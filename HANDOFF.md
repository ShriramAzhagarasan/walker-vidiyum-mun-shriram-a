# HANDOFF

*Rewritten at the end of every A10 build run (CHANGE-BRIEF Part H). The next run starts by reading this and
rerunning every test listed under "Tests to rerun". The previous runs' handoffs are in git history.*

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
  Failing lines seen first (before the fix):
  - `test_a10_save.gd`:
    - `[FAIL] notes-km: notes round-trip includes KEYS_WITH_MANI   ["KNOW_SELVAM", "KNOW_KEYS"]`
    - `[FAIL] notes-km: hand-crafted file with KEYS_WITH_MANI is ok   corrupt`
    - `[FAIL] km-hook: file notes include KEYS_WITH_MANI   []`
  - `test_a10_goap_continue.gd`:
    - `[FAIL] rev2: reloaded notes include KEYS_WITH_MANI   []`
- `godot/autoload/controls.gd`: the pause action now requires `ls.running` in addition to `not ls.is_ended()`, so Esc
  or P on the title (where no pause menu lives) leaves the tree un-paused. Slice pause unchanged — `begin_slice()` /
  `start_new_night()` / `continue_saved()` set `running = true` before the slice can receive input, and `Quit to title`
  sets it back to false. Failing line seen first:
  - `test_a10_menus.gd`: `[FAIL] esc/title: Esc on title did not pause the tree (no pause menu on title)   true`
- `godot/tests/audit_goap_continue.gd`: new scenario (e) added below (c)/(d). `_play_continue_e()` plays a straight
  loop 1 to crash, bridges to loop 2, fires the ask (which triggers `_save_progress()`), then simulates a relaunch
  and calls `continue_saved()`. The audit compares the in-memory `notes` after continue to the straight run's
  in-memory `notes` at the same moment. Before the Revision 2 fix: 1 mismatch ("notes after reload match straight
  notes != `["KNOW_SELVAM", "KNOW_KEYS"]` | `["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"]`"). After the fix: 0
  mismatches. Scenarios (c) and (d) were committed by run 3 and still read correctly; (c) prints `ask_about_selvam()
  return = false` and the loop-2 signal list; (d) asserts `(d) state matches fresh continue(b) == true`.
- `godot/tests/test_a10_save.gd`: two new sub-tests (10 checks total). `_notes_keys_with_mani_round_trip` saves a dict
  with `notes` holding all three ids, reloads, checks that `status == "ok"` and the reloaded notes array equals the
  input. It also writes a hand-crafted file containing only `KEYS_WITH_MANI` and checks that it loads as `ok`.
  `_save_after_ask_keeps_keys_with_mani` points `LoopState.progress` at an injected path, calls `test_setup(2, ...)`
  then `ask_about_selvam()`, and checks that the file the hook wrote has `KEYS_WITH_MANI` in notes. No existing
  assertion is weakened — the earlier "unknown_clue_in_notes" corrupt variant still uses `"UNKNOWN"`, which is still
  rejected; no existing test asserted that `KEYS_WITH_MANI` is invalid, so nothing is edited.
- `godot/tests/test_a10_goap_continue.gd`: `_notes_keys_with_mani_round_trip()` added (4 new checks). It calls
  `test_setup(2, {both clues})`, advances to 1:30, calls `ask_about_selvam()` (fires the save), then simulates a
  relaunch (`_reset_state(PATH)`), calls `continue_saved()` and checks `ls.notes.has("KEYS_WITH_MANI")`. The 71 run-3
  checks still pass; the suite is now 75.
- `godot/tests/test_a10_menus.gd`: `_title_esc_does_not_clear_save` now ends with `check("esc/title: Esc on title did
  not pause the tree (no pause menu on title)", not paused, paused)` instead of the `paused = false` cleanup line.
  No other assertion is changed.

**Tests to rerun** (one command; the runner itself is unchanged):
```bash
./scripts/run-all-tests.sh logs/<run-name>
# single test or audit (runner picks up godot/tests/test_a10_*.gd and godot/tests/audit_*.gd):
./scripts/run-all-tests.sh logs/<run-name> audit_goap_continue.gd
```

**Real results** (`logs/run3b-after/SUMMARY.txt`, ~3 min 30 s): 36 runs, overall **PASS**. Every game suite passes
with its expected check count: `test_a10_menus` 56/56, `test_a10_save` 132/132, `test_a10_goap_continue` 75/75, and
`audit_goap_continue` reports `0 mismatches across straight-vs-continue(b)/(e)`. The 4 solution checks pass and the
4 starter checks fail on assertions. Error-grep hits (excluding starter logs): 0.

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

**Audit finding (one sentence):** when a night is continued from a save written during the ask or at the safe dawn
of loop 2, Advay's beliefs, plan, goal, step, `departure_committed`, the keys, the loop-2 signal order and the dawn
outcome all match a straight-through run — and, now that the store allows `KEYS_WITH_MANI` in `notes` (Revision 2),
Hari's "keys with Mani" phone note also survives the round trip.

**Audit summary table** (every scenario's one-line verdict, from
`logs/run3b-after/godot_audit_goap_continue_60fps.log`):

| Scenario | What it does | Finding |
|---|---|---|
| (b) continue from loop-1's crash save | save hooks fired during loop 1, relaunch, `continue_saved()` | 0 mismatches vs straight at 8 PM, midnight, 1:40, dawn, including the loop-2 signal list `[keys_exchanged car->manikandan, clue_saved KEYS_WITH_MANI, advay_arrived false, safe_dawn]` |
| (c) saved loop 2 with KNOW_KEYS missing | hand-crafted file, `continue_saved()`, loop 2 with ask | `ask_about_selvam()` returns false (needs both clues); Advay takes the keys at 1:40; dawn crashes. Signals `[advay_arrived true, keys_exchanged car->advay, clue_saved KNOW_KEYS, dawn_crash]`. |
| (d) past-midnight quit-to-title then continue | continue, advance to 1:00 (Advay planned), simulate quit, continue again | `(d) state matches fresh continue(b) == true` at every moment. |
| (e) save written during loop 2 (after the ask) | run-3b scenario; relaunch from the save the ask hook wrote; compare `notes` | After Revision 2 fix: notes round-trip `["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"]`. Before the fix, the file dropped `KEYS_WITH_MANI` silently. |

**Other ERROR lines in the logs:**
- `ERROR: N resources still in use at exit (run with --verbose for details).` and the matching
  `ERROR: 1 RID allocations of type 'N13RendererDummy15MaterialStorage11DummyShaderE' were leaked at exit.` —
  Godot's own shutdown-cleanup noise on the headless dummy renderer. Present in every A10 run (including Run 0,
  before any A10 code existed); not grepped by `run-test.sh`.
