<p align="center"><img src="toros-logo.svg" width="112" alt="Toros"></p>

# Toros

**The friendliest terminal for people who build things.** A native macOS terminal with a warm, minimal interface built around your projects.
Real shells, GPU-accelerated rendering (Ghostty's engine), workspaces, tabs, split panes, git and port awareness, a command palette, and drag and drop: drop a file, folder or image on the terminal and its path is typed for you.

Local-first: **no account, no telemetry, no AI service required.** The only connection Toros makes by itself is a once-a-day check of GitHub for a newer version (see [Update](#update)); you can switch it off.
Works with Claude Code, OpenCode and Codex (launch tested).

> **Early release (0.x).** This repository only hosts downloads, release notes and the issue tracker. Toros itself is closed-source and free to use ([EULA](LICENSE)).

## Install

macOS 14 or newer (Apple silicon and Intel builds in one app).

```sh
curl -fsSL https://raw.githubusercontent.com/ardakaano/toros-releases/main/install.sh | bash
```

It downloads the newest DMG, checks its SHA-256 against the published `.sha256` file (a missing checksum aborts the install), verifies the Developer ID signature and the notarization ticket, copies **Toros.app** to `/Applications` and opens it. No `sudo`. Read the [script](install.sh) first if you like.

Flags, if you need them:

```sh
bash install.sh --help                    # everything below, documented
bash install.sh --version 0.1.2           # install a specific release
bash install.sh --dest ~/Applications     # install somewhere else
bash install.sh --no-open --quiet         # no launch, less output
```

With `curl … | bash` the same knobs are environment variables: `TOROS_VERSION`, `TOROS_DEST`, `TOROS_NO_OPEN`, `TOROS_QUIET`.

Prefer to do it by hand? Download `Toros-<version>.dmg` from [Releases](../../releases), check it against the `.sha256` file
(`shasum -a 256 -c Toros-*.dmg.sha256`), and drag Toros to Applications. Every release ships a `.dmg`, its `.sha256`, and the notes in [CHANGELOG.md](CHANGELOG.md).

## Update

Toros tells you when a newer version is out: an **Update Available** button appears in the title bar and opens the steps below.
**Toros → Check for Updates…** asks right away. It does not install anything by itself.

*Privacy:* once a day Toros asks `api.github.com` for this repository's latest release. The request carries your IP address and the app's name and version (`Toros/0.1.4`), nothing else: no account, no identifier, no cookies. Only stable releases are announced.
Turn it off in **Settings → General → Privacy → Check for updates automatically**; then Toros makes no network connections of its own.
You can also just watch the [Releases page](../../releases), or use *Watch → Custom → Releases* on this repository to get an email. To update:

1. **Quit Toros** (⌘Q, also from the Dock). Quitting ends running shells and commands: tabs, splits and folders come back next time, running processes do not, so finish or stop an agent session first.
2. **Run the install command again.** It replaces the old app with the newest release:
   ```sh
   curl -fsSL https://raw.githubusercontent.com/ardakaano/toros-releases/main/install.sh | bash
   ```
   If it answers *"Toros is running; quit it first"*, Toros is still open: quit it and run the command again.
   Or do it by hand: download `Toros-<version>.dmg` from Releases and drag **Toros** onto **Applications**, choosing *Replace*.
3. **Open Toros.** Your projects, workspaces and settings are kept; they live in `~/Library/Application Support/Toros/`, not in the app.

Which version do I have? **Settings (⌘,) → About** shows it, next to **Check for Updates…**.
To go back to an older release: `curl -fsSL https://raw.githubusercontent.com/ardakaano/toros-releases/main/install.sh | TOROS_VERSION=v0.1.2 bash`.

**Uninstall:** delete `/Applications/Toros.app`. Your settings live in `~/Library/Application Support/Toros/` (delete it to reset).

## Signed and notarized

Releases are signed with a Developer ID (`Arda Kaan Özcan, TTHQABHB4H`) and notarized by Apple, so a DMG downloaded in a browser opens without a Gatekeeper warning.
Verify it yourself: `spctl --assess --type execute -vv /Applications/Toros.app` should print `source=Notarized Developer ID`.

## Verified, and not

Each release is tested end-to-end on the exact binary you download (real shells, vim, nano, top, resize, split panes, copy/paste, git/port/process indicators, launching Claude Code, OpenCode and Codex).
Not yet verified: Intel Macs, macOS 14/15, VoiceOver. The notes of each release list the current numbers and known gaps.

## Release history

[CHANGELOG.md](CHANGELOG.md) mirrors the notes of every release, newest first, with the asset names and checksums.
The same text is on the [Releases page](../../releases), which also feeds the in-app update check.

## Report a problem

[Open an issue](../../issues/new). Please include your macOS version, chip (Apple silicon / Intel), what you did, and what you expected.
**Never paste secrets, tokens or private terminal output.**

## Legal

Toros bundles open-source software; full notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and inside the app
(`Toros.app/Contents/Resources`). Includes Ghostty's terminal engine (MIT), Termini (MIT), SwiftTerm (MIT) and others.
Portions of this software are copyright © The FreeType Project (www.freetype.org). All rights reserved.
**Toros is free to use** (personal and commercial) under the [End-User License Agreement](LICENSE); it is closed-source and may not be resold or redistributed. © 2026 Arda Kaan Özcan.
