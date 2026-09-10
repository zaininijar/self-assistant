# Assistant Z

macOS floating voice assistant. Speak to open or quit apps from an always-on-top panel.

## Features

- Floating panel (stays above other windows)
- Speech recognition (English / Indonesian commands)
- Open or quit apps by voice (`open Safari`, `buka Notes`, `quit Music`)

## Stack

- SwiftUI + AppKit
- Speech framework
- AVFoundation

## Requirements

- macOS
- Xcode
- Microphone + Speech Recognition permission

## Run

1. Open `AssistantZ.xcodeproj` in Xcode
2. Select the **AssistantZ** scheme
3. Build and run

On first launch, allow microphone and speech recognition when prompted.

## Voice commands

| Command | Action |
|---------|--------|
| `open <app>` / `buka <app>` | Launch an app |
| `close <app>` / `quit <app>` / `tutup <app>` | Quit an app |
| `clear` | Clear the transcript |

## License

Private / personal project.
