# Simple English Keyboard
[![Emulator tests](https://github.com/ThatOneSam/koreader-simple-english-keyboard/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/ThatOneSam/koreader-simple-english-keyboard/actions/workflows/test.yml)
[![Downloads](https://img.shields.io/github/downloads/ThatOneSam/koreader-simple-english-keyboard/total?color=blue&label=Downloads)](https://github.com/ThatOneSam/koreader-simple-english-keyboard/releases)

A KOReader plugin that adds an "English (simple)" on-screen keyboard layout for everyday note typing.

> **Heads up:** this plugin is entirely vibe-coded. I built it with an AI assistant to fix a problem I kept running into myself: typing a quick note on a highlight shouldn't mean hunting for the apostrophe. It works for me, but no seasoned KOReader developer has reviewed it. Use it at your own risk. Issues and pull requests are welcome.

## Why

KOReader's stock English layout is built for power users. Its punctuation keys carry regex and CSS characters, its symbol page is full of maths, and the apostrophe is only reachable by swiping. Simple English Keyboard puts the common punctuation where you expect it and leaves the rest of KOReader alone.

## What's different

- Digits 1-0 in the top row, QWERTY below.
- A dedicated apostrophe key to the right of L (tap for ', swipe up for ").
- Comma and full stop on the bottom row, with ! and ? on swipe up.
- A symbols page with the characters you need for writing, and cursor keys in place of comma and full stop.
- A second symbols page (Shift on the symbols page) with currency, marks, and common maths signs.
- Type two spaces after a word or number to get ". " (the same as phone keyboards).
- No maths symbols on the letters page. The X key has no Σ label and no Σ on its swipe.

Everything else works as stock: hold a letter for accents, hold backspace to delete to the start of the line, swipe left on backspace to delete a word, and hold ← or → to jump to the start or end of the line.

## Layout

Letters page:

<img src="images/letters.png" alt="The letters page" width="480">

```
 1 2 3 4 5 6 7 8 9 0
  q w e r t y u i o p
   a s d f g h j k l '
   Shift z x c v b n m Backspace
 [123] [🌐] , [    space    ] . [Enter]
```

Symbols page (reached with [123]; press [ABC] to go back):

<img src="images/symbols.png" alt="The symbols page" width="480">

```
 ! @ # $ % & * ( ) ^
  - _ = + / \ : ; ? …
   ' " “ ” ‘ ’ « » ` |
   Shift [ ] { } < > # Backspace
 [ABC] [🌐] ← [    space    ] → [Enter]
```

Symbols page 2 (Shift on the symbols page):

<img src="images/symbols2.png" alt="The second symbols page" width="480">

```
 € £ ¥ ¢ ° § ¶ © ® ™ / – — • · ± × ÷ ≠ ≈ ~ / < > ≤ ≥ ¡ ¿ ‹ › ‰ № / ½ ¼ ¾ ¹ ² ³ †
```

Use [🌐] to switch to another keyboard layout you have enabled.

## Install

1. Download this repository: on GitHub choose Code > Download ZIP, or use a release.
2. Unzip it and copy the `simplekeyboard.koplugin` folder into KOReader's `plugins` folder:
   - Kindle: `koreader/plugins/` on the USB drive.
   - Kobo: `.adds/koreader/plugins/`.
3. Restart KOReader.
4. Open the top menu, then ⚙ Settings > Device > Keyboard > Keyboard layouts, and tick "English (simple) (en_simple)".

To type with it, open any text field. Switch between layouts with the 🌐 key.

### Upgrading from Plain Keyboard 1.0.0

Version 1.1.0 changed the plugin's name. Untick "English (plain) (en_plain)" in Keyboard layouts and delete the `plainkeyboard.koplugin` folder. Then install as above.

## Uninstall

1. Open the top menu, then ⚙ Settings > Device > Keyboard > Keyboard layouts, and untick "English (simple) (en_simple)". Do this first: if the plugin is removed while it is still ticked, the 🌐 key cycles to a missing layout and one tap does nothing.
2. Delete the `simplekeyboard.koplugin` folder from KOReader's `plugins` folder.
3. Restart KOReader. It falls back to the stock English layout.

## Compatibility

Tested on KOReader v2026.07.2 on a Kindle (firmware 5.20.1) and in the desktop emulator. It should also work on other KOReader devices (Kobo, PocketBook, Android), because it only uses KOReader's own keyboard code. Reports from other devices are welcome: if it works or breaks for you, please open an issue on the repository.

Uses KOReader's own key popups (accents on hold) at runtime.

## License

AGPL-3.0-or-later (KOReader itself is AGPL-3.0). See `LICENSE`.

Not affiliated with the KOReader project.
