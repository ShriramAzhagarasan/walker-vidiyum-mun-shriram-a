# HANDOFF

*Rewritten at the end of every A10 build run (CHANGE-BRIEF Part H). The next run starts by reading this and
rerunning every test listed under "Tests to rerun". The previous runs' handoffs are in git history.*

## Gate after run 9c — FINAL GAME REVISION (main session, 2026-12-20 ~19:05)

- **Result events:** `success` (46 turns), then `success` (9). The denials were `sed` and `git -C` reads. **Rerun**
  (`logs/run9c-gate`): **40 runs**, overall PASS. `test_a10_staging` 36/36; it failed first on the four real-rate Beat C
  checks, and now the driver and Krish jog at 3.5 m/s and reach the SUV before 5:48.
- **This commit is the final game-source revision** for both films, the export and PERFORMANCE.md. Later commits are
  docs, evidence and film records only.

## Run 9c — the drive hurries (2026-12-20)

Run 9b's gate found that `probe_stage_run9b.txt` at 1x play left Advay and Krish at x ≈ 10.8 at 5:45, with the
SUV body at x = 2.4; the 5:50 crash card fired before either reached the car. `test_a10_staging` passed only
because its Beat C checks used `test_advance_to` jumps (no frames spent walking) and a loose 4 m tolerance
around `SUV_POS`. Beat C is an emergency in the story — Krish's arm is burned — so the driver and Krish hurry
to the SUV. Presentation only: no change to `LoopState`, `Story`, `SoundBank`, the GOAP planner,
`progress_store.gd`, the menu flow, the export preset, Hari's state machine or flash timer, A5/A6/A7 files,
`scripts/run-test.sh`, `scripts/run-all-tests.sh`, `godot/project.godot`, `godot/data/dialogue.json`,
`godot/autoload/*.gd` or any `.gdshader`. `git diff --stat godot/shaders/` is empty.

**Files changed** (1 edit, 1 test extended):

- `godot/scenes/slice.gd`: new constant `BEAT_C_HURRY_SPEED = 3.5` (jog, not a sprint; fits the drive-him-
  to-hospital emergency). `_tick_beatC` and the Beat C branch of `_update_krishna` use it instead of
  `NPC_WALK_SPEED`. Every other speed constant (`NPC_WALK_SPEED`, `KRISH_RUN_SPEED`, `KRISH_WALK_BACK_SPEED`)
  is unchanged, so Beat 1's midnight walk-in, the 1:40 arrival/leave at 1.4 m/s (`test_a10_layout` (f) still
  reads the same ~3.33 s) and Beat B's 4:45 rail run and walk-back read the same as before. Stage 1 → 2
  transition is unchanged: Krish still starts walking toward the SUV at the moment the driver reaches him.
  The headlights tween at stage 3 is unchanged, and the dawn-crash sweep still ramps from 3.0 → 14.0.
- `godot/tests/test_a10_staging.gd`: 6 new checks (test now 36 total, was 30) in a new group
  `_test_beatC_reaches_suv_at_1x`:
  - Two new constants `SUV_DRIVER_POS = (5.0, 0, -1.4)` and `SUV_PASSENGER_POS = (5.6, 0, -1.4)` (mirror of
    `slice.gd`'s stops beside the SUV body at x = 2.4).
  - For loop 1 (crash path) and loop 2 safe (keys moved to Mani via `ask_about_selvam`), `test_setup` →
    `test_advance_to(29*60 + 24)` fires the midnight/1:40/4:45 events. Then the test drains the caption
    queue and resets Beat B, and — instead of `test_advance_to` jumps — bumps `ls.clock_minutes` by
    `MINUTES_PER_SECOND / 60` once per frame until it reaches `29*60 + 48` (23 game minutes = ~6.96 real
    seconds; two game-minutes before the 29:50 dawn card). Asserts both the driver and Krish are within
    1.5 m of their SUV stop positions.
  - Pre-check rows verify `keys_holder` is `advay` (L1) / `manikandan` (L2 safe) before each 1x run.

**Failing lines seen first** (revert the `slice.gd` edits and re-run
`./scripts/run-all-tests.sh logs/run9c-see-fail test_a10_staging.gd`; log saved to
`logs/run9c-see-fail/godot_test_a10_staging_60fps.log`):

```
[FAIL] Beat C 1x L1: Advay within 1.5 m of SUV_DRIVER_POS before 29:48
       clock=1788.02037037042 pos=(10.15004, 0.0, -0.255902) dist=5.27559471130371
[FAIL] Beat C 1x L1: Krish within 1.5 m of SUV_PASSENGER_POS before 29:48
       clock=1788.02037037042 pos=(10.73949, 0.0, -0.257895) dist=5.26486158370972
[FAIL] Beat C 1x L2 safe: Manikandan within 1.5 m of SUV_DRIVER_POS before 29:48
       clock=1788.02037037042 pos=(14.78381, 0.0, 0.779638) dist=10.0236597061157
[FAIL] Beat C 1x L2 safe: Krish within 1.5 m of SUV_PASSENGER_POS before 29:48
       clock=1788.02037037042 pos=(15.5, 0.0, 0.8) dist=10.1414985656738
```

At 1.4 m/s Advay (L1) finishes stage 1 but only gets halfway through stage 2 before 29:48. In L2 safe, Mani
is still 0.1 m short of Krish's approach when the window closes, so Beat C never transitions to stage 2 and
Krish is still parked at `KRISHNA_START` (15.5, 0.8).

**Exact commands and results** (counted from `exit=` lines in each `SUMMARY.txt`):

```
./scripts/run-all-tests.sh logs/run9c-before                                  # baseline, before any edit
./scripts/run-all-tests.sh logs/run9c-see-fail test_a10_staging.gd            # new group, pre-fix (4/36 fail)
./scripts/run-all-tests.sh logs/run9c-fixcheck test_a10_staging.gd            # staging only, post-fix (36/36)
./scripts/run-all-tests.sh logs/run9c-after                                   # final full suite
```

- `logs/run9c-before/SUMMARY.txt`: **40** `exit=` lines (36 game `exit=0`, 4 solution `exit=0`, 4 starter
  `exit=1` — expected), overall **PASS**. `error-grep hits (excluding starter logs): 0`.
- `logs/run9c-see-fail/SUMMARY.txt`: `test_a10_staging.gd exit=1  36 checks, 4 failed -> FAIL`.
- `logs/run9c-fixcheck/SUMMARY.txt`: `test_a10_staging.gd exit=0  36 checks, 0 failed -> PASS`.
- `logs/run9c-after/SUMMARY.txt`: **40** `exit=` lines (36 game `exit=0`, 4 solution `exit=0`, 4 starter
  `exit=1`), overall **PASS**. `error-grep hits (excluding starter logs): 0`. The only row that changed
  from run 9b is `test_a10_staging.gd exit=0  36 checks, 0 failed -> PASS` (was 30/30; the 6 new rows are
  the 1x Beat C group). Every other pre-existing test reports the same check count as run 9b's final
  suite: `test_assets_present 70`, `test_audio_mix 10`, `test_sound_triggers 86`, `test_loop_logic 36`,
  `test_slice_smoke 13`, `check_a3_assets 31`, `check_a3_selftest 17`, `test_night_skip 33` at 30/60/144,
  `test_materials 156`, `normal_map_check 11`, `test_footstep_scuff_config 128`,
  `test_footstep_scuff_trigger 19`, `test_string_light_moths_config 255`,
  `test_string_light_moths_controller 63`, `test_a7_pins 19`, `test_a7_clips_readback 147`,
  `test_a7_state 102`, `test_a9_pins 11`, `test_a9_goap 20`, `test_a9_overlay 9`,
  `test_a10_caption_staleness 7`, `test_a10_goap_continue 75`, `test_a10_guests 100`,
  `test_a10_layout 43`, `test_a10_menus 56`, `test_a10_props 12`, `test_a10_save 132`,
  `test_a10_story 99`. `audit_goap_continue` still reports `0 mismatches`.

**What a human must look at by eye** (headless draws nothing; these are the checks this run cannot make):
- **1x play, crash path (Advay has the keys).** At 5:25 Advay should jog toward Krish and both should
  jog together to the SUV; the headlights should turn on well before 5:50. The pace should read as a
  hurry — jogging, not sprinting — and the sprite should face the direction of travel through both legs.
- **1x play, safe path (Mani has the keys).** At 5:25 Mani should jog from his usual spot to Krish and
  both should jog to the SUV before the safe dawn whites out. Same jog pace as the crash variant.
- **T fast-forward through Beat C.** Still reads as a brief flash, not a frozen tableau.
- **Earlier beats unchanged.** The midnight walk-in (Advay along the rail) and Krish's 4:45 run to the
  rail should still read at their existing speeds — only 5:25 is faster.

**What is unverified in this run** (headless-only limits):
- Every visual item in the look-check list above.
- Whether 3.5 m/s reads as a plausible jog for an emergency drive, or whether a human playtester would
  expect a sprint. If a slower pace is preferred, the window to 29:48 could be widened by raising
  `BEAT_C_HURRY_SPEED`; the test's 1.5 m tolerance leaves headroom (at 3.5 m/s, L2 uses 5.71 s of the
  6.96 s budget).

**Tests to rerun** (one command; the runner picks up the extended `test_a10_staging.gd` via the existing
`test_a10_*.gd` glob):

