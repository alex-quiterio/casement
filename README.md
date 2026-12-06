<div align="center">

<img src="docs/icon.png" width="128" height="128" alt="Casement icon">

# Casement

**Windows, where you want them.**

A tiny, modern window manager for macOS, in the spirit of the classic Spectacle.<br>
It lives in your menu bar, snaps windows with one keystroke, and shows a glassy badge every time a window moves.

[![Download for Mac](https://img.shields.io/badge/Download_for_Mac-6b5cff?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/alex-quiterio/casement/releases/latest/download/Casement.zip)
&nbsp;
[![Website](https://img.shields.io/badge/Website-29c7f5?style=for-the-badge&logo=safari&logoColor=white)](https://alex-quiterio.github.io/casement/)

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![Universal](https://img.shields.io/badge/Apple_silicon_%26_Intel-universal-555)

</div>

---

## ✨ Highlights

- **Snap with a keystroke:** halves, quarters, thirds, center and fill. Press a half again to cycle ½ → ⅔ → ⅓.
- **Jump across displays:** send a window to your next or previous screen. It keeps its relative size and position.
- **Undo any move:** ⌥⌘Z puts the window back, ⌥⇧⌘Z redoes the move.
- **Feels native:** a SwiftUI menu bar panel with every layout, a HUD after each move, and no Dock icon.
- **Light and private:** about a 1 MB download, no network access, no telemetry. It only needs Accessibility access.

## ⌨️ Shortcuts

The classic Spectacle defaults, so your fingers already know them.

| | Action | Shortcut | Notes |
|---|---|---|---|
| ◧ | Left / Right half | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>←</kbd> / <kbd>→</kbd> | press again: ⅔, then ⅓ |
| ⬒ | Top / Bottom half | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>↑</kbd> / <kbd>↓</kbd> | press again: ⅔, then ⅓ |
| ◰ | Top left / Top right | <kbd>⌃</kbd><kbd>⌘</kbd><kbd>←</kbd> / <kbd>→</kbd> | |
| ◱ | Bottom left / Bottom right | <kbd>⌃</kbd><kbd>⇧</kbd><kbd>⌘</kbd><kbd>←</kbd> / <kbd>→</kbd> | |
| ■ | Fill screen | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>F</kbd> | |
| ▣ | Center | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>C</kbd> | keeps the window's size |
| ▥ | Next / Previous third | <kbd>⌃</kbd><kbd>⌥</kbd><kbd>→</kbd> / <kbd>←</kbd> | vertical thirds on portrait screens |
| 🖥 | Next / Previous display | <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>→</kbd> / <kbd>←</kbd> | keeps relative size and position |
| ⤢ | Larger / Smaller | <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⇧</kbd><kbd>→</kbd> / <kbd>←</kbd> | |
| ↶ | Undo / Redo move | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>Z</kbd> / <kbd>⌥</kbd><kbd>⇧</kbd><kbd>⌘</kbd><kbd>Z</kbd> | |

You can also click any tile in the menu bar panel.

## 📦 Install

1. **[Download Casement.zip](https://github.com/alex-quiterio/casement/releases/latest/download/Casement.zip)**, unzip it, and drag **Casement** into **Applications**.
2. **Allow it to open.** Casement isn't notarized by Apple, so the first launch is blocked.
   Open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway**. Or run:
   ```sh
   xattr -dr com.apple.quarantine /Applications/Casement.app
   ```
3. **Grant Accessibility access** under **Privacy & Security → Accessibility**. The panel shows **Active** once it's ready.
4. Turn on **Launch at login** in the panel, then press <kbd>⌥</kbd><kbd>⌘</kbd><kbd>←</kbd>.

### Build from source

```sh
git clone https://github.com/alex-quiterio/casement.git
cd casement
./scripts/install.sh     # builds, copies to ~/Applications, launches
./scripts/uninstall.sh   # quits and removes it
```

Only the Xcode Command Line Tools are needed.

> [!NOTE]
> A source build is ad-hoc signed, so macOS treats each rebuild as a new app.
> After reinstalling, remove Casement from the Accessibility list and add it again.
> To avoid this, set `SIGN_IDENTITY` to a developer certificate before running the script.

## 🛠 Develop

```sh
swift build
swift test                      # layout geometry tests (needs Xcode for swift-testing)
./scripts/bundle.sh             # build/Casement.app (UNIVERSAL=1 for arm64 + x86_64)
./scripts/release.sh            # universal build, zip, and GitHub release
```

| Path | What lives there |
|---|---|
| `Sources/CasementCore` | Pure window geometry. No AppKit, fully tested. |
| `Sources/Casement` | The app: global hotkeys (Carbon), window moves (Accessibility API), SwiftUI panel and HUD. |
| `Support/` | What goes into the app bundle: `Info.plist` and the icon. |
| `scripts/` | Build, install, uninstall and release scripts, and the icon generator. |
| `docs/` | The download page, served by GitHub Pages. |

The project builds with the Command Line Tools alone, so it avoids SwiftUI macros (`@State`, `@Observable`) whose plugin ships only with Xcode.

### Shipping a release

1. Bump `CFBundleShortVersionString` in `Support/Info.plist`.
2. Run `./scripts/release.sh`. It tags `v<version>` and uploads `Casement.zip`.
3. The download buttons point at `releases/latest/download/Casement.zip`, so they pick up the new build on their own.
