# CAPTURE — Vidiyum Mun A10 walkthrough

## Method
| Item | Value |
|---|---|
| Game | `walker-vidiyum-mun-shriram-a/godot`, Godot 4.7.2.stable.official.ed1daf0bf, Forward+ on Metal 4.0, Apple M1 Pro |
| Revision | `evidence/capture-revision.txt` (git HEAD at capture; `godot/` must be clean or the script refuses) |
| Build id | `tools/source_snapshot.py`: SHA-256 over sorted `(relpath, sha256(file))` rows of every file under `godot/` except `.godot/` |
| Method | **scripted-input**, not a human playtest. The human playtest is Shriram's and is not in this film. |
| Recorder | Godot Movie Maker, windowed, `--write-movie capture/run-X.avi --fixed-fps 30`, native **3840×2160** (project override in the copy). Offline render (~26 % of real time on this machine): **not** evidence of real-time FPS. |
| Raw | MJPEG (quality 0.85) + PCM s16le 48 kHz stereo AVI |
| Derived | `capture/run-X.mp4` (H.264 CRF 12, video only, hashed in coverage.json), `capture/run-X.wav` (PCM from the AVI) |
| Input log | `capture/run-X-inputs.jsonl`: every key event sent, every observed game event, checks, overlay text and the save file contents, against the rendered frame (`t = frame / 30`) |
| Save isolation | Every Godot run used `HOME=…/virtualenvironments/scratch-home-film`; the driver refuses to start unless `OS.get_user_data_dir()` is inside it. The real `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` was listed before (`evidence/real-userdata-before.txt`) and after (`evidence/real-userdata-after.txt`). |

## Isolated harness copy (`capture-project/`, git-ignored)
`tools/prepare_capture_copy.sh` rsyncs `godot/` (minus `.godot/`) and changes exactly two things
(`evidence/capture-copy-diff.txt`):
1. `project.godot`: `window/size/window_width_override=3840`, `window_height_override=2160`, `window/size/no_focus=true`
   (the capture window can never take keyboard focus), and `[editor] movie_writer/mjpeg_quality=0.85`.
   The 3D view renders natively at 4K; the 1280×720 `canvas_items` HUD scales ×3.
2. `capture_driver.gd` added (source of truth: `tools/capture_driver.gd`). No game file is changed.

## Driver rules (`tools/capture_driver.gd`)
- Instantiates the project's main scene (`res://scenes/intro.tscn`) and plays only with `Input.parse_input_event`
  key events: arrows + Enter (menus), W/A/S/D (walk, chosen each frame from the camera basis), E (talk/advance),
  W/S (choice cursor), P (pause), T held (the game's own ×8), F9, M, N, R. **Esc is never sent** (teach/DEBUGGING.md 6).
- It observes position, clock, focus, phase and planner fields to decide *when* to press. It never teleports, sets
  the clock or state, or calls any `test_*` API or LoopState method (no `test_hold_clock`, no `test_advance_to`).
- `InputMonitor` fails the take if any key/mouse event the driver didn't send reaches the game.
- Each route asserts its outcomes (`"check"` rows) and prints `CAPTURE OK` or `CAPTURE FAIL`, exit 0/1.
- Before any capture, every route was dry-run headless (`capture/dry-X.log`), per DEBUGGING.md 7.

## The four launches (four separate processes, same scratch HOME)
| Launch | Precondition | Route |
|---|---|---|
| A | scratch user data deleted: no save | title (no Continue) → focus Down/Up → New night → comic (Enter on panel 4) → loop 1: call, walk, M/N, Krish, pause menu focus + Resume, Lakshmi aunty (talk), mid deck: 10:30 at 1x, T to 11:50, F9, midnight staging + plan, walk to the SUV, T to 1:21, overhear, 1:40 Advay walks up and takes the keys, F9 off, T mid deck to 4:40, 4:45 and 5:25 at 1x, crash → loop 2: Restart night mid-call → repeat call → Quit to title (Continue — night 2) → Quit button ends the process |
| B | save from A (loop 2, both clues) | title Continue — night 2 → loop 2 → F9 → Disha (talk) → T mid deck, 10:30 at 1x → T to 11:56 → midnight staging + plan → walk to the SUV → Ask about Selvam → T to 1:36 → 1:40 refused, replan, sulk → F9 off → mid deck, 4:45 and 5:25 at 1x → safe dawn → end card (driver quits) |
| C | save from B (completed) | title Replay from the last night → loop 2 → tap through call → ask → T to dawn → end card → R → loop 1 (driver quits) |
| D | **setup outside the game**: `progress.json` overwritten with truncated JSON by `tools/run_capture.sh` | title shows the corrupt-save warning, Continue hidden → Quit button |

Save file snapshots before/after each launch: `evidence/saves/`.

## Takes
| Take | Revision | Result | Used? |
|---|---|---|---|
| `probe-4k` (40 s of A) | 974e2d5 | PROBE OK, 3840×2160 MJPEG + PCM | No: pipeline check only (deleted) |
| A, B (1st try), B, C, D | 73ff5e7 | A OK; B 1st try **CAPTURE FAIL: foreign input reached the game: Left Mouse Button** (a real click on the window, caught by InputMonitor); B, C, D OK | **No.** Superseded by Revision 5 (`capture/superseded-73ff5e7/`). This footage is where six on-screen defects were found (HANDOFF.md Run 7b). |
| export-title (73ff5e7 export) | 73ff5e7 | 1280×720 | No (superseded) |
| run-A..D | 647055e | all CAPTURE OK; rendered as an 8:12 cut (SHA-256 a78b0ccd…) | **No.** Superseded by Revisions 6–7 (`capture/superseded-647055e/`, AVIs deleted for disk, MP4/WAV/logs kept) |
| run-A 1st try | 797cd84 | **CAPTURE FAIL: foreign input reached the game: Left Mouse Button** at frame 134 (a real click on the window; InputMonitor stopped the take) | No (`capture/failed-797cd84/`) |
| **run-A, run-B, run-C, run-D** | **797cd84** (FINAL; `godot/` clean) | see `capture/run_capture.out` and `capture/SHA256.txt` | **Yes: the film's footage** |
| export-title (797cd84 export) | 797cd84 | the exported .app's own 1280×720 window, Movie Maker, `--quit-after 270`, no input | Yes, as a labelled still in the export evidence beat only (not a coverage capture: below 2160p) |

Story stops (Revision 5): the driver releases T five game minutes before 10:30 PM, 4:45 AM and 5:25 AM and waits at 1x
until the caption queue is empty (`_story_stop`), as a reading player would; launch C fast-forwards through them.

## Probe (not footage)
(see the table above)
`capture/probe-4k.*` (40 s of launch A at the pre-Revision-3 revision `974e2d5`) only proved the pipeline (3840×2160
MJPEG + PCM, Metal Forward+). It was made before the coordinator's hold and is **not used in the film**.
