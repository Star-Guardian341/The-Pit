# The Pit

A medieval judgment game built in Godot 4 and GDScript. Read the charges, weigh the clerk’s evidence, and decide whether to grant mercy or send the accused into a shifting dungeon shaft.

![Two guards present a prisoner and a parchment court record with Spare and The Pit verdict buttons](CourtPreview.png)

## Features

- **Procedural cases.** Each prisoner arrives with a history, a final plea, and up to five charges ranging from teaching a chicken to read to murder.
- **Physics-driven falls.** Two guards lift and release a 16-part ragdoll into a shaft filled with swinging pendulums, gears, chains, and breakable platforms.
- **Replay.** Watch the last descent again without changing the next case or counting a second verdict.
- **Lifetime ledger.** Track mercy, wrongful executions, guilty prisoners released, and fall records across sessions.
- **Offline play.** The game generates its pixel art and audio locally and uses system fonts.

![A prisoner tumbles past a swinging iron pendulum in the torchlit shaft](ShaftPreview.png)

<details>
<summary>View the spike bed (pixel-art blood)</summary>

![Pixel-art impact effect on the spikes at the bottom of the shaft](ImpactPreview.png)

</details>

## Install and play

1. Download the standard edition of [Godot Engine](https://godotengine.org/download/). The project was tested with **Godot 4.7.2 on Windows**.
2. On GitHub, choose **Code → Download ZIP** and extract the archive, or clone the repository.
3. Open Godot’s Project Manager, select **Import**, and choose [project.godot](project.godot) in the extracted folder.
4. Open the project and press **F5** to start the game.

**Windows shortcut.** Double-click `Play The Pit.cmd` if `godot.exe` is on your PATH or you extracted Godot 4.7.2 to its default-named folder on the desktop. The launcher requires Godot.

## Sitting in judgment

Wait for the escort or press Space to see the charges immediately. Each clerk's note affects the hidden probability of guilt. One guilt result covers the whole case. The ledger reveals aggregate errors after your decisions.

| Key | Action |
| --- | --- |
| A | Spare |
| D | Send to the pit |
| Space | Skip the entrance, departure, fall or replay |
| R | Replay the last fall while reviewing another case |
| Esc | Pause or resume |

The latest fall is held in memory for the session. Replay uses recorded transforms at 60 samples per simulation second. It plays at normal speed with simplified effects. Skipping a fall ends the recording and counts only the distance and time simulated. The verdict still stands.

## Local saves

The game saves each verdict immediately and adds fall results at the end of the descent. The ledger also stores settings, the next case seed, and up to 140 decorative pieces of debris and remains.

On Windows, paste `%APPDATA%\Godot\app_userdata\The Pit` into File Explorer to find `pit_court_ledger_v1.json`.

## Physics and tuning

- rig.gd builds 16 collision bodies, 15 pinned joints, soft angular limits and two temporary hand grips. Animated poses and simulation use the same bodies. Allow frozen bodies to register for several physics ticks before pinning.
- shaft.gd generates a seeded series of obstacle groups. The simulation runs at 120 Hz with 50 world units per metre. A stalled prisoner receives a physical impulse after 0.86 seconds without progress. A 24-second safety timeout advances the queue.
- court.gd coordinates cases, camera, replay and saves. Significant contacts are grouped over 105 ms. Hardest impact measures contact speed, not force.
- docket.gd contains the crime, evidence, appearance and dialogue pools. art.gd and dungeon.gd draw the world. hud.gd handles the interface. sound.gd synthesizes placeholder audio.

## Regression tests

Run these commands from the project directory with your Godot console executable in place of godot.

```
godot --headless --fixed-fps 60 --script smoke.gd -- --test
godot --headless --fixed-fps 60 --script stress.gd -- --test
```

Smoke exercises the decision loop, replay, pause, skipping and ledger round trip. Stress runs 24 full executions. Both write a disposable .test-ledger.json inside the project. Omit --headless for rendered smoke screenshots. Headless tests skip audio. The procedural seeds reproduce the case and layout. Physics timing can vary between runs.
