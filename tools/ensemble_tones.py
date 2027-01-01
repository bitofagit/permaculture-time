"""Rebuild single-note instruments for the parlour with Python 3.

No sound packs or input recordings are used. File suffixes give the MIDI
root pitch (60 = middle C). Run from the game project root.
"""
from array import array
from math import cos, exp, sin, sqrt, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave


RATE = 24_000
OUT = Path("audio/parlour")


def bass(p, t, air):
    # The pluck goes quiet long before the wooden body stops ringing.
    p += .052 * (1 - exp(-51 * t))
    body = (sin(p) + .55 * sin(2 * p + .38) + .27 * sin(3 * p + 1.9)
            + .15 * sin(4.002 * p + .41) + .07 * sin(6.007 * p))
    pluck = .12 * sin(7.011 * p) + .075 * sin(10.03 * p) + .32 * air
    return body * exp(-.86 * t) + pluck * exp(-15 * t)


def strings(p, t, air):
    # A central bow and two quieter desks with independent pitch motion.
    swell = 1 - exp(-2.6 * t)
    bow = sin(p) + .44 * sin(2 * p + .6) + .25 * sin(3 * p + 1.5)
    bow += .14 * sin(4 * p) + .09 * sin(5 * p + .9) + .035 * sin(7 * p)
    for detune, rate, phase in ((.9974, 4.8, .5), (1.0021, 5.3, -1.2)):
        q = p * detune + phase + .19 * swell * sin(tau * rate * t + phase)
        bow += .31 * (sin(q) + .52 * sin(2 * q + .4) + .21 * sin(3 * q))
    return (bow + .043 * air) * (1 + .11 * sin(3.2 * t)) * exp(-.31 * t)


def reed(p, t, air):
    p += .11 * sin(tau * 5.1 * t) * (1 - exp(-3.7 * t))
    pipe = sin(p) + .13 * sin(2 * p + .1) + .32 * sin(3 * p + .37)
    pipe += .056 * sin(5 * p) + .021 * sin(7 * p + 1.6)
    breath = air * (.048 + .34 * exp(-20 * t))
    return (pipe + breath) * (.95 + .05 * sin(tau * 4.8 * t)) * exp(-.42 * t)


def bell(p, t, air):
    # Non-harmonic modes of a lightly struck bar under a soft mallet.
    return (sin(p) * exp(-1.21 * t) + .26 * sin(2.003 * p) * exp(-2.14 * t)
            + .25 * sin(3.984 * p) * exp(-3.5 * t)
            + .12 * sin(7.12 * p) * exp(-7.4 * t) + .19 * air * exp(-81 * t))


def chip(p, t, air):
    # Rounded pulse with a little quantisation inside the envelope.
    p += .062 * sin(35 * t)
    pulse = sin(p) + .255 * sin(3 * p) + .11 * sin(5 * p) + .052 * sin(7 * p)
    return round(pulse * 16) / 16 * exp(-1.25 * t)


# Instrument, root keys, sample length, attack and release in seconds.
BANK = (
    (bass, (36, 48), 3.5, .007, .44),
    (strings, (48, 60, 72), 4.8, .089, 1.3),
    (reed, (60, 72, 84), 3.9, .032, .93),
    (bell, (72, 84), 3.1, .004, .42),
    (chip, (60, 72), 2.1, .011, .32),
)


def render(tone, key, seconds, attack, release):
    frames = round(seconds * RATE)
    step = tau * 440 * 2 ** ((key - 69) / 12) / RATE
    rng = Random(tone.__name__ + str(key))
    values = []
    air = 0.
    for i in range(frames):
        t = i / RATE
        air += .32 * (rng.uniform(-1, 1) - air)
        fade = min(1., (frames - 1 - i) / (RATE * release))
        env = (1 - exp(-t / attack)) * fade * fade * (3 - 2 * fade)
        values.append(tone(i * step, t, air) * env)

    # Match the body of the note before limiting the largest peaks.
    part = values[RATE // 10:RATE // 2]
    level = sqrt(sum(x*x for x in part) / len(part))
    drive = .23 / level
    values = [tanh(x * drive) for x in values]
    # Keep the endpoints at zero, including when correcting a DC bias.
    dc = sum(values) / frames
    values = [x - dc * (1 - cos(tau * i / frames))
              for i, x in enumerate(values)]
    peak = {chip: .51, reed: .53}.get(tone, .6)
    scale = peak * 32767 / max(map(abs, values))
    data = array("h", (round(x * scale) for x in values))
    if sys.byteorder == "big":
        data.byteswap()
    path = OUT / f"{tone.__name__}{key}.wav"
    with wave.open(str(path), "wb") as f:
        f.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        f.writeframes(data.tobytes())


if __name__ == "__main__":
    for tone, keys, duration, attack, release in BANK:
        for key in keys:
            render(tone, key, duration, attack, release)
