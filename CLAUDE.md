# CLAUDE.md

## Project context

**Engine:** Godot 4.7.2.stable.official.ed1daf0bf, macOS (`godot/project.godot:16`). **Renderer:** Forward+
(`project.godot:38`). **Main scene:** `res://scenes/intro.tscn` (`:15`). Both A7 clips play in
`res://scenes/slice.tscn` on `Hari`, a `CharacterBody3D` (`slice.tscn:244`, `godot/scenes/hari.gd`), through four
nodes A7 adds under it (`slice.tscn`, after `StateLabel`):
- **Sprite route (cycle):** `WalkSheet`, a `Sprite3D` (4×1 sheet `assets/art/hari/walk_sheet.png`), keyed by clips
  `walk_right`/`walk_left`: discrete `frame`, `flip_h`, continuous `position:y` bob (CHANGE-BRIEF §A.1, §B, §C).
- **Cutout-rig route (commits):** `StartleRig/Root` (`Node3D`) with flat `Sprite3D` parts `Legs` and `Waist/Torso`
  (billboard disabled), keyed by the one-shot `startled` clip on `Root` and `Waist` (§A.2, §D).
- **`Animator`:** the one `AnimationPlayer` (`root_node = ".."`); library `godot/animations/hari_clips.tres`.
- **`AnimState`** (`godot/scenes/hari_anim_state.gd`): the only caller of `Animator.play()`; plays the clip for
  `Story.hari_state_changed` and sets `speed_scale = horizontal_speed / 2.2` during WALK (§A, §C, §E, §G).

**State machine.** `Story` (`godot/autoload/story.gd`) is the sole owner of Hari's shown state:
`STATES` (`:16`), `hari_state`/`_refresh_state()` (`:25,122-131`), `hari_state_changed(state)` (`:10`),
`FLASH_SECONDS` incl. 1.2 s STARTLED (`:17`), flash timer in `Story._process` (`:45-56`). `LoopState`
(`godot/autoload/loop_state.gd`) owns phases and the clock. **Clocks:** `Animator` and the flash timer advance on
the process tick; movement on the 60 Hz physics tick (`hari.gd:42-63`).

### Tests (all through `scripts/run-test.sh`)

`scripts/run-test.sh <file.gd> <fps|realtime> [timeout-seconds]` runs
`godot --headless --path godot --script res://tests/<file>`, adds `--fixed-fps <fps>` when `$2` is
numeric and omits it when `$2` is `realtime`; tees to `logs/<name>_<fps|realtime>.log` and exits 1 on
`SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (`scripts/run-test.sh:1-14`; default timeout 120 s).
The three wall-clock A2 suites need `realtime`. Baseline: `logs/a7-baseline/SUMMARY.txt`.

```bash
scripts/run-test.sh test_assets_present.gd 60                 # A2 70/70
scripts/run-test.sh test_audio_mix.gd 60                      # A2 10/10
scripts/run-test.sh test_sound_triggers.gd realtime           # A2 86/86 wall-clock
scripts/run-test.sh test_loop_logic.gd realtime               # A2 36/36 wall-clock
scripts/run-test.sh test_slice_smoke.gd realtime              # A2 13/13 wall-clock
scripts/run-test.sh check_a3_assets.gd 60                     # A3 31/31
scripts/run-test.sh check_a3_selftest.gd 60                   # A3 17/17
scripts/run-test.sh test_night_skip.gd 30                     # A5 33/33 (also 60, 144)
scripts/run-test.sh test_materials.gd 60                      # A5 156/156
scripts/run-test.sh normal_map_check.gd 60                    # A5 11/11
scripts/run-test.sh test_footstep_scuff_config.gd 60          # A6 128/128
scripts/run-test.sh test_footstep_scuff_trigger.gd 60         # A6 19/19
scripts/run-test.sh test_string_light_moths_config.gd 60      # A6 255/255
scripts/run-test.sh test_string_light_moths_controller.gd 60  # A6 63/63
scripts/run-test.sh test_a7_pins.gd 60                        # A7 pins (Step 2)
scripts/run-test.sh test_a7_clips_readback.gd 60              # A7 read-back, both clips
scripts/run-test.sh test_a7_state.gd 60 300                   # A7 state table, authority, edges
scripts/run-test.sh test_a9_pins.gd 60                        # A9 pins: Advay's 1:40/dawn signals (written before the change)
scripts/run-test.sh test_a9_goap.gd 60                        # A9 rules R1-R5 (CHANGE-BRIEF D.3)
scripts/run-test.sh test_a9_overlay.gd 60                     # A9 F9 debug view in the slice
scripts/run-test.sh cost_goap.gd 60                           # A9 cost vs D.4 budget; run 3x in fresh processes
# A10: run everything (HOME redirected to ../scratch-home; writes SUMMARY.txt; exits 1 on any failure)
./scripts/run-all-tests.sh logs/<name>                         # or one test: ./scripts/run-all-tests.sh logs/<name> <test.gd>
#   A10 suites it includes: test_a10_save, test_a10_menus, test_a10_goap_continue, test_a10_props, test_a10_story,
#   test_a10_layout, test_a10_staging, test_a10_guests, test_a10_caption_staleness, audit_goap_continue
# A9 teaching projects: every check must PASS on the solution and FAIL ON AN ASSERTION on the starter
for c in check_e1_planner check_e2_action check_e3_replan check_e4_overlay; do
  GODOT_PROJECT=teach/solution scripts/run-test.sh $c.gd 60
  GODOT_PROJECT=teach/starter  scripts/run-test.sh $c.gd 60
