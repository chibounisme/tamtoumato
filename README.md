<p align="center">
  <img src="docs/images/icon.png" alt="" width="80">
</p>

<h1 align="center">tamtoumato</h1>

<p align="center">A Pomodoro timer for the Mac menu bar with silent, full-screen breaks.</p>

<p align="center">
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest/download/tamtoumato-macOS-arm64.dmg"><strong>Download for Mac (.dmg)</strong></a> · macOS 27 or later · Apple silicon
</p>

<p align="center">
  <img src="docs/images/menu-bar.png" width="620" alt="Menu bar preview with 24:59 left on run 1 of 4. The open menu shows Pause, End Session, settings and quit.">
</p>

## Install

Open the disk image, drag **tamtoumato** onto **Applications**, then launch it from there. Look for the tomato in the menu bar.

The app is ad hoc signed and hasn’t been notarized by Apple. If macOS blocks it, [verify the download](docs/RELEASING.md#verify-a-download) and check [Apple’s first-open instructions](https://support.apple.com/en-us/102445).

## Using tamtoumato

- Click the tomato, then **Start 25m**. Move the pointer away to cancel.
- Click the countdown to see your run number, pause, resume, or end the session.
- At zero, the break fills every display. Hold **Esc** for 1.5 seconds to end it early. You choose when the next session starts.

Right-click the tomato to change the schedule. The defaults are 25 minutes of focus and a 5-minute break, with a 15-minute break every fourth run. Your settings stay on your Mac.

<p align="center">
  <img src="docs/images/settings.png" width="41%" alt="Settings for focus, short breaks, long breaks and runs between long breaks">
  <img src="docs/images/break.png" width="49.7%" alt="Full-screen break with 04:59 remaining">
</p>

## Build from source

With Xcode 27 installed, run the following in a clone of this repository.

```sh
make install
open ~/Applications/tamtoumato.app
```

[Releases](https://github.com/chibounisme/tamtoumato/releases) · [Build and release guide](docs/RELEASING.md) · [MIT license](LICENSE)
