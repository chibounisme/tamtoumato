<p align="center">
  <img src="docs/images/icon.png" alt="" width="80">
</p>

<h1 align="center">tamtoumato</h1>

<p align="center">A Pomodoro timer for the Mac menu bar with silent, full-screen breaks.</p>

<p align="center">
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest/download/tamtoumato-macOS-arm64.dmg"><strong>Download for Mac (.dmg)</strong></a> · macOS 27 or later · Apple silicon
</p>

<p align="center">
  <img src="docs/images/menu-bar.png" width="620" alt="A smiling tomato and 24:59 in the menu bar, with Pause, End Session, settings and quit controls below.">
</p>

## Install

Open the disk image, drag **tamtoumato** onto **Applications**, then launch it from there. Look for the tomato in the menu bar.

The app is ad hoc signed and hasn’t been notarized by Apple. If macOS blocks it, [verify the download](docs/RELEASING.md#verify-a-download) and check [Apple’s first-open instructions](https://support.apple.com/en-us/102445).

## Using tamtoumato

- Click or right-click the tomato to open the menu, then choose **Start 25m**.
- Click the countdown to see your run number, pause, resume, or end the session. Hold **⌘** and drag the tomato to move it farther from the clock.
- At zero, the break fills every display. Hold **Esc** for 1.5 seconds to end it early. You choose when the next session starts.
- To quit, click the power button and **Confirm Quit** within five seconds.

Choose the sliders for **Timer Settings**. Type a value or hold **−** or **+** to adjust it. **Reset** restores 25 minutes of focus, a 5-minute short break, and a 15-minute break every fourth run. Click **Save** to apply changes.

Turn on **Start at Login** to put the tomato in the menu bar when you sign in. Reset leaves this switch alone.

<p align="center">
  <img src="docs/images/settings.png" width="38%" alt="Timer Settings with adjustable durations, Start at Login and Reset">
  <img src="docs/images/break.png" width="54%" alt="Full-screen break with 04:59 remaining">
</p>

## Build from source

With Xcode 27 installed, run the following in a clone of this repository.

```sh
make install
open ~/Applications/tamtoumato.app
```

[Releases](https://github.com/chibounisme/tamtoumato/releases) · [Build and release guide](docs/RELEASING.md) · [MIT license](LICENSE)
