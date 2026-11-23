# Submission

*(Earlier submission notes are in git at tags `a3`, `a5` and `a6`.)*

- **Assignment:** Assignment 7 - Doing Animation with Claude and Godot
- **Student:** Shriram Alagarasan (azhagarasan.s@northeastern.edu)
- **Project name:** walker-vidiyum-mun-shriram-a, *Vidiyum Mun* (விடியும் முன், "Before Dawn")
- **GitHub repository URL:** https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a
- **Git tag and submitted commit SHA:** tag `a7`. The Canvas submission note gives the submitted commit's SHA, because a
  commit can't contain its own SHA.
- **Game-source revision shown in the film:** `b50089b`. Later commits change only docs, captures, logs and film
  records: `git diff b50089b a7 -- godot scripts` is empty.
- **Godot version, renderer, and operating system:** Godot 4.7.2.stable.official.ed1daf0bf · Forward+ (Metal) ·
  macOS 26.6.2 (Apple M1 Pro)
- **Sprite clip: route, node, scene, frame rate:**
  - **Clip:** Hari's walk cycle.
  - **Route:** `Sprite3D` with an AnimationPlayer frame track (the 3D form of the Sprite2D route: same `hframes`,
    `vframes` and `frame`).
  - **Node:** `Hari/WalkSheet`, with clips `walk_right` and `walk_left` on `Hari/Animator`.
  - **Scene:** `godot/scenes/slice.tscn`.
  - **Frame rate:** 5.2381 frames/s (2.2 / 0.42, one frame per 0.42 m), `step` 0.19091 s; `speed_scale` follows
    Hari's speed.
- **Rig clip: route, rig source, node, scene, frame rate:**
  - **Clip:** the STARTLED flinch.
  - **Route:** cutout rig, baked from code. `godot/tools/bake_hari_clips.gd` saves it with `ResourceSaver` to
    `godot/animations/startled.tres` from the brief's phase table.
  - **Rig source:** Hari's `startled.png`, cut into `startled_legs.png` and `startled_torso.png` by
    `scripts/split_hari_startled.py`.
  - **Nodes:** `Hari/StartleRig/Root` holding `Legs` and `Waist/Torso`.
  - **Scene:** `godot/scenes/slice.tscn`.
  - **Frame rate:** 30 fps, `step` 1/30 s, 36 frames.
- **Which clip loops and which commits:** the walk cycle loops (`LOOP_LINEAR`). The flinch commits (`LOOP_NONE`):
  startup frames 0–5, active 6–17, recovery 18–35.
- **The one authority over each animated node:**
  - **`Hari/Animator`** (the AnimationPlayer) is the only writer of every keyed property: WalkSheet's `frame`,
    `flip_h`, `position:y` and `visible`; Root's `visible`, `position` and `scale`; Waist's `rotation`.
  - **`Hari/AnimState`** (`godot/scenes/hari_anim_state.gd`) is the only caller of `Animator.play()` and the only writer
    of `speed_scale`. It reads `Story.hari_state_changed`.
  - **`hari.gd`** owns the old `Hari/Sprite` (hidden in WALK and STARTLED) and `StartleRig.scale.x` (facing).
  - **`slice.gd`** writes the lamp tint (`modulate`) on every character sprite; that's never keyed.
- **Sprite sheet source and licence (or model, version, and terms):**
  - **Source:** Hari's own art, generated under Assignment 2's rules with FLUX.2 [klein] 4B (reference edits; model,
    terms and prompts in SOURCES.md and ASSET-LOG.md).
  - **Sheet:** written by code, with the script committed (`scripts/pack_hari_walk.py`). The original frames
    `walk_1..4.png` are committed beside it.
  - **No downloaded art.** The YouTube reference clip was only viewed, never committed or shown.
- **Final film URL and filename:** https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQCGnfG962lCSaHwK2UGfPhcAQaULybvzCL8MO5gN5KHsKY?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=X9ZNu8 · `claude-liam-vidiyum-mun-a7-gamedev.mp4`, 3840×2160, 30 fps, 7:57 (476.6 s)
- **Final film SHA-256:** `901652b310224c3e4b643e805be4d2042e436d650bba0b5855b5e0c1f6a21b4b`
- **Summary of my work:**
  - **The brief:** I chose both clips and wrote CHANGE-BRIEF.md Parts A–L (the clips, sheet, cycle spec, phase table,
    state machine, clocks, authority, boundaries, evidence split, strip plan, predicted failures and the seven
    answers), with ChatGPT's help (SOURCES.md).
  - **Decisions:** I approved Claude's engine-check edits E1–E5 and chose the step bob and the `_travel`-phase start.
  - **Approvals:** I approved the wiring plan and the r1 change.
  - **Captures:** I captured both frame strips.
  - **Play checks:** I checked the walk (both facings, dark and lit) and the flinch in the real game.
  - **Revision:** I gave the observation that drove r1, "the flinch felt like a pendulum", and the verdict that kept it.
  - **Claude's part:**
    - §0 of the brief, the CLAUDE.md review, the art scripts, the bake tool and clips, the adapter and the `hari.gd`
      changes;
    - every test: pins, read-back, state and edges, plus the mutations;
    - the preview, the tuning proposal and the film (Brutalist `godot-gamedev`, Kokoro "Liam" narration).
  - **Scoped agent session:** the Step 1 `claude -p` session wrote the CLAUDE.md draft. It stopped at `--max-turns`;
    see FRICTIONAL.md.
- **Known limitations:**
  - The flinch's frame counts are design targets: my reference clip was a top-down view and couldn't be measured.
  - The flinch always plays at loop start (x = 7.5, under the lights), so it never appears in the dark stretch in play.
  - The walk's bob no longer scales with speed, and the turn squash isn't shown during WALK.
  - The billboard reasoning behind E1/E2 is from Godot's billboard maths, confirmed only by eye in the strips.
  - One `--import` aborted once during the empty-cache mutation; the re-run passed.
  - Headless tests prove structure and state, not how the motion reads.
  - The Godot editor rewrites `project.godot` and `default_bus_layout.tres`; they were checked after every session.
- **Changed games since Assignment 2:** no.
