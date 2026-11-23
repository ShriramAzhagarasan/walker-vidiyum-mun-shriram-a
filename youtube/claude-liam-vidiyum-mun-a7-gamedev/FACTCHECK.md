# Fact check: every claim in the narration and on screen, with its source

All paths are relative to the repo root. Root-doc line numbers are as of commit 24dd0d5 (docs moved while the film was built; refs were remapped by matching line text). Game source at git `b50089b` (`evidence/source-revision.txt`,
`git log -1 --format=%h -- godot scripts`); every file below was read from the working tree, where `godot/` and
`scripts/` are identical to `b50089b`. "Reel" means `youtube/claude-liam-vidiyum-mun-a7-gamedev/`.

| Beat | Claim | Source |
|---|---|---|
| B00 | prompt on screen is an illustrative reconstruction | labelled on screen; the real prompts are `prompts/a7/prompt-1.txt` and the interactive session |
| B00 | read-back 147/147; state, authority and edges 102/102; pins 19/19; three mutations each exit 1 | `logs/test_a7_clips_readback_60fps.log:last`, `logs/test_a7_state_60fps.log:last`, `logs/a7-pins-before/test_a7_pins_60fps.log:23`, `logs/a7-mutations/SUMMARY.txt:5-10` |
| B01 | walk loops; flinch plays once and commits | CHANGE-BRIEF.md:119, :130; `godot/animations/walk_right.tres:5` (loop_mode 1), `startled.tres` (no loop_mode = LOOP_NONE, read back in `test_a7_clips_readback.gd:139`) |
| B02 | Vidiyum Mun; Godot 4.7.2; 3D; time loop at a beach party in Chennai | CLAUDE.md:5; CHANGE-BRIEF.md:24-28 (§0: "the 3D game scene"); README.md:8 ("time-loop mystery … ECR, Chennai") |
| B02 | sprite clip: four cells on Sprite3D WalkSheet, looping while WALK | CHANGE-BRIEF.md:116, :119 (verbatim on screen); `godot/scenes/slice.tscn:266-273` |
| B02 | cutout rig: two flat parts, legs and torso; plays once from loop 2; 1.2 s; holds last pose | CHANGE-BRIEF.md:127, :130 (verbatim on screen), :221-222 (E1 flat parts); `godot/autoload/story.gd:180-181` (`if index >= 2: flash_state("STARTLED")`); `slice.tscn:275-293` |
| B02 | commits 121cee1 (clips), a5a6d2a (wiring), b50089b (r1) | `git log --oneline` |
| B03 | a clip is tracks (node path + property) with keys in time | `godot/animations/walk_right.tres:7-18` (track type, path, keys) |
| B03 | a track naming a missing property plays nothing, without an error | `logs/a7-mutations/subname.log` (no engine line names `rotaton`; see B04) |
| B03 | the test finds each track's node, then asks if the subname is a property of it | `godot/tests/test_a7_clips_readback.gd:36-42, 52-54` (lines 48-55 on screen) |
| B04 | Claude made the mutation, in a separate worktree; rotation → rotaton in startled.tres | `logs/a7-mutations/SUMMARY.txt:1-3,5`; `logs/a7-mutations/subname.diff.txt` |
| B04 | no engine message: every line naming rotaton is the test's own | `grep -n rotaton logs/a7-mutations/subname.log` → lines 5 and 20, both test lines (on screen) |
| B04 | the "is a value track" check passed on the misspelt track | `logs/a7-mutations/subname.log:20` |
| B04 | only track_problems caught it: "Waist has no property rotaton"; exit 1 | `logs/a7-mutations/subname.log:5` and last lines (`exit=1`); SUMMARY.txt:5-6 |
| B05 | exactly one script writes each animated property | CLAUDE.md:77 |
| B05 | Animator writes WalkSheet frame, flip_h, visible, bob; Root and Waist | CLAUDE.md:81-82 |
| B05 | adapter is the only caller of play() | CLAUDE.md:87; CHANGE-BRIEF.md:287; `godot/scenes/hari_anim_state.gd:2` |
| B05 | hari.gd keeps the old Sprite and hides it during WALK and STARTLED | CLAUDE.md:85; `godot/scenes/hari.gd:18, 85` |
| B05 | with two writers presentations conflict; the old distance-driven swap was removed | CHANGE-BRIEF.md:289, :388 ("removed to prevent conflicting presentation systems") |
| B05 | slice.gd tints the new sprites' modulate, a non-keyed second writer | CLAUDE.md:83; `godot/scenes/slice.gd:202-213` |
| B06 | Story's flash timer counts down by delta in `_process` and pops the flash at zero | `godot/autoload/story.gd:45-54` (on screen) |
| B06 | Animator on the process tick, default mode; the read-back pins it | CHANGE-BRIEF.md:99 (default PROCESS_IDLE), :263-267; `test_a7_clips_readback.gd:72`; `slice.tscn:295-299` (no callback mode set) |
| B06 | movement on the 60 Hz physics tick; no gameplay fact read from a clip | CHANGE-BRIEF.md:26-27, :271; `godot/scenes/hari.gd:42-63`; TEST-REPORT.md:777 |
| B07 | the log shows clip frame 0 on log frames 10 and 11: one process frame, 1/30 s at 30 fps | `logs/startled_r0_frames.log` lines "frame 10" and "frame 11" (on screen); TUNING.md:194-197; TEST-REPORT.md:775-776 |
| B07 | state test: clip and flash end within one frame; both ended on frame 71 | `logs/test_a7_state_60fps.log:38` (`[71, 71]`); `godot/tests/test_a7_state.gd:84-92` |
| B07 | the pausing frame lets Story tick once more than the clip; unpausing evens them | reel `evidence/a7_play_frames.txt` rows 177-179 (clip 4.0, flash 1.067 → paused, clip 4.0, flash 1.033) and 198-200 (unpause: clip 5.0 with flash 1.033, then 6.0 / 1.000); the same in runs 2 and 3 (rows 316-317, 337-338; 453-454, 474-475) |
| B08 | brief counts the flinch at 30 fps: startup 0-5, active 6-17, recovery 18-35 | CHANGE-BRIEF.md:198, :204-208 |
| B08 | bake tool copies the keys: frame 6 jolt 0.05 h, 11° back; frame 18 recovery; 36 frames = STARTLED's 1.2 s | `godot/tools/bake_hari_clips.gd:18-30` (lines 18-27 on screen); CHANGE-BRIEF.md:229-234; `story.gd:17` (`STARTLED: 1.2`) |
| B09 | key times as baked 0, 0.2, 0.6, 1.2 s; read-back each key on its frame | `godot/animations/startled.tres:36`; `logs/test_a7_clips_readback_60fps.log:100,103,106,109` (on screen) |
| B09 | two flat parts cut at the shirt hem by a committed script | `scripts/split_hari_startled.py:4-9,16-17`; `godot/assets/art/hari/startled_legs.png`, `startled_torso.png` (shown) |
| B09 | Shriram's FIXTURE strip at each phase boundary, clip frames 0, 3, 6, 12, 18, 27, 35, 36, recaptured after the first strip's labels proved one frame off | `captures/startled/r1b/frame000000{10,13,16,22,28,37,45,46}.png` (commit 24dd0d5); `logs/startled_r1b_frames.log` log frames 11, 14, 17, 23, 29, 38, 46, 47 (PNG N = log N+1, commit 092971a); tiles relabelled by the film from that log |
| B09 | counts are design targets; reference clip couldn't be measured and isn't shown | CHANGE-BRIEF.md:191-196; SOURCES.md:177-180. No frame of it is in this film. |
| B10 | length 0.764 s, loop_mode 1 (linear), step 0.191 s, track 0 WalkSheet:frame, update 1 discrete, keys 0-3 | `godot/animations/walk_right.tres:4-17` (on screen); CHANGE-BRIEF.md:96-98 (enum values) |
| B11 | walk_1..4, Hari's FLUX.2 [klein] art from A2, packed by a committed script into 4 cells of 286 × 692 | CHANGE-BRIEF.md:72-78, :136, :142-150; `scripts/pack_hari_walk.py:4,13`; SOURCES.md:181-182 |
| B11 | contact, passing, contact, passing | CHANGE-BRIEF.md:74-76, :152 |
| B11 | real play, D then A held through input events | reel `tools/capture_a7_play.gd`; `evidence/a7_play_frames.txt` rows 34-154 |
| B11 | the clip's speed follows Hari's speed | `godot/scenes/hari_anim_state.gd:32`; state test `logs/test_a7_state_60fps.log` ("W speed_scale = speed / 2.2 every frame") |
| B11 | turning left switches to walk_left at the same position, flip_h keyed | `hari_anim_state.gd:33-34, 40-41`; `godot/animations/walk_left.tres` (flip_h true); `logs/test_a7_state_60fps.log` ("W A held -> walk_left, flip_h true") |
| B11 | Shriram's FIXTURE walk frames: cells 0, 1, 2, 3, then 0 after the wrap | `captures/walk/r0/frame000000{46,52,58,64,69}.png` = `logs/walk_r0_frames.log` frames 47, 53, 59, 65, 70 (sheet frame 0, 1, 2, 3, 0); commit 092971a |
| B12 | the state machine stays in Story; the adapter only listens | CHANGE-BRIEF.md:244, :253; `hari_anim_state.gd:2-4, 13` |
| B12 | walk seeks to the phase _travel implies; startled from frame 0; others play hidden and the old Sprite returns | `hari_anim_state.gd:16-26` (on screen; connected at :13); `hari.gd:85`; CHANGE-BRIEF.md:183-185 |
| B12 | a state that doesn't change emits nothing, so nothing restarts | `godot/autoload/story.gd:127-131` (`if shown != hari_state`) |
| B13 | loop 2 by a script call, as a crash does | `godot/autoload/loop_state.gd:31,60-63,78`; reel `tools/capture_a7_play.gd` header |
| B13 | run 1 facing left, startup: E advances Amma's line (D8 → D8b), P freezes clip frame 4 | reel `evidence/a7_play_frames.txt` rows 174-198 (line D8 → D8b at 176; clip_frame 4.0 held 177-198; facing L) |
| B13 | run 2 facing right, active: E, then P freezes frame 14 | rows 303-338 (E at 312, clip 10.0; held 14.0 from 316 to 337) |
| B13 | run 3 recovery: E, D held and Hari doesn't move, P freezes 32 | rows 422-475 (E at 443; D held 446-452 with hari_x 7.500; held 32.0 from 453 to 474) |
| B13 | each flinch plays through once and holds its last pose until the dialogue moves on | rows 230, 359, 478 (clip_frame 36.0, flash -1) to the D8c → D1a change (state PHONE) in the full log |
| B14 | Shriram in play: "felt like a pendulum" | TUNING.md:216 |
| B14 | Claude traced it to its own bake-tool choice, the start key eased in at 2.0; r1 → 0.4, fastest on frame 0 | TUNING.md:218-227, 231-234; FRICTIONAL.md:473; CHANGE-BRIEF.md:407-411 |
| B14 | baked Root position transitions 0.4, 1, 0.5, 1 | `godot/animations/startled.tres:37` (lines 29-40 on screen) |
| B15 | predicted 82 % at clip frame 3, against 25 % in r0 | TUNING.md:235-236 |
| B15 | r1 log: 0.072 m, 9.1° at clip frame 3 | `logs/startled_r1_frames.log` "frame 14" (on screen); TUNING.md:243-245 |
| B15 | in Shriram's frames at clip 4, r1 already leans and lifts; from clip 7 on the two match | r0/r1 PNG 14 = log 15 = clip 4 (0.0389 m / 4.9° vs 0.0819 m / 10.3°, logs on screen); PNG 17 = clip 7; logs identical from clip 6 (TUNING.md, r1 comparison); `evidence/compare_r0_r1_relabelled.png` built from `captures/startled/r0|r1/` with labels from the logs |
| B15 | Claude's r0 reading flagged the ~9 cm hop; Shriram kept it | TEST-REPORT.md:780-781; TUNING.md:219-221 |
| B15 | verdict "now i feel this is much more natural way of startling…"; kept | TUNING.md:248; CHANGE-BRIEF.md:412-413 |
| B16 | read-back 147/147; state 102/102 | `logs/test_a7_clips_readback_60fps.log`, `logs/test_a7_state_60fps.log` (last lines) |
| B16 | pins 19/19 before A7 and 19/19 after | `logs/a7-pins-before/test_a7_pins_60fps.log:23`; `logs/a7-wired/test_a7_pins_60fps.log:23`; TEST-REPORT.md:668-674 |
| B16 | re-run for this film: same counts | reel `evidence/rerun/test_a7_*_60fps.log` (19, 147, 102; `tools/rerun_a7_tests.sh`) |
| B16 | three mutations each exited 1: subname, walk_right LOOP_NONE, frame key past the last cell | `logs/a7-mutations/SUMMARY.txt:5-10` (on screen) |
| B16 | empty-cache import passed after one aborted attempt | SUMMARY.txt:11-14; TEST-REPORT.md:730-733 |
| B16 | no headless run draws a frame; whether the motion reads took strips and Shriram's eyes | CLAUDE.md:56-57 (on screen); TEST-REPORT.md:765-770 |
| B17 | Step 1 agent stopped at max turns, 41 turns, 4 permission denials | FRICTIONAL.md:447-450; commit `fa5831e` message |
| B17 | its draft named the node wrongly, said the clips were editor-authored, called AnimatedSprite3D a Godot 3 name; Claude's review fixed them | FRICTIONAL.md:451-453; commit `a3b4886` message |
| B17 | the first cutout put the right slipper's tip in the torso | FRICTIONAL.md:459-460 |
| B17 | two pin values were estimates, corrected to observed values | TEST-REPORT.md:679-680; FRICTIONAL.md:455-457 |
| B17 | the state test read the flash timer before the P tap | TEST-REPORT.md:721-722; FRICTIONAL.md:464-466 |
| B17 | one empty-cache import aborted, then passed on a re-run | `logs/a7-mutations/SUMMARY.txt:11-14` |
| B18 | Shriram chose both clips | CHANGE-BRIEF.md:13-14; FRICTIONAL.md:436-438 |
| B18 | Shriram wrote Parts A–L with ChatGPT's help | CHANGE-BRIEF.md:4 (verbatim on screen); SOURCES.md:173-174 |
| B18 | Shriram approved E1–E5 | CHANGE-BRIEF.md:7-9; FRICTIONAL.md:439-442 |
| B18 | Shriram captured every strip and gave every verdict | TUNING.md:194-197, 239-241; commits `874d180`, `2132c04`; TEST-REPORT.md:765-770 |
| B18 | Claude: §0, CLAUDE.md review, art scripts, bake tool, clips, adapter, tests, preview, mutations | CHANGE-BRIEF.md:14-15; commits `a3b4886`, `121cee1`, `a5a6d2a`, `874d180` (preview), `f283a86`; FRICTIONAL.md:455-468 |
| B18 | the sheet is Hari's FLUX.2 [klein] 4B art, Apache 2.0, packed by a committed script | SOURCES.md:9 (licence), :20, :181-182 (verbatim on screen); ASSET-LOG.md (A2 rows) |
| B18 | game source revision b50089b | `evidence/source-revision.txt` |
| B19 | checked: structure, every state edge, pause, two clocks within a frame | B16 sources; `test_a7_state.gd:9-11, 84-92` |
| B19 | billboard-ignores-parent-rotation reasoning seen only in strips | CLAUDE.md:118-119; FRICTIONAL.md:484 |
| B19 | phase counts are design targets; walk judged only by Shriram's eyes; a drift Shriram saw once in the walk preview, not in play, is open | CHANGE-BRIEF.md:194-195; FRICTIONAL.md:483; TEST-REPORT.md A7.7 registration check ("i feel hari drifts at one point, this didn't occur while playing the game…", recorded as open) |
| B19 | next: measure a side-on startle and retime the phase table | suggestion; CHANGE-BRIEF.md:189 (the reference plan: a side-on 30 fps recording) |
| B20 | Your Turn prompt | PROMPTS.md (this film) |
| B21 | title + "At Nik Bear Brown" | OUTRO-LOCK.md |

Corrections made while authoring (before rendering):
- B04 first draft said "the only line naming rotaton is the test's own"; `grep` shows two test lines (5 and 20), so it now
  says "every line that names rotaton is the test's own".
- B03 first excerpt (lines 40-55) didn't fit the code panel; the excerpt is now lines 48-55 and the narration no longer
  points at `get_subname` (line 42, outside the excerpt).
- B07, B09, B15 (after the coordinator's correction, commit 092971a): Movie Maker's `frameN.png` shows log frame N+1. The
  narration no longer calls the log frames "capture frames"; B09 now shows the exact-boundary strip r1b (24dd0d5); B15's
  comparison is relabelled from the logs (clip 0, 1, 4, 7, 19) and the narration says "at clip four", not three.
- B19 adds Shriram's open walk-registration observation (TEST-REPORT A7.7).