- `ERROR: Parse JSON failed. Error at line 0: ...` (two lines) — emitted by `JSON.parse_string` on the two
  deliberately-malformed inputs (`"garbage not json"` / `"not json at all"`) in `test_a10_save.gd`'s corrupt-variant
  table. Expected.

**What run 4 may rely on (public API only):**
- `progress_store.gd` accepts `KEYS_WITH_MANI` in `notes` (Revision 2); `knowledge` is unchanged. The save version
  stays `1` — no migration is needed because no file with this note can have been written before the fix (the old
  store dropped it on save).
- `LoopState.continue_saved()`, `LoopState.continuable_loop()`, `LoopState.can_continue()`,
  `LoopState.continuable_completed()`, `LoopState.refresh_progress()` behave exactly as described in the run 2
  handoff; no change in this run.
- `controls.gd` toggles pause only while `LoopState.running` is true. So export tests that launch into the title and
  press Esc see the title, not the pause overlay. Nothing about the pause menu changes: the slice sets
  `running = true`, Esc or P paints the pause menu, Resume / Restart / Quit to title work as before.
- The audit script `godot/tests/audit_goap_continue.gd` is evidence (exit 0); it never asserts and never fails the
  suite. Rerun it after an export to capture a fresh table.

**What is unverified in this run:**
- The exported build (`.pck` and `.app`) has not been produced or launched; nothing about the export preset,
  dialogue inclusion or Gatekeeper is probed (that is run 4).
- `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/progress.json` was not created at any point: the
  runner sets `HOME=../scratch-home`, so every save goes under the scratch folder. The `test_a10_goap_continue`
  suite also asserts `user://progress.json` never appears inside the scratch `user://` from the test session.
- Headless draws nothing: the visuals listed under "What is unverified" in the run 2 handoff (title focus ring,
  Continue text, pause overlay, controls hint) remain unverified until a human playtest. The pause-menu
  accessibility names are asserted; VoiceOver readout isn't observable here.
- `test_sound_triggers.gd` is a wall-clock suite and may occasionally need a rerun (A2 limitation; not touched this
  run).

## Gate after runs 2 and 2b (main session, 2026-12-19)

- **Result events:** run 2 was a single `error_max_turns` (61 turns) with four denials, all for `HOME=`-prefixed test
  commands. Run 2b ended `success` (43 turns), with no denials. Excerpts are in `evidence/a10/sessions/`.
- **Import:** exited 0. It generated `test_a10_menus.gd.uid` and `pause_menu.gd.uid`, which are committed.
- **Rerun:** `logs/run2-gate` gave 36 runs, overall PASS, with `test_a10_menus` 49/49 and `test_a10_save` 122/122.
- **Real save untouched:** `logs/` kept the same modified time and there is no `progress.json`. The scratch `user://`
  has no `progress.json` either.
