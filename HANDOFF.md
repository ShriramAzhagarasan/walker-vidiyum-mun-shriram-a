# HANDOFF

*Rewritten at the end of every A10 build run (CHANGE-BRIEF Part H). The next run starts by reading this and
rerunning every test listed under "Tests to rerun". The previous runs' handoffs are in git history.*

## Run 0 — baseline (main session, 2026-12-19, at `93e6a8d` + this commit)

**Files added:**
- `scripts/run-all-tests.sh`: runs every documented check through `scripts/run-test.sh` in its time mode, with
  `HOME` set to `../scratch-home`. It writes `SUMMARY.txt` and exits 1 on any failure or error-grep hit. It picks up
  any `godot/tests/test_a10_*.gd` automatically. Starter checks must fail.
- `HANDOFF.md`;
- `prompts/a10/run-{1..4}-*.txt`: the prompts for runs 1–4;
- `prompts/walker/zelda-gdd.md`: the public Walker GDD prompt, MIT, `nikbearbrown/walker@1468f110c38c`.

**Tests to rerun** (one command):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** (`logs/a10-baseline/SUMMARY.txt`, 3 min 10 s): 34 runs. Every game suite passes with its A9 count;
the 4 solution checks pass and the 4 starter checks fail on assertions. Error-grep hits (excluding starter logs): 0.
Overall: PASS.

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
  `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` wasn't touched: its `logs/` kept a 14:58 modified
  time, from before the run.
- The scratch folder now holds `app_userdata/Vidiyum Mun`, `GOAP for Advay (solution)` and `GOAP for Advay (starter)`.
- No `progress.json` exists in the real folder (checked before the run).

**Unverified:** nothing about saving exists yet.
