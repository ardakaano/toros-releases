# Changelog

Toros for macOS. Newest first. Each entry mirrors the GitHub release notes for that tag, and lists the
assets shipped with it. The app is closed-source; this repository hosts the downloads, the notes and the
issue tracker.

Install or update:

```sh
curl -fsSL https://raw.githubusercontent.com/ardakaano/toros-releases/main/install.sh | bash
```

## 0.1.4 — 2026-10-16

**Toros now tells you when an update is available.**

- An **Update Available** button appears in the title bar when a newer release exists. It opens a window
  with the steps, a *Download* button (the signed and notarized DMG), the one-line installer, *Release
  Notes*, *Skip This Version* and *Not Now*.
- **Toros → Check for Updates…** (and Settings → About) asks right away and always answers.
- Toros never downloads or installs anything by itself: it is a notice, not an auto-updater.

**A change in what Toros does on the network.** Until this version Toros made no connections of its own.
From 0.1.4 it asks GitHub **once a day** whether a newer release exists: one HTTPS request to
`api.github.com`, carrying the app name and version and your IP address, nothing else. It can be switched
off in Settings → General → Privacy, after which Toros makes no network connections of its own.

Assets: `Toros-0.1.4.dmg`, `Toros-0.1.4.dmg.sha256`.

## 0.1.3 — 2026-10-16

**Drag and drop.** Drop a file, a folder or an image onto a terminal and its path is typed at the prompt,
escaped for the shell. Handy for giving a screenshot or a folder to Claude Code, OpenCode or Codex.

- **Files and folders** become their paths (spaces, quotes, `$`, brackets and the like are escaped). Drop
  several at once and you get all of them.
- **Images** dragged out of a browser, Preview or a design tool (where there is no file) are saved as a PNG
  in `~/Library/Caches/Toros/DroppedImages` and the path is typed. Those copies are deleted after 7 days.
- A file name containing a line break can never run as a command.
- Works with both engines (Ghostty and the SwiftTerm fallback).

Assets: `Toros-0.1.3.dmg`, `Toros-0.1.3.dmg.sha256`.

## 0.1.2 — 2026-10-14

Adds the **End-User License Agreement** (free to use, closed source), shipped inside the app
(`Toros.app/Contents/Resources/LICENSE.txt`) and reachable from Settings → About, together with the
third-party notices and the FreeType credit.

- Checked on this exact signed build: 84/84 end-to-end checks and 28 unit tests.
- Universal binary (arm64 + x86_64). Only the arm64 slice has been run, on macOS 26. Intel and macOS 14/15
  remain untested.

Assets: `Toros-0.1.2.dmg`, `Toros-0.1.2.dmg.sha256`.

## 0.1.1 — 2026-10-14

The first **signed and notarized** build.

- Developer ID signed, hardened runtime, notarized and stapled by Apple (app and DMG).
- Universal binary (arm64 + x86_64). Only the arm64 slice has been run, on macOS 26. Intel and macOS 14/15
  remain untested.
- Checked on this exact signed build: 84/84 end-to-end checks (real shells, vim, nano, top, split panes,
  copy/paste, git/port/process indicators; Claude Code, OpenCode and Codex launch, render and quit) and 28
  unit tests.

Assets: `Toros-0.1.1.dmg`, `Toros-0.1.1.dmg.sha256`.

## Verifying a download

```sh
shasum -a 256 -c Toros-<version>.dmg.sha256     # checksum, published next to the DMG
spctl --assess --type execute -vv /Applications/Toros.app   # -> source=Notarized Developer ID
codesign --verify --deep --strict /Applications/Toros.app   # signature chain
```

The installer does all three for you.
