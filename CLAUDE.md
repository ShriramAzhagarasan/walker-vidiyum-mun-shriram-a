# CLAUDE.md

## Project context

**Engine:** Godot 4.7.2.stable.official.ed1daf0bf, macOS (`godot/project.godot:16`). **Renderer:**
Forward+ (`project.godot:38`). **Main scene:** `res://scenes/intro.tscn` (`project.godot:15`). Both A7
clips play in `res://scenes/slice.tscn` on `Hari`, a `CharacterBody3D` at `slice.tscn:239`
(`godot/scenes/hari.gd`). A7 adds three nodes under `Hari`, none present today: `WalkSheet`, a
`Sprite3D` driven by a shared `Hari/AnimationPlayer` through clips `walk_right`/`walk_left` keying
`WalkSheet:frame`, `:flip_h` and the `:position:y` bob (CHANGE-BRIEF §A.1, §B, §C); `StartleRig/Root`,
a `Node3D` pivot with `Legs` and `Waist/Torso` flat `Sprite3D` children (billboard disabled), driven
by the same `AnimationPlayer` through a one-shot `startled` clip (§A.2, §D); and `AnimState`
(`godot/scenes/hari_anim_state.gd`), the only caller of `AnimationPlayer.play()`, which listens to
`Story.hari_state_changed` and sets `speed_scale = horizontal_speed / 2.2` during WALK (§A, §C, §G).

**State machine.** `Story` (`godot/autoload/story.gd`) is the sole owner of Hari's shown state:
`STATES` (`:16`), `hari_state`/`_refresh_state()` (`:25,122-131`), `hari_state_changed(state)` (`:10`),
`FLASH_SECONDS` incl. 1.2 s STARTLED (`:17`), flash timer in `Story._process` (`:45-56`). `LoopState`
(`godot/autoload/loop_state.gd`) owns phases and the clock.

### Tests (all through `scripts/run-test.sh`)

`scripts/run-test.sh <file.gd> <fps|realtime> [timeout-seconds]` runs
`godot --headless --path godot --script res://tests/<file>`, adds `--fixed-fps <fps>` when `$2` is
numeric and omits it when `$2` is `realtime`; tees to `logs/<name>_<fps|realtime>.log` and exits 1 on
`SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (`scripts/run-test.sh:1-14`; default
timeout 120 s). The three wall-clock A2 suites need `realtime`; the rest pass at any fps.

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
scripts/run-test.sh test_footstep_scuff_config.gd 60          # A6
scripts/run-test.sh test_footstep_scuff_trigger.gd 60         # A6
scripts/run-test.sh test_string_light_moths_config.gd 60      # A6
scripts/run-test.sh test_string_light_moths_controller.gd 60  # A6
scripts/run-test.sh cost_effects.gd 60 300                    # A6 price
```

A7 tests use the same wrapper, frame `delta` (never `Time.get_ticks_msec()`), and base class
`godot/tests/harness.gd` (`tap()`/`key()` + `Input.parse_input_event` `:47-53`; `steps(n)` for n
physics+process pairs `:42-45`). `godot` on PATH: `/opt/homebrew/bin/godot`; never add
`--rendering-driver`. Headless uses a dummy renderer: `AnimationPlayer.current_animation`/
`:current_animation_position`, `Animation.loop_mode`, keyed properties and `Sprite3D.frame`/`visible`
are observable; the look is not — frame strips are a windowed Movie Maker run Shriram starts.

## Current change

@CHANGE-BRIEF.md

## Ownership

Files in `godot/shaders/` are hand-written by Shriram. An agent must never create, edit, or rewrite
any `.gdshader` file (A5 shaders, the hint-experiment shader, and
`godot/shaders/particles_generated.gdshader`, the A6 process shader Shriram saved from the editor).
Agent sessions leave `git diff --stat godot/shaders/` empty. Shriram's A7 brief text (Parts A–L),
every prediction and every verdict are Shriram's and aren't rewritten.

**A6 particle effects (unchanged)** — every per-emitter setting lives in scene files under
`godot/effects/` (`.tscn` + `.tres`), not in code. **A7 animation clips** — the `Animation` resources
and the `AnimationLibrary` holding them live in `godot/animations/` (new) or as sub-resources in the
scene that owns the `AnimationPlayer`; authored in the editor and never built, keyed, or mutated in
code at runtime. Scripts may `play()`, seek, set `speed_scale`, read `Story`/`_travel`, and show/hide
the new nodes — but never construct `Animation` objects or insert tracks or keys programmatically.

