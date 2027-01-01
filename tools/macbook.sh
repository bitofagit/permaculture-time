#!/bin/bash
# Run with bash tools/macbook.sh /absolute/path/to/new.zip on an Apple silicon Mac.
# Export to a private staging directory. The public Low Res package keeps both architectures.
set -eu
out="${1:?Supply a new output zip path}"
test ! -e "$out" || { echo "Choose a new output path" >&2; exit 1; }
root="$(cd "$(dirname "$0")/.." && pwd)"
staging="$(mktemp -d "${TMPDIR:-/tmp}/permatime.XXXXXXXX")"
echo "Low Res arm64 staging directory $staging"
"${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}" --headless --path "$root" --log-file "$staging/export.log" --export-release "Mac - Low Res" "$staging/universal.zip"
ditto -x -k "$staging/universal.zip" "$staging/game"
app="$staging/game/Permaculture Time.app"
binary="$app/Contents/MacOS/Permaculture Time"
# Godot ships a universal template. Keep only its native arm64 slice in
# this copy and renew the local playtest signature after changing the app.
lipo "$binary" -thin arm64 -output "$staging/arm64"
mv "$staging/arm64" "$binary"
chmod 755 "$binary"
test "$(lipo -archs "$binary")" = arm64
codesign --force --sign - --timestamp=none "$app"
codesign --verify --deep --strict --verbose=2 "$app"
ditto -c -k --norsrc --keepParent "$app" "$out"
unzip -tq "$out"
