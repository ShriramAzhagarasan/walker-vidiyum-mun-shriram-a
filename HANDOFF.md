# HANDOFF

*Rewritten at the end of every A10 build run (CHANGE-BRIEF Part H). The next run starts by reading this and
rerunning every test listed under "Tests to rerun". The previous runs' handoffs are in git history.*

## Gate after run 1 (main session, 2026-12-19)

- **Final result events:** the session's first result event was `error_max_turns` (61 turns, 721 s). The session then
  resumed three times, woken by its own background test runs, and ended `success`. Permission denials: none. The CLI
  reported its model as `claude-opus-4-7[1m]`. Excerpt: `evidence/a10/sessions/session-1-excerpt.md`.
- **Import:** `godot --headless --path godot --import` (HOME=scratch) exited 0 with no script errors. It generated the
  13 missing `.uid` files, which are committed with this gate (CHANGE-BRIEF Part F, prediction 3).
- **Rerun:** `./scripts/run-all-tests.sh logs/run1-gate` gave 35 runs, overall PASS, and `test_a10_save` 122/122.
- **Real save:** `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` was untouched. `logs/` kept the same
  modified time before and after, and there is no `progress.json`. The scratch `user://` has no `progress.json` either,
  so no existing suite saved.
- **For run 2 (found in review, not yet fixed):**
  1. `slice.gd:78` calls `LoopState.begin_slice()` whenever the slice loads, and `start_loop()` now saves. Once the
     title has set the real path, every launch would therefore write loop 1 over the progress file, and Continue would
     be overwritten by the slice. Run 2 must start the night from the title's choice (`start_new_night()` or
     `continue_saved()`) and make the slice not restart a night that's already running.
  2. `progress.save()` returns `"unwritable"` but doesn't set `last_status`. The title has no way to show Part C's
     unwritable warning, so run 2 should expose it.
  3. `controls.gd:29` also calls `begin_slice()` (R on the end card). Decide whether that's a new night, which clears
     the save, and say so.

## Run 1 — persistence (2026-12-19, run 1 of Part H, on top of Run 0)

Implements CHANGE-BRIEF Part C save rules. No menus, no audit, no export yet (those are runs 2–4).

**Files changed:**
- Added `godot/logic/progress_store.gd` (RefCounted): the whole store. Injectable `path` (default `""`:
  no I/O). `load_progress()` returns `{"status": String, "data": Dictionary}`, status in
  `{missing, ok, corrupt, newer, unwritable}`; data valid only when `status == "ok"`. `save(data)` returns the
  same status strings. `clear()` removes the file. Reads `version` before anything else; validates the whole
  file before returning data. A `newer` file sets `save_locked = true` for the session (every subsequent
  `save` / `clear` returns `"newer"` without touching disk). A `corrupt` file is renamed to
  `progress.corrupt.json` before the next save or clear. Writes are atomic: `progress.json.tmp` then
  `DirAccess.rename_absolute` over `progress.json`; any step failing leaves the old file intact.
- Edited `godot/autoload/loop_state.gd`:
  - `var progress := preload("res://logic/progress_store.gd").new()` (owned like `advay_ai`, no new autoload).
  - `var completed := false` (persists across loops; true once `safe_dawn` is reached).
  - Save calls added in `start_loop`, `_save_note`, and `_dawn`'s safe branch (only these three events).
  - `begin_slice()` now also sets `completed = false`.
  - New API: `start_new_night()`, `continue_saved() -> bool`, `refresh_progress()`, `can_continue() -> bool`,
    `continuable_loop() -> int` (returns `-1` when no continuable save).
- Edited `godot/scenes/intro.gd`: in `_ready()`, sets `LoopState.progress.path = "user://progress.json"`
  once and calls `LoopState.refresh_progress()`. The slice scene, `test_slice_smoke.gd` and the other tests
  that load `slice.tscn` directly never set the path, so they keep the store's empty default and never
  touch disk. The title's existing start still goes straight to the slice, which still calls `begin_slice()`
  (a fresh loop 1) — run 1 only adds the write-through, not a Continue button.
- Added `godot/tests/test_a10_save.gd` (`extends harness.gd`, frame counts only, 122 checks): round trip;
  missing + empty default path; 17 corrupt variants (not JSON, array, null, missing version, non-int /
  fractional version, loop out of range / 0 / non-int, unknown clue in knowledge or notes, duplicate note,
  wrong-type completed / knowledge / notes, knowledge missing a key, bools stored as ints); corrupt
  rename on the next save; newer locks saves for the whole session, from a fresh-store load too; unwritable
  (a path whose parent directory can't exist); no `.tmp` left after a good save; a failed write (a directory
  placed at the `.tmp` path) leaves the old file intact; LoopState's title API (`can_continue`,
  `continuable_loop`, `continue_saved`, `start_new_night`); save-on-event hooks through a scripted full
  night with a crash and a safe dawn; the default empty path writes nothing during a full scripted loop,
  crash and clue (and `user://progress.json` is not created from such a test session).
- Every test uses its own path under `user://a10_test/<name>/progress.json` and removes it at the end.

**Tests to rerun** (one command; the runner itself is unchanged from Run 0):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** (`logs/run1-after3/SUMMARY.txt`, ~3 min): 34 runs, overall **PASS**. Every game suite
passes with its expected check count (added: `test_a10_save` 122/122). The 4 solution checks pass and the 4
starter checks fail on assertions. Error-grep hits (excluding starter logs): 0.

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
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 122 checks, 0 failed -> PASS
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

**Non-fatal ERROR lines in the logs:** every test log that uses an isolated scene node tree ends with
`ERROR: N resources still in use at exit (run with --verbose for details).` (and a matching leaked-ObjectDB
warning). These are Godot's own shutdown-cleanup noise, were present in Run 0 (`logs/a10-baseline`) before
any A10 code existed, and do not change the suite's result. They are not grepped by `run-test.sh`.