- **Correction to the run 2 notes below:** `LoopState.pause_changed` and `set_paused()` already existed before A10
  (`loop_state.gd:16,94`). Run 2 routed the pause toggle and the menu through them; it didn't add them.
- **For run 3 (found in review, not fixed):** Esc on the title calls `_on_new_night_pressed()` (`intro.gd:70-73`),
  which **clears the save**. A player with progress who presses Esc, a natural "back" key, loses it without choosing
  New night, and no test covers it. Esc on the title must not clear or overwrite a continuable save. Keep Esc as "skip
  the comic" only once New night has been chosen. Add a regression test that fails before the fix.

## Run 2 — menus (2026-12-19, runs 2 and 2b of Part H, on top of Run 1)

Implements CHANGE-BRIEF §1 decision 3 and Part H run 2: the title menu (New night / Continue / Quit) and the pause
menu (Resume / Restart night / Quit to title), the three Run 1 gate findings, and the A8 pitch's on-screen controls
hint. Run 2 (one `claude -p` session) made the game-code changes but hit `--max-turns` before `test_a10_menus.gd`
parsed or `HANDOFF.md` was rewritten. Run 2b (this session) fixed the test and finished the handoff; no game code
was changed.

**Files changed by run 2 (game code, already in the working tree at run 2b start):**
- `godot/autoload/loop_state.gd`: new `pause_changed(paused)` signal and `set_paused(bool)` setter — the pause menu
  and `screen_cards.set_paused` listen to the signal so pause-visible state is a single source of truth.
  `restart_current_loop()` added for the pause menu's "Restart night" (same `loop_index`, clock back to 8 PM).
  `continuable_completed()` added so the title can show "Replay from the last night".
- `godot/scenes/intro.gd`: title phase now carries real `Button` controls (New night / Continue / Quit) in a
  `VBoxContainer` named `MenuBox`, built in code and `add_child`ed to the Control. Focus is grabbed through
  `grab_focus.call_deferred()` on Continue (if a continuable save is read) else on New night. Continue is hidden
  when no save can be continued; its text names the loop ("Continue — night N") or, after `completed`, reads
  "Replay from the last night". A `WarningLabel` shows the store's corrupt / newer / unwritable text (Part C).
  A `ControlsLabel` lists the play keys, read from the same action names `input_setup.gd` defines, so the hint
  stays in sync with the bindings. The motion comic and its look are unchanged: "New night" clears the save (if
  not locked) and plays the panels; "Continue" calls `LoopState.continue_saved()` and skips straight to the slice;
  "Quit" calls `get_tree().quit()`. Every Button has `accessibility_name` and `accessibility_description`.
- `godot/ui/pause_menu.gd` (new): Control-based pause menu, `process_mode = ALWAYS`, hidden until
  `LoopState.pause_changed(true)` fires, then `visible = true` and `resume_button.grab_focus.call_deferred()`.
  Three Buttons (Resume / Restart night / Quit to title) with `accessibility_name` and
  `accessibility_description`, explicit `focus_neighbor_top/bottom`, and a music/sfx/fast-forward/resume hint
  Label. Added to the slice's `$HUD` by `slice.gd` so no scene edits are required.
- `godot/ui/screen_cards.gd`: the drawn "PAUSED" overlay is gone (the real pause menu replaces it). `set_paused`
  still freezes caption processing so lines don't tick while paused; `_draw` no longer paints the overlay.
- `godot/autoload/controls.gd`: pause toggle now goes through `LoopState.set_paused(...)` (so `pause_changed`
  fires once); R on the end card calls `LoopState.start_new_night()` — an explicit "new night" that clears the
  save and starts loop 1 (gate finding 3).
- `godot/logic/progress_store.gd`: `save()` now sets `last_status = "unwritable"` and a sticky
  `unwritable_warned = true` on any failure, so the title can show Part C's unwritable warning (gate finding 2).
- `godot/scenes/slice.gd`: adds the pause menu to `$HUD` and only calls `LoopState.begin_slice()` when
  `not LoopState.running` — the title's `start_new_night()` or `continue_saved()` already left `running = true`,
  so `slice.gd` no longer restarts (and overwrites) a night the title just started (gate finding 1).

**Files changed by run 2b:**
- `godot/tests/test_a10_menus.gd`: the harness extends `SceneTree`, so Node methods `get_tree()` / `get_viewport()`
  are undefined on `self`. Rewrote the test to use the SceneTree's own API: `root.gui_get_focus_owner()` (root is
  the `Window` that owns GUI focus), `paused` and `current_scene` as properties on `self`, and
  `change_scene_to_file(...)` as a SceneTree method. Also `is_equal_approx(ls.clock_minutes, float(ls.NIGHT_START))`
  to keep the compare in float space (`NIGHT_START` is `int`). No assertion was weakened, deleted or widened.
