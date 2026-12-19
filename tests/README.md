# Emulator test

`2-zz-simplekeyboard-test.lua` is a KOReader user patch that drives the plugin's keyboard headless in the KOReader emulator. It is not part of the plugin.

GitHub runs it on every push to `main` and on every pull request, and keeps the screenshots with each run.

To run it yourself on Linux:

1. Download `koreader-linux-x86_64-<version>.tar.xz` from the [KOReader releases](https://github.com/koreader/koreader/releases) and unpack it into a folder named `koreader-linux`.
2. Run `bash tests/run.sh koreader-linux`.
3. Read the output. Every check should print `PASS`. The screenshots and the full log are in `test-output`.

Never install this patch on a real device.