```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 9b (main session, 2026-12-20 ~18:55)

- **Result events:** `success` (37 turns), then `success` (6), with no denials. **Rerun** (`logs/run9b-gate`): **40 runs**,
  overall PASS. `test_a10_caption_staleness` 7/7 (it failed first on four checks); `test_night_skip` passes unchanged
  at 30, 60 and 144 fps.
- **Fast-forward look check replayed** (`evidence/a10/look-run8/s3_sheet.png`): the captions now keep pace with the
  clock under T.
- **Probe of NPC positions in a real T-then-1× play-through** (`probe_stage_run9b.txt`): the staging works, but at 1×
  the Beat C walk is too slow. At 5:45 Advay and Krish are still at x ≈ 10.8, with the SUV at x = 2.4, and the crash
  card comes at 5:50 before they reach the car. `test_a10_staging` passed because it moves the clock with frames, not
  at the real rate. That goes to run 9c.

## Run 9b — stale captions dropped (2026-12-20)

CHANGE-BRIEF Revision 7 amendment. The windowed look check under T-held play
(`evidence/a10/look-run8/s2_*.png`, `evidence/a10/look-run8/look_stage2.gd`) showed the night's story
captions falling hours behind the clock during fast-forward: at 4:47 the strip still read the 1:40 line
"Anna, keys kudunga", at 5:38 it still read the 4:45 rockets line, and Advay waited at the car until
5:29 because his 1:40 captions had not finished draining. Each line lasts 3.2 real seconds, and at ×8
that covers ~84 game minutes, so the sequence trailed the clock. The fix is presentation-only: no
change to `LoopState`, `Story`, `SoundBank`, the GOAP planner, `progress_store.gd`, the menu flow, the
export preset, Hari's state machine, A5/A6/A7 files, `scripts/run-test.sh`, `scripts/run-all-tests.sh`,
`godot/project.godot`, `godot/data/dialogue.json`, `godot/autoload/*.gd` or any `.gdshader`.
`git diff --stat godot/shaders/` is empty.

**Files changed** (1 edit, 1 new test file):

- `godot/ui/screen_cards.gd`: a caption sequence now records each line's scheduled 1x game
  minute (`beat_start_clock + i * CAPTION_SECONDS * MINUTES_PER_SECOND`) on push. In
  `_process`, two new clock-based cuts fire with `CAPTION_LATE_WINDOW_MIN = 15.0`:
  1. **Stale-head drop on pop**: when `caption_time` reaches 0 and the queue is non-empty,
     drop every head whose `scheduled_clock` is more than 15 game minutes before `clock_now`
     before popping the first fresh line. At 1x play, each line's natural pop lands at its
     scheduled time (delta ≈ 0), so nothing is dropped. At ×8 play, 3.2 s of show has already
     advanced the clock ~84 game minutes, so the whole tail of the sequence is dropped in one
     frame.
  2. **Current-line cut while fast-forward is held**: if `LoopState.fast_forward` is true and
     the currently-shown line's `scheduled_clock` is more than 15 game minutes in the past,
     clear `caption_line` and `caption_time` so the strip and `slice._advay_arrival_captions_pending`
     both drop it. Gated on `fast_forward` so `test_a10_story`'s `test_advance_to` jumps
     (which are not fast-forward play) do not cut the lines those assertions still expect on
     the strip.
  3. **Clear identity when drained**: when `caption_time` hits 0 with nothing fresh to pop,
     clear `caption_line` so the 1:40 hold on Advay (reads `caption_line.id` ∈ `ADVAY_ARRIVAL_IDS`)
     releases as soon as the arrival captions are gone. Existing `clear()` / `clear_captions()`
     behaviour is unchanged.
- **New**: `godot/tests/test_a10_caption_staleness.gd` (7 checks, 3 phases).
  - Phase 1 (×8 through midnight and 1:40): `test_hold_clock = true`, hold `T` (so
    `LoopState.fast_forward = true`), bump the clock by `MINUTES_PER_SECOND * 8 / 60` per
    frame from 23:50 to 2:30. Asserts no M1-M4 visible past 1:00 AM, no D4a-c / D7a-c
    visible past 2:10 AM, and `slice._advay_arrival_captions_pending()` is false (Advay is
    not held at the car by pending captions).
  - Phase 2 (×8 through Beat B): fresh loop 1, hold T, bump 4:30 → 5:40. Asserts no
    B1-B3 visible past 5:15 AM.
  - Phase 3 (1x shows all four midnight lines): fresh loop 1, T is **not** held, bump at
    `MINUTES_PER_SECOND / 60` per frame from 23:50 to 25:00 and record which M* ids become
    current. Asserts the four ids are shown in order (`["M1","M2","M3","M4"]`).

**Failing lines seen first** (revert the `screen_cards.gd` edits and re-run — logs captured
in `logs/run9b-see-fail/godot_test_a10_caption_staleness_60fps.log`):

```
[FAIL] 8x: no midnight caption (M1-M4) visible once clock is past 1:00 AM
        clock=1590.4 cap=["A2", "M1", "M2", "M3", "M4", "D4a", "D4b", "D4c"]
[FAIL] 8x: no 1:40 arrival caption (D4a-c / D7a-c) visible past 2:10 AM
        clock=1590.4 cap=["A2", "M1", "M2", "M3", "M4", "D4a", "D4b", "D4c"]
[FAIL] 8x: Advay not held at the car by pending captions past 2:10
        pending=true line={ "id": "A2", "speaker": "advay", ... } queue=7
[FAIL] 8x: no Beat B line (B1-B3) visible past 5:15 AM
        clock=1780.1 cap=["D4a","D4b","D4c","M1","M2","M3","M4","A1","A2","B1","B2","B3","C1","C2"]
```

(The 1x "all four midnight lines shown in order" check passed even against the unfixed
code — at 1x each line's natural pop and 3.2 s display line up with the clock, so the fix
never fires there. The fix is only observable under fast-forward.)

**Exact commands and results** (counted from `exit=` lines in each `SUMMARY.txt`, not
estimated):

```
./scripts/run-all-tests.sh logs/run9b-before                                    # baseline, before any edit
./scripts/run-all-tests.sh logs/run9b-see-fail test_a10_caption_staleness.gd    # new test, pre-fix
./scripts/run-all-tests.sh logs/run9b-fixcheck test_a10_caption_staleness.gd    # pop-only intermediate (3/7)
./scripts/run-all-tests.sh logs/run9b-fixcheck2 test_a10_caption_staleness.gd   # new test, post-fix (7/7)
./scripts/run-all-tests.sh logs/run9b-after                                     # final full suite
```

- `logs/run9b-before/SUMMARY.txt`: **39** `exit=` lines (35 game `exit=0`, 4 solution `exit=0`,
  4 starter `exit=1` — expected), overall **PASS**. `error-grep hits (excluding starter logs): 0`.
- `logs/run9b-see-fail/SUMMARY.txt`: `test_a10_caption_staleness.gd exit=1  7 checks,
  4 failed -> FAIL` (the four failing lines above).
- `logs/run9b-fixcheck2/SUMMARY.txt`:
  `test_a10_caption_staleness.gd exit=0  7 checks, 0 failed -> PASS`.
- `logs/run9b-after/SUMMARY.txt`: **40** `exit=` lines (36 game `exit=0`, 4 solution
  `exit=0`, 4 starter `exit=1`), overall **PASS**. The one new row is
  `test_a10_caption_staleness.gd exit=0  7 checks, 0 failed -> PASS` (suite grew from 39 to
  40). `error-grep hits (excluding starter logs): 0`. Every other pre-existing test reports
  the same check count as run 9's final suite:
  `test_assets_present 70`, `test_audio_mix 10`, `test_sound_triggers 86`, `test_loop_logic 36`,
  `test_slice_smoke 13`, `check_a3_assets 31`, `check_a3_selftest 17`, `test_night_skip 33` at
  30/60/144, `test_materials 156`, `normal_map_check 11`, `test_footstep_scuff_config 128`,
  `test_footstep_scuff_trigger 19`, `test_string_light_moths_config 255`,
  `test_string_light_moths_controller 63`, `test_a7_pins 19`, `test_a7_clips_readback 147`,
  `test_a7_state 102`, `test_a9_pins 11`, `test_a9_goap 20`, `test_a9_overlay 9`,
  `test_a10_goap_continue 75`, `test_a10_guests 100`, `test_a10_layout 43`,
  `test_a10_menus 56`, `test_a10_props 12`, `test_a10_save 132`, `test_a10_staging 30`,
  `test_a10_story 99`. `audit_goap_continue` still reports `0 mismatches`.

**Tests to rerun** (one command; the runner picks up `test_a10_caption_staleness.gd` via
the existing `test_a10_*.gd` glob):

```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**What a human must look at by eye** (headless draws nothing; these are the checks this
run cannot make):
- **Hold T through midnight (×8).** The midnight M1-M4 lines should flash briefly on the
  strip and then be gone well before 1:00 AM on the clock; the 1:40 D4a-c (crash path) or
  D7a-c (refused path) lines should flash and clear before 2:10 AM, and Advay should start
  walking back to the deck as soon as the strip is clear instead of waiting at the car
  until 5:29 as in the run-8 footage.
- **Hold T through Beat B (×8).** The 4:45 rockets/fire lines B1-B3 should flash and
  clear before 5:15 AM; Beat C at 5:25 should appear on time.
- **Release T at any point and let the night play 1x.** Every caption line should display
  for its full 3.2 s; none should be cut short.

## Gate after run 9 (main session, 2026-12-20 ~18:05)

- **Result events:** `success` (75 turns), then a resumed `success` (10 turns). The denials were `sed` and `grep`
  reads. Excerpt: `evidence/a10/sessions/session-9-excerpt.md`.
- **Import:** exited 0; the four portraits' `.import` files were generated and are committed. **Rerun**
  (`logs/run9-gate`): **39 runs**, overall PASS. `test_a10_guests` 100/100; `test_assets_present` 70/70,
  `test_a10_story` 99/99, `test_a10_layout` 43/43 and `test_a10_staging` 30/30 unchanged.
- **The pause-menu warning** no longer appears in any log of the gate.

## Run 9 — four talkable party guests, pause-menu anchor warning removed (2026-12-20)

CHANGE-BRIEF Revision 7. Presentation and dispatch only. No new `LoopState` signal, no new `SoundBank`
trigger, no change to LoopState, the GOAP planner, `progress_store.gd`, the menu flow, the export
preset, Hari's state machine or flash timer, A5/A6/A7 files, `scripts/run-test.sh`,
`scripts/run-all-tests.sh`, `godot/project.godot` or any `.gdshader`. `git diff --stat godot/shaders/`
is empty.

**Files changed** (4 edits, 1 new test file):

- `godot/data/dialogue.json`: four new `speakers` entries (`nila` "Nila", `kk` "KK", `lakshmi`
  "Lakshmi aunty", `disha` "Disha"); four new `conversations` entries `nila_talk` (N1-N3), `kk_talk`
  (K1-K2), `lakshmi_talk` (L1-L2), `disha_talk` (D1-D2). Lines verbatim from Revision 7's table;
  English-only lines carry `"gloss": ""`. Every pre-existing entry (speakers, conversations,
  captions, clues, end_card, crash_card) is byte-identical.
- `godot/autoload/story.gd`: `INTERACTABLES` extended to
  `["manikandan", "krishna", "nila", "kk", "lakshmi", "disha"]`; `press_interact` match adds the
  four new cases, each calling `start_conversation("<id>_talk")`. The state machine, `FLASH_SECONDS`,
  the flash timer, `MIN_LINE_SECONDS`, `INTERACT_COOLDOWN`, `WHITEOUT_DELAY`, every existing
  conversation and every pre-existing dispatch (Manikandan topic selector / Krish ambient variants)
  are unchanged.
- `godot/scenes/slice.gd`: new `const GUESTS` table (four entries: node name, texture path, height
  and `Vector3` deck position) and `var guests: Array[Node3D]` populated at `_ready` by
  `_build_guests()`. Each guest is a `Node3D` named `Nila` / `KK` / `Lakshmi` / `Disha` with a child
  `Sprite` (`billboard_art.gd`, same preload as the existing NPCs) and a `blob_shadow` instance,
  added as a child of the slice. `_nearest_interactable` iterates
  `[manikandan, krishna] + guests` (same visibility and `INTERACT_RANGE` rules); `_tint_characters`
  appends `[g, [g.get_node("Sprite")]]` pairs for each guest so the night/dawn tint path writes to
  them with no change to the existing tint math. Nothing in `_process`, `_update_npcs`,
  `_update_keys_icon`, `_update_lighting`, `_update_beat_staging`, `_on_loop_started`,
  `_on_dawn_crash`, `_on_safe_dawn`, `_on_advay_arrived`, `_on_fire_glow`, `_on_clue_saved`,
  `_on_keys_exchanged`, `_on_dialogue_closed`, any Rev 6 staging stage (Beats 1/B/C), the 1:40
  walk-in, the headlights tween or the A7 authority table changed.
- `godot/ui/pause_menu.gd`: dropped the explicit `size = get_viewport_rect().size` after
  `set_anchors_and_offsets_preset(FULL_RECT)`. The preset is authoritative: with anchors (0,0,1,1)
  and offsets (0,0,0,0), the Control fills the parent viewport every layout pass. Setting `size`
  while the opposite anchors differed raised the "size overridden after _ready()" warning seen in
  the real game log; the preset alone keeps the layout identical, and `test_a10_layout`'s pause
  checks still pass unchanged (43/43). The dim/VBox, buttons, focus wiring and `_on_pause_changed`
  are unchanged.
- **New**: `godot/tests/test_a10_guests.gd` (100 checks, 8 groups). Uses `test_hold_clock`, frame
  counts via `harness.gd`, `Input.parse_input_event` for key injection. Groups: (1) LoopState
  signal list unchanged; (2) `Story.INTERACTABLES` holds Mani, Krish and the four guests; (3) each
  guest exists as a slice child with the right texture, a `Sprite3D` and a blob-shadow
  `MeshInstance3D`; (4) each guest is inside the deck interior rect `x ∈ (0, 26), z ∈ (-4, 4)` and
  outside the pool and SUV colliders; (5) pairwise separation — each guest is ≥ 1.2 m from Hari
  start, Mani, Krish, Advay-at-car and every other guest; (6) each guest is ≥ 1.2 m from the eight
  sampled staging/walk-in segments (midnight walk-in and exit, 1:40 walk-in, Advay leaves,
  Krish to rail, Beat C driver walk, Beat C Krish to SUV, Beat C driver to SUV); (7) moving Hari
  next to each guest (position printed as a fixture) makes `_nearest_interactable` pick it and a
  single `KEY_E` tap opens the matching `<id>_talk` with the brief's first line id
  (N1 / K1 / L1 / D1); (8) `SoundBank.trigger_counts` captured before the four guest talks is
  byte-identical afterwards (no guest conversation touches a sound trigger).

**Guest positions chosen** (constants in `slice.gd`'s `GUESTS` table):

| Guest | Position (x, 0, z) | Why that spot |
|---|---|---|
| `Nila` | `(24.0, 0, 3.0)` | Far east-front corner of the deck, 1 m from the Front wall and 2 m from the East wall — the photographer with the best angle on the beach backdrop. ~8.8 m from Krish; ~3.2 m from the nearest point on Advay's midnight exit route (12,3.6)→(23,0). |
| `KK` | `(20.0, 0, -3.5)` | East-back corner, past the pool (pool ends at x=16). The startup founder is off to the side, talking shop. ~2.5 m from Lakshmi, ~13.8 m from Advay-at-car; ≥ 4.2 m from every staging segment. |
| `Lakshmi` | `(17.5, 0, -3.5)` | East-middle-back, past the pool. The aunty sits by the back wall. ~4.7 m from Krish's start and the Beat-C Mani-walks diagonal to Krish; ≥ 2.9 m from Advay's post-1:40 leave path. |
| `Disha` | `(2.5, 0, 3.0)` | West-front, clear of the SUV (SUV is at z ∈ [-3.15, -1.25]). The architecture student watches the deck from the quiet west end. ~4.7 m from Mani, ~5.4 m from Hari's start, ~5.3 m from both Advay's 1:40 walk-in and the Beat-C driver→SUV diagonal. |

Each guest is reachable by Hari's normal walking inside `Deck/Bounds`: all four lie inside the
interior rect, none is inside the pool or SUV colliders, and the paths from Hari's start avoid both
colliders. Node names lower-case to the `Story.INTERACTABLES` ids
(`Nila → "nila"`, `KK → "kk"`, `Lakshmi → "lakshmi"`, `Disha → "disha"`).

**Exact commands and results** (counted from `exit=` lines in `SUMMARY.txt`, not estimated):

```
./scripts/run-all-tests.sh logs/run9-before                              # baseline, before any Rev 7 edit
./scripts/run-all-tests.sh logs/run9-guests-only  test_a10_guests.gd     # new test only (diagnosed initial sort() bug)
./scripts/run-all-tests.sh logs/run9-guests-only2 test_a10_guests.gd     # new test only, after .duplicate() fix
./scripts/run-all-tests.sh logs/run9-after                               # final suite, after Rev 7 lands
```

- `logs/run9-before/SUMMARY.txt`: **38** `exit=` lines (34 game `exit=0`, 4 solution `exit=0`,
  4 starter `exit=1` — expected: the teaching starter must fail on an assertion), overall **PASS**.
  `error-grep hits (excluding starter logs): 0`.
- `logs/run9-guests-only2/SUMMARY.txt`:
  `test_a10_guests.gd exit=0  100 checks, 0 failed -> PASS`.
- `logs/run9-after/SUMMARY.txt`: **39** `exit=` lines (35 game `exit=0`, 4 solution `exit=0`,
  4 starter `exit=1`), overall **PASS**. The one new row is
  `test_a10_guests.gd exit=0  100 checks, 0 failed -> PASS` (suite grew from 38 to 39).
  `error-grep hits (excluding starter logs): 0`. Every other pre-existing test reports the
  same check count as run 8's final suite:
  `test_assets_present 70`, `test_audio_mix 10`, `test_sound_triggers 86`, `test_loop_logic 36`,
  `test_slice_smoke 13`, `check_a3_assets 31`, `check_a3_selftest 17`, `test_night_skip 33` at
  30/60/144, `test_materials 156`, `normal_map_check 11`, `test_footstep_scuff_config 128`,
  `test_footstep_scuff_trigger 19`, `test_string_light_moths_config 255`,
  `test_string_light_moths_controller 63`, `test_a7_pins 19`, `test_a7_clips_readback 147`,
  `test_a7_state 102`, `test_a9_pins 11`, `test_a9_goap 20`, `test_a9_overlay 9`,
  `test_a10_goap_continue 75`, `test_a10_layout 43`, `test_a10_menus 56`, `test_a10_props 12`,
  `test_a10_save 132`, `test_a10_staging 30`, `test_a10_story 99`. `audit_goap_continue` still
  reports `0 mismatches`.

**Pause-menu warning check.** Every A10 suite's `godot_*_60fps.log` under `logs/run9-after/`
reports `0` matches for `non-equal opposite anchors`, including the four logs that instantiate
the pause menu via slice.tscn: `test_a10_guests`, `test_a10_layout`, `test_a10_menus`,
`test_a10_props`, `test_a10_save`, `test_a10_staging`. The warning that run 8's gate flagged in
the real game log (from `pause_menu.gd:21` setting `size` after a full-rect preset) is gone.

**What a human must look at by eye** (headless draws nothing; these are the checks this run
cannot make):
- **Each guest reads as the right person.** Open `scenes/slice.tscn`, walk Hari to each of the
  four deck positions above, and confirm the sprite is recognisable: Nila (camera / photographer
  silhouette) at the east-front corner, KK (shirt / casual) at the east-back corner, Lakshmi
  aunty (sari / shorter silhouette) next to KK, Disha (young / architect) at the west-front
  corner. None should float or clip through the floor (shadows sit at y=0.015).
- **Talking opens the right conversation.** Walk up to each guest, press E or Space. The
  dialogue panel should open with N1 / K1 / L1 / D1 respectively. Advancing to the end should
  close cleanly; Hari's flash states (NOTES / STARTLED / KEYS) never queue because no guest
  line sets those.
- **Guests don't block the Rev 6 staging.** Let midnight pass — Advay walks in along the rail
  (past Lakshmi's spot but 2.9 m clear of her); at 4:45 Krish runs to his rail spot (clear of
  the guests); at 5:25 the driver (Advay or Mani) and Krish walk to the SUV (clear). The guests
  do not visibly obstruct any staged motion.
- **Pause layout unchanged.** In the slice, press Esc or P. The full-screen dim and the Resume
  / Restart / Quit box should sit centred on the viewport exactly as in run 7b (the test
  verifies this headless-ly, but confirm by eye).
- **Night-tint on the guests.** At 8 PM the guests read cool-blue like Hari and the existing
  NPCs; between x=4..6 and x=19..21 they warm up under the string lights (Disha is east of 4,
  KK and Lakshmi east of 19, Nila east of 21 — so KK and Lakshmi should pick up the warm tint
  and Disha the cool tint). At dawn (5:50 onward) they turn warm like the others.

**What is unverified in this run** (headless-only limits):
- Every visual item in the look-check list above. The headless suite verifies existence,
  texture paths, positions, bounds-inclusion, separation and the dispatch, but it draws
  nothing.
- The exported `.app` picking up the new `conversations` and `speakers` entries. The preset
  already includes `data/*.json`, so no new include rule is needed; the next export run's pack
  listing should show four new conversation hashes under `data/dialogue.json`.
- Whole-level profile with four more billboards per frame — the four sprites + four blob
  shadows add eight draw calls at most, all within the existing `_tint_characters` loop; not
  re-profiled.

**Tests to rerun** (one command; the runner picks up `test_a10_guests.gd` via the existing
`test_a10_*.gd` glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 8 (main session, 2026-12-20 ~17:40)

- **Result events:** `error_max_turns` (101 turns), then a resumed `success` (5 turns). One denial, a `ps` command.
  Excerpt: `evidence/a10/sessions/session-8-excerpt.md`.
- **Import:** exited 0. **Rerun** (`logs/run8-gate`): **38 runs**, overall PASS. `test_a10_staging` 30/30;
  `test_a10_layout` 43/43 and `test_a10_story` 99/99 unchanged.
- **The real save folder:** `progress.json` now exists there, written at 17:13:55 with `loop 3, KNOW_KEYS`. That is
  **Shriram's own play session**: his 16:55 screenshot was loop 2 on the keys path, and the real `logs/godot.log` shows
  a game launch at 17:05. All test runs use `HOME=../scratch-home`. This is real-play evidence of the save working.
- **The real game log** shows `WARNING: Nodes with non-equal opposite anchors will have their size overridden after
  _ready()` from `pause_menu.gd:21` (run 7b's size fix). It's harmless to the layout, which `test_a10_layout` checks,
  but run 9 removes the warning.

## Run 8 — staging the midnight, 4:45 and 5:25 beats with the existing characters (2026-12-20)

CHANGE-BRIEF Revision 6. Presentation only. No new `LoopState` signal, no new `SoundBank` trigger,
no change to `dialogue.json`, Story, LoopState, the GOAP planner, A5/A6/A7 files, the pause menu,
`progress_store.gd`, the export preset, `scripts/run-test.sh`, `scripts/run-all-tests.sh`,
`godot/project.godot` or any `.gdshader`. Every existing test's expectations are byte-identical.

**Files changed** (1 edit, 1 new test file):

- `godot/scenes/slice.gd`: Rev 6 constants and state (positions, speeds, stage flags, Tween refs);
  `_on_loop_started` resets every staged NPC to its scene-file start position, kills every staging
  Tween and clears the stage flags; `_on_fire_glow` also sets `_beatB_stage = 1`; `_on_dawn_crash`
  kills `_headlights_tween` before the crash sweep so the ramp to 14.0 is unchanged;
  `_on_advay_arrived` cancels any still-running midnight staging so the 1:40 walk-in from
  `ADVAY_ARRIVE_FROM → ADVAY_AT_CAR` is untouched. `_process` adds `_update_beat_staging(delta)` and
  starts Beat 1 staging only when `clock_minutes < ADVAY_TIME` (so a clock-jump past 1:40 queues the
  captions without staging movement). `_update_npcs` is split into `_update_advay`,
  `_update_krishna`, `_update_manikandan`, each with staging priority (Beat C > Beat 1 > the
  existing 1:40 arrival/leave logic for Advay; Beat C > Beat B for Krish). `_tick_beatC` walks the
  driver to Krish then both to the SUV and tweens the Headlights' `light_energy` to 3.0; the crash
  tween still ramps to 14.0 from whatever value this left. `_step_toward` flips the sprite's
  `flip_h` along the walking direction the way `billboard_art.gd` exposes it. Sprite lurch (Advay,
  on M1) and jitter (Krish, on B3) are offset-Tweens on `Sprite3D.offset` so the fixed-Y billboard
  doesn't fight them.
- **New**: `godot/tests/test_a10_staging.gd` (30 checks, 7 groups). Uses `test_hold_clock`, frame
  counts, `test_advance_to` for events. Groups: (1) midnight — Advay forced visible, spawns at
  `ADVAY_MIDNIGHT_FROM`, reaches `ADVAY_RAIL_SPOT`, is hidden again before 1:40;
  (2) 1:40 walk-in still starts at `ADVAY_ARRIVE_FROM` and reaches `ADVAY_AT_CAR` after the same
  ~3.33 s as test_a10_layout (f); (3) 4:45 — Krish reaches the rail, `FireLight.light_energy` rises
  above its pre-4:45 value, Krish walks back to his start; (4) 5:25 L1 crash path — Advay and Krish
  end within 4 m of the SUV, Headlights energy > 0; (5) 5:25 L2 safe path — Manikandan (driver when
  keys are safe) and Krish end near the SUV, Headlights energy > 0; (6) new loop starts return
  Advay, Krish and Manikandan to their scene-file positions, Headlights back to 0; (7)
  `SoundBank.trigger_counts` and the `LoopState` signal list are unchanged across the new staging.

**Positions chosen** (constants on `slice.gd`):

| Const | Value | What it is |
|---|---|---|
| `ADVAY_RAIL_SPOT` | `(12.0, 0, 3.6)` | Beach-side railing midpoint; the railing-zone camera's framing centre, between Hari's spawn (7.5) and Krish's spot (15.5). |
| `ADVAY_MIDNIGHT_FROM` | `(15.5, 0, 3.6)` | He walks in from along the rail, ~3.5 m east of `ADVAY_RAIL_SPOT`. |
| `ADVAY_MIDNIGHT_EXIT` | `(23.0, 0, 0.0)` | Storms back across the deck and out of view; he's hidden on arrival. |
| `KRISH_RAIL_SPOT` | `(15.5, 0, 3.6)` | Straight forward from Krish's start (same x). |
| `KRISHNA_START` | `(15.5, 0, 0.8)` | Mirrors slice.tscn's `Krishna` node. |
| `MANIKANDAN_START` | `(5.2, 0, -0.9)` | Mirrors slice.tscn's `Manikandan` node. |
| `SUV_DRIVER_POS` | `(5.0, 0, -1.4)` | Driver stand-in beside the SUV body at x = 2.4. |
| `SUV_PASSENGER_POS` | `(5.6, 0, -1.4)` | Passenger door, next to the driver. |

**Exact commands and results** (counted from `exit=` lines in `logs/run8-after/SUMMARY.txt` and
`logs/run8-before/SUMMARY.txt`):

```
./scripts/run-all-tests.sh logs/run8-before          # baseline, before the slice.gd change
./scripts/run-all-tests.sh logs/run8-staging-only2 test_a10_staging.gd   # new test only
./scripts/run-all-tests.sh logs/run8-after           # final suite, after Rev 6 lands
```

- `logs/run8-before/SUMMARY.txt`: 37 game+solution runs `exit=0`, 4 starter runs `exit=1`
  (expected — teaching starter must fail on an assertion), overall `PASS`.
- `logs/run8-staging-only2/SUMMARY.txt`: `test_a10_staging.gd exit=0  30 checks, 0 failed -> PASS`.
- `logs/run8-after/SUMMARY.txt` (final): identical game+solution and starter counts, overall `PASS`.
  The A10 suites' exact exit-line numbers:
  `test_a10_layout.gd exit=0  43/43`, `test_a10_story.gd exit=0  99/99`,
  `test_a10_menus.gd exit=0  56/56`, `test_a10_save.gd exit=0  132/132`,
  `test_a10_goap_continue.gd exit=0  75/75`, `test_a10_props.gd exit=0  12/12`,
  `test_a10_staging.gd exit=0  30/30`.
  A9: `test_a9_pins 11/11`, `test_a9_goap 20/20`, `test_a9_overlay 9/9`.
  A7 and earlier layers unchanged. `test_sound_triggers.gd` (realtime) `86/86`.

**Observed realtime flake, not a Rev 6 regression:** the first `run8-after` pass failed 1 check in
`test_sound_triggers.gd` ("muted L1 Hari OVERHEAR while the call is open — IDLE"), a
realtime-sensitive key-press + state-transition race. The test ran clean in isolation
(`logs/run8-flakecheck/SUMMARY.txt`) and clean on the second `run8-after` pass; slice.gd is not
instantiated by this test, so Rev 6's `_process` cannot affect it.

**What a human must look at.** None of the staging motion is visible in a headless run; a windowed
look check must confirm:

- the midnight scene reads as a shouting-across-the-fence beat (Advay walks in along the rail,
  lurches on M1, holds for M2-M3, storms back on M4);
- Krish's 4:45 run to the rail is quick (2.4 m/s) and the recoil on B3 reads as a shake;
- at 5:25, the driver (Advay in loop 1 crash, Manikandan in loop 2 safe) and Krish converge on the
  SUV and the headlights visibly turn on before the dawn sequence;
- the crash's own headlight sweep still plays (SUV lights flare from the staged 3.0 to the crash
  14.0, then white-out).

## Gate after run 7b — FINAL GAME REVISION (main session, 2026-12-20)

- **Result events:** `error_max_turns` (101 turns), then a resumed `success` (22 turns). No denials. Excerpt:
  `evidence/a10/sessions/session-7b-excerpt.md`.
- **Import:** exited 0; `test_a10_layout.gd.uid` was generated and is committed. **Rerun** (`logs/run7b-gate`):
  **37 runs**, overall PASS. `test_a10_layout` 43/43 (each defect was seen failing first; the lines are below);
  `test_a10_story` 99/99; `test_a10_menus` 56/56; `test_a9_overlay` 9/9 and `test_a9_pins` 11/11 unchanged. The real
  save folder is untouched.
- **Look check** (`evidence/a10/look-run7b/`): with F9 open during Amma's call, the panel sits above the dialogue box.
  The pause menu is centred on a full-screen dim, with focus on Resume. (The F9 panel draws above the dim; it's a debug
  view, so that's accepted.)
- **This commit is the final game-source revision.** The films are captured at it, and the export, profile and cost
  runs are redone at it. Later commits are docs, evidence and film records only.

## Run 7b — overlaps, pause layout, caption timing, Advay arrival (2026-12-20)

Fixes the six on-screen defects the GDD film agent found in the walkthrough footage at `73ff5e7`
(CHANGE-BRIEF Revision 5 amendment). Presentation only. No new `LoopState` signal, no new
`SoundBank` trigger, no change to `dialogue.json`, Story, LoopState, the GOAP planner, the pause
menu behaviour, A5/A6/A7 files, `progress_store.gd`, the export preset, `scripts/run-test.sh`,
`scripts/run-all-tests.sh`, `godot/project.godot` or any `.gdshader`. One expected-value change
in `test_a10_story.gd` is tied to Revision 5's own amendment (Beat C 29:30 → 29:25); every other
existing test is byte-identical in its expectations.

**Files changed** (6 edits, 1 new test file):
- `godot/ui/goap_debug_overlay.gd`: new consts `DIALOGUE_TOP = 566.0`, `BASE_MARGIN = 16.0` and a
  `_reposition()` helper called from `_process` when the overlay is `visible`. When
  `LoopState.talking`, it shifts the bottom-left panel up so its bottom edge sits at `DIALOGUE_TOP
  - BASE_MARGIN = 550 px` instead of `viewport_h - BASE_MARGIN = 704 px`; otherwise it keeps
  today's placement. Reads `LoopState.talking` only; never writes it. The A9 overlay test
  (`test_a9_overlay.gd`) is unchanged and still passes 9/9.
- `godot/scenes/intro.gd`: (b) the `WarningLabel` y moved from `size_v.y * 0.48` (which drew over
  the "Before Dawn" subtitle at `size_v.y * 0.36 + 108`) to `size_v.y * 0.80`, below the MenuBox
  bottom (`size_v.y * 0.56 + 150`) and above the ControlsLabel at `size_v.y * 0.92`. Size grew
  from (600, 20) to (600, 40) so a two-line warning still fits. (c) `_controls_hint` `want[0]`
  grew from `["Walk", "move_left", "move_up"]` to `["Walk", "move_left", "move_up", "move_down",
  "move_right"]`, so the hint lists every key bound to each of the four move actions.
- `godot/ui/pause_menu.gd`: (d) `set_anchors_preset(FULL_RECT)` by itself kept the Control at
  size `(0, 0)` because `_ready` runs with the default `(0,0,0,0)` rect and that preset leaves
  the offsets alone. Replaced with `set_anchors_and_offsets_preset(FULL_RECT)` plus an explicit
  `size = get_viewport_rect().size`. The VBox also got `grow_horizontal/vertical =
  GROW_DIRECTION_BOTH` so it stays centred around the viewport centre as its content sets its
  minimum size (the earlier `PRESET_CENTER` alone parked the top-left at the viewport centre).
  No change to the Button list, focus behaviour, signal wiring or `pause_changed` handler.
- `godot/scenes/slice.gd`: (e) `BEAT_C_MINUTES` moved from `29*60+30` to `29*60+25` (Revision 5
  amendment). `_on_dawn_crash` and `_on_safe_dawn` now call `cards.clear_captions()` so a
  night's caption queue cannot survive the crash card or the safe-dawn sunrise. (f) added
  `ADVAY_ARRIVE_FROM = Vector3(10.7, 0, -0.5)` (4.2 m from `ADVAY_AT_CAR` along x, so the
  existing 1.4 m/s walk covers it in ~3 real seconds), `ADVAY_ARRIVAL_IDS = ["D4a"..."D7c"]`,
  and a `_advay_arriving` flag reset in `_on_loop_started`. `_on_advay_arrived` now sets
  `advay.position = ADVAY_ARRIVE_FROM` (instead of teleporting to the car) and marks
  `_advay_arriving = true`; `_update_npcs` walks him in, then holds him at the car while
  `_advay_arrival_captions_pending()` reports a D4a-c or D7a-c line is on the strip. Nothing
  else in slice.gd moved.
- `godot/ui/screen_cards.gd`: new `clear_captions()` helper (wipes `caption_queue`,
  `caption_time`, `caption_line`). Separated from the existing `clear()` because the dawn clear
  must leave the crash card / end card state untouched.
- `godot/tests/test_a10_story.gd`: Beat C timing checks updated from 29:30 to 29:25 (and the
  pre-Beat-C clock check from 29:29 to 29:24), per Revision 5's amendment. All other 97 checks
  unchanged. Total check count still 99.
- **New**: `godot/tests/test_a10_layout.gd` (43 checks across six groups): (a) F9 panel vs
  dialogue box and caption strip, (b) title warning vs subtitle and MenuBox, (c) every move key
  in the hint, (d) pause menu size == viewport and box centred, (e-safe) and (e-crash) caption
  queue empty after dawn, (f) Advay walks from `ADVAY_ARRIVE_FROM` to `ADVAY_AT_CAR` and holds
  during arrival captions.

**Failing lines seen first** (each defect was reproduced by reverting its fix and running
`./scripts/run-all-tests.sh logs/run7b-see-fail-<tag> test_a10_layout.gd`, then restoring):

- (a) `logs/run7b-see-fail-a/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (a) overlay panel bottom sits above the dialogue box top (y < 566)
          panel_rect=[P: (16.0, 625.0), S: (575.0, 79.0)]
  [FAIL] (a) overlay panel rect does not intersect the dialogue box rect
          panel_rect=[P: (16.0, 625.0), S: (575.0, 79.0)] dlg=[P: (60.0, 566.0), S: (1160.0, 146.0)]
  ```
- (b) `logs/run7b-see-fail-bcef/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (b) WarningLabel rect does not intersect the 'Before Dawn' subtitle
          warning=[P: (340.0, 345.6), S: (600.0, 23.0)] subtitle=[P: (0.0, 349.2), S: (1280.0, 24.0)]
  ```
- (c) `logs/run7b-see-fail-bcef/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (c) controls hint contains 'Down' key for move_down
          hint='Walk: A / Left / W / Up   ·   Talk: E / Space   ·   ...'
  [FAIL] (c) controls hint contains 'D' key for move_right        (same hint)
  [FAIL] (c) controls hint contains 'Right' key for move_right    (same hint)
  ```
- (d) `logs/run7b-see-fail-d/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (d) pause menu box centre is within 2 px of the viewport centre
          centre=(839.0, 471.5) viewport_centre=(640.0, 360.0)
  ```
  (With the `set_anchors_preset(FULL_RECT)` bug still in place the earlier failure was
  `(d) pause menu size equals the viewport size   pm.size=(0, 0) viewport=(1280, 720)`.)
- (e) `logs/run7b-see-fail-bcef/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (e-safe) caption queue empty after safe_dawn
          queue=13 line={ "id": "M1", "speaker": "advay", ...}
  [FAIL] (e-crash) caption queue empty after dawn_crash
          queue=13 line={ "id": "D4a", "speaker": "advay", ...}
  ```
- (f) `logs/run7b-see-fail-bcef/godot_test_a10_layout_60fps.log`:
  ```
  [FAIL] (f) just after 1:40 Advay is NOT at ADVAY_AT_CAR (he's walking in)
          pos=(6.5, 0.0, -0.5) at_car=(6.5, 0.0, -0.5)
  [FAIL] (f) just after 1:40 Advay is near ADVAY_ARRIVE_FROM
          pos=(6.5, 0.0, -0.5) arrive_from=(10.7, 0.0, -0.5)
  ```

**One expected-value change** (brief-driven, not a code drift):
- `test_a10_story.gd`'s three Beat C timing checks now read 29:25 / 29:24 instead of 29:30 / 29:29,
  because CHANGE-BRIEF Revision 5's amendment moved Beat C from 5:30 AM to 5:25 AM so the two
  3.2-second caption lines finish before the 5:50 crash card. The strings mentioning "5:30" were
  rewritten to "5:25" verbatim. The 62 pre-Revision-5 checks and the 35 other Revision-5 checks
  are byte-identical in their expectations; the total stays at 99.

**Files not changed** (verified by `git diff --stat`):
- `godot/data/dialogue.json`, `godot/autoload/loop_state.gd`, `godot/autoload/story.gd`,
  `godot/autoload/sound_bank.gd`, `godot/autoload/controls.gd`, `godot/ai/` (planner and
  advay_ai), `godot/logic/progress_store.gd`, `godot/logic/story_data.gd`,
  `godot/logic/input_setup.gd`, `godot/scenes/hari.gd`, every A5 shader (`godot/shaders/` diff
  empty), every A6 particle scene and `.tres` under `godot/effects/`, `scripts/run-test.sh`,
  `scripts/run-all-tests.sh`, `godot/project.godot`, `godot/export_presets.cfg`, every `.tscn`,
  every `.glb`. `git diff --stat` reports only the six files listed under "Files changed" above,
  plus the new `godot/tests/test_a10_layout.gd` as an untracked addition.

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run7b-before
./scripts/run-all-tests.sh logs/run7b-layout test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-layout2 test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-layout3 test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-story test_a10_story.gd
./scripts/run-all-tests.sh logs/run7b-menus test_a10_menus.gd
./scripts/run-all-tests.sh logs/run7b-overlay test_a9_overlay.gd
./scripts/run-all-tests.sh logs/run7b-see-fail-d test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-after
./scripts/run-all-tests.sh logs/run7b-see-fail-a test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-see-fail-bcef test_a10_layout.gd
./scripts/run-all-tests.sh logs/run7b-restore-check test_a10_layout.gd
```

**Real results — `exit=` line counts from each `SUMMARY.txt`** (counted with
`grep -c "exit=" <summary>`, not estimated):
- `logs/run7b-before/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**.
  `test_a10_story.gd` reports 99 checks (the run-7 state). The four `exit=1` entries are the
  expected starter-project assertion failures; `error-grep hits (excluding starter logs): 0`.
- `logs/run7b-after/SUMMARY.txt`: **37** `exit=` lines, overall **PASS**. The new row is
  `test_a10_layout.gd  exit=0  test_a10_layout.gd: 43 checks, 0 failed -> PASS` (the suite
  grew from 36 to 37). `test_a10_story.gd` still reports 99 checks (the three Beat-C-timing
  strings changed from "5:30" to "5:25" per Revision 5's amendment, but the 99 total is
  unchanged). Every other pre-existing test reports the same check count as the run-7 gate:
  `test_assets_present` 70, `test_audio_mix` 10, `test_sound_triggers` 86, `test_loop_logic`
  36, `test_slice_smoke` 13, `check_a3_assets` 31, `check_a3_selftest` 17, `test_night_skip`
  33 at 30/60/144, `test_materials` 156, `normal_map_check` 11, `test_footstep_scuff_config`
  128, `test_footstep_scuff_trigger` 19, `test_string_light_moths_config` 255,
  `test_string_light_moths_controller` 63, `test_a7_pins` 19, `test_a7_clips_readback` 147,
  `test_a7_state` 102, `test_a9_pins` 11, `test_a9_goap` 20, `test_a9_overlay` 9,
  `test_a10_goap_continue` 75, `test_a10_menus` 56, `test_a10_props` 12, `test_a10_save` 132.
  `audit_goap_continue` still reports `0 mismatches`. `error-grep hits (excluding starter
  logs): 0`. Real save folder untouched (the runner uses `HOME=../scratch-home`, verified by
  `test_a10_save.gd` which still passes 132/132).

**What the main session (or Shriram) must look at by eye** (headless draws nothing; these are
the human checks this run cannot make):
- **F9 during a dialogue.** Open `scenes/slice.tscn`, let `amma_call_first` open, press F9. The
  GOAP panel should sit above the dialogue box (its bottom edge at ~y=550, clear of the box at
  y=566..712). Press F9 again; the panel disappears. Press F9 when no dialogue is open; the
  panel should sit at the bottom-left as it did in A9 (grows upward from ~y=704).
- **Title warning placement.** Delete `~/Library/Application Support/Godot/app_userdata/Vidiyum
  Mun/progress.json` and launch the title. No warning (missing save). Then corrupt the file
  (write garbage) and relaunch; the warning "Saved progress couldn't be read, starting fresh"
  should sit below the MenuBox at y ≈ 0.80 * viewport_h, not over "Before Dawn".
- **Controls hint on the title.** The hint line at the bottom should read
  "Walk: A / Left / W / Up / S / Down / D / Right · Talk: E / Space · Fast-forward (hold): T
  · Pause: Escape / P · Mute music: M · Mute sfx: N" (or the actual keys bound by
  `input_setup.gd`). All four move actions' keys must appear in Walk.
- **Pause menu layout.** In the slice, press Esc or P. A full-screen dim should cover everything
  (including the phone status bar at (14, 12, 300, 38)) and the Resume / Restart night / Quit
  to title buttons should sit centred on screen. The box centre should be within 2 px of the
  viewport centre, so on a 1280x720 window the box is at ~(640, 360).
- **Caption timing at dawn.** Fast-forward through the night; at 5:25 AM Beat C's two lines
  (either C1/C2 or S1) should appear; by 5:50 AM they should be gone. On a crash dawn the
  crash card should land at 5:50 with no stray "Advay: Anna, keys." behind it. On a safe dawn
  the sunrise takes over cleanly with no residual caption lingering past 5:50.
- **Advay's 1:40 approach.** Just before 1:40 the deck is empty. At 1:40 Advay appears about
  4.2 m to the right of Manikandan and walks toward him over ~3 real seconds (same step speed
  as his existing walk between the car and the deck). His 1:40 captions (D4a-c for the crash
  path, D7a-c for the refused path) play while he stays at the car. Only after the last
  caption clears does he start walking back to `ADVAY_ON_DECK`.

**What is unverified in this run** (headless-only limits):
- Every visual item in the look-check list above. The headless suite verifies rects, positions
  and caption queue state, but it draws nothing.
- Whether the exported `.app` picks up the Beat C timing change and the layout tweaks. The
  files edited are `.gd` scripts that the preset already includes, so no new include rule is
  needed; the next export run's pack listing should still show the same hashes for every
  caption string.
- The whole-level profile on the M1 Pro after these edits. The only new per-frame cost is the
  overlay's `_reposition()` (two numeric compares and an arithmetic branch while the overlay
  is visible) and `_update_npcs` walking Advay from `ADVAY_ARRIVE_FROM` (one extra Vector3
  compare and the caption-pending scan over an array that usually has 0 or 3 entries); both
  negligible but not re-profiled.
- The handful of ERROR lines in the logs are the two deliberate JSON parse errors in
  `test_a10_save.gd` and `test_a10_layout.gd`'s intentional corrupt-save fixture, plus the
  usual shutdown-cleanup noise — unchanged from earlier runs.

**Tests to rerun** (one command; the runner picks up the new `test_a10_layout.gd` via its
existing `test_a10_*.gd` glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 7 (main session, 2026-12-20)

- **Result event:** `success`, 45 turns. One denial, a compound `ls`/`git diff` command. Excerpt:
  `evidence/a10/sessions/session-7-excerpt.md`.
- **Import:** exited 0. **Rerun** (`logs/run7-gate`): **36 runs**, overall PASS. `test_a10_story` 99/99; `test_a9_pins`
  11/11, `test_sound_triggers` 86/86 and `test_a7_pins` 19/19 unchanged. The real save folder is untouched.
- **Next:** run 7b, which fixes six defects seen in the walkthrough film's footage at `73ff5e7` (CHANGE-BRIEF Revision 5
  amendment).

## Run 7 — complete the chain (2026-12-20, applies CHANGE-BRIEF Revision 5 on top of Run 6b)

Implements Revision 5 as Shriram approved it ("Yes, as drafted"): the three new beats on the existing deck
complete the story chain from the 10:30 PM argument through the 4:45 AM fire to the 5:30 AM drive, and the
variant at 5:30 AM is picked from `LoopState.keys_holder` ("advay" ⇒ C1/C2, otherwise S1). Presentation only.
No new `LoopState` signal, no new `SoundBank` trigger, no change to Advay's planner, the 1:40 emission order,
D4a-c / D7a-c, Revision 4's three beats, Hari's movement/collision/input, Story's state machine, the A7
authority table, A5/A6, save, menus or the export preset. `test_a9_pins` is byte-identical and still prints
"midnight emits nothing today". `scripts/run-test.sh`, `scripts/run-all-tests.sh` and `project.godot` are
unchanged (`git diff --stat` empty for each). `git diff --stat godot/shaders/` is empty.

**Files changed** (3 edits, no new files):
- `godot/data/dialogue.json`: one new `speakers` entry `"vastav": "Vastav"`; four new `captions` entries
  verbatim from the brief —
  - `argument_1030`: A1 (Vastav plea) and A2 (Advay retort);
  - `fire_445`: B1 narration (rockets), B2 Krish's "Dei — valai! Thanni, thanni!", B3 narration (burn);
  - `drive_530_advay`: C1 Advay's "Ukkaaru, Krish. Naan unna hospital-ku kootittu poren." and C2 narration
    ("Advay has been drinking since ten.");
  - `drive_530_safe`: S1 Manikandan's "Thambi, ukkaaru. Naan hospital-ku kootittu poren.".
  Every other entry (speakers, conversations, Revision-4 captions `midnight_humiliation` /
  `loop2_hari_thought_*`, clues, `end_card`, `crash_card`) is byte-identical to run 6b.
- `godot/scenes/slice.gd`: three new instance guards `_beatA_shown`, `_beatB_shown`, `_beatC_shown`
  (plus two constants `BEAT_A_MINUTES = 22*60+30` and `BEAT_C_MINUTES = 29*60+30`), all reset to `false`
  in `_on_loop_started` next to Revision 4's `_beat1_shown` / `_beat3_shown`. The `_process` block
  grew two new once-per-loop clock polls (Beat A when `clock_minutes >= BEAT_A_MINUTES`, Beat C when
  `clock_minutes >= BEAT_C_MINUTES` with the variant chosen from `LoopState.keys_holder == "advay"`).
  `_ready` now connects `LoopState.fire_glow.connect(_on_fire_glow)`; the new handler guards on
  `_beatB_shown` and calls `cards.show_caption("fire_445")`. No signal was added, no autoload was touched,
  and no other `_process` path or signal handler was edited.
- `godot/tests/test_a10_story.gd`: one new group `_test_rev5_beats()` (called at the end of `run()` after
  `_test_crash_card`) and one tiny helper `_ids_from(want: Array)` beside `_beat1_ids`. The group runs 37
  new checks (99 total, up from 62):
  - **Fresh loop 1**: no `A1`/`A2` at 20:00; no `A1`/`A2` at 22:29; crossing 22:30 → 22:31 emits no
    LoopState signal (recorder pattern over all 10 known signals) and `SoundBank.trigger_counts` is
    byte-identical before/after; `A1`, `A2` appear in order; advancing to 23:30 does not re-queue them.
  - **Beat B (fire_glow)**: advancing to `FIRE_GLOW_TIME - 1` crosses 1:40 silently (the earlier midnight
    and 1:40 signals happen on the way, caught in the subsequent sig_log window intentionally reset).
    At 4:44, no `B1`/`B2`/`B3` yet; keys are with Advay (crash path). Crossing 4:45 emits exactly
    `["fire_glow"]` (the pre-existing signal); `SoundBank.trigger_counts` is unchanged (fire_glow is not
    in `SFX_IDS`); `B1`, `B2`, `B3` appear in order; advancing further doesn't re-queue.
  - **Beat C L1 (keys with Advay)**: at 5:29, none of `C1`/`C2`/`S1` shown; crossing 5:30 → 5:31 emits no
    signal and no SFX trigger; the queue contains `["C1", "C2"]`, not `S1`.
  - **Beat C L2 (safe path)**: `test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})` then
    `test_advance_to(25:30)` and `ask_about_selvam()` ⇒ `keys_holder == "manikandan"`; advancing to 5:31
    shows `["S1"]`, not `C1`/`C2`; Beat B's `B1`, `B2`, `B3` are also present (same loop crossed 4:45).
  - The existing 62 checks are unchanged (same groups, same strings, same expected values); the new
    `midnight: LoopState emits no signal` and `midnight: SoundBank.trigger_counts unchanged` still pass
    even though Beat A has already fired by 23:59 (Beat A sets its guard before midnight; nothing re-queues).
  - The existing `_check_caption_widths()` now measures 20 lines (12 from Revision 4 + 8 new from Revision 5)
    and every one fits. Widths printed by the suite (headless FontVariation):
    - argument_1030/A1 body = 815/860 (wraps to 1), gloss = 397 (1 line);
    - argument_1030/A2 body = 705 (1), gloss = 451 (1);
    - fire_445/B1 body = 555 (1, narration — no "who:" prefix), gloss empty;
    - fire_445/B2 body = 276 (1), gloss = 198 (1);
    - fire_445/B3 body = 374 (1, narration), gloss empty;
    - drive_530_advay/C1 body = 505 (1), gloss = 291 (1);
    - drive_530_advay/C2 body = 295 (1, narration), gloss empty;
    - drive_530_safe/S1 body = 529 (1), gloss = 240 (1).

**Caption queueing (brief §Task 2b).** `cards.show_caption(id)` always calls `caption_queue.append_array` —
the caption strip's existing behaviour — so a beat that starts while an earlier beat is still on screen
queues and shows afterward in FIFO order. For example, in the loop-1 crash path the whole-night
`test_advance_to(DAWN_TIME)` from `_test_crash_card` produces the queue order:
`[argument_1030 (A1, A2), midnight_humiliation (M1, M2, M3, M4), advay_takes_keys (D4a, D4b, D4c),
fire_445 (B1, B2, B3), drive_530_advay (C1, C2)]`, then the crash card overlay. Nothing is dropped and
nothing starts before its predecessor finishes (`CAPTION_SECONDS = 3.2 s` each). `cards.clear()` on
`loop_started` wipes any carryover between loops.

**Files not changed** (verified by `git diff --stat`):
- `git diff --stat godot/shaders/` reports an empty diff (no `.gdshader` edited).
- `scripts/run-test.sh`, `scripts/run-all-tests.sh`, `godot/project.godot`, `godot/export_presets.cfg`,
  every A5 shader, every A6 particle scene and `.tres` under `godot/effects/`, `godot/ai/` (planner and
  advay_ai), `godot/autoload/loop_state.gd`, `godot/autoload/story.gd`, `godot/autoload/sound_bank.gd`,
  `godot/autoload/controls.gd`, `godot/logic/progress_store.gd`, `godot/logic/story_data.gd`,
  `godot/ui/screen_cards.gd`, `godot/ui/pause_menu.gd`, every `.tscn`, every `.glb` — all unchanged.
- `git diff --stat` reports only: `godot/data/dialogue.json`, `godot/scenes/slice.gd`,
  `godot/tests/test_a10_story.gd` (plus the pre-existing untracked `pitch/FRICTIONAL.md` edit from before
  the run started).

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run7-before
./scripts/run-all-tests.sh logs/run7-story test_a10_story.gd
./scripts/run-all-tests.sh logs/run7-after
```

**Real results — `exit=` line counts from each `SUMMARY.txt`** (counted with `grep -c "exit=" <summary>`,
not estimated):
- `logs/run7-before/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**. `test_a10_story.gd` reports
  62 checks (the run 6b state, before Revision 5). The four `exit=1` entries are the expected
  starter-project assertion failures; `error-grep hits (excluding starter logs): 0`.
- `logs/run7-story/SUMMARY.txt`: **1** `exit=` line. `test_a10_story.gd` with **99 checks, 0 failed**,
  PASS. Mid-run sanity against the finished implementation.
- `logs/run7-after/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**. The new row is
  `test_a10_story.gd  exit=0  test_a10_story.gd: 99 checks, 0 failed -> PASS` (62 → 99 = 37 new checks).
  Every pre-existing test reports the same check count as the run 6b gate: `test_assets_present` 70,
  `test_audio_mix` 10, `test_sound_triggers` 86, `test_loop_logic` 36, `test_slice_smoke` 13,
  `check_a3_assets` 31, `check_a3_selftest` 17, `test_night_skip` 33 at 30/60/144, `test_materials` 156,
  `normal_map_check` 11, `test_footstep_scuff_config` 128, `test_footstep_scuff_trigger` 19,
  `test_string_light_moths_config` 255, `test_string_light_moths_controller` 63, `test_a7_pins` 19,
  `test_a7_clips_readback` 147, `test_a7_state` 102, `test_a9_pins` 11, `test_a9_goap` 20,
  `test_a9_overlay` 9, `test_a10_goap_continue` 75, `test_a10_menus` 56, `test_a10_props` 12,
  `test_a10_save` 132. `audit_goap_continue` still reports `0 mismatches`.
  `error-grep hits (excluding starter logs): 0`. Real save folder untouched (the runner uses
  `HOME=../scratch-home`, verified by `test_a10_save.gd` which still passes 132/132).

**What the main session (or Shriram) must look at by eye** (headless draws nothing; these are the human
checks this run cannot make — every beat is `draw_string` / `draw_multiline_string` on the HUD layer):
- **Beat A at 10:30 PM, both loops.** Open `scenes/slice.tscn` and fast-forward through 22:30. A1 and A2
  land in the usual caption strip at `y = 200`, each for `CAPTION_SECONDS = 3.2 s`, with "Vastav:" and
  "Advay:" prefixes the new `vastav` speaker produces. The gloss sits below as grey. The lines do not
  overlap the dialogue box, the F9 panel or anything else on screen.
- **Beat B at 4:45 AM, both loops.** Reach the fire_glow moment (loop 1 after Advay takes the keys, or
  loop 2 after Mani refuses). B1 appears as the bare narration string `"(Rockets streak toward the village
  boats. The drying nets catch fire.)"` with no `":"` prefix (the empty `narration` speaker value), B2 as
  `"Krish: Dei — valai! Thanni, thanni!"`, B3 again as a bare narration string. Fire glow on the beach
  comes up in sympathy (unchanged from run 6b).
- **Beat C at 5:30 AM, variant by keys.** Loop 1 crash path (don't ask about Selvam): at 5:30 the strip
  shows `"Advay: Ukkaaru, Krish…"` followed by `"(Advay has been drinking since ten.)"`, then the dawn
  crash card from Revision 4 lands at 5:50. Loop 2 safe path (ask about Selvam in loop 1 or 2 before
  1:40): at 5:30 the strip shows `"Manikandan: Thambi, ukkaaru. Naan hospital-ku kootittu poren."` and
  the safe dawn comes up without the crash card.
- **One beat per loop.** Replaying a loop (via `R` on the end card or the pause menu's "Restart night")
  should re-queue every beat exactly once at its clock mark; carrying over from the previous loop would
  mean the guards weren't reset in `_on_loop_started`.
- **No beat overlap with the crash card.** On a loop-1 dawn, Beat C (C1, C2) should finish or be about
  to finish when the crash card paints at 5:50; the card draws above the caption strip (y = 70..180 vs
  y = 200), so even if C1/C2 is still on screen it won't be hidden. The `CAPTION_SECONDS = 3.2 s` per
  line means the C-queue drains in ~6.4 s at 1× real time; 5:30 → 5:50 is well over that at the slice's
  clock rate.

**What is unverified in this run** (headless-only limits):
- Visually, every item in the look-check list above. The headless suite verifies the queued caption
  ids, the once-per-loop guards and the width measurements, but it draws nothing.
- Whether the **exported `.app`** ships the new captions. The preset already includes `data/*.json`
  (run 4), and the new keys sit inside the same `dialogue.json`; no new include rule is needed, but the
  next export run's pack listing should confirm `argument_1030`, `fire_445`, `drive_530_advay` and
  `drive_530_safe` are present. The export, profile, cost and film runs are not repeated here
  (presentation only; no scene file, no new asset, no new signal).
- Whether Beat C at 5:30 reads clearly against the sunrise sky (the beach tint reaches dawn colour by
  29:50, not 29:30, so the strip should still have strong contrast; not photographed).
- The caption-queue overlap in extreme fast-forward (holding T). The test uses `test_hold_clock`, which
  does not model the player holding T; if a player blasts through 20:00 → 29:50 in a few real seconds,
  every beat and the Revision-4 beats could pile up in the queue. The queue still shows them in order
  without dropping any, but the player sees ~60 s of captions after the clock stops. This matches the
  existing behaviour of mid-night fast-forward and is intended.
- The handful of ERROR lines in the logs are the same shutdown-cleanup noise and the two deliberate JSON
  errors `test_a10_save.gd` parses — unchanged from earlier runs.

**Tests to rerun** (one command; the runner picks up the edited `test_a10_story.gd` via its existing
glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 6b — GAME REVISION LOCKED (main session, 2026-12-20)

- **Result event:** `success`, 39 turns, no denials. Excerpt: `evidence/a10/sessions/session-6b-excerpt.md`.
- **Import:** exited 0. **Rerun** (`logs/run6b-gate`): **36 runs**, overall PASS. `test_a10_story` 62/62 (35 before,
  plus 27 width checks); it failed first on M2 (1101/860 px). The real save folder is untouched.
- **Look check** (`evidence/a10/look-run6b/`): M2 now wraps to two lines inside the strip, and the gloss fits on one.
- **This commit is the game-source revision both films show.** Any later commit before `a10` changes only docs, film
  records and evidence, which the final commit is checked for.

## Run 6b — captions fit (2026-12-20, fixes the run 6 look-check defect)

Fixes the caption-strip clipping the run 6 look-check caught in `evidence/a10/look-run6/crash_card.png`:
Selvam's M2 line was drawn single-line by `draw_string(...860, 17)` and truncated after "…munnaadiye.
Lond". The test added here measures every caption line in `dialogue.json` with the same Font object and
font sizes `screen_cards.gd` uses, and failed on **two** lines before the fix, not just the one visible
in the still.

**Files changed** (2 edits, no new files):
- `godot/ui/screen_cards.gd`:
  - Four new constants: `CAPTION_STRIP_WIDTH = 860.0`, `CAPTION_BODY_FONT_SIZE = 17`,
    `CAPTION_GLOSS_FONT_SIZE = 14`, `CAPTION_MAX_BODY_LINES = 2`.
  - The caption body now draws through `draw_multiline_string` at `CAPTION_STRIP_WIDTH` with
    `CAPTION_MAX_BODY_LINES` so a long body wraps to at most two lines.
  - The strip's background `Rect2` height and the gloss baseline both grow by `extra_h` (the
    wrapped body's extra line height) only when the body wraps; for one-line bodies `extra_h == 0`
    and the strip is 880 × 62 at `y = 200` with the gloss at `y = 250` — byte-identical to run 6.
  - The phone card, crash card, end card and `clear()` are untouched.
- `godot/tests/test_a10_story.gd`: one new group `_check_caption_widths()` (called before the slice
  loads). For every line of every `captions` entry it:
  - builds `body` with the same `"Speaker: text"` / bare-text rule `screen_cards._draw` uses
    (via `StoryData.speaker_name`, and the `""` narration speaker keeps the bare text);
  - builds the same `Font` object `screen_cards` draws with (`Cards.make_tamil_font()`);
  - measures the natural single-line width with `Font.get_string_size` and the wrapped height at
    `CAPTION_STRIP_WIDTH` with `Font.get_multiline_string_size`;
  - prints `[WIDTH] cap_id/line_id body=N/860 px (wraps to K at 860 px) gloss=N/860 px (wraps to K)`
    for every line, so the next look-check has the numbers in the log;
  - asserts the body wraps to ≤ `CAPTION_MAX_BODY_LINES` and the gloss wraps to ≤ 1 line.

  Check count: 35 → **62** (27 new = 2 setup + 2 per-line × 12 caption lines + 1 summary). The
  pre-existing 35 checks are unchanged and still all pass.

**The failing line seen first** (run before the fix, with `CAPTION_MAX_BODY_LINES = 1`):
- `logs/run6b-see-fail/godot_test_a10_story_60fps.log`: **62 checks, 3 failed**, exit 1.
  ```
  [WIDTH] midnight_humiliation/M2 body=1101/860 px (wraps to 2 at 860 px) gloss=691/860 px (wraps to 1)
  [FAIL] caption midnight_humiliation/M2 body fits in 1 line(s) at 860 px (wraps to 2)   single-line width=1101 px
  [WIDTH] loop2_hari_thought_selvam/T1s body=1008/860 px (wraps to 2 at 860 px) gloss=654/860 px (wraps to 1)
  [FAIL] caption loop2_hari_thought_selvam/T1s body fits in 1 line(s) at 860 px (wraps to 2)   single-line width=1008 px
  [FAIL] every caption line fits as the strip draws it (12 lines checked)   false
  ```
  So the look-check still only caught **one** of the two overflowing lines: the loop-2 Selvam-variant
  Hari thought (T1s, 1008 px) was being clipped silently too, because it only appears after the Amma
  call in loop 2 with the Selvam clue and the look-check's `test_advance_to` jumped past it.

**Why the exact reference viewport only needs one measurement.** `project.godot:31-34` sets
`window/size/viewport_width = 1280`, `viewport_height = 720`, `window/stretch/mode = canvas_items`.
`canvas_items` stretch keeps the control coordinate system at 1280×720 for every window size, and the
strip is drawn at `Rect2(w/2 − 440, 200, 880, …)` — fixed 880 px band centred horizontally. The strip
does not scale with the window, so measuring at 1280×720 covers 3840×2160 and every other size.

**Short captions look exactly as now.** `draw_multiline_string` with a 1-line text that doesn't need
wrapping renders identically to `draw_string` with the same font, position, alignment, width and font
size; and `extra_h == 0` for every 1-line body (`body_h == body_line_h`), so the strip rect and gloss
baseline are byte-identical to run 6 for D4a-c, D7a-c, M1, M3, M4 and T1a. Only M2 and T1s get the
grown strip (62 → ~82 px) and the gloss nudge (y 250 → ~270).

**Files not changed** (verified with `git diff --stat`):
- `godot/data/dialogue.json`, `godot/autoload/story.gd`, `godot/autoload/loop_state.gd`,
  every A5 shader (`godot/shaders/` diff empty), every A6 particle scene and `.tres` under
  `godot/effects/`, `godot/ai/`, `godot/logic/progress_store.gd`, `scripts/run-test.sh`,
  `scripts/run-all-tests.sh`, `godot/project.godot`, `godot/export_presets.cfg`, every other test
  under `godot/tests/`, every `.tscn`, every `.glb`. `git diff --stat godot/shaders/
  scripts/run-test.sh godot/project.godot godot/data/dialogue.json` reports an empty diff.

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run6b-before
./scripts/run-all-tests.sh logs/run6b-see-fail test_a10_story.gd
./scripts/run-all-tests.sh logs/run6b-see-pass test_a10_story.gd
./scripts/run-all-tests.sh logs/run6b-after
```

**Real results — `exit=` line counts from each `SUMMARY.txt`** (counted with `grep -c "exit=" <summary>`,
not estimated):
- `logs/run6b-before/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**. `test_a10_story.gd`
  reports 35 checks (the run-6 state, before the width group was added). The four `exit=1` entries
  are the expected starter-project assertion failures; `error-grep hits (excluding starter logs): 0`.
- `logs/run6b-see-fail/SUMMARY.txt`: **1** `exit=` line, `test_a10_story.gd` with 62 checks, 3 failed,
  **FAIL** (exit 1). This is the failing state: width checks fail on M2 and T1s with
  `CAPTION_MAX_BODY_LINES = 1`, before the drawing swap.
- `logs/run6b-see-pass/SUMMARY.txt`: **1** `exit=` line, `test_a10_story.gd` with 62 checks, 0 failed,
  PASS. Same test file, after the `screen_cards.gd` fix (constant = 2 and `draw_multiline_string`).
- `logs/run6b-after/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**. The new row is
  `test_a10_story.gd  exit=0  test_a10_story.gd: 62 checks, 0 failed -> PASS`. Every pre-existing
  test reports the same check count as the run 6 gate: `test_assets_present` 70, `test_audio_mix`
  10, `test_sound_triggers` 86, `test_loop_logic` 36, `test_slice_smoke` 13, `check_a3_assets` 31,
  `check_a3_selftest` 17, `test_night_skip` 33 at 30/60/144, `test_materials` 156,
  `normal_map_check` 11, `test_footstep_scuff_config` 128, `test_footstep_scuff_trigger` 19,
  `test_string_light_moths_config` 255, `test_string_light_moths_controller` 63, `test_a7_pins` 19,
  `test_a7_clips_readback` 147, `test_a7_state` 102, `test_a9_pins` 11, `test_a9_goap` 20,
  `test_a9_overlay` 9, `test_a10_goap_continue` 75, `test_a10_menus` 56, `test_a10_props` 12,
  `test_a10_save` 132. `audit_goap_continue` still reports `0 mismatches`. `error-grep hits
  (excluding starter logs): 0`.

**What the main session (or Shriram) must look at by eye** (headless draws nothing; these are the
human checks this run cannot make):
- **Re-capture `evidence/a10/look-run6/crash_card.png`** (or an equivalent still): M2 should now
  show two centred rows ("Selvam: Indha paara-la enga aaya-ngo kumbtaanga, un mama mannu
  vaangradhukku munnaadiye." on line 1, "London-ukke thirumbi po, thambi." on line 2), with the
  English gloss sitting below the wrapped body (gloss y ≈ 270 instead of 250 on the clock-jumped
  still). The strip background should grow in sympathy (~62 → ~82 px) and the crash card at
  y = 70..180 above it should still clear the strip. No clip on either end.
- **Capture a still of T1s in loop 2** (ask Mani about Selvam in loop 1, crash, let Amma call close
  in loop 2): the thought should read "Hari (thinking): Amma call… marupadiyum. Car. Keys.
  Manikandan anna phone-la yaaro kitta pesittu irundhaaru — Selvam." on two lines. The look-check
  from run 6 did not cover this path.
- **Every other caption looks exactly as in run 6.** The one-line captions (D4a..D4c, D7a..D7c,
  M1, M3, M4, T1a) should be byte-identical pixels; only the strip-height and gloss-y for M2 and
  T1s change. If anyone sees a shift on a 1-line caption, the `extra_h` branch leaked.

**What is unverified in this run** (headless-only limits):
- Visually, the wrap for M2 and T1s on an actual render. The headless suite verifies that
  `get_multiline_string_size` reports 2 wrapped lines at `CAPTION_STRIP_WIDTH` for both and that
  the drawing code uses `CAPTION_MAX_BODY_LINES = 2`, but it doesn't draw anything.
- Whether the wrapped second line of T1s still sits above the Dialogue box when the Amma call has
  just closed — the Dialogue box fades out on `_on_dialogue_closed` before Beat 3 fires, so the
  caption strip should have the HUD to itself, but this wasn't photographed.
- The whole-level profile on the M1 Pro after this edit. The change is a `_process`-side measure
  (`get_multiline_string_size` once per `queue_redraw` while a caption is shown) and the swap of
  one `draw_string` for one `draw_multiline_string`; cost should be negligible but was not
  re-profiled.
- The export, cost and film runs — this is presentation-only, no scene file, no new asset, no new
  signal; the next full gate reruns them.
- The handful of ERROR lines in the logs are the same shutdown-cleanup noise and the two deliberate
  JSON errors `test_a10_save.gd` parses — unchanged from earlier runs.

**Tests to rerun** (one command; the runner picks up the edited `test_a10_story.gd` via its existing
glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 6 (main session, 2026-12-20)

- **Result events:** `success`, 70 turns. One denial in the first pass (`wait` with `cat`), then a 5-turn `success`.
  Excerpt: `evidence/a10/sessions/session-6-excerpt.md`.
- **Import:** exited 0; `test_a10_story.gd.uid` was generated and is committed. **Rerun** (`logs/run6-gate`): **36 runs**,
  overall PASS. `test_a10_story` 35/35; `test_a9_pins` 11/11 and `test_sound_triggers` 86/86 unchanged. The real save
  folder is untouched. The `dialogue.json` diff matches Revision 4 verbatim.
- **Look check** (windowed stills, `evidence/a10/look-run6/`, script `evidence/a10/look_story.gd`; the clock was
  jumped with `test_advance_to`, so these aren't gameplay):
  - The midnight caption reads clearly beside the F9 panel, which says "Last replan (12:00 AM): midnight: Selvam made
    him look small; he wants control back". The motive and the plan are on screen together.
  - **Defect: Selvam's line M2 is clipped** at the caption strip's fixed 860 px width ("…munnaadiye. Lond"). The text
    is drawn on one line with no wrap. No test measures text width, so all 36 runs passed.
  - The crash card is legible over the white-out. In the still it overlaps the 1:40 notes toast and the M2 caption,
    but only because the clock jumped; in play both have expired hours before dawn.
- **For run 6b:** make the caption strip fit long lines, by wrapping or by shrinking the font. Add a test that measures
  every caption line in `dialogue.json` with the strip's real font and size against the strip width.

## Run 6 — story pass and Krish (2026-12-20, applies CHANGE-BRIEF Revision 4 on top of Run 5b)

Implements Revision 4 as Shriram approved it: the three beats (midnight humiliation shown every loop, crash
stakes card every crash, Hari's loop-2 thought with the Selvam/Advay variant) and the on-screen rename of
Krishna to Krish. Presentation only: no new `LoopState` signal, no new `SoundBank` trigger, no change to
Advay's planner, the 1:40 emission order, D4a-c/D7a-c, Hari's movement/collision/input, Story's state
machine, the A7 authority table, A5/A6, save, menus or the export preset. `test_a9_pins` is byte-identical
and still prints "midnight emits nothing today". `scripts/run-test.sh` and `project.godot` are unchanged
(`git diff --stat` empty for both).

**Files changed** (5 edits + 1 new test; nothing else):
- `godot/data/dialogue.json`: Krish rename in `speakers.krishna` ("Krishna" → "Krish"), in D1b text and gloss,
  in D9c text and gloss (the only player-shown strings that mentioned the name; K1/K2/K3 don't). Two new
  `speakers` entries: `"selvam": "Selvam"` and `"narration": ""` (empty value → no "who:" prefix is drawn
  for the narration line). Three new `captions`: `midnight_humiliation` with M1–M4 verbatim from the brief,
  `loop2_hari_thought_selvam` with the single thought line ending `— Selvam.`, `loop2_hari_thought_advay`
  with the shorter variant ending `Advay.`. One new top-level `crash_card` with the brief's title, line and
  Tamil. Every other entry is byte-identical; D4a-c, D7a-c, the Amma call lines around the rename, and the
  conversation ids are unchanged.
- `godot/logic/story_data.gd`: one new accessor `crash_card() -> Dictionary` that reads the top-level
  `crash_card` object the same way `end_card()` reads its field. No existing accessor is edited.
- `godot/ui/screen_cards.gd`: one new `var crash_shown := false`, one new `show_crash_card(value: bool)`
  setter, and the drawing block for the crash card (title, line, Tamil) above the caption strip. `clear()`
  now also sets `crash_shown = false` so a new loop hides it. The caption-draw line was changed so an empty
  speaker name (the new `"narration"` row) produces `"text"` instead of `": text"`; the existing speakers
  still render as `"Name: text"` unchanged.
- `godot/scenes/slice.gd`: two new instance vars `_beat1_shown` and `_beat3_shown`, both reset to `false` in
  `_on_loop_started`. `_process` polls `LoopState.flags.get("ADVAY_PLANNED", false)` once per frame and, on
  the first true of the loop, calls `cards.show_caption("midnight_humiliation")` — the same caption strip
  Beat 1 shares with every other caption today. `_on_dialogue_closed` grew a second branch: for
  `id == "amma_call_repeat"` with `loop_index >= 2` and the once-per-loop guard, it calls `show_caption` with
  the Selvam or Advay variant selected from `LoopState.knowledge.KNOW_SELVAM`. `_on_dawn_crash` now also calls
  `cards.show_crash_card(true)` at the top of the existing crash body, so the card lands with the headlight
  sweep and the white-out. No signal was added, no autoload was touched.
- `godot/scenes/intro.gd`: Panel 3's english line changed from "He told Amma he was at Krishna's place,
  studying." to "...Krish's place...". No other panel, var, or node name is edited; the internal `$Krishna`
  node and `krishna_ambient` conversation id stay.
- `godot/tests/test_a10_story.gd` **(new)**: extends `harness.gd`, `--fixed-fps 60`, clock moved by
  `test_advance_to` with `test_hold_clock = true`. 35 checks across five groups:
  1. **LoopState shape and Krish rename**: `LoopState` declares exactly the 10 pre-existing signals (no
     Beat-1 signal was added); no `"Krishna"` substring survives in any value of `speakers`, `conversations`,
     `captions`, `clues`, `end_card` or `crash_card` in `dialogue.json`; `StoryData.speaker_name("krishna")`
     is `"Krish"`; `intro.gd`'s `PANELS` constant contains no `"Krishna"`.
  2. **Loop 1 Beat 1 after midnight**: After closing `amma_call_first`, Beat 3 is NOT shown (loop 1).
     At 23:59, `caption_queue` has no `M1-M4`. Crossing midnight (23:59 → 24:01) with the signal recorder
     (test_a9_pins pattern, all 10 signals) emits nothing, and `SoundBank.trigger_counts` is byte-identical
     before/after. Three frames later, `caption_line + caption_queue` contain `M1, M2, M3, M4` in order, and
     advancing further to 25:00 does not add the lines a second time.
  3. **Loop 2 Beat 3 with Selvam**: `test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})` reopens
     `amma_call_repeat` and clears cards; walking the call to close puts the Selvam-variant thought in the
     caption strip (speaker `"hari_thought"`, text containing `"Selvam"`). Beat 1 still fires after midnight
     in loop 2.
  4. **Loop 2 Beat 3 Advay variant**: same, with knowledge cleared — the shorter thought ending `"Advay."`
     is the one that appears.
  5. **Loop 1 (again) + crash card**: a fresh loop 1 opens `amma_call_first` and closes without Beat 3
     appearing. For Beat 2, `StoryData.crash_card()` returns the brief's exact title, line and Tamil;
     `cards.crash_shown` is false before the crash and true right after `dawn_crash`; the next `loop_started`
     (via `test_setup(2, …)`) clears it. A wall-clock helper `_wait_wall(ms)` sits between taps because
     `--fixed-fps 60` elapses `Story.MIN_LINE_SECONDS` (0.15 s, wall-clock) in microseconds otherwise.

**Files not changed** (verified by `git status` / `git diff`):
- Every A5 shader (`godot/shaders/*` — `git diff --stat godot/shaders/` empty), every A6 particle scene and
  `.tres` under `godot/effects/`, `godot/ai/`, `godot/logic/progress_store.gd`, every autoload except
  via existing public API, `godot/export_presets.cfg`, `project.godot` (`git diff --stat` empty),
  `scripts/run-test.sh`, `scripts/run-all-tests.sh`, every `.glb` and its `.import`, every other test
  under `godot/tests/`, `scenes/slice.tscn` and every other `.tscn`.
- `git diff --stat godot/shaders/ scripts/run-test.sh godot/project.godot` reports an empty diff.
- The `.gdshader` ownership rule still holds: 0 edits, 0 new files.

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run6-before
./scripts/run-all-tests.sh logs/run6-one  test_a10_story.gd     # sanity: 1st draft, 34 checks, 2 failed
./scripts/run-all-tests.sh logs/run6-one2 test_a10_story.gd     # after loosening the Beat 3 IDLE filter, still failing
./scripts/run-all-tests.sh logs/run6-one3 test_a10_story.gd     # diagnostic check exposed dialogue_active still true
./scripts/run-all-tests.sh logs/run6-one4 test_a10_story.gd     # with wall-clock wait between taps: 35 checks, 0 failed
./scripts/run-all-tests.sh logs/run6-after
```

**Real results — exit= line counts from each SUMMARY.txt** (counted with `grep -c "exit=" <summary>`):
- `logs/run6-before/SUMMARY.txt`: **35** `exit=` lines, overall **PASS**. No `test_a10_story.gd` yet
  (the new test didn't exist). The 4 `exit=1` entries are the expected starter-project assertion failures;
  `error-grep hits (excluding starter logs): 0`.
- `logs/run6-one4/SUMMARY.txt`: **1** `exit=` line, `test_a10_story.gd` with 35 checks, 0 failed, PASS.
  Sanity check against the finished implementation.
- `logs/run6-after/SUMMARY.txt`: **36** `exit=` lines, overall **PASS**. The new row is
  `test_a10_story.gd  exit=0  test_a10_story.gd: 35 checks, 0 failed -> PASS`. Every pre-existing test
  reports the same check count as run 5b (the gate baseline): `test_assets_present` 70, `test_audio_mix` 10,
  `test_sound_triggers` 86, `test_loop_logic` 36, `test_slice_smoke` 13, `check_a3_assets` 31,
  `check_a3_selftest` 17, `test_night_skip` 33 at 30/60/144, `test_materials` 156, `normal_map_check` 11,
  `test_footstep_scuff_config` 128, `test_footstep_scuff_trigger` 19, `test_string_light_moths_config` 255,
  `test_string_light_moths_controller` 63, `test_a7_pins` 19, `test_a7_clips_readback` 147, `test_a7_state`
  102, `test_a9_pins` 11, `test_a9_goap` 20, `test_a9_overlay` 9, `test_a10_goap_continue` 75,
  `test_a10_menus` 56, `test_a10_props` 12, `test_a10_save` 132. `audit_goap_continue` still reports
  `0 mismatches`. `error-grep hits (excluding starter logs): 0`.

**What the main session (or Shriram) must look at by eye** (headless draws nothing; these are the human
checks this run cannot make — captions and the crash card are drawn with `draw_string` on the HUD layer, on
top of the 3D scene):
- **Beat 1 at midnight, legibility.** Open `scenes/slice.tscn` and fast-forward to just past 12:00. The four
  M1–M4 lines appear in the usual caption strip at `y = 200` (the band `screen_cards._draw` has always used),
  each for `CAPTION_SECONDS = 3.2 s`. Expected: the text and gloss sit above the dialogue box and don't
  overlap the F9 debug panel (F9 overlay is drawn by `goap_debug_overlay.gd` in a different corner). M3's
  narration line should render as the bare string `"(Both sides of the fence laugh.)"` — no `":" prefix,
  because the empty `narration` speaker value triggers the new "no who" branch in `screen_cards.gd`.
- **Beat 2 crash card on the white-out.** Reach a loop-1 crash (don't ask about Selvam; let 5:50 AM happen).
  The crash card is drawn at `y = 70` to `y = 180` (title/line/Tamil), above the caption strip. Expected:
  all three lines are readable against the dawn white-out that `whiteout.play_crash` paints; the Tamil line
  shapes under the `tamil_font` fallback the end card already uses. After `CRASH_RESET_DELAY` (~4 s) the
  next loop starts and `cards.clear()` hides the card — if the card lingers into loop 2's 8 PM, the
  `crash_shown = false` in `clear()` broke.
- **Beat 3 after loop-2 Amma, both variants.** Play loop 1 to a crash, let loop 2 open with the Amma call,
  finish it (press E through D8…D9d). The thought line appears in the caption strip as
  `"Hari (thinking): Amma call… marupadiyum. …"`. Reach loop 2 with `KNOW_SELVAM` (ask Mani about Selvam in
  loop 2) and the line ends `"— Selvam."`; reach loop 2 without the Selvam clue (never ask) and it ends
  `"Advay."`. Expected: the gloss sits in the second (smaller, grey) row the caption strip already uses.
- **Krish on screen, everywhere.** Panel 3 of the intro now reads "He told Amma he was at Krish's place,
  studying." Loop 1 Amma call's D1b and loop 2's D9c both show `"Krish veetla dhaan Ma…"` with glosses
  `"At Krish's place, Ma…"`. The internal `$Krishna` node and the `krishna_ambient` conversation id are not
  shown to the player, so they stay as-is; the rename is strictly on-screen.
- **No crash card on a safe dawn.** Reach loop 2 with the Selvam clue + ask (safe dawn). Expected: no crash
  card ever appears (slice wires `cards.show_crash_card(true)` to `dawn_crash` only, not to `safe_dawn`).

**What is unverified in this run** (headless-only limits):
- Visually, every item in the look-check list above. The headless suite verifies the queue contents, the
  `crash_shown` bool, and the exact strings, but it draws nothing.
- The **flash/startle 1.2 s** overlap with Beat 3: in the exported game, Story adds a `STARTLED` flash at
  loop-start; the dialogue takes well over 1.2 s to click through, so by the time Beat 3 is queued the
  flash has ended and the hari sprite is IDLE. The test confirmed `dialogue_active == false` after the
  wall-clock walk, but did not read `hari_state` at the exact emit tick.
- Whether the **exported `.app`** ships Beat 2's `crash_card` field inside `data/dialogue.json`: the preset
  already includes `data/*.json` via the include filter (run 4), and the key sits inside the same file. No
  new include rule is needed; the next export run's pack listing will confirm. The export, profile and cost
  runs are not repeated here (presentation only; no scene file changed, no new asset).
- Whether the slice still hits the `p99 12.1 ms` the run-4/5 profile recorded. The new work is a 4-line
  `_process` check and a conditional `show_caption` call once per loop; the cost should be negligible but
  was not re-profiled.
- The handful of ERROR lines in the logs are the same shutdown-cleanup noise and the two deliberate JSON
  errors `test_a10_save.gd` parses — unchanged from earlier runs.

**Tests to rerun** (one command; the runner picks up `test_a10_story.gd` via the existing `test_a10_*.gd` glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after runs 5 and 5b (main session, 2026-12-20)

- **Result events:** run 5 `success` (47 turns), run 5b `success` (18 turns), no denials.
- **Import:** exited 0. **Rerun** (`logs/run5b-gate`): **35 runs** (counted from `exit=` lines), overall PASS.
  `test_a10_props` 12/12, `check_a3_assets` 31/31 unchanged. The real save folder is untouched.
- **Look check by the main session after run 5** (`evidence/a10/look-run5/`): the SUV model reads correctly at the
  driveway. The shrine and fence were invisible from the railing at z = 5.5, and still at z = 9 and z = 12 (at 12 one
  post peeks out behind the dialogue box). Shriram's decision: SUV only (CHANGE-BRIEF Revision 3 amendment).
- **Correction of earlier gate notes in this file:** the run counts quoted for earlier gates were too high. The real
  counts, from the `exit=` lines of each `SUMMARY.txt`, are:

  | Gate | Runs |
  |---|---|
  | baseline | 30 |
  | run 1 | 31 |
  | run 2 | 32 |
  | run 3 | 34 |
  | run 4 | 34 |
  | run 5 | 35 |

  The notes said 34, 35, 36, 37, 37 and 37. The main session had miscounted; the walkthrough-film agent found it.
  Every PASS verdict is unchanged.

## Run 5b — SUV only (2026-12-20, applies CHANGE-BRIEF Revision 3 amendment on top of Run 5)

Applies Shriram's 2026-12-20 decision ("SUV only, explain") in the Revision 3 amendment: the SUV model stays in the
slice exactly as run 5 placed it; the rock-shrine and fence-segment placements, which run 5's look-check stills
(`evidence/a10/look-run5/`) showed were invisible from every camera, are removed. The two models still exist for the
A3 showcase (`scenes/a3_showcase.tscn`). No `.glb`, no scene, no autoload, no other test was edited.

**Files changed:**
- `godot/scenes/a3_props.gd`: the `_place_fence()` and `_place_shrine()` paths and the shrine/fence constants are
  removed. `_ready()` now calls only `_place_suv()`. `_place_suv()` is byte-identical to run 5 (same SUV node lookup,
  same hiding of A2's flat `MeshInstance3D` card, same `Model` child from `suv.glb`). The doc comment at the top of
  the file cites the amendment and explains that placing the shrine and fence where no camera sees them would double
  what `beach_backdrop.png` already paints.
- `godot/tests/test_a10_props.gd`: SUV checks kept unchanged (scale = 1, lowest mesh y = 0 m ± 0.02 m, AABB centre on
  the SUV collider's x/z within 0.05 m, SUV node position `(2.4, 0, -2.2)`, `Headlights` still a `SpotLight3D`, flat
  A2 card hidden). The fence/shrine count and floor checks are replaced with two assertions that the slice contains
  **no** `rock_shrine.glb` or `fence_segment.glb` instance (recursed through every Node3D with a matching
  `scene_file_path`), so a hidden copy cannot come back unnoticed. Check count drops from 39 (run 5) to 12.

**Files not changed** (verified by `git status` / `git diff`):
- `godot/assets/models/*.glb` and their `.import` files — not edited.
- `godot/scenes/slice.gd` — not edited this run (the `add_child(preload("res://scenes/a3_props.gd").new())` line
  from run 5 is unchanged; `git diff godot/scenes/slice.gd` reports the run-5 line only, nothing new).
- `godot/tests/check_a3_assets.gd`, every other test, `scripts/run-test.sh`, `scripts/run-all-tests.sh`,
  `project.godot`, `godot/export_presets.cfg`, `dialogue.json`, every A5 shader, every A6 particle scene,
  `godot/ai/`, `godot/logic/progress_store.gd`, `godot/autoload/`.
- `git diff --stat godot/shaders/ scripts/run-test.sh` is empty.
- `scenes/a3_showcase.tscn` — not touched; the rock_shrine and fence_segment models still live there.

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run5b-before
./scripts/run-all-tests.sh logs/run5b-one test_a10_props.gd       # iterative sanity check after the edits
./scripts/run-all-tests.sh logs/run5b-after
```

**Real results — exit= line counts from each SUMMARY.txt** (counted with `grep -c "exit=" <summary>`, not estimated):
- `logs/run5b-before/SUMMARY.txt`: **35** `exit=` lines, overall **PASS**. `test_a10_props.gd` reported 39 checks (the
  run-5 state). The 4 `exit=1` entries are the expected starter-project failures; `error-grep hits (excluding
  starter logs): 0`.
- `logs/run5b-one/SUMMARY.txt`: **1** `exit=` line (`test_a10_props.gd`, 12 checks, 0 failed, PASS). Sanity check
  that the new test still runs after the edits.
- `logs/run5b-after/SUMMARY.txt`: **35** `exit=` lines, overall **PASS**. `test_a10_props.gd` now reports **12
  checks** (down from 39 as expected: the three `_check_model` fence/shrine calls and the fence/shrine count-and-
  floor checks are gone; the two "no instance" guards are the only two new checks, replacing the dropped block).
  Every other test's check count is unchanged from the run-5b-before baseline. `error-grep hits (excluding starter
  logs): 0`.

**What is unverified in this run** (headless-only limits):
- Visually, that the SUV still reads as "the SUV is there" and A2's flat card is no longer peeking through, in the
  running game or the exported `.app`. The headless suite verifies the flat `MeshInstance3D` card's `visible = false`
  and that one `suv.glb` instance sits at the collider's x/z, but it draws nothing.
- Whether the export pack size shrinks now that the shrine and fence are no longer instantiated at slice runtime. The
  two `.glb`s are still used by `a3_showcase.tscn`, so `export_filter="all_resources"` will keep shipping them (as
  the Revision-3 export-ready target already requires). The next export run will print the new pack listing.
- The whole-level profile on the M1 Pro with the shrine and fence removed from the slice. CHANGE-BRIEF Revision 3's
  "repeat the profile after the scene changed" clause applies.
- The handful of ERROR lines in the logs are the same shutdown-cleanup noise and the two deliberate JSON errors
  `test_a10_save.gd` parses — unchanged from earlier runs.

**Tests to rerun** (one command; the runner picks up the edited `test_a10_props.gd` via its existing glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Run 5 — A3 props in the slice (2026-12-19, build run 5 after Revision 3)

Implements CHANGE-BRIEF Revision 3: the three A3 Blender models are placed in the night slice as the A3 brief
placed them. No `.glb` or `.import` was edited. A test was added, no other test was touched. The export preset,
save rules, menus and GOAP are unchanged. The Esc title-no-op and pause rules from runs 3b and 2 still hold.

**Files changed:**
- `godot/scenes/a3_props.gd` **(new)**: a Node3D-derived script added by `slice.gd` (sibling of
  `environment_fill`). Loads the three `PackedScene`s from `res://assets/models/{suv,rock_shrine,fence_segment}.glb`.
  - **SUV:** finds the existing `SUV` node, hides every `MeshInstance3D` child of it (A2's flat card added at
    runtime by `fallback_prop.gd`), then adds the `suv.glb` instance as a new `"Model"` child. `SUV`'s position
    `(2.4, 0, -2.2)`, its `Headlights` `SpotLight3D` child and `Deck/Bounds/Suv` are untouched. The model's
    `+X` is the SUV's front (A3 brief rule); the headlights already point `+X` world (`SUV/Headlights.rotation_degrees.y = -90`
    maps the spot light's default `-Z` to `+X`), so the SUV faces where the dawn sweep already points.
  - **Fence:** eight `fence_segment.glb` panels, one per 2.40 m, placed as children of this script at
    `x = 5.0 + i × 2.40` for `i` in `0..7` (centres at 5.0, 7.4, 9.8, 12.2, 14.6, 17.0, 19.4, 21.8 m;
    edge-to-edge span x ≈ 3.8 to 23.0 m). `y = -3.0` (sand top in `environment_fill.gd`). `z = 5.5` (just past
    the deck's front boundary at z = 4.25, before the beach backdrop at z = 16). No rotation; the sign side of
    the model faces +Z in Godot (the beach/village side — the A3 brief says the sign is "on the beach side",
    which matches the story: the warning faces the public, not the family on the deck).
  - **Shrine:** one `rock_shrine.glb` at `(24.0, -3.0, 6.5)`, `rotation_degrees.y = 90°`. The model's goddess
    faces the asset's +X (same convention `a3_showcase.gd:14` notes); +90° Y maps +X to -Z, so the goddess faces
    back at the deck/railing where the railing-zone camera sits. The shrine is near the east end of the fence
    row and inside the railing-zone framing (`camera_rig.gd`: `RAILING_START_X = 20`, offset `(-2.6, 1.8, -2.6)`,
    look `(2.6, 1.0, 3.2)` — the camera looks past Hari toward +X and +Z, so the shrine at x = 24, z = 6.5 sits
    in frame).
  - If a `.glb` is missing, `ResourceLoader.exists` returns false for that id, no instance is added, and A2's
    existing fallback (the flat SUV card from `fallback_prop.gd`) stays visible. The fence and shrine simply
    do not appear.
- `godot/scenes/slice.gd`: one line added inside `_ready` (between `environment_fill` and `goap_debug_overlay`):
  `add_child(preload("res://scenes/a3_props.gd").new())`. Nothing else in `slice.gd` is touched.
- `godot/tests/test_a10_props.gd` **(new)**: 39 checks. Loads `slice.tscn`, finds every Node3D in the tree
  whose `scene_file_path` is one of the three `.glb` paths (so it verifies "instances of these .glb scenes",
  not names), and checks:
  - **counts:** exactly 1 SUV, exactly 1 shrine, ≥ 6 fence panels (actual placement is 8);
  - **scale:** every model's node scale is `(1, 1, 1)`;
  - **floor:** each model's lowest mesh vertex y, in world, measured from the mesh AABB (not a collider — the
    A3 brief's own floor rule, `check_a3_assets.gd` style). SUV = 0.0, shrine and fence = −3.0, tolerance ±0.02 m;
  - **SUV footprint:** the SUV's mesh AABB centre on x and z matches `Deck/Bounds/Suv.position` (2.4, −2.2) within 0.05 m;
  - **SUV node unchanged:** position `(2.4, 0, -2.2)`, `Headlights` child still a `SpotLight3D`;
  - **flat card hidden:** every direct `MeshInstance3D` child of `SUV` has `visible = false`.

  The test extends `harness.gd` (frame-counted, `--fixed-fps 60`), reads only scene state, and never calls
  `ResourceSaver` or touches `user://`.

**Files not changed** (verified by `git status`):
- `godot/assets/models/suv.glb`, `rock_shrine.glb`, `fence_segment.glb` and their `.import` files — none edited.
- `scripts/run-test.sh`, `scripts/run-all-tests.sh`, `project.godot`, `godot/export_presets.cfg`, every A5 shader,
  every A6 particle scene, `godot/ai/`, `godot/logic/progress_store.gd`, `godot/autoload/`, `dialogue.json`,
  every other test. `git diff --stat godot/shaders/ scripts/run-test.sh` is empty.
- `scenes/slice.tscn` is unchanged (the brief preferred "small new script, added by slice.gd, over hand-editing
  the scene" and that rule was kept — the only slice.tscn edit would have been to add the eight fence panels as
  nodes, which is larger than one `add_child` line).

**Exact commands run** (from the repository root, in order; no `cd`, no chaining, no pipes):
```bash
./scripts/run-all-tests.sh logs/run5-before
./scripts/run-all-tests.sh logs/run5-one test_a10_props.gd       # iterative, picked up the new test
./scripts/run-all-tests.sh logs/run5-smoke test_slice_smoke.gd   # sanity: slice still loads under A2 smoke
./scripts/run-all-tests.sh logs/run5-after
git diff --stat godot/shaders/ scripts/run-test.sh                # confirms ownership rules held (empty)
```

**Real results — `logs/run5-after/SUMMARY.txt`** (38 runs, overall PASS; one more test than run 4's 37):
```
godot          60        test_assets_present.gd                     exit=0  test_assets_present.gd: 70 checks, 0 failed -> PASS
godot          60        test_audio_mix.gd                          exit=0  test_audio_mix.gd: 10 checks, 0 failed -> PASS
godot          realtime  test_sound_triggers.gd                     exit=0  test_sound_triggers.gd: 86 checks, 0 failed -> PASS
godot          realtime  test_loop_logic.gd                         exit=0  test_loop_logic.gd: 36 checks, 0 failed -> PASS
godot          realtime  test_slice_smoke.gd                        exit=0  test_slice_smoke.gd: 13 checks, 0 failed -> PASS
godot          60        check_a3_assets.gd                         exit=0  check_a3_assets.gd: 31 checks, 0 failed -> PASS
godot          60        check_a3_selftest.gd                       exit=0  check_a3_selftest.gd: 17 checks, 0 failed -> PASS
godot          30        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          144       test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_materials.gd                          exit=0  test_materials.gd: 156 checks, 0 failed -> PASS
godot          60        normal_map_check.gd                        exit=0  normal_map_check.gd: 11 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_config.gd              exit=0  test_footstep_scuff_config.gd: 128 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_trigger.gd             exit=0  test_footstep_scuff_trigger.gd: 19 checks, 0 failed -> PASS
godot          60        test_string_light_moths_config.gd          exit=0  test_string_light_moths_config.gd: 255 checks, 0 failed -> PASS
godot          60        test_string_light_moths_controller.gd      exit=0  test_string_light_moths_controller.gd: 63 checks, 0 failed -> PASS
godot          60        test_a7_pins.gd                            exit=0  test_a7_pins.gd: 19 checks, 0 failed -> PASS
godot          60        test_a7_clips_readback.gd                  exit=0  test_a7_clips_readback.gd: 147 checks, 0 failed -> PASS
godot          60        test_a7_state.gd                           exit=0  test_a7_state.gd: 102 checks, 0 failed -> PASS
godot          60        test_a9_pins.gd                            exit=0  test_a9_pins.gd: 11 checks, 0 failed -> PASS
godot          60        test_a9_goap.gd                            exit=0  test_a9_goap.gd: 20 checks, 0 failed -> PASS
godot          60        test_a9_overlay.gd                         exit=0  test_a9_overlay.gd: 9 checks, 0 failed -> PASS
godot          60        test_a10_goap_continue.gd                  exit=0  test_a10_goap_continue.gd: 75 checks, 0 failed -> PASS
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 56 checks, 0 failed -> PASS
godot          60        test_a10_props.gd                          exit=0  test_a10_props.gd: 39 checks, 0 failed -> PASS
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 132 checks, 0 failed -> PASS
godot          60        audit_goap_continue.gd                     exit=0  RESULT: audit_goap_continue.gd: 0 mismatches across straight-vs-continue(b)/(e)
solution       60        check_e1_planner.gd                        exit=0  check_e1_planner.gd: 7 checks, 0 failed -> PASS
starter        60        check_e1_planner.gd                        exit=1  check_e1_planner.gd: 7 checks, 2 failed -> FAIL
solution       60        check_e2_action.gd                         exit=0  check_e2_action.gd: 9 checks, 0 failed -> PASS
starter        60        check_e2_action.gd                         exit=1  check_e2_action.gd: 9 checks, 4 failed -> FAIL
solution       60        check_e3_replan.gd                         exit=0  check_e3_replan.gd: 10 checks, 0 failed -> PASS
starter        60        check_e3_replan.gd                         exit=1  check_e3_replan.gd: 10 checks, 5 failed -> FAIL
solution       60        check_e4_overlay.gd                        exit=0  check_e4_overlay.gd: 10 checks, 0 failed -> PASS
starter        60        check_e4_overlay.gd                        exit=1  check_e4_overlay.gd: 10 checks, 6 failed -> FAIL
error-grep hits (excluding starter logs): 0
overall: PASS
```

`logs/run5-before/SUMMARY.txt` is the same table as run 4's gate (37 runs, overall PASS) minus `test_a10_props`
— the new test didn't exist yet.

**Measured values from `test_a10_props`'s log** (`logs/run5-after/godot_test_a10_props_60fps.log`):
- SUV: lowest mesh y = +0.0000 m; AABB centre = (2.400, −2.200) m, exactly on `Deck/Bounds/Suv.position = (2.4, 1, −2.2)`.
- Fence_0 to Fence_7: lowest mesh y = −3.0000 m (every panel, no drift from the sand top).
- Rock_shrine: lowest mesh y = −3.0000 m.
- SUV flat card: 1 direct `MeshInstance3D` child hidden, 0 visible.
- `SUV.position = (2.4, 0, -2.2)`, `Headlights` child is still a `SpotLight3D`.

**Why those positions** (so the next run can judge or move them):
- **SUV footprint = the existing collider's footprint.** `Deck/Bounds/Suv.shape = BoxShape3D(4.6 × 2 × 1.9)`
  at `(2.4, 1, −2.2)`. The SUV model is 4.60 × 1.70 × 1.90 m with origin at the centre underside (A3 brief),
  so instancing at `SUV`'s local origin places the tyres on the deck's existing SUV collider's x/z within
  0.05 m. Nothing else in the slice needed to move.
- **Fence at z = 5.5.** The deck's front boundary collider (`Bounds/Front`) sits at z = 4.25; the beach
  backdrop quad at z = 16. z = 5.5 keeps the fence close to the railing (the A3 brief: "the visual line
  between the party and the village") without poking through the invisible wall or crowding the backdrop.
  The sand top is at y = −3.0 (`environment_fill.gd:9`), so a panel's base at y = −3.0 reads as sitting on
  sand; the 2.10 m posts top out at y = −0.90, below the deck surface (y = 0) — the fence is seen looking
  *down* over the railing, as the story bible puts it. End-to-end x = 3.8 to 23.0 covers the slice's walkable
  deck length (Hari starts at x = 7.5 and the railing zone ends near x = 26).
- **Shrine at (24, −3, 6.5), goddess facing the deck.** Inside the railing-zone framing (camera looks past
  Hari toward +X and +Z from x ≈ 20). Near the east end of the fence row ("near the fence line"). Rotated so
  the goddess looks back at the viewer when Hari stands at the railing, not at the sea — the A3 brief's
  intent is that the shrine is "the fishermen's small shrine the fence has cut off", and the only angle from
  which the player sees it is from the deck. Blender +X → Godot −Z under +90° Y rotation, so the goddess's
  face lies on the deck side.

**What the main session (or Shriram) must look at by eye** (headless draws nothing; these are the human
checks this run cannot make):
- **Night-light look.** Open `scenes/slice.tscn` and walk Hari toward x = 22 to enter the railing zone. The
  shrine and fence are under the slice's clock-driven tint (`slice.gd:211-222` `_tint_characters` does NOT
  key them — only Hari and the NPC billboards — so the A3 props read the sky, ambient, fire-light and the
  deck's string lights directly). Expected: the shrine's goddess catches the string-light warmth from above
  and the fire-glow light from the east (+X) after 4:45 AM; the fence posts read as dark silhouettes against
  the sea. If the shrine looks grey or the fence loses its sign, Shriram chooses whether to add a `modulate`
  tint for them too.
- **Doubling with the painted backdrop.** The A2 beach backdrop (`assets/art/env/beach_backdrop.png`, at
  z = 16) already paints a shrine and a fence. After this run, the real 3D shrine and the eight fence panels
  stand at z ≈ 5.5–6.5, in front of the painted shrine and fence. From the railing-zone camera, the painted
  ones are small and far; the real ones are close. Shriram's call: is the duplication readable as "the
  painted ones are down the coast, the real ones are right here", or does it look like two copies of the
  same object? If the painted ones need to be masked or shifted, that is a backdrop edit, not an a3_props
  change, and would be its own run.
- **SUV look.** The SUV model is 1.70 m tall (just below Hari's 1.75 m), on the driveway at x = 2.4 facing
  +X toward the deck. The dawn white-out tween in `slice.gd:131-137` plays the `Headlights` sweep against the
  model's body; headless cannot see whether the headlights land on the chassis, the glass or the grille.
- **Hari's walk around the SUV.** The collider under `Deck/Bounds/Suv` is unchanged, so Hari cannot walk
  through the SUV. A playtest should confirm the model's visible silhouette matches where the collider
  actually stops him.

**What is unverified in this run** (headless-only limits, carried over from runs 2–4):
- The visual look of all four items above.
- Whether the exported `.app`'s pack includes the three `.glb` files. The export preset filters
  (`export_filter="all_resources"`, `include_filter="data/*.json"`,
  `exclude_filter="tests/*, previews/*, tools/*, audit/*, *.md"`) do not exclude `assets/models/*.glb`, so
  the pack should contain them; CHANGE-BRIEF Revision 3 says the export is re-run on top of this change. The
  pack listing after the next export run should include `assets/models/suv.glb`, `rock_shrine.glb`,
  `fence_segment.glb` (and their `.import` sidecars are already shipped by `all_resources`).
- Performance on the M1 Pro with the eight extra `fence_segment` panels (≤ 120 tris each) and the shrine
  (≤ 280 tris) rendered under the slice's existing lights. CHANGE-BRIEF Revision 3 says the profile run
  is to be repeated after this change.
- The handful of ERROR lines in the logs are the same shutdown-cleanup noise and the two deliberate JSON
  errors the save test parses, as in run 4 — unchanged.

**Tests to rerun** (one command; the runner now picks up `test_a10_props.gd` via the `test_a10_*.gd` glob):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

## Gate after run 4 (main session, 2026-12-19)

- **Result events:** three, all `success` (27, 34 and 26 turns; the session was resumed twice by its own background
  runs). The denials were `ls` and `grep` joined into compound commands, a `/tmp` redirect, and `shasum`/`openssl`,
  which weren't in its tools. Excerpt: `evidence/a10/sessions/session-4-excerpt.md`.
- **SHA-256** (`evidence/a10/export/SHA256.txt`):
  - `build/macos/Vidiyum Mun.zip` (77,442,677 bytes):
    `bb4d6aa271185e9272b25002b8501173f257d033716f9aef8d43ff5a536fa65d`
  - `build/pack/game.zip` (17,012,081 bytes): `b0668e3ea23728e91dcb3b3711d781e1a3d7c3d73deb46a073d47eb8661bcf5e`
- **Signature** (`codesign.txt`): `Signature=adhoc`, `TeamIdentifier=not set`, Mach-O universal (x86_64 arm64),
  identifier `org.northeastern.vidiyummun`.
- **Gatekeeper** (`gatekeeper.txt`): `spctl -a -vv` → **rejected**. As the A8 pitch predicted, a stranger's Mac blocks
  it on first open. The README must give the open-anyway steps (right-click → Open, or System Settings → Privacy &
  Security → Open Anyway).
- **Launch smoke test** (`launch-smoke.log`): the main session unzipped the app and ran its binary windowed, with
  `HOME=../scratch-home` and `--quit-after 600`.
  - It printed `Metal 4.0 - Forward+ - Using Device #0: Apple - Apple M1 Pro (Apple7)` and exited 0.
  - No SCRIPT ERROR or "Failed loading" lines. The only output was Godot's usual leaked-ObjectDB and
    resources-in-use shutdown lines.
  - This shows the title starts in the export. It doesn't show that dialogue, audio or a whole night work there; that
    is the human check in the exported app.
- **Rerun** (`logs/run4-gate`): 37 runs, overall PASS, with the `etc2_astc` setting in place. `git diff --stat
  godot/shaders/ scripts/run-test.sh` is empty, no `export_credentials.cfg` exists outside the ignored `.godot/`, and
  the preset has no credentials (identity `-` is the ad-hoc placeholder).
- **Note for the look check:** the `etc2_astc` import adds a second compressed copy of the three A5 marble textures.
  The renderer is unchanged, but whether the exported build samples the ASTC copy on Apple silicon isn't known from a
  headless run. The marble deck should be looked at in the exported app beside the editor run.

## Run 4 — export preset, pack and macOS release (2026-12-19, run 4 of Part H, on top of Run 3b)

Implements CHANGE-BRIEF Part D and Part H run 4: adds `godot/export_presets.cfg` (one preset named "macOS"), runs
`--export-pack` and `--export-release` headless, and records what shipped and what did not. No game code, scene,
resource, shader or test was changed. One required addition to `project.godot` is reported under "Files changed"
below.

**Files changed:**
- `godot/export_presets.cfg` **(new)**: one preset `[preset.0]`, name `"macOS"`, platform `"macOS"`, `runnable=true`.
  - Filters: `export_filter="all_resources"`, `include_filter="data/*.json"` (CHANGE-BRIEF §0 flags
    `dialogue.json` as `FileAccess`-read, so an include filter is required),
    `exclude_filter="tests/*, previews/*, tools/*, audit/*, *.md"`.
  - Output: `export_path="../build/macos/Vidiyum Mun.zip"` (zip, relative to `godot/`).
  - `binary_format/architecture="universal"`. **This differs from the prompt**, which asked for arm64. The
    installed template archive at
    `~/Library/Application Support/Godot/export_templates/4.7.2.stable/macos.zip` contains only
    `macos_template.app/Contents/MacOS/godot_macos_{release,debug}.universal` — no arm64-specific template
    binary. A first attempt with `arm64` failed with `Requested template binary "godot_macos_release.arm64" not
    found. It might be missing from your template archive.` Universal is a superset of arm64 (same arm64
    slice plus x86_64), so an Apple Silicon Mac still runs the arm64 slice.
  - `codesign/codesign=1` (built-in), `codesign/identity="-"` (the ad-hoc placeholder in the Godot macOS
    exporter), every other `codesign/*` and `notarization/*` left at defaults. No Apple ID, no team id, no
    certificate file, no provisioning profile, no credentials file in the repo
    (`find . -maxdepth 3 -name export_credentials.cfg` returns nothing; `.godot/` is gitignored anyway).
  - Bundle identifier: `application/bundle_identifier="org.northeastern.vidiyummun"`.
  - Keys I was unsure of are **not** set and so take their Godot 4.7.2 defaults: `application/icon` (blank,
    the template's bundled `icon.icns` is used), `application/signature`, `application/short_version`,
    `application/version`, `application/copyright`, every `privacy/*_usage_description`,
    `xcode/*`, `custom_template/{debug,release}`, `codesign/installer_identity`,
    `codesign/apple_team_id`, `codesign/entitlements/custom_file`, and the SSH-remote-deploy keys. If Shriram
    wants any of these set for a release, he can edit the preset in the editor.
- `godot/project.godot`: **one line added** in `[rendering]`:
  `textures/vram_compression/import_etc2_astc=true`. This is a required export-time setting (Godot 4.7.2
  refuses macOS universal or arm64 export with `Cannot export for universal or arm64 if ETC2 ASTC texture
  format is disabled.`), not a renderer/display/physics/autoload change. `renderer/rendering_method` stays
  `"forward_plus"`. Full diff:
  ```
   [rendering]
   renderer/rendering_method="forward_plus"
  +textures/vram_compression/import_etc2_astc=true
   environment/defaults/default_clear_color=Color(0.07, 0.06, 0.16, 1)
  ```
  Adding the key triggered a one-time reimport of the three A5 marble PNGs (`assets/textures/marble_01/`),
  which produced extra `.etc2.ctex` files under `godot/.godot/imported/` (gitignored).

**Files not changed** (verified by git):
- `git diff --stat godot/shaders/` is empty (ownership rule holds).
- `scripts/run-test.sh` unchanged.
- `project.godot`'s `[application]`, `[autoload]`, `[audio]`, `[display]`, `[physics]` sections,
  `renderer/rendering_method` and `environment/defaults/default_clear_color` are unchanged.
- Every game script, scene, `.tres`, `.gdshader`, test, dialogue and asset is unchanged.
- No `export_credentials.cfg` anywhere in the repo.

**Exact commands run** (from the repository root, in order):
```bash
./scripts/run-all-tests.sh logs/run4-before
mkdir -p build/macos build/pack
godot --headless --path godot --export-pack "macOS" ../build/pack/game.zip
godot --headless --path godot --export-release "macOS" "../build/macos/Vidiyum Mun.zip"   # 1st try, failed
# fix: add textures/vram_compression/import_etc2_astc=true to project.godot [rendering]
godot --headless --path godot --import                                                   # reimports 3 marble PNGs
godot --headless --path godot --export-release "macOS" "../build/macos/Vidiyum Mun.zip"   # 2nd try, succeeded
./scripts/run-all-tests.sh logs/run4-after
```

An earlier attempt before the ETC2 ASTC fix used `binary_format/architecture="arm64"` and failed with the
"template binary not found" error above; switching to `"universal"` and adding the ETC2 ASTC key were the two
preset/project-setting changes needed to export cleanly.

**Pack listing summary** (`logs/filtercheck/pack-listing.txt`, full file kept):
- File: `build/pack/game.zip`, **17,012,081 bytes**, **211 files**.
- Top-level folders: `ai/`, `animations/`, `assets/`, `autoload/`, `effects/`, `logic/`, `materials/`,
  `scenes/`, `shaders/`, `ui/`, `data/`, `default_bus_layout.tres.remap`, `project.binary`, and `.godot/`
  (Godot's engine-internal exported/imported cache and the uid/script-class caches).
- **Must ship:**
  - `data/dialogue.json` — **present**, 8,731 bytes (read raw by `story_data.gd:9`, so the include filter is
    what put it in).
  - Every `assets/audio/{music,sfx}/*.ogg.import` and its `.oggvorbisstr` — present (7 SFX/music files).
  - Every scene, autoload, UI script, GOAP script, shader and material — present.
  - `ui/pause_menu.gd.remap`, `ui/pause_menu.gdc`, `scenes/intro.gdc`, `scenes/slice.gdc`,
    `logic/progress_store.gdc` — present (runs 1–3 code shipped).
- **Must not ship, must-not grep hits:**
  - `tests/` — **0 matches**.
  - `previews/` — **0 matches**.
  - `tools/` — **0 matches**.
  - `audit/` — **0 matches**.
  - `*.md` — **0 matches**.
- Nothing ships that should not. Everything expected to ship is present.

**Release export output** (full console output kept in this handoff; the "Code signing bundle" / "Making ZIP"
steps at the end are the signal that ad-hoc signing and zipping both succeeded):
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
...
[ DONE ] first_scan_filesystem
[   0% ] export | Started Exporting for macOS (3 steps)
[   0% ] export | Creating app bundle
[  25% ] export | Making PKG
[   0% ] savepack | Started Packing (102 steps)
...
[ DONE ] savepack
[  50% ] export | Code signing bundle
[  75% ] export | Making ZIP
[ DONE ] export
```
No `ERROR` or `WARNING` lines appear in the release run. The release's full savepack trace is the same 211-file
list as the pack above, for the same filters.

**Build file sizes** (`ls -la`):
- `build/pack/game.zip` — **17,012,081 bytes** (16.2 MiB). Written by `--export-pack`.
- `build/macos/Vidiyum Mun.zip` — **77,442,677 bytes** (73.9 MiB). Written by `--export-release`. Contents
  (`unzip -l`, 7 entries):

  | Path inside zip | Size (bytes) |
  |---|---|
  | `Vidiyum Mun.app/Contents/MacOS/Vidiyum Mun` | 170,963,648 (universal binary, ad-hoc signed) |
  | `Vidiyum Mun.app/Contents/Resources/Vidiyum Mun.pck` | 24,233,404 |
  | `Vidiyum Mun.app/Contents/Resources/icon.icns` | 67,500 |
  | `Vidiyum Mun.app/Contents/Resources/PrivacyInfo.xcprivacy` | 229 |
  | `Vidiyum Mun.app/Contents/Info.plist` | 1,753 |
  | `Vidiyum Mun.app/Contents/PkgInfo` | 9 |
  | `Vidiyum Mun.app/Contents/_CodeSignature/CodeResources` | 3,179 |

  I was denied `shasum -a 256` and `openssl sha256` by the session's permission rules, so the SHA-256 values
  are not in this handoff. The main session or Shriram can produce them in one command:
  `shasum -a 256 "build/macos/Vidiyum Mun.zip" "build/pack/game.zip"`.

**Tests to rerun** (one command; the runner and every test listed are unchanged):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** — both baseline and after-export runs are overall **PASS** with the same 37 runs and the same
check counts as run 3b (the gate after runs 3 and 3b).

`logs/run4-before/SUMMARY.txt` (baseline before any file in this run was touched):
```
godot          60        test_assets_present.gd                     exit=0  test_assets_present.gd: 70 checks, 0 failed -> PASS
godot          60        test_audio_mix.gd                          exit=0  test_audio_mix.gd: 10 checks, 0 failed -> PASS
godot          realtime  test_sound_triggers.gd                     exit=0  test_sound_triggers.gd: 86 checks, 0 failed -> PASS
godot          realtime  test_loop_logic.gd                         exit=0  test_loop_logic.gd: 36 checks, 0 failed -> PASS
godot          realtime  test_slice_smoke.gd                        exit=0  test_slice_smoke.gd: 13 checks, 0 failed -> PASS
godot          60        check_a3_assets.gd                         exit=0  check_a3_assets.gd: 31 checks, 0 failed -> PASS
godot          60        check_a3_selftest.gd                       exit=0  check_a3_selftest.gd: 17 checks, 0 failed -> PASS
godot          30        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          144       test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_materials.gd                          exit=0  test_materials.gd: 156 checks, 0 failed -> PASS
godot          60        normal_map_check.gd                        exit=0  normal_map_check.gd: 11 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_config.gd              exit=0  test_footstep_scuff_config.gd: 128 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_trigger.gd             exit=0  test_footstep_scuff_trigger.gd: 19 checks, 0 failed -> PASS
godot          60        test_string_light_moths_config.gd          exit=0  test_string_light_moths_config.gd: 255 checks, 0 failed -> PASS
godot          60        test_string_light_moths_controller.gd      exit=0  test_string_light_moths_controller.gd: 63 checks, 0 failed -> PASS
godot          60        test_a7_pins.gd                            exit=0  test_a7_pins.gd: 19 checks, 0 failed -> PASS
godot          60        test_a7_clips_readback.gd                  exit=0  test_a7_clips_readback.gd: 147 checks, 0 failed -> PASS
godot          60        test_a7_state.gd                           exit=0  test_a7_state.gd: 102 checks, 0 failed -> PASS
godot          60        test_a9_pins.gd                            exit=0  test_a9_pins.gd: 11 checks, 0 failed -> PASS
godot          60        test_a9_goap.gd                            exit=0  test_a9_goap.gd: 20 checks, 0 failed -> PASS
godot          60        test_a9_overlay.gd                         exit=0  test_a9_overlay.gd: 9 checks, 0 failed -> PASS
godot          60        test_a10_goap_continue.gd                  exit=0  test_a10_goap_continue.gd: 75 checks, 0 failed -> PASS
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 56 checks, 0 failed -> PASS
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 132 checks, 0 failed -> PASS
godot          60        audit_goap_continue.gd                     exit=0  RESULT: audit_goap_continue.gd: 0 mismatches across straight-vs-continue(b)/(e)
solution       60        check_e1_planner.gd                        exit=0  check_e1_planner.gd: 7 checks, 0 failed -> PASS
starter        60        check_e1_planner.gd                        exit=1  check_e1_planner.gd: 7 checks, 2 failed -> FAIL
solution       60        check_e2_action.gd                         exit=0  check_e2_action.gd: 9 checks, 0 failed -> PASS
starter        60        check_e2_action.gd                         exit=1  check_e2_action.gd: 9 checks, 4 failed -> FAIL
solution       60        check_e3_replan.gd                         exit=0  check_e3_replan.gd: 10 checks, 0 failed -> PASS
starter        60        check_e3_replan.gd                         exit=1  check_e3_replan.gd: 10 checks, 5 failed -> FAIL
solution       60        check_e4_overlay.gd                        exit=0  check_e4_overlay.gd: 10 checks, 0 failed -> PASS
starter        60        check_e4_overlay.gd                        exit=1  check_e4_overlay.gd: 10 checks, 6 failed -> FAIL
error-grep hits (excluding starter logs): 0
overall: PASS
```

`logs/run4-after/SUMMARY.txt` (after the preset, the `project.godot` key, both exports and the reimport):
```
godot          60        test_assets_present.gd                     exit=0  test_assets_present.gd: 70 checks, 0 failed -> PASS
godot          60        test_audio_mix.gd                          exit=0  test_audio_mix.gd: 10 checks, 0 failed -> PASS
godot          realtime  test_sound_triggers.gd                     exit=0  test_sound_triggers.gd: 86 checks, 0 failed -> PASS
godot          realtime  test_loop_logic.gd                         exit=0  test_loop_logic.gd: 36 checks, 0 failed -> PASS
godot          realtime  test_slice_smoke.gd                        exit=0  test_slice_smoke.gd: 13 checks, 0 failed -> PASS
godot          60        check_a3_assets.gd                         exit=0  check_a3_assets.gd: 31 checks, 0 failed -> PASS
godot          60        check_a3_selftest.gd                       exit=0  check_a3_selftest.gd: 17 checks, 0 failed -> PASS
godot          30        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          144       test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_materials.gd                          exit=0  test_materials.gd: 156 checks, 0 failed -> PASS
godot          60        normal_map_check.gd                        exit=0  normal_map_check.gd: 11 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_config.gd              exit=0  test_footstep_scuff_config.gd: 128 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_trigger.gd             exit=0  test_footstep_scuff_trigger.gd: 19 checks, 0 failed -> PASS
godot          60        test_string_light_moths_config.gd          exit=0  test_string_light_moths_config.gd: 255 checks, 0 failed -> PASS
godot          60        test_string_light_moths_controller.gd      exit=0  test_string_light_moths_controller.gd: 63 checks, 0 failed -> PASS
godot          60        test_a7_pins.gd                            exit=0  test_a7_pins.gd: 19 checks, 0 failed -> PASS
godot          60        test_a7_clips_readback.gd                  exit=0  test_a7_clips_readback.gd: 147 checks, 0 failed -> PASS
godot          60        test_a7_state.gd                           exit=0  test_a7_state.gd: 102 checks, 0 failed -> PASS
godot          60        test_a9_pins.gd                            exit=0  test_a9_pins.gd: 11 checks, 0 failed -> PASS
godot          60        test_a9_goap.gd                            exit=0  test_a9_goap.gd: 20 checks, 0 failed -> PASS
godot          60        test_a9_overlay.gd                         exit=0  test_a9_overlay.gd: 9 checks, 0 failed -> PASS
godot          60        test_a10_goap_continue.gd                  exit=0  test_a10_goap_continue.gd: 75 checks, 0 failed -> PASS
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 56 checks, 0 failed -> PASS
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 132 checks, 0 failed -> PASS
godot          60        audit_goap_continue.gd                     exit=0  RESULT: audit_goap_continue.gd: 0 mismatches across straight-vs-continue(b)/(e)
solution       60        check_e1_planner.gd                        exit=0  check_e1_planner.gd: 7 checks, 0 failed -> PASS
starter        60        check_e1_planner.gd                        exit=1  check_e1_planner.gd: 7 checks, 2 failed -> FAIL
solution       60        check_e2_action.gd                         exit=0  check_e2_action.gd: 9 checks, 0 failed -> PASS
starter        60        check_e2_action.gd                         exit=1  check_e2_action.gd: 9 checks, 4 failed -> FAIL
solution       60        check_e3_replan.gd                         exit=0  check_e3_replan.gd: 10 checks, 0 failed -> PASS
starter        60        check_e3_replan.gd                         exit=1  check_e3_replan.gd: 10 checks, 5 failed -> FAIL
solution       60        check_e4_overlay.gd                        exit=0  check_e4_overlay.gd: 10 checks, 0 failed -> PASS
starter        60        check_e4_overlay.gd                        exit=1  check_e4_overlay.gd: 10 checks, 6 failed -> FAIL
error-grep hits (excluding starter logs): 0
overall: PASS
```

**Other ERROR lines in the logs:**
- `ERROR: N resources still in use at exit (run with --verbose for details).` and the matching
  `ERROR: 1 RID allocations of type 'N13RendererDummy15MaterialStorage11DummyShaderE' were leaked at exit.`
  — Godot's own shutdown-cleanup noise on the headless dummy renderer. Present in every A10 run (including
  Run 0, before any A10 code existed); not grepped by `run-test.sh`. Also appears once at the end of the
  export-pack and export-release runs for the same reason.
- `ERROR: Parse JSON failed. Error at line 0: ...` (two lines) — emitted by `JSON.parse_string` on the two
  deliberately-malformed inputs in `test_a10_save.gd`'s corrupt-variant table. Expected.
- During the export-release attempt that failed (before the ETC2 ASTC fix):
  - `ERROR: Cannot export project with preset "macOS" due to configuration errors:
    Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled. Enable it in the Project
    Settings (Rendering > Textures > VRAM Compression > Import ETC2 ASTC).` — means Godot 4.7.2 requires the
    `textures/vram_compression/import_etc2_astc` setting to be true for macOS universal/arm64 exports. Fixed
    by adding the one line to `project.godot` under `[rendering]`.
  - `ERROR: Export: Requested template binary "godot_macos_release.arm64" not found.` — means the installed
    template is universal-only (no arm64-specific binary). Fixed by changing
    `binary_format/architecture` from `"arm64"` to `"universal"` in the preset. The failed attempt did not
    overwrite the previous `build/macos/Vidiyum Mun.zip`.

Both fixes above were made to the preset / `project.godot` only; no game code was touched, and both
`run-all-tests.sh` runs after the fixes exit 0 with the same 37-run PASS as before.

**Real save folder unchanged:** `scripts/run-all-tests.sh` ran with `HOME=../scratch-home`, so every save
redirected into the scratch `user://`. The exports themselves do not write to `user://` (the export plugin
writes the pack and the `.app` into `../build/` only). This session did not access
`~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` — the path is outside the session's allowed
directory (`find` and `ls` were blocked). Shriram can verify independently by comparing
`~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/`'s modified times before and after this run;
no `progress.json` existed there before (run 3b gate finding), and nothing in this run should have created
one.

**What run 4 (and the main session) may rely on (public API only):**
- `godot/export_presets.cfg` defines one preset named `"macOS"`, platform `"macOS"`, that produces
  `../build/macos/Vidiyum Mun.zip` from `--export-release "macOS" "../build/macos/Vidiyum Mun.zip"` and a
  `.pck`-equivalent zip from `--export-pack "macOS" <output.zip>`. The preset ships `data/dialogue.json`
  explicitly (via `include_filter`) and excludes `tests/`, `previews/`, `tools/`, `audit/` and every `*.md`.
- `project.godot` has `textures/vram_compression/import_etc2_astc=true` in `[rendering]`. Opening the editor
  on a different machine will not re-disable it. On a fresh clone, the first import will take a little longer
  because the marble textures are produced in two formats (S3TC for desktop, ETC2 ASTC for mobile/arm macOS).
- `build/` is gitignored; neither the pack nor the release zip is committed.

**What the main session (or Shriram) must verify by launching the app** (headless cannot see the window):
- Unzip `build/macos/Vidiyum Mun.zip` on an Apple Silicon Mac and open `Vidiyum Mun.app`. Right-click →
  Open is likely needed the first time because the bundle is ad-hoc signed, not notarized (CHANGE-BRIEF
  Part D's Gatekeeper risk). The title screen appears with the "New night / Continue / Quit" Buttons,
  focus on New night (no save yet), controls hint beneath, and the warning label hidden.
- New night → the four-panel comic → the 8 PM slice. The slice runs with Forward+ on Metal. Hari walks and
  can talk; dialogue is read from the baked-in `res://data/dialogue.json` — the include filter is what put
  it into the pack, so missing dialogue means the filter didn't survive an edit.
- Pause (Esc or P) opens the pause menu with three Buttons and focus on Resume; the music muffles. Quit to
  title returns to the title with a Continue button if a save was written mid-night.
- Reach a safe dawn (hold T) to write `completed: true` to `user://progress.json`; Continue then reads as
  "Replay from the last night".
- Confirm the exported `.pck` sees `data/dialogue.json` by looking for the first clue line when Hari answers
  Amma's call.
- Independently SHA-256 both zips:
  `shasum -a 256 "build/macos/Vidiyum Mun.zip" "build/pack/game.zip"` — I was blocked from running those
  commands here.

**What is unverified in this run:**
- The exported `.app` has not been launched. CHANGE-BRIEF Part D's "export-ready" target explicitly separates
  "exported" from "verified": every item under "What the main session must verify by launching the app"
  above is still unconfirmed.
- Gatekeeper behaviour on first launch (ad-hoc signed, not notarized) is not probed headless.
- No second-Mac verification was done. CHANGE-BRIEF Part D states this may not happen and to report actual
  results — see Shriram's own text.
- The requested architecture was `arm64`; what shipped is `universal` because the installed template is
  universal-only. An Apple Silicon Mac runs the arm64 slice of a universal binary, but a true arm64-only
  binary would be smaller (the current 170,963,648-byte executable contains both slices). An Intel Mac can
  also launch it, which was not part of the brief.
- The CHANGE-BRIEF said Apple silicon templates were installed; the archive actually contains a universal
  template. Nothing in the brief or Part F said otherwise; the first time this was checked is right now.
- `test_sound_triggers.gd` is a wall-clock suite and may occasionally need a rerun (A2 limitation; not
  touched this run).
- Headless draws nothing: the visuals the run 2/3 handoffs listed under "What is unverified" remain
  unverified until a human playtest.

## Gate after run 3b (main session, 2026-12-19)

- **Result event:** `success`, 68 turns, 767 s. One denial, a `sed -n` read. Excerpt:
  `evidence/a10/sessions/session-3b-excerpt.md`.
- **Import:** exited 0. It generated `audit_goap_continue.gd.uid` and `test_a10_goap_continue.gd.uid`, committed.
- **Rerun** (`logs/run3-gate`): 37 runs, overall PASS. `test_a10_save` 132/132, `test_a10_goap_continue` 75/75,
  `test_a10_menus` 56/56. The audit reports 0 mismatches across (b) and (e), and prints (c) and (d).
- **Real save folder:** untouched. `logs/` kept its modified time and there is no `progress.json`.
- **Correction of the main session's own note:** the "Gate after run 3" note below says scenarios (c) and (d) weren't
  done. That was wrong. They are in run 3's commit `3c2ab3f` (19 matching lines in the file), and run 3b says so
  correctly.

## Run 3 — GOAP in the finished game (runs 3 and 3b, 2026-12-19)

Implements CHANGE-BRIEF Part H run 3 and its gate findings: the audit for §1 decision 4 / Part F prediction 1, the
regression test that pins the straight-vs-continue equality, the three gate findings on top of run 3's own work, and
CHANGE-BRIEF Revision 2 (a note the previous Part C draft missed). Run 3 itself (one `claude -p` session) hit
`--max-turns` after writing the audit, the base test, and the Esc-clears-save fix in `intro.gd`; it did not rewrite
HANDOFF. Run 3b (this session) picked up the three items the main-session gate found after run 3 and did them
test-first. No game code was touched beyond progress_store.gd and controls.gd.

**Files changed by run 3** (already in the working tree at run 3b start; from the `3c2ab3f` commit):
- `godot/scenes/intro.gd`: Esc on the title is a no-op (no auto-start, no save clear). In panels/outro Esc still
  skips to the slice. Regression test in `test_a10_menus.gd` (`_title_esc_does_not_clear_save`, seen failing first
  with "Esc deleted the save (status: missing, 0 bytes)" before the fix).
- `godot/tests/audit_goap_continue.gd`: evidence-only `SceneTree` script driving the real LoopState through `test_setup`,
  `test_advance_to`, `finish_overhearing`, `ask_about_selvam`, `start_loop` and `continue_saved`, with scenarios (a)
  straight, (b) continue-from-loop-1-save, (c) saved loop 2 with KNOW_KEYS missing, (d) past-midnight quit-to-title then
  continue. Fields compared at 8 PM, midnight, the line after 1:40, and dawn; 0 mismatches between (a) and (b).
- `godot/tests/test_a10_goap_continue.gd`: 71 checks pinning the straight-vs-continue equality for every GOAP and
  LoopState field, the loop-2 signal order, no-double-fire, and the real `progress.json` never being touched.
- `scripts/run-all-tests.sh`: picks up `godot/tests/audit_*.gd` the same way it picks up `test_a10_*.gd`.

**Files changed by run 3b:**
- `godot/logic/progress_store.gd`: CHANGE-BRIEF Revision 2. A new `NOTE_IDS` constant adds `KEYS_WITH_MANI` to the
  set of ids allowed in `notes`. `_notes_array` filters against `NOTE_IDS` (not `CLUE_IDS`), and `_validate_v1`
  checks notes against `NOTE_IDS` too. `knowledge` is unchanged (still exactly `KNOW_SELVAM` and `KNOW_KEYS`), the
  version stays 1, and every other Part C rule stands (atomic write, newer locks, corrupt renamed).
- `godot/autoload/controls.gd`: the pause action now requires `ls.running` in addition to `not ls.is_ended()`, so Esc
  or P on the title (where no pause menu lives) leaves the tree un-paused.
- `godot/tests/audit_goap_continue.gd`: new scenario (e) added below (c)/(d).
- `godot/tests/test_a10_save.gd`: two new sub-tests (10 checks total) covering the KEYS_WITH_MANI round-trip.
- `godot/tests/test_a10_goap_continue.gd`: `_notes_keys_with_mani_round_trip()` added (4 new checks).
- `godot/tests/test_a10_menus.gd`: `_title_esc_does_not_clear_save` adjusted to pin "Esc on title does not pause".

**Audit finding (one sentence):** when a night is continued from a save written during the ask or at the safe dawn
of loop 2, Advay's beliefs, plan, goal, step, `departure_committed`, the keys, the loop-2 signal order and the dawn
outcome all match a straight-through run — and, now that the store allows `KEYS_WITH_MANI` in `notes` (Revision 2),
Hari's "keys with Mani" phone note also survives the round trip.

**Audit summary table** (every scenario's one-line verdict):

| Scenario | What it does | Finding |
|---|---|---|
| (b) continue from loop-1's crash save | save hooks fired during loop 1, relaunch, `continue_saved()` | 0 mismatches vs straight at 8 PM, midnight, 1:40, dawn, including the loop-2 signal list `[keys_exchanged car->manikandan, clue_saved KEYS_WITH_MANI, advay_arrived false, safe_dawn]` |
| (c) saved loop 2 with KNOW_KEYS missing | hand-crafted file, `continue_saved()`, loop 2 with ask | `ask_about_selvam()` returns false (needs both clues); Advay takes the keys at 1:40; dawn crashes. Signals `[advay_arrived true, keys_exchanged car->advay, clue_saved KNOW_KEYS, dawn_crash]`. |
| (d) past-midnight quit-to-title then continue | continue, advance to 1:00 (Advay planned), simulate quit, continue again | `(d) state matches fresh continue(b) == true` at every moment. |
| (e) save written during loop 2 (after the ask) | run-3b scenario; relaunch from the save the ask hook wrote; compare `notes` | After Revision 2 fix: notes round-trip `["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"]`. Before the fix, the file dropped `KEYS_WITH_MANI` silently. |

**What run 4 inherited (public API only; still true after this run):**
- `progress_store.gd` accepts `KEYS_WITH_MANI` in `notes` (Revision 2); `knowledge` is unchanged.
- `LoopState.continue_saved()`, `LoopState.continuable_loop()`, `LoopState.can_continue()`,
  `LoopState.continuable_completed()`, `LoopState.refresh_progress()` behave as described above.
- `controls.gd` toggles pause only while `LoopState.running` is true.
- The audit script `godot/tests/audit_goap_continue.gd` is evidence (exit 0); it never asserts and never fails the
  suite.

## Run 2 — menus (2026-12-19, runs 2 and 2b of Part H, on top of Run 1)

Implements CHANGE-BRIEF §1 decision 3 and Part H run 2: the title menu (New night / Continue / Quit) and the pause
menu (Resume / Restart night / Quit to title), the three Run 1 gate findings, and the A8 pitch's on-screen controls
hint.

**Files changed by run 2 (game code):**
- `godot/autoload/loop_state.gd`: new `pause_changed(paused)` signal and `set_paused(bool)` setter;
  `restart_current_loop()` and `continuable_completed()` added.
- `godot/scenes/intro.gd`: title phase carries real `Button` controls (New night / Continue / Quit) in a
  `VBoxContainer` with focus on Continue (if any) else New night, a `WarningLabel` for corrupt/newer/unwritable,
  and a `ControlsLabel` listing the play keys from the action names.
- `godot/ui/pause_menu.gd` (new): Control-based pause menu with Resume / Restart night / Quit to title Buttons,
  `accessibility_name`, focus on Resume.
- `godot/ui/screen_cards.gd`: the drawn PAUSED overlay was removed.
- `godot/autoload/controls.gd`: pause toggle now goes through `LoopState.set_paused(...)`.
- `godot/logic/progress_store.gd`: `save()` sets `last_status = "unwritable"` and sticky
  `unwritable_warned = true` on failure.
- `godot/scenes/slice.gd`: adds the pause menu to `$HUD` and only calls `LoopState.begin_slice()` when
  `not LoopState.running`.

**Files changed by run 2b:** `godot/tests/test_a10_menus.gd` rewritten against the SceneTree harness API.

## Run 1 — persistence (2026-12-19, run 1 of Part H, on top of Run 0)

Implements CHANGE-BRIEF Part C save rules. No menus, no audit, no export yet.

**Files changed:**
- Added `godot/logic/progress_store.gd` (RefCounted): the whole store. Injectable `path`; `load_progress()`
  returns `{"status": String, "data": Dictionary}`, `save(data)` returns the status; atomic writes via
  `DirAccess.rename_absolute`; corrupt files are renamed, newer files lock saves.
- Edited `godot/autoload/loop_state.gd`: `var progress`, `var completed`, save hooks in `start_loop`,
  `_save_note` and `_dawn`'s safe branch, and the title API (`start_new_night`, `continue_saved`,
  `refresh_progress`, `can_continue`, `continuable_loop`).
- Edited `godot/scenes/intro.gd`: sets the real save path from the title.
- Added `godot/tests/test_a10_save.gd` (122 checks initially, later 132).

## Run 0 — baseline (main session, 2026-12-19)

**Files added:**
- `scripts/run-all-tests.sh`: runs every documented check through `scripts/run-test.sh`, with `HOME` set to
  `../scratch-home`. Picks up any `godot/tests/test_a10_*.gd` and `godot/tests/audit_*.gd` automatically.
- `HANDOFF.md`, `prompts/a10/run-{1..4}-*.txt`, `prompts/walker/zelda-gdd.md`.

**Baseline result** (`logs/a10-baseline/SUMMARY.txt`): 34 runs, overall PASS. The error-grep hits (excluding
starter logs) were 0.