**One flake observed and explained:** on the first attempt (`logs/run1-after2`) the wall-clock test
`test_sound_triggers.gd` failed one check in its "muted" iteration (observed `IDLE` where the test expects
`OVERHEAR` one frame after a `KEY_E` press). `test_sound_triggers` is a `realtime` suite — `run-test.sh`
intentionally omits `--fixed-fps`, so a frame-length jitter can push the state update one frame late. The
rerun (`logs/run1-after3`, same code) was 86/86 PASS. Nothing in this run touches SoundBank, Story,
Controls, timings, physics, or fixed-fps handling; the flake is wall-clock sensitivity, not a regression.

**What run 2 may rely on (public API only):**
- `LoopState.progress` — the shared `progress_store.gd` RefCounted. Fields readable by UI:
  - `path: String` — set once from the title scene to `"user://progress.json"`; `""` means the store is
    inert (default for tests and non-title scenes).
  - `last_status: String ∈ {"missing", "ok", "corrupt", "newer"}` — set by the most recent `load_progress()`.
  - `save_locked: bool` — true once a `newer` file has been read in this session; stays true for the whole
    session, so the newer file is never overwritten.
- `LoopState.refresh_progress()` — call from the title's `_ready()` and whenever the title is re-entered.
  Reads the file, updates `last_status` and the Continue-button state.
- `LoopState.can_continue() -> bool` — whether the title should show a Continue button.
- `LoopState.continuable_loop() -> int` — the saved loop (1..99), or `-1` when no continuable save.
- `LoopState.start_new_night() -> void` — the "New night" button: clears knowledge/notes/completed, clears
  the save file (unless locked), starts loop 1 at 8 PM and writes loop 1 to disk.
- `LoopState.continue_saved() -> bool` — the "Continue" button: loads the save, restores knowledge, notes
  and `completed`, and starts the saved loop at 8 PM. Returns false (and changes nothing) on
  missing / corrupt / newer.
- `LoopState.completed: bool` — read-only for UI; written to disk as part of each save.
- Save hooks (automatic; the UI never calls `progress.save` itself): on every `start_loop(...)`, on every
  `_save_note(id)` for a new clue, and once in `_dawn()`'s safe branch (`completed: true`).

**What is unverified in this run:**
- No menu is in place yet: the title still falls straight into `begin_slice()`, so there is still no
  observed "Continue" button press, only the API that run 2 will wire up.
- The exported build has not been produced or launched; nothing checks the preset or its file inclusions
  yet (that is run 4).
- Advay's beliefs / plan after `continue_saved()` are not yet asserted against the "would a continued
  night diverge from a fresh one" audit question (that is run 3).
- The file `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/progress.json` (Shriram's real
  save, redirected to `../scratch-home` for this run) was not created at any point: with
  `HOME=$(pwd)/../scratch-home`, `user://` maps into `scratch-home/...`. The empty-default-path test also
  checks that `user://progress.json` itself is not created during a test session that never sets the path.
- The flake above means `test_sound_triggers.gd` may occasionally need a rerun under realtime wall-clock
  (unchanged A2 limitation, documented in README).

## Run 0 — baseline (main session, 2026-12-19, at `93e6a8d` + its commit)

**Files added:**
- `scripts/run-all-tests.sh`: runs every documented check through `scripts/run-test.sh` in its time mode,
  with `HOME` set to `../scratch-home`. It writes `SUMMARY.txt` and exits 1 on any failure or error-grep
  hit. It picks up any `godot/tests/test_a10_*.gd` automatically. Starter checks must fail.
- `HANDOFF.md`;
- `prompts/a10/run-{1..4}-*.txt`: the prompts for runs 1–4;
- `prompts/walker/zelda-gdd.md`: the public Walker GDD prompt, MIT, `nikbearbrown/walker@1468f110c38c`.

**Tests to rerun** (one command):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** (`logs/a10-baseline/SUMMARY.txt`, 3 min 10 s): 34 runs. Every game suite passes with its
A9 count; the 4 solution checks pass and the 4 starter checks fail on assertions. Error-grep hits
(excluding starter logs): 0. Overall: PASS.

| Suite | Checks |
|---|---|
| test_assets_present | 70 |
| test_audio_mix | 10 |
| test_sound_triggers (realtime) | 86 |
| test_loop_logic (realtime) | 36 |
| test_slice_smoke (realtime) | 13 |
| check_a3_assets | 31 |
| check_a3_selftest | 17 |
| test_night_skip (30, 60 and 144 fps) | 33 each |
| test_materials | 156 |
| normal_map_check | 11 |
| test_footstep_scuff_config | 128 |
| test_footstep_scuff_trigger | 19 |
| test_string_light_moths_config | 255 |
| test_string_light_moths_controller | 63 |
| test_a7_pins | 19 |
| test_a7_clips_readback | 147 |
| test_a7_state | 102 |
| test_a9_pins | 11 |
| test_a9_goap | 20 |
| test_a9_overlay | 9 |
| teach/solution E1–E4 | 7, 9, 10, 10 (all pass) |
| teach/starter E1–E4 | 2, 4, 5, 6 failed (as required) |

**What run 1 may rely on:**
- `HOME` redirection moves `user://` on this Mac (CHANGE-BRIEF §0). During this run the real
  `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` wasn't touched: its `logs/` kept a 14:58
  modified time, from before the run.
- The scratch folder now holds `app_userdata/Vidiyum Mun`, `GOAP for Advay (solution)` and
  `GOAP for Advay (starter)`.
- No `progress.json` exists in the real folder (checked before the run).

**Unverified:** nothing about saving exists yet.
