# Casement

A tiny, modern window manager for macOS, in the spirit of the classic Spectacle app.
It lives in the menu bar, snaps windows with keyboard shortcuts, and shows a glassy badge every time a window moves.

Requires macOS 14 or later. Built and tested on macOS 27.

## Shortcuts

| Action | Shortcut | Notes |
|---|---|---|
| Left / Right half | ⌥⌘← / ⌥⌘→ | press again: ⅔, then ⅓ |
| Top / Bottom half | ⌥⌘↑ / ⌥⌘↓ | press again: ⅔, then ⅓ |
| Top left / Top right | ⌃⌘← / ⌃⌘→ | |
| Bottom left / Bottom right | ⌃⇧⌘← / ⌃⇧⌘→ | |
| Fill screen | ⌥⌘F | |
| Center | ⌥⌘C | keeps the window's size |
| Next / Previous third | ⌃⌥→ / ⌃⌥← | vertical thirds on portrait screens |
| Next / Previous display | ⌃⌥⌘→ / ⌃⌥⌘← | keeps relative size and position |
| Larger / Smaller | ⌃⌥⇧→ / ⌃⌥⇧← | |
| Undo / Redo move | ⌥⌘Z / ⌥⇧⌘Z | |

You can also click any tile in the menu bar panel.

## Install

```sh
./scripts/install.sh   # builds, copies to ~/Applications, launches
```

On first launch, allow Casement under **System Settings → Privacy & Security → Accessibility**.
The panel shows **Active** once access is granted. Turn on **Launch at login** in the panel.

Casement is ad-hoc signed, so macOS treats each rebuild as a new app.
After reinstalling, remove Casement from the Accessibility list and add it again.
To avoid this, set `SIGN_IDENTITY` to a developer certificate before running the script.

## Develop

```sh
swift build
swift test             # layout geometry tests
./scripts/bundle.sh    # build/Casement.app
```

- `Sources/CasementCore`: pure window geometry, no AppKit, fully tested.
- `Sources/Casement`: the app: global hotkeys (Carbon), window moves (Accessibility API), SwiftUI menu bar panel and HUD.

The project builds with the Command Line Tools alone, so it avoids SwiftUI macros (`@State`, `@Observable`) whose plugin ships only with Xcode.
