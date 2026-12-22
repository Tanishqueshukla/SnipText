# SnipText

Free macOS menu bar app. Press a hotkey, drag a box on screen, and the text inside is copied to your clipboard. Works offline.

## Features

- Hotkey: Command + Shift + 2.
- Drag to select any area of the screen.
- Text is read with the built-in macOS Vision OCR.
- Result goes straight to the clipboard.
- History of the last 15 snips. Click one to copy it again.
- Small toast shows how many characters were copied.
- No account, no network, no cost.

## Requirements

- macOS 13 or newer.
- Screen Recording permission (macOS will ask on first use).

## Build

```sh
./build.sh
open SnipText.app
```

Needs the Swift compiler (`swiftc`), which ships with Xcode or the Command Line Tools.

## Use

1. Click the ✂︎ icon in the menu bar, or press Command + Shift + 2.
2. Drag a box over the text you want.
3. The text is on your clipboard. Paste it anywhere.

## Notes

- OCR quality depends on the text size and contrast.
- The first run may ask for Screen Recording permission. Open System Settings, Privacy and Security, Screen Recording, and turn it on for SnipText. If you rebuild the app from source without a stable signing certificate, macOS can ask again.

## License

MIT. See LICENSE.
