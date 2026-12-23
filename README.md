# You Didn't Look

[![Tests](https://github.com/TawhidUmar9/you-didnt-look/actions/workflows/game.yml/badge.svg)](https://github.com/TawhidUmar9/you-didnt-look/actions/workflows/game.yml)
[![Release](https://img.shields.io/github/v/release/TawhidUmar9/you-didnt-look?color=d9ae4a)](https://github.com/TawhidUmar9/you-didnt-look/releases/latest)
[![Made with Godot 4.7](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)

A quiet, hand-drawn story game in three parts, made with Godot. It has six endings.

**[Play it in your browser](https://tawhidumar9.github.io/you-didnt-look/play/)** · [Watch the trailer](https://tawhidumar9.github.io/you-didnt-look/trailer.mp4) · [Download](https://github.com/TawhidUmar9/you-didnt-look/releases/latest)

[![A girl at a kitchen table says: You didn't look.](docs/teaser.gif)](https://tawhidumar9.github.io/you-didnt-look/trailer.mp4)

You are a scientist. Every morning you have breakfast with your daughter, walk forty steps to the gate, keep the needles in the green, and check Row C. Nobody has asked you to look any closer.

| | |
| --- | --- |
| ![Row C](docs/row_c.jpg) | ![Inside a cell](docs/cell.jpg) |

The story deals with captivity, the loss of a child and medication. Nothing graphic is shown.

## Play

The quickest way is [in the browser](https://tawhidumar9.github.io/you-didnt-look/play/). Or download the file for your system from [Releases](https://github.com/TawhidUmar9/you-didnt-look/releases/latest), unpack it and start it.

| System | File |
| --- | --- |
| Windows 10 or newer | `windows-x86_64.zip`. Use `windows-arm64` on an ARM laptop, `windows-x86_32` on an old 32-bit system |
| Linux, SteamOS | `linux-x86_64.tar.gz`. There are also `linux-arm64`, `linux-arm32` and `linux-x86_32` |
| macOS 11 or newer | `macos.zip`, for Apple and Intel chips |
| Your own website | `web.zip`. It has to be served by a web server; opening `index.html` from the disk does not work |

- **Windows** may say that it protected your PC, because the file is not signed. Choose **More info**, then **Run anyway**.
- **macOS** blocks the first start, because the app is not notarized. Try to open it once, then go to **System Settings > Privacy & Security** and choose **Open Anyway**.

A keyboard, a mouse with a keyboard, or a controller is needed. There are no touch controls.

## Controls

| Key | Controller | What it does |
| --- | --- | --- |
| Left, Right or A, D | Left stick or D-pad | Walk; choose |
| E, Enter or Space | A | Interact, and finish the line being typed. Some things have to be held |
| Up, Down or W, S | Left stick or D-pad | Levers, knobs, ladders |
| Y, N | Y, B | Take it, or leave it |
| Esc | Menu | Pause: sound, full screen, moving lines, leave |
| F11 | In the pause menu | Full screen |
| Mouse | | Click or hold instead of Interact; choose spots, knobs and answers |

The game saves at the start of every scene. **Moving lines** in the pause menu holds the drawing still, for anyone the wobble makes uncomfortable. In a browser, Esc also leaves full screen.

## How it is made

- Every scene is a script that builds its own nodes. `scripts/story_flow.gd` holds their order and `scripts/story_scene.gd` is the base they share.
- Characters and most scenery are drawn by code: jointed figures in `scripts/draw/puppet.gd`, pen strokes in `scripts/draw/sketch.gd`.
- One shader, `shaders/pencil.gdshader`, gives the whole picture its pencil look. It changes with the story: guilt makes the lines shake, medication makes them still and grey.
- Text is typed letter by letter, and each voice has its own speed and sound (`scripts/ui/typed_text.gd`).
- Nearly all sounds are synthesised by `tools/make_sounds.py`.

## Run it from source

Install [Godot 4.7.1](https://godotengine.org/download), standard version. Then import `project.godot` and press **F5**, or:

```
godot --path . --import     # once, the first time
godot --path .
```

## Tests

The game can play itself with real key presses.

```
godot --headless --path . --script tools/check_scripts.gd      # every script and scene loads
godot --headless --path . -- --menutest                        # menus, saves, mouse, controller, timing
godot --headless --path . -- --autotest --plan=good --speed=30 # the whole story
```

The other plans are `recalibrate`, `routine`, `refuse_once`, `lens`, `blank`, `still`, `ledger`, `patient` and `asleep`. `--from=PART,DAY,STEP` starts later, and `--pad` plays with controller events. The tests never touch your saved game. GitHub runs them on every push, and publishes the browser version when they pass (`.github/workflows/game.yml`).

## Build

```
tools/build.sh                  # every system
tools/build.sh "Web" "macOS"    # only these
```

It needs Godot's export templates (**Editor > Manage Export Templates**). The packed builds go to `builds/`, which is not kept in git.

## Credits

Story, drawings and design by Tawhid.

- Fonts: Caveat by Impallari Type and Courier Prime by Quote-Unquote Apps, both under the SIL Open Font License (`fonts/`).
- Recordings, all public domain: laugh by Joseph Sardin (BigSoundBank), cough by ezwa (PDSounds), scream by WuxiaScrub (OpenGameArt). Links are in `tools/recordings/SOURCES.txt`.
- Made with [Godot Engine](https://godotengine.org).

## Licence

The code is under the MIT License. The story, drawings, sounds and trailer are not: all rights reserved, though you may share the unmodified game for free and make videos of it. The details are in [LICENSE](LICENSE).
