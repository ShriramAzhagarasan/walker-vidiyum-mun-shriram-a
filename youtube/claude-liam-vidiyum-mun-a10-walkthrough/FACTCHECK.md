# FACTCHECK — every typed fact in the narration and on screen

Sources are repo files at the captured revision, or this film's own capture logs (`capture/run-X-inputs.jsonl`).
"Observed" = seen in this capture (log row + frame). "Source" = a code/document fact. Nothing here is a playtest.

| Claim (beat) | Kind | Source |
|---|---|---|
| Scripted keyboard input, not a playtest (all gameplay) | method | `tools/capture_driver.gd`; `CAPTURE.md` |
| Title: New night / Continue / Quit buttons; focus on New night with no save; Continue hidden (title) | observed | run-A log `title` + `check` rows (`title: no save, Continue hidden`, `title focus on New night`); `godot/scenes/intro.gd` `_refresh_menu` |
| Controls line built from the key bindings (title) | source | `intro.gd` `_controls_hint()` reads `InputMap.action_get_events`; text logged in run-A `controls hint shown` |
| Motion comic: four generated stills, slow camera moves (comic) | source+observed | `intro.gd` `PANELS` (4 entries, zoom/pan); run-A frames |
| Enter on the last panel moves on; "…and Hari wakes up at 8 PM. Again." (comic) | observed | run-A `route` "Enter on the last panel"; `intro.gd` `_draw` outro text |
| 8 PM, loop 1, Amma's call; Hari says he's at Krishna's place studying (deck) | observed | run-A `dialogue_line` rows (amma_call_first) |
| Walk cycle follows movement; scuffs; moths at string lights; marble (deck) | source (+ eyes in QC) | CLAUDE.md A7 (`AnimState` speed_scale from horizontal speed); A6 scuff/moth scenes in `godot/effects/`; A5 marble materials. Visibility checked by eye in `_qc/REPORT.md` |
| M / N mute music / SFX, icons dim (deck) | observed | run-A `input` M/N rows; `ui/hud.gd` mute indicators; frames |
| Pause menu: focus on Resume; Down/Up move through Restart night, Quit to title (pause) | observed | run-A `check` rows `pause menu focus on Resume`, `focus -> …`; `ui/pause_menu.gd` |
| Railing: music crossfades to gaana; the SUV is the A3 Blender model (railing) | source + observed | README "crossfade as you walk toward the fence"; CHANGE-BRIEF Revision 3 amendment (`0aeefe5`: SUV only; shrine and fence not in the slice); frames. RE-VERIFY on the gated run-5b revision. |
| T = ×8 fast-forward (midnight1) | source | `loop_state.gd` `FAST_FORWARD := 8.0` |
| No plan before midnight; at 12:00 AM plan WalkToCar > DemandKeysFromMani > Drive, cost 4 (midnight1) | observed | run-A `check` "overlay: no plan before midnight", "midnight plan … cost 4" with overlay text |
| Midnight = Selvam has just humiliated him (midnight1) | source | `loop_state.gd` `ADVAY_PLAN_TIME` comment and replan reason string |
| 1:21 overhear Manikandan's call to Selvam; clue saved to phone notes (overhear) | observed | run-A `dialogue_line` (mani_overhear), `sfx_event clue_saved KNOW_SELVAM` |
| 1:40 decided inside one clock event; keys to Advay; second clue; departure committed (keys1) | observed+source | run-A `check` "1:40 loop 1: keys to Advay" (`departure_committed` true on the frame after 1:40); `loop_state.gd _set_clock/_advay_arrives` |
| Crash at dawn; 4 s to 8 PM; loop 2 keeps both clues (crash) | observed+source | run-A `sfx_event dawn_crash`, `loop_started 2` (`knowledge` both true); `CRASH_RESET_DELAY := 4.0` |
| Restart night keeps loop number (restart) | observed | run-A `check` "Restart night: same loop, 8 PM, unpaused" |
| Quit to title shows "Continue — night 2" focused; Quit ends the process (quit1) | observed | run-A `check` "title shows Continue — night 2 with focus"; run-A log ends after the Quit Enter; `capture/run-A.log` "Done recording movie" |
| Second launch is a separate process with the same scratch save folder (continue) | method | `tools/run_capture.sh`; `evidence/saves/progress-after-A.json` = `progress-before-B.json` |
| Loop 2 midnight plan same as loop 1; he can't see loyalty (midnight2) | observed+source | run-B `check` "loop 2 midnight plan is the same…"; `advay_ai.gd observe()` comment |
| Ask about Selvam needs both clues; keys stay with Manikandan; third note; overlay unchanged (ask) | observed+source | run-B `check` "plan unchanged after the ask (no replan)" (replans == 1); `loop_state.gd ask_selvam_available` |
| Refused → replan inside the same event → save face / SulkOnDeck cost 1; reason printed (replan) | observed | run-B `check` "1:40 loop 2: keys stay, replanned to save_face" + overlay text |
| Safe dawn; end card; save marks completed (safe) | observed | run-B `sfx_event safe_dawn`, `slice_ended`, `check` "save marks completed" (file text logged) |
| "Replay from the last night" after completion (replay) | observed | run-C `check` row |
| R on the end card: loop 1, clues cleared, save reset (restart_r) | observed | run-C `check` "R started a new night at loop 1"; `save` row (loop 1, completed false) |
| Corrupt file → warning, Continue hidden (corrupt) | observed | run-D `check` row; setup in `tools/run_capture.sh` (truncated JSON written outside the game) |
| Gate run count, overall PASS, starter checks fail by design (tests) | source | `logs/run7b-gate/SUMMARY.txt`: 37 lines with `exit=` (counted by `tools/author_sheet.py`), `overall: PASS`; the 4 `starter` rows exit=1 by design. (History: `logs/run4-gate` listed 34 while HANDOFF said 37; HANDOFF's later gate notes corrected the earlier counts.) |
| Audit 0 mismatches (tests) | source | gate `SUMMARY.txt` audit RESULT line |
| Profile at 647055e: whole night 21,333 frames, p99 13.431 ms, max 125.061 ms, gpu_ms 0.000 (not captured), 1280×720 (tests) | source | `evidence/a10/performance/profile_level.log` (`--- whole night` block); PERFORMANCE.md §0. **Overlap:** PERFORMANCE.md says ~12:40–12:55 "with nothing else running", but this film's 4K Movie Maker launch A ran 12:40:16–12:54 and its transcode to ~12:56 on the same Mac (`capture/run_capture.out`). Stated in the narration. |
| Export at 647055e: universal, ad-hoc signed; Gatekeeper rejected; launches on Metal 4.0 Forward+ M1 Pro; title screen (export) | source + observed | `evidence/a10/export/REVISION.txt`, `codesign.txt`, `gatekeeper.txt`, `launch-smoke.log`, `SHA256.txt` (zip `0a2dfb0b…`); this film's `capture/export-title.avi` (1280×720, the export's own window; not a coverage capture) |
| A9 worst decision step at 647055e: max 211 / 253 / 170 µs, all `[PASS]` vs 0.5 ms; a day earlier 2 of 6 runs over (export) | source | `evidence/a10/performance/cost_goap_run1-3.log`; `evidence/a10/performance/at-3be79e1/`; PERFORMANCE.md §0 and §3 |
| Untested: a whole night in the exported app; another Mac (verdict) | source | HANDOFF run 4 "What is unverified"; CHANGE-BRIEF Part D |
| Planned not built: the rest of ECR, driving (verdict) | source | `design/GAME-BIBLE.md` §2 vs the one-deck slice |
| 10:30 PM: Vastav asks for one quiet night (officials at seven); Advay's retort (argument1) | observed | run-A `caption` A1, A2; `dialogue.json` `argument_1030` |
| 4:45 AM rockets, nets on fire, Krish's arm burned; 5:25 AM Advay offers the drive, "drinking since ten" (fire1) | observed | run-A `caption` B1–B3, C1–C2; `dialogue.json` `fire_445`, `drive_530_advay`; `slice.gd BEAT_C_MINUTES = 29*60+25` |
| Loop 2: fire again; Manikandan drives Krish (fire2) | observed | run-B `caption` B1–B3, S1; `drive_530_safe` |
| Six defects found in this film's 73ff5e7 footage, fixed test-first in run 7b (cycle) | source | HANDOFF.md "Run 7b" failing lines; `logs/run7b-see-fail-{a,bcef,d}/`; `test_a10_layout` 43/43 in `logs/run7b-gate`. The 73ff5e7 footage itself is not in the film. |
| Rough edges: SUV a black silhouette at night; 10:30/4:45 are captions only (verdict) | observed (by eye) | `_qc/final-peek/tile.png`, gameplay QC frames |
