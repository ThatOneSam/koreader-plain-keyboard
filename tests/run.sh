#!/usr/bin/env bash
# Runs the plugin inside a real, headless KOReader and fails unless every check passes.
# usage: tests/run.sh <unpacked koreader-linux folder> [screenshot folder]
set -euo pipefail

koreader=$(realpath "$1")
out=${2:-test-output}
mkdir -p "$out"
out=$(realpath "$out")
repo=$(realpath "$(dirname "$0")/..")

# A throwaway profile, so a run never touches real KOReader settings.
profile=$(mktemp -d)
trap 'rm -rf "$profile"' EXIT
mkdir -p "$profile/koreader/plugins" "$profile/koreader/patches"
cp -r "$repo/simplekeyboard.koplugin" "$profile/koreader/plugins/"
cp "$repo/tests/2-zz-simplekeyboard-test.lua" "$profile/koreader/patches/"
# No first-run colour notice, and an on-screen keyboard even though a PC has a real one, so the
# screenshots show the keyboard.
echo 'return { ["color_rendering"] = false, ["virtual_keyboard_enabled"] = true }' > "$profile/koreader/settings.reader.lua"
# The test starts when a book opens, so give it one.
echo "Keyboard test." > "$profile/book.txt"

status=0
XDG_CONFIG_HOME="$profile" SDL_VIDEO_DRIVER=offscreen SIMPLEKB_TEST_OUT="$out/keyboard" \
EMULATE_READER_W=1072 EMULATE_READER_H=1448 EMULATE_READER_DPI=300 \
    timeout 120 "$koreader/bin/koreader" "$profile/book.txt" > "$out/koreader.log" 2>&1 || status=$?

if ! grep '^SIMPLEKB' "$out/koreader.log"; then
    echo "The test never started. Last lines of the KOReader log:"
    tail -n 40 "$out/koreader.log"
fi
# KOReader can exit with 0 without running the test, so require the final line too.
if [ "$status" -ne 0 ] || ! grep -qx 'SIMPLEKB result=PASS' "$out/koreader.log"; then
    echo "FAILED (KOReader exit status $status)"
    exit 1
fi