done
```

A7 tests use the wrapper, base class `godot/tests/harness.gd` (keys via `Input.parse_input_event`, `:47-53`;
`steps(n)`, `:42-45`) and frame counts, never `Time.get_ticks_msec()`. `godot` is `/opt/homebrew/bin/godot`;
never add `--rendering-driver`.

### Headless facts (confirmed on this machine, 2026-11-22)
- A headless run advances clips and reads their structure. It draws nothing, so whether the motion
  reads is not observable here.
- Key times are 32-bit floats; compare them with a tolerance (a baked 0.1909090909 reads back 0.1909090877).
- `value_track_get_update_mode` applies only to value tracks (on a position track it errors and answers 0).
- Frame strips come from a windowed Movie Maker run, which I start (`godot/previews/hari_anim_preview.tscn`).

### A9: GOAP for Advay (where it lives)
- `godot/ai/goap_action.gd`, `goap_planner.gd` (uniform-cost forward search; ties go to action order),
  `advay_ai.gd` (beliefs, goals, plan, replan, act). Owned by `LoopState.advay_ai`; no new autoload.
- `LoopState._set_clock()`: new silent midnight event (`ADVAY_PLAN_TIME`, flag `ADVAY_PLANNED`) plans; the 1:40
  event calls `advay_ai.act(self)`, which calls back `advay_takes_keys()` / `advay_refused()`: the only places the
  keys move or Advay's signals fire, in the same order as before (`test_a9_pins.gd`). `_dawn()` reads
  `advay_ai.departure_committed`.
- `godot/ui/goap_debug_overlay.gd`, added by `slice.gd`: F9 (`debug_ai`, registered by the overlay) shows goal,
  plan, step and last replan. Presentation reads the planner, never writes it.
- `teach/starter/`, `teach/solution/`: standalone greybox projects with the four exercise checks.

### A10: final project (where it lives; see HANDOFF.md first)
- **Every build run starts by reading `HANDOFF.md`** and rerunning every test it lists; it ends by rewriting it.
- Save rules are CHANGE-BRIEF Part C. The store's default path is empty (saves nothing); only the title sets
  `user://progress.json`. Save-touching tests run with `HOME="$PWD/../scratch-home"` (verified on this Mac, §0).
- Export: macOS, Forward+, preset `godot/export_presets.cfg`; templates in
  `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`. Never commit `.godot/export_credentials.cfg`
  or anything under `build/`.

## Current change

@CHANGE-BRIEF.md

## Ownership

**A9:** `teach/TUTORIAL.md` prose, the learning objectives, the exercise designs, predictions, tryout record and
reflections are Shriram's; an agent never writes or edits tutorial prose. The agent may write `teach/DEBUGGING.md`
only from failures that actually happened, and the starter must never contain solution code.

