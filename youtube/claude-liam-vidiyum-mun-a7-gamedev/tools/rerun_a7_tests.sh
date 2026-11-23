#!/bin/bash
# Re-runs the three A7 suites for the film with the exact godot command scripts/run-test.sh uses, but writes the logs into
# the reel (evidence/rerun/) instead of the repo's logs/, so the repo is untouched. Same status rule as the wrapper.
R=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/walker-vidiyum-mun-shriram-a; REEL=$R/youtube/claude-liam-vidiyum-mun-a7-gamedev
cd $R
for t in "test_a7_pins.gd 60 120" "test_a7_clips_readback.gd 60 120" "test_a7_state.gd 60 300"; do
  bash -c '
    set -o pipefail; f=$1; fps=$2; to=$3; log=$4/evidence/rerun/$(basename $f .gd)_${fps}fps.log
    timeout $to godot --headless --fixed-fps $fps --path godot --script res://tests/$f > $log 2>&1; s=$?
    if grep -qE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" $log; then s=1; fi
    echo "$f exit $s: $(grep -E "checks, [0-9]+ failed" $log)"' _ $t $REEL
done
git -C $R status --short godot/project.godot godot/default_bus_layout.tres
