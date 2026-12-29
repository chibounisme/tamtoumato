<p align="center">
  <img src="docs/images/icon.png" alt="" width="108" height="108">
</p>

<h1 align="center">tamtoumato</h1>

<p align="center">
  A Pomodoro timer for the Mac menu bar. A quiet countdown while you work, a full screen when it’s time to rest.
</p>

<p align="center">
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest/download/tamtoumato-macOS-arm64.dmg"><strong>Download for Mac (.dmg)</strong></a> ·
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest">Release notes</a> ·
  <a href="#build-from-source">Build from source</a>
</p>

<p align="center">
  <a href="https://github.com/chibounisme/tamtoumato/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/chibounisme/tamtoumato/actions/workflows/ci.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/chibounisme/tamtoumato?color=d94a39"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-555"></a>
</p>

## Install

Requires **macOS 27 or later** on a Mac with **Apple silicon**.

1. [Download the disk image](https://github.com/chibounisme/tamtoumato/releases/latest/download/tamtoumato-macOS-arm64.dmg) and double-click it.
2. Drag **tamtoumato** onto **Applications** and eject the disk image.
3. Open **tamtoumato** from Applications. Look for the tomato in the menu bar.

> [!IMPORTANT]
> The app uses an ad hoc signature and has no Apple notarization. macOS may block the first launch. If you trust the source and have [verified the download](#verify-a-download), follow [Apple’s instructions](https://support.apple.com/en-us/102445) for **System Settings → Privacy & Security → Open Anyway**. You can also [build locally](#build-from-source).

To update, quit the running copy and replace it with the new one. Your schedule stays on your Mac.

## Start a session

Click the tomato once to reveal **▶ Start 25m**. Click again to begin. Move the pointer away or wait five seconds to cancel.

The tomato becomes a countdown like **24:59**. Click it to check your run number, pause, resume, or end the session. Only completed sessions count toward a long break.

### Set your rhythm

<img src="docs/images/settings.png" align="right" width="296" alt="Timer Settings with focus, short break, long break and run interval controls">

Right-click the tomato to open **Timer Settings**. During a session, click the countdown and choose the sliders.

The defaults give you **25 minutes of focus**, a **5-minute break**, and a **15-minute break** after every fourth completed run.

Choose 1–999 minutes for each duration and 1–99 runs between long breaks. Saving a change keeps the current countdown and completed runs intact.

<br clear="right">

### Take a break

At zero, the break fills every display in silence. The next focus session starts when you choose.

<p align="center">
  <img src="docs/images/break.png" width="680" alt="Full-screen break with 04:59 remaining and a Hold Esc to end break hint">
</p>

- Hold **Esc** or press and hold the on-screen hint for 1.5 seconds to finish early.
- If you switch apps, choose **Show Break** from the menu bar to bring the break back.
- The clock keeps running while your Mac sleeps. Quitting resets the cycle.

## Privacy

The app works offline. It stores your schedule in macOS preferences. It has no accounts, analytics, or session history.

## Verify a download

GitHub Actions publishes build provenance for both downloads. With the [GitHub CLI](https://cli.github.com/) installed, run this in the folder containing the disk image.

```sh
gh attestation verify tamtoumato-macOS-arm64.dmg --repo chibounisme/tamtoumato
```

To check file integrity, compare the output below with the matching entry in [SHA256SUMS](https://github.com/chibounisme/tamtoumato/releases/latest/download/SHA256SUMS).

```sh
shasum -a 256 tamtoumato-macOS-arm64.dmg
```

## Build from source

Install Xcode 27 with the macOS 27 SDK. The app uses SwiftUI and AppKit and has no external Swift packages.

```sh
git clone https://github.com/chibounisme/tamtoumato.git
cd tamtoumato
make install
open ~/Applications/tamtoumato.app
```

| Command | Result |
| --- | --- |
| `make test` | Runs the Swift tests |
| `make app` | Builds and signs `dist/tamtoumato.app` locally |
| `make install` | Installs the app in `~/Applications` for your user |
| `make check` | Tests the app, builds the DMG and ZIP, and verifies both in `dist/release` |

[Report a bug](https://github.com/chibounisme/tamtoumato/issues/new) · [Release process](docs/RELEASING.md) · [MIT license](LICENSE)