## One authority — exactly one script writes to each animated node or property; no second writer added.

| Node or property | Sole writer |
|---|---|
| `Hari/WalkSheet` `frame`, `flip_h`, `visible`, `position:y` (bob) | `Hari/AnimationPlayer` via `walk_right`/`walk_left` |
| `Hari/StartleRig/Root` and children (`Legs`, `Waist`, `Torso`) — visibility and keyed transforms | `Hari/AnimationPlayer` via `startled` |
| `Hari/StartleRig.scale.x` (cutout rig facing mirror) | `hari.gd` |
| `Hari/Sprite` artwork, scale, facing, bob, visibility (legacy non-WALK/STARTLED states) | `hari.gd` |
| `Story.hari_state`, `_base_state`, flash queue and timer | `Story` |
| Clip selection and `AnimationPlayer.speed_scale` | `Hari/AnimState` (the only `play()` caller) |

## Godot 4 names

Use Godot 4 / 4.7.2 names, not Godot 3 names; if unsure a property or enum exists here, say so.

- **`AnimationPlayer`** (not `AnimatedSprite`/`AnimatedSprite3D`) has `speed_scale` (not
  `playback_speed`), `current_animation`, `current_animation_position`, `root_node`, `autoplay`,
  `callback_mode_process` ∈ {`ANIMATION_CALLBACK_MODE_PROCESS_IDLE` (default), `_PROCESS_PHYSICS`}.
- **`Animation`** has `step`, `length`, `loop_mode` ∈ {`LOOP_NONE`=0, `LOOP_LINEAR`=1,
  `LOOP_PINGPONG`=2} — **no** boolean `loop`. Value-track update modes: `UPDATE_CONTINUOUS`=0,
  `UPDATE_DISCRETE`=1, `UPDATE_CAPTURE`=2 (CHANGE-BRIEF §0).
- **`Sprite3D`**: `hframes`, `vframes`, `frame`, `frame_coords`, `flip_h`, `pixel_size`; the rig's
  `Legs`/`Torso` need `BILLBOARD_DISABLED` so Waist rotation tilts the torso (§D [E1]). A5/A6
  reminders hold: `ParticleProcessMaterial` min/max pairs, `GPU`/`CPUParticles3D`, attractors,
  `StandardMaterial3D`, `Curve` clamping.

## Out of scope

A7 must not touch: Hari's movement, collision or input (`hari.gd` `_physics_process`, `controls.gd`,
`input_setup.gd`, `hari_spec.gd`); `_travel`, `STRIDE_M`, `WALK_SPEED`, `BOB_M` or the step-bob math
the A6 scuff reads; `Story`'s state machine, `FLASH_SECONDS` (incl. the 1.2 s STARTLED flash),
`MIN_LINE_SECONDS`, or the `dialogue.json` lines that hold STARTLED; `LoopState` phases and the clock
(read-only); A5 shaders and materials; A6 particle scenes, `.tres` and triggers under
`godot/effects/`; the string lights in `deck_dressing.gd` (read-only); existing tests and their
expectations; `scripts/run-test.sh` (diff it in every review); any HUD or 3D node other than
`WalkSheet`, `StartleRig`, `AnimationPlayer` and `AnimState`; `project.godot` renderer, display,
physics and autoloads. The legacy `Hari/Sprite` must keep working for every non-WALK/STARTLED state.

## Unconfirmed

- No `AGENTS.md` at the repository root. `godot/animations/`, `Hari/WalkSheet`, `Hari/StartleRig`,
  `Hari/AnimationPlayer` and `Hari/AnimState` do not exist until the A7 build begins.
- Editor sessions rewrite `project.godot`, `default_bus_layout.tres` and scenes; restore with git
  after each (TEST-REPORT A5.8 / A6). Assumed to still hold for A7.
- Whether a hidden `AnimationPlayer` keeps advancing `current_animation_position` in 4.7.2 is
  unconfirmed; A7 tests should assert `is_playing()`, `current_animation` and
  `:current_animation_position` directly, not infer from visibility alone.
