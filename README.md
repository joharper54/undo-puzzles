# Undo Puzzles

A portrait puzzle: the kitchen is already a mess, and you tap pieces back in an order the pile allows. Wrong taps shake and explain themselves. Nothing is simulated with physics. Every motion is a tween.

The look is **Sunday Kitchen**: soft illustrated objects, warm plaster and sage, and light from the window on the left. Pieces, rooms, and UI are drawn in code. Credits are in `ASSETS.md`.

Verified in Godot **4.7.2 stable**. Any current Godot 4.x stable should open the project. Export templates have to match the editor you export with.

## Open and run

1. Install Godot 4.7.x from [godotengine.org/download](https://godotengine.org/download).
2. In the Project Manager, choose **Import**, and select this folder's `project.godot`.
3. Press **F5** or the Play button.

The design viewport is 1080×1920. The desktop window opens at 540×960 so it fits a monitor. Stretch mode is `canvas_items` with aspect `expand`, so a taller phone adds space around the locked kitchen and the Hint and Pause controls stay on the screen edges, inside the display safe area. Mouse clicks are taps. On a phone, touch uses the same path (`emulate_mouse_from_touch`).

## How a level plays

- **Play** on the title screen starts level 1. **Level select** opens any of the five kitchens. All five are unlocked. **Quit** leaves the app.
- Tap a wrecked piece. It can go home only when every piece in `pinned_by` is already restored and every piece in `requires` is already restored. Independent pieces may go in either order.
- A legal tap tweens that piece from its wrecked pose to its restored pose. An illegal tap shakes for 0.2s, plays a clink, and shows one line for about 1.2s: “The {name} is still on it.” for the first unmet pin, otherwise “It needs the {name} back first.” The piece does not move, and nothing new is added to the mess.
- **Hint** has three rungs and advances one rung per press. Rung 1 outlines every piece you can take now. Rung 2 also pulses the recommended piece (the first id in `preferred_order` that is still wrecked and legal). Rung 3 adds a ghost of that piece at its home and the line “Put the {name} back.” Further presses refresh rung 3. Using Hint at least once marks the attempt as hinted. After a restore, the highlights follow the new legal set and the rung stays where it is.
- **Before (hold)** shows every piece at its restored pose at about 60% opacity, then returns to the wreck on release. It does not count as a hint. It is ignored while a piece is rewinding or the replay is playing.
- When the last piece finishes its rewind, the game holds, snaps to the restored kitchen, plays the disaster forward (the reverse of `replay_order`, 0.35s each), holds on the wreck, then rewinds in `replay_order`. The win overlay comes after that clip.
- **Replay clip** and **Share** both play that clip again. Share does not open a system share sheet.
- **Replay level** starts the attempt over. **Next** loads the following level. On level 5 it returns to level select.
- Stars, only at the win: 3 if there were no wrong taps and no hint; 2 if wrong taps, plus one if any hint was used, are at most `stars.two_max_misses` (2 in every level); otherwise 1. Leaving or restarting throws the attempt away. A cleared level is stored locally in `user://progress.cfg`. **Reset progress** on level select clears those flags.

## Check the levels

From this folder, with `godot` on your PATH:

```
godot --headless --path . --fixed-fps 30 -s res://tests/validate_levels.gd
```

The script loads every JSON file in `res://levels/` and checks:

- the schema (ids, poses, tap targets of at least 200×200, permutations, no interactive props)
- the dependency graph has no cycles and is solvable
- the order rule matches an independent check on every subset of restored pieces
- valid orders are accepted and invalid ones are rejected, including level 1 (mug first is illegal, book or lemon is legal, and all four lemon interleavings win)
- in every reachable state, each legal piece still has a tap point that hit-testing selects
- a scripted play of all five levels, including a wrong tap that does not move the piece, Before not spending a hint, and the forward-then-rewind clip running before the win overlay

`tests/capture_play.gd` is an optional display capture (`godot --path . -s res://tests/capture_play.gd`). It is not part of the headless check.

## Export to an Android phone

You do not need a Google Play developer account.

1. In Godot, open **Editor → Manage Export Templates** and download the templates for this exact editor version.
2. Install JDK 17 and the Android SDK (Android Studio, or the command-line SDK).
3. **Editor Settings → Export → Android**: set the SDK path. If you have no debug keystore, create one there. It stays on that machine. `export_presets.cfg` in this repo has no keystore path, alias, or password.
4. **Project → Export… → Android → Export Project**, and choose a debug APK. The preset builds for `arm64-v8a` and `armeabi-v7a`, package name `com.undopuzzles.graybox`, and signs with the editor's debug keystore.
5. Install with `adb install path/to/undo-puzzles.apk`.

Official steps: [Exporting for Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).

Try the five levels on a 16:9 phone and a taller one. Thumb-check stacked piles: a buried piece can still be tapped on the part of its target that sticks out, and it should shake instead of moving.

## What an iOS build needs

A Linux machine cannot produce an installable iOS build. That pass needs:

- a Mac with Xcode
- Godot export templates that match the editor
- an Apple Developer account, so you can set a team ID, signing certificate, and provisioning profile and install on a device

There is no iOS preset and no signing material in this repo. Add the preset on the Mac when you export.

Official steps: [Exporting for iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html).

## Project structure

| Path | Role |
| --- | --- |
| `project.godot` | 1080×1920 portrait, `canvas_items` + `expand`, GL Compatibility, `GameState` autoload |
| `levels/*.json` | One file per level, loaded at runtime. A new level is a new file. |
| `scenes/main.tscn` | Root. Swaps title, level select, and the level host. |
| `scenes/title.tscn` | Play, Level select, Quit |
| `scenes/level_select.tscn` | All levels, plus reset progress |
| `scenes/level_host.tscn` | Loads JSON, spawns the room, owns input, hints, and the win flow |
| `scenes/piece.tscn` | Illustrated piece. Tap rect and tweens come from the JSON. The drawing is in `scripts/kitchen_draw.gd`. |
| `scenes/prop.tscn` | Non-interactive illustrated prop |
| `scenes/hud.tscn` | Hint, Before (hold), Pause, reason line |
| `scenes/pause_menu.tscn` | Resume, Restart, Level select |
| `scenes/win_overlay.tscn` | Stars, Replay clip, Share, Next, Replay level |
| `scenes/backgrounds/` | Kitchen rooms. Each scene sets a style on `scripts/kitchen_background.gd`. |
| `scripts/kitchen_draw.gd` | Original illustrations for every piece and prop |
| `scripts/restore_rules.gd` | Legal-move rule, hit testing, star count, solvability |
| `scripts/game_state.gd` | Level list, attempt counters, local clear flags |
| `scripts/replay_director.gd` | Hold, forward collapse, hold, rewind |
| `audio/` | Original clink, whoosh, chime, win fanfare, and a looping music bed. See `ASSETS.md`. |
| `export_presets.cfg` | Android debug preset. No secrets. |
| `tests/validate_levels.gd` | Headless validation |

## Calls made where the spec was open

- Level 1's file is the sample JSON. Levels 2–5 use the same fields, the ids and waits from the spec, and poses that keep the floor pile and the counter homes readable. “Blocks the shelf” and “occupies the home” are `requires`. Something sitting on a piece is `pinned_by`.
- `replay_order` matches `preferred_order` in every level, so the clip is staged the same way every time rather than following the player's own order.
- Hint rung 3 asks for the soft-fail reason line, but the recommended piece is legal, so that line would be empty. It shows “Put the {name} back.” on the same label, with a ghost at the restored pose.
- Every wrecked piece also has a home outline. It gets stronger once every `requires` id is already restored, which is how a support or a cleared shelf reads before you tap.
- Broken mugs, cups, bowls, and plates are drawn as a few shards that tween into one shape. The jam jar pulls a spill back in. Those are still single pieces.
- The story line sits under the title so the graybox is readable. Hint and Pause use a margin that also respects the display safe area.
- On the last level the Next button is labeled **Level select**.