- `HANDOFF.md`: this section.

**Tests to rerun** (one command; the runner itself is unchanged):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** (`logs/run2b-after/SUMMARY.txt`, ~3 min 20 s): 35 runs, overall **PASS**. Every game suite passes
with its expected check count, including the new `test_a10_menus` (49 checks). The 4 solution checks pass and the
4 starter checks fail on assertions. Error-grep hits (SCRIPT/SHADER/Failed-loading, excluding starter logs): 0.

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
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 49 checks, 0 failed -> PASS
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

**Other ERROR lines in the logs:**
- `ERROR: N resources still in use at exit (run with --verbose for details).` and the matching
  `ERROR: 1 RID allocations of type 'N13RendererDummy15MaterialStorage11DummyShaderE' were leaked at exit.` —
  Godot's own shutdown-cleanup noise on the headless dummy renderer. Present in every A10 run (including the Run 0
  baseline, before any A10 code existed); not grepped by `run-test.sh`.
- `ERROR: Parse JSON failed. Error at line 0: ...` (two lines) — emitted by `JSON.parse_string` on the two
  deliberately-malformed inputs (`"garbage"` / `not json`) in `test_a10_save.gd`'s corrupt-variant table. Expected.

**What run 3 may rely on (public API only):**
- Title menu, all built in code as children of `intro.tscn`'s Control:
  - `MenuBox` (VBoxContainer): child 0 is the "New night" Button, child 1 "Continue", child 2 "Quit"; every Button
    has a non-empty `accessibility_name`.
  - `WarningLabel`: shows "Saved progress couldn't be read, starting fresh.", "Progress was saved by a newer
    version. Saving is disabled for this session.", or "Progress couldn't be saved." when the corresponding store
    state holds; hidden otherwise.
  - `ControlsLabel`: the controls hint listing the play keys (derived from `InputMap`).
  - Focus is on Continue when visible, else on New night.
- Pause menu, added in code to `slice.tscn/HUD` by `slice.gd`:
  - A `Control` whose script is `res://ui/pause_menu.gd`; `VBox` holds [Label "PAUSED", Resume, Restart night,
    Quit to title, hint Label]. Every Button has `accessibility_name`. Hidden until
    `LoopState.pause_changed(true)` fires; focus grabs on Resume on open.
- `LoopState.pause_changed(paused)` — fired by `LoopState.set_paused(bool)`. `screen_cards.set_paused` and
  `pause_menu._on_pause_changed` are the two listeners today; both get the same truth.
- `LoopState.restart_current_loop()` — calls `start_loop(loop_index)`: clock back to 8 PM, loop number kept,
  knowledge kept (only `start_new_night()` / `begin_slice()` clear knowledge).
- `LoopState.continuable_completed()` — true when the saved file reports `completed: true`; the title uses it to
  switch Continue's text to "Replay from the last night".
- `LoopState.progress.unwritable_warned` — sticky bool, true once a `save()` returned "unwritable" this session.
  Used by the title's warning label.
- `slice.gd` no longer calls `begin_slice()` when `LoopState.running` is true: the title's choice holds.
- R on the end card calls `LoopState.start_new_night()` (a new night that clears the save).

**What is unverified (headless run draws nothing — list for a human playtest):**
- Title visuals: with no save, only "New night" and "Quit" should be visible; focus ring on "New night". With a
  save, "Continue — night N" appears above "Quit", focus ring on "Continue". With a completed save, the Continue
  button reads "Replay from the last night". The `WarningLabel` should be visible only for corrupt / newer /
  unwritable, with the exact Part C wording.
- Pause visuals: Esc or P opens a dim overlay with "PAUSED" and three buttons. Focus ring on "Resume" at open.
  Down / Up moves focus; Enter presses. Esc/P toggle back. The music/sfx/fast-forward/resume hint reads correctly.
- Controls hint on the title lists Walk, Talk, Fast-forward (hold), Pause, Mute music, Mute sfx with the actual
  key labels (Up, Down, Left, Right, A, D, W, S, E, T, P, Esc, M, N — whatever the InputMap has).
- Accessibility: keyboard-only navigation works (Tab, arrows, Enter/Space). A VoiceOver reader should announce each
  button's `accessibility_name` and `accessibility_description`.
- Full-loop playthrough from Continue: run 3 (audit) is what proves Advay's plan doesn't diverge from a fresh
  night; no test asserts that yet.
- Exported build: not touched this run (that is run 4). `godot/export_presets.cfg` does not exist yet.
- `test_sound_triggers.gd` is a wall-clock suite and may occasionally need a rerun (unchanged A2 limitation).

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
