#!/usr/bin/env python3
"""Read-only checker for a farm-game WAV take library (Python 3.9+, stdlib only).

Usage
  python3 check_takes.py <folder> [--manifest /path/to/Recording.csv]

Scans only direct files named *.wav in <folder>, sorted, with no recursion and
without following symlinks. Never writes, deletes, plays, or records audio.

Optional UTF-8 CSV manifest columns: Filename, Status (Connected or Planned).
Other columns are ignored. If --manifest is omitted, Recording.csv next to this
script is used when present; otherwise manifest matching is skipped.

Expected take names: lower_snake_stem_01.wav through stem_08.wav.
Preferred audio: 16-bit signed little-endian PCM, 48000 Hz, mono (stereo accepted).
File size cap: 8 MiB. Compressed WAV is refused.

Exit codes: 0 good or warnings only; 1 one or more invalid WAV files; 2 bad invocation.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import math
import os
import re
import struct
from array import array
import filecmp
import sys
import wave
from pathlib import Path

MAX_BYTES = 8 * 1024 * 1024
NAME_RE = re.compile(r"^([a-z][a-z0-9]*(?:_[a-z0-9]+)*)_(0[1-8])\.wav$")
LOOSE_RE = re.compile(r"^(.+)_([0-9]{1,2})\.(wav|WAV)$")
SILENCE_ABS = 64
CLIP_ABS = 32767
HEAD_TAIL_SEC = 0.75
CLIP_RUN_SEC = 0.001
BLANK_PEAK_DB = -60.0
MISSING_RUN = 3


def db_fs(amplitude: float) -> float:
    """Convert a linear 16-bit amplitude to dBFS; silence maps to -inf."""
    if amplitude <= 0.0:
        return float("-inf")
    return 20.0 * math.log10(amplitude / 32768.0)


def fmt_db(value: float) -> str:
    return "-inf" if math.isinf(value) else f"{value:.1f}"


def is_direct_wav(folder: Path, name: str) -> bool:
    """True for a non-symlink regular file whose name ends with .wav (any case)."""
    if not name.lower().endswith(".wav"):
        return False
    path = folder / name
    try:
        if path.is_symlink():
            return False
        return path.is_file()
    except OSError:
        return False


def list_wavs(folder: Path) -> list[str]:
    """Return sorted direct WAV names; skip subfolders and symlink entries."""
    names = []
    try:
        entries = os.listdir(folder)
    except OSError as exc:
        raise SystemExit(f"cannot list folder: {exc}") from exc
    for name in entries:
        if is_direct_wav(folder, name):
            names.append(name)
    names.sort()
    return names


def load_manifest(path: Path) -> dict[str, str]:
    """Load Filename -> Status from a UTF-8 CSV; require Filename and Status."""
    rows: dict[str, str] = {}
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        fields = reader.fieldnames or []
        if "Filename" not in fields or "Status" not in fields:
            raise ValueError("manifest needs Filename and Status columns")
        for row in reader:
            name = (row.get("Filename") or "").strip()
            status = (row.get("Status") or "").strip()
            if name:
                rows[name] = status
    return rows


def resolve_manifest(explicit: str | None) -> tuple[dict[str, str] | None, str]:
    """Return manifest map and a short note; None means matching is skipped."""
    if explicit:
        path = Path(explicit)
        if path.is_symlink() or not path.is_file():
            raise FileNotFoundError(f"manifest not found: {path}")
        return load_manifest(path), str(path)
    beside = Path(__file__).resolve().parent / "Recording.csv"
    if beside.is_file() and not beside.is_symlink():
        return load_manifest(beside), str(beside)
    return None, "none (matching skipped)"


def filename_notes(name: str, known: set[str]) -> list[str]:
    """Warn on case errors, padding, take range, and near-miss stem typos."""
    notes = []
    match = NAME_RE.match(name)
    if match:
        return notes
    lower = name.lower()
    if NAME_RE.match(lower) and name != lower:
        notes.append(f"case error; expected {lower}")
        return notes
    loose = LOOSE_RE.match(name)
    if loose:
        stem, take, ext = loose.group(1), loose.group(2), loose.group(3)
        hint_stem = re.sub(r"[^a-z0-9]+", "_", stem.lower()).strip("_")
        hint = f"{hint_stem}_{int(take):02d}.wav" if take.isdigit() else f"{hint_stem}_01.wav"
        if ext != "wav":
            notes.append("filename exception: use a lowercase .wav extension")
        if not take.startswith("0") or len(take) != 2 or not ("01" <= take <= "08"):
            notes.append(f"filename exception: takes must be _01.wav through _08.wav (hint: {hint})")
        if stem != stem.lower() or not re.fullmatch(r"[a-z][a-z0-9]*(?:_[a-z0-9]+)*", stem.lower()):
            notes.append(f"filename exception: use a lower_snake stem (hint: {hint})")
        if not notes:
            notes.append(f"filename exception: expected {hint}")
    else:
        notes.append("filename exception: expected lower_snake_stem_01.wav .. _08.wav")
    for other in sorted(known):
        if other != name and other.lower() == lower:
            notes.append(f"case/stem clash with {other}")
            break
        if other != name and _near_name(lower, other.lower()):
            notes.append(f"possible stem typo versus {other}")
            break
    return notes


def _near_name(a: str, b: str) -> bool:
    """True when two names differ by one insertion, deletion, or substitution."""
    if a == b or abs(len(a) - len(b)) > 1:
        return False
    if len(a) == len(b):
        return sum(x != y for x, y in zip(a, b)) == 1
    shorter, longer = (a, b) if len(a) < len(b) else (b, a)
    i = j = skips = 0
    while i < len(shorter) and j < len(longer):
        if shorter[i] == longer[j]:
            i += 1
            j += 1
        else:
            skips += 1
            j += 1
            if skips > 1:
                return False
    return True


def read_pcm(path: Path) -> tuple[dict, array | None, str | None]:
    """Validate WAV header and sample length; return info, samples, or error."""
    info: dict = {"path": path}
    try:
        size = path.stat().st_size
    except OSError as exc:
        return info, None, f"cannot stat file ({exc})"
    info["size"] = size
    if size > MAX_BYTES:
        return info, None, f"file exceeds 8 MiB cap ({size} bytes)"
    if size < 12:
        return info, None, "truncated file; not a RIFF/WAVE header"
    try:
        with path.open("rb") as raw:
            header = raw.read(12)
    except OSError as exc:
        return info, None, f"cannot read file ({exc})"
    if header[0:4] != b"RIFF" or header[8:12] != b"WAVE":
        return info, None, "not a RIFF/WAVE file"
    try:
        with wave.open(str(path), "rb") as wav:
            comptype = wav.getcomptype()
            channels = wav.getnchannels()
            sampwidth = wav.getsampwidth()
            rate = wav.getframerate()
            nframes = wav.getnframes()
            frames = wav.readframes(min(nframes, MAX_BYTES))
    except wave.Error as exc:
        return info, None, f"wave header rejected ({exc}); compressed audio is refused"
    except (EOFError, struct.error, ValueError, OverflowError):
        return info, None, "truncated WAV data"
    except OSError as exc:
        return info, None, f"cannot read WAV ({exc})"
    info.update(channels=channels, sampwidth=sampwidth, rate=rate, nframes=nframes, comptype=comptype)
    if comptype != "NONE":
        return info, None, f"compressed audio refused ({comptype})"
    if sampwidth != 2:
        return info, None, f"need 16-bit signed little-endian PCM, got sampwidth {sampwidth}"
    if channels not in (1, 2) or rate < 1:
        return info, None, "invalid channel count or sample rate in header"
    expected = nframes * channels * sampwidth
    if len(frames) != expected:
        return info, None, f"sample length mismatch: header {expected} bytes, read {len(frames)}"
    if nframes == 0:
        return info, None, "empty sample data"
    samples = array("h")
    samples.frombytes(frames)
    if sys.byteorder != "little":
        samples.byteswap()
    return info, samples, None


def analyze_samples(samples: array, channels: int, rate: int) -> dict:
    """Measure peak, RMS, clipping runs, head/tail silence, and blank takes."""
    peak = 0
    acc = 0.0
    clip_run = clip_best = 0
    clip_need = max(8, int(rate * CLIP_RUN_SEC))
    for sample in samples:
        mag = -sample if sample < 0 else sample
        if mag > peak:
            peak = mag
        acc += float(sample) * float(sample)
        if mag >= CLIP_ABS or sample == -32768:
            clip_run += 1
            if clip_run > clip_best:
                clip_best = clip_run
        else:
            clip_run = 0
    rms = math.sqrt(acc / len(samples))
    nframes = len(samples) // channels
    head = tail = 0
    while head < nframes and _frame_silent(samples, head, channels):
        head += 1
    while tail < nframes - head and _frame_silent(samples, nframes - 1 - tail, channels):
        tail += 1
    duration = nframes / float(rate)
    return {
        "peak_db": db_fs(peak),
        "rms_db": db_fs(rms),
        "duration": duration,
        "clip_best": clip_best,
        "clip_need": clip_need,
        "head_sec": head / float(rate),
        "tail_sec": tail / float(rate),
        "blank": peak == 0 or db_fs(peak) < BLANK_PEAK_DB,
    }


def _frame_silent(samples: array, frame: int, channels: int) -> bool:
    base = frame * channels
    for offset in range(channels):
        mag = samples[base + offset]
        if mag < 0:
            mag = -mag
        if mag > SILENCE_ABS:
            return False
    return True


def missing_run_notes(names: list[str]) -> list[str]:
    """Warn when a stem skips an unreasonably long run of take numbers."""
    takes: dict[str, set[int]] = {}
    for name in names:
        match = NAME_RE.match(name.lower())
        if match:
            takes.setdefault(match.group(1), set()).add(int(match.group(2)))
    notes = []
    for stem, present in sorted(takes.items()):
        missing = [n for n in range(1, max(present)) if n not in present]
        run = best = 0
        for n in range(1, max(present)):
            if n not in present:
                run += 1
                best = max(best, run)
            else:
                run = 0
        if best >= MISSING_RUN:
            shown = ", ".join(f"{stem}_{n:02d}.wav" for n in missing)
            notes.append(f"{stem}: missing run of {best} takes ({shown})")
    return notes


def file_digest(path: Path) -> str:
    data = path.read_bytes()
    return hashlib.sha256(data).hexdigest()


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="check_takes.py",
        description="Read-only WAV take checker for a farm-game recording library.",
        epilog="Exit 0 good/warnings, 1 invalid WAVs, 2 bad invocation.",
    )
    parser.add_argument("folder", help="folder of direct WAV takes (not scanned recursively)")
    parser.add_argument("--manifest", help="UTF-8 CSV with Filename,Status (Connected or Planned)")
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(sys.argv[1:] if argv is None else argv)
    folder = Path(args.folder)
    if folder.is_symlink() or not folder.is_dir():
        print(f"bad invocation: folder not found: {folder}", file=sys.stderr)
        print("usage: python3 check_takes.py <folder> [--manifest /path/to/Recording.csv]", file=sys.stderr)
        return 2
    try:
        manifest, manifest_note = resolve_manifest(args.manifest)
    except (OSError, ValueError, csv.Error) as exc:
        print(f"bad invocation: {exc}", file=sys.stderr)
        return 2

    names = list_wavs(folder)
    known = set(names)
    if manifest:
        known.update(manifest)
    print(f"check_takes: {folder}")
    print(f"manifest: {manifest_note}")
    print(f"WAV files {len(names)}")

    valid_names = set()
    invalid = warnings = 0
    digests: dict[str, list[str]] = {}

    for name in names:
        path = folder / name
        notes = filename_notes(name, known)
        if manifest is not None:
            status = manifest.get(name)
            if status is None:
                lower_hits = [key for key in manifest if key.lower() == name.lower()]
                if lower_hits:
                    notes.append(f"manifest name differs by case: {lower_hits[0]}")
                    status = manifest[lower_hits[0]]
                else:
                    notes.append("not listed in manifest")
            if status == "Planned":
                notes.append("file exists but manifest Status is Planned (expected Connected)")
            elif status and status != "Connected":
                notes.append(f"manifest Status {status!r} is not Connected or Planned")

        info, samples, error = read_pcm(path)
        if error:
            invalid += 1
            print(f"INVALID  {name}: {error}")
            for note in notes:
                warnings += 1
                print(f"WARN     {name}: {note}")
            continue

        valid_names.add(name)
        metrics = analyze_samples(samples, info["channels"], info["rate"])
        print(
            f"OK       {name}  {metrics['duration']:.2f}s  "
            f"{info['channels']}ch  {info['rate']} Hz  "
            f"peak {fmt_db(metrics['peak_db'])} dBFS  RMS {fmt_db(metrics['rms_db'])} dBFS"
        )
        if info["rate"] != 48000:
            notes.append(f"{info['rate']} Hz; 48000 Hz preferred")
        if info["channels"] == 2:
            notes.append("stereo accepted; mono preferred")
        elif info["channels"] != 1:
            notes.append(f"{info['channels']} channels; mono preferred, stereo accepted")
        if metrics["blank"]:
            notes.append("blank recording (near-silent peak)")
        else:
            if metrics["head_sec"] >= HEAD_TAIL_SEC:
                notes.append(f"excessive head silence ({metrics['head_sec']:.2f}s)")
            if metrics["tail_sec"] >= HEAD_TAIL_SEC:
                notes.append(f"excessive tail silence ({metrics['tail_sec']:.2f}s)")
        if metrics["clip_best"] >= metrics["clip_need"]:
            notes.append(f"sustained clipping ({metrics['clip_best']} samples)")
        try:
            digest = file_digest(path)
        except OSError as exc:
            invalid += 1
            print(f"INVALID  {name}: cannot re-read for duplicate check ({exc})")
            continue
        digests.setdefault(digest, []).append(name)
        for note in notes:
            warnings += 1
            print(f"WARN     {name}: {note}")

    for group in digests.values():
        if len(group) < 2:
            continue
        for name in group[1:]:
            if filecmp.cmp(folder / name, folder / group[0], shallow=False):
                warnings += 1
                print(f"WARN     {name} matches {group[0]} byte for byte")

    if manifest:
        live = {k for k, v in manifest.items() if v == "Connected"}
        all_stems = {k[:-7] for k in live}
        present = {k[:-7] for k in valid_names if k in live}
        print(f"Connected cues with recordings  {len(present)} / {len(all_stems)}")

    for note in missing_run_notes(names):
        warnings += 1
        print(f"WARN     {note}")

    print(f"summary: {len(names)} files, {invalid} invalid, {warnings} warnings")
    if not names:
        print("empty folder is valid – add stem_01.wav takes when ready")
    return 1 if invalid else 0


if __name__ == "__main__":
    sys.exit(main())
