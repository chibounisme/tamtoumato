<p align="center">
  <img src="docs/images/icon.png" alt="" width="80">
</p>

<h1 align="center">tamtoumato</h1>

<p align="center">A Pomodoro timer for the Mac menu bar with silent, full-screen breaks.</p>

<p align="center">
  <a href="https://github.com/chibounisme/tamtoumato/releases/latest/download/tamtoumato-macOS-arm64.dmg"><strong>Download for Mac (.dmg)</strong></a> · macOS 27 or later · Apple silicon
</p>

<p align="center">
  <img src="docs/images/menu-bar.png" width="620" alt="Menu bar showing 24:59. The open menu shows Focus → 5 min break, Pause and End Session.">
</p>

## Install

Open the disk image, drag **tamtoumato** onto **Applications**, then launch it from there. Look for the tomato in the menu bar.

The app is ad hoc signed and hasn’t been notarized by Apple. If macOS blocks it, [verify the download](docs/RELEASING.md#verify-a-download) and check [Apple’s first-open instructions](https://support.apple.com/en-us/102445).

## Using tamtoumato

- Click or right-click the tomato to open the menu, then choose **Start 25m**.
- Click the countdown to see how long your next break will be, pause, resume, or end the session. Hold **⌘** and drag the tomato to move it farther from the clock.
- At zero, a silent pixel-art scene fills every display. Follow its hint or press **Return** or **Esc** to end the break early. You choose when the next session starts.
- To quit, click the power button and **Confirm Quit** within five seconds.

In **Timer Settings**, use **Break Scene** to pick a favorite or leave it on **Automatic** to cycle through all eight. Click the play button to preview a scene without starting a session, then **Save**. Turn on **Reduce Motion** in macOS for a still scene with a live countdown.

By default, a 25-minute focus session earns a 5-minute break. Every fourth completed session gets a 15-minute break instead. Ending a session early doesn't count. Ending a break early still counts the session you finished.

In **Timer Settings**, change the durations and **Long break every** by typing a value or holding **−** or **+**. **Reset** restores the default schedule. Click **Save** to apply changes.

Turn on **Start at Login** to put the tomato in the menu bar when you sign in. Reset leaves this switch and your scene selection alone.

<p align="center">
  <img src="docs/images/break.png" width="620" alt="A 04:48 break countdown surrounded by a glowing black hole">
</p>

## Build from source

With Xcode 27 installed, run the following in a clone of this repository.

```sh
make install
open ~/Applications/tamtoumato.app
```

[Releases](https://github.com/chibounisme/tamtoumato/releases) · [Build and release guide](docs/RELEASING.md) · [MIT license](LICENSE)
