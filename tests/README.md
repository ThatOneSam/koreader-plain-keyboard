# Emulator test

`2-zz-plainkeyboard-test.lua` is a KOReader user patch that drives the plugin's keyboard headless in the KOReader emulator. It is not part of the plugin.

1. Copy `2-zz-plainkeyboard-test.lua` into the emulator's `koreader/patches/` folder, and `plainkeyboard.koplugin` into `koreader/plugins/`.
2. Set `PLAINKB_TEST_OUT` to a screenshot path prefix (for example `/out/plainkb`), then start the emulator.
3. Read the run output. Lines start with `PLAINKB`; every check should print `PASS`, and the run ends with `PLAINKB done`.

Never install this patch on a real device.