Files in `godot/shaders/` are hand-written by Shriram: an agent never creates, edits or rewrites any `.gdshader`
(A5's, the hint experiment's, A6's `particles_generated.gdshader`). Agent sessions leave
`git diff --stat godot/shaders/` empty. The brief's Parts A–L, predictions and verdicts are Shriram's.

A6 particle settings stay in `godot/effects/` scenes, not code. **A7 clips** live as resources in
`godot/animations/` or in the scene that owns them, never built in code at runtime. They are baked once by the
headless tool `godot/tools/bake_hari_clips.gd` (ResourceSaver, from the brief's tables); game scripts may only
`play()`, `seek()` and set `speed_scale`.

## One authority — exactly one script writes to each animated node or property; no second writer added.

| Node or property | Sole writer |
|---|---|
| `Hari/WalkSheet` `frame`, `flip_h`, `visible`, `position:y` (bob) | `Hari/Animator` via `walk_right`/`walk_left`/`startled`/`hidden` |
| `Hari/StartleRig/Root` `visible`, `position`, `scale`; `Root/Waist` `rotation` | `Hari/Animator` via `startled` (and `visible` in every clip) |
| `modulate` of `Sprite`, `WalkSheet`, `Legs`, `Torso` (night/lamp tint, never keyed) | `slice.gd` `_tint_characters` (`slice.gd:202-213`) |
| `Hari/StartleRig.scale.x` (cutout rig facing mirror) | `hari.gd` |
| `Hari/Sprite` artwork, scale, facing, bob, visibility (legacy non-WALK/STARTLED states) | `hari.gd` |
| `Story.hari_state`, `_base_state`, flash queue and timer | `Story` |
| Clip selection and `AnimationPlayer.speed_scale` | `Hari/AnimState` (the only `play()` caller) |

## Godot 4 names

Use Godot 4 / 4.7.2 names, not Godot 3 names; if unsure a property or enum exists here, say so.

- **`AnimationPlayer`** has `speed_scale` (not `playback_speed`), `current_animation`,
  `current_animation_position`, `root_node`, `autoplay`, `callback_mode_process` ∈ {`ANIMATION_CALLBACK_MODE_PROCESS_IDLE` (default), `_PROCESS_PHYSICS`}.
  Godot 3's `AnimatedSprite` is `AnimatedSprite2D`/`AnimatedSprite3D` here (`sprite_frames`, `play()`).
- **`Animation`** has `step`, `length`, `loop_mode` ∈ {`LOOP_NONE`=0, `LOOP_LINEAR`=1,
  `LOOP_PINGPONG`=2} — **no** boolean `loop`. Value-track update modes: `UPDATE_CONTINUOUS`=0,
  `UPDATE_DISCRETE`=1, `UPDATE_CAPTURE`=2 (CHANGE-BRIEF §0).
- **`Sprite3D`**: `hframes`, `vframes`, `frame`, `frame_coords`, `flip_h`, `pixel_size`; the rig's parts are
  `BILLBOARD_DISABLED` so the Waist's rotation tilts the torso (§D [E1]).

## Out of scope

A7 must not touch: Hari's movement, collision or input (`hari.gd` `_physics_process`, `controls.gd`,
`input_setup.gd`, `hari_spec.gd`); `_travel`, `STRIDE_M`, `WALK_SPEED`, `BOB_M` or the step-bob math
the A6 scuff reads; `Story`'s state machine, `FLASH_SECONDS` (incl. the 1.2 s STARTLED flash),
`MIN_LINE_SECONDS`, or the `dialogue.json` lines that hold STARTLED; `LoopState` phases and the clock
(read-only); A5 shaders and materials; A6 particle scenes, `.tres` and triggers under
`godot/effects/`; the string lights in `deck_dressing.gd` (read-only); existing tests and their
expectations; `scripts/run-test.sh` (diff it in every review); any HUD or 3D node other than
`WalkSheet`, `StartleRig`, `Animator` and `AnimState`; `project.godot` renderer, display,
physics and autoloads. The legacy `Hari/Sprite` must keep working for every non-WALK/STARTLED state.

## Unconfirmed

- No `AGENTS.md` at the repository root. Editor sessions rewrite `project.godot`, `default_bus_layout.tres`
  and scenes; restore them with git after each (TEST-REPORT A5.8, A6). Assumed to still hold for A7.
- That a billboarded `Sprite3D` ignores its parent's rotation and the sign of its scale (why E1/E2
  exist) is from Godot's billboard maths, not yet seen in a render; the first strip checks it.
