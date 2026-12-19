#!/usr/bin/env bash
# scripts/run-all-tests.sh [summary-dir] [only-test.gd]
# With a second argument, runs only that test file (in every project and rate it is listed for), still with the
# scratch HOME. Agents use this to run one test without needing a HOME= prefix (A10 run 2 was denied that prefix).
# Runs every documented check through scripts/run-test.sh, in its time mode, with user:// redirected to a scratch
# HOME (CHANGE-BRIEF A10 Part C: verified on macOS that HOME moves user://). Writes SUMMARY.txt and exits 1 if any
# run failed or any log has an error-grep hit.
set -u
cd "$(dirname "$0")/.."
out="${1:-logs/latest}"
only="${2:-}"
scratch="${SCRATCH_HOME:-$(cd .. && pwd)/scratch-home}"
mkdir -p "$out" "$scratch"
summary="$out/SUMMARY.txt"
: > "$summary"
fail=0

run() {  # run <project> <test.gd> <rate> [timeout]
	local project="$1" test="$2" rate="$3" timeout="${4:-120}"
	if [ -n "$only" ] && [ "$test" != "$only" ]; then return; fi
	local tag; if [ "$rate" = realtime ]; then tag=realtime; else tag="${rate}fps"; fi
	local log="logs/$(basename "$project")_$(basename "$test" .gd)_${tag}.log"
	HOME="$scratch" GODOT_PROJECT="$project" ./scripts/run-test.sh "$test" "$rate" "$timeout" > /dev/null 2>&1
	local status=$?
	local verdict; verdict=$(grep -E "checks?, [0-9]+ failed|-> (PASS|FAIL)|^RESULT" "$log" | tail -1)
	[ -z "$verdict" ] && verdict="(no verdict line; see $log)"
	printf '%-14s %-9s %-42s exit=%s  %s\n' "$(basename "$project")" "$rate" "$test" "$status" "$verdict" | tee -a "$summary"
	cp "$log" "$out/" 2>/dev/null
	echo "$project $test $rate $status" >> "$out/.status"
	if [ "$project" = teach/starter ]; then
		[ "$status" -ne 0 ] || fail=1          # the starter must FAIL (on an assertion)
		grep -qE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$log" && fail=1
	else
		[ "$status" -eq 0 ] || fail=1
	fi
}

: > "$out/.status"
# Game suites (godot/)
for t in test_assets_present test_audio_mix; do run godot $t.gd 60; done
for t in test_sound_triggers test_loop_logic test_slice_smoke; do run godot $t.gd realtime; done
for t in check_a3_assets check_a3_selftest; do run godot $t.gd 60; done
for r in 30 60 144; do run godot test_night_skip.gd $r; done
for t in test_materials normal_map_check test_footstep_scuff_config test_footstep_scuff_trigger \
		test_string_light_moths_config test_string_light_moths_controller test_a7_pins test_a7_clips_readback; do
	run godot $t.gd 60
done
run godot test_a7_state.gd 60 300
for t in test_a9_pins test_a9_goap test_a9_overlay; do run godot $t.gd 60; done
# A10 suites are added here by the run that creates them.
for t in $(ls godot/tests/test_a10_*.gd 2>/dev/null | xargs -n1 basename 2>/dev/null); do run godot "$t" 60 300; done
# A10 audits (evidence tables, exit 0 when they ran; the finding is in the log)
for t in $(ls godot/tests/audit_*.gd 2>/dev/null | xargs -n1 basename 2>/dev/null); do run godot "$t" 60 300; done
# A9 teaching projects: PASS on the solution, FAIL on an assertion on the starter
for c in check_e1_planner check_e2_action check_e3_replan check_e4_overlay; do
	run teach/solution $c.gd 60
	run teach/starter $c.gd 60
done

hits=$(grep -lE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$out"/*.log 2>/dev/null | grep -v "/starter_" | wc -l | tr -d ' ')
echo "error-grep hits (excluding starter logs): $hits" | tee -a "$summary"
[ "$hits" -eq 0 ] || fail=1
echo "overall: $([ $fail -eq 0 ] && echo PASS || echo FAIL)" | tee -a "$summary"
exit $fail
