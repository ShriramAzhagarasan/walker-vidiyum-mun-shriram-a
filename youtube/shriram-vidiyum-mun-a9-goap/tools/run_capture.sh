#!/bin/bash
# SCRIPTED-INPUT capture for the A9 film (windowed, real renderer; never --rendering-driver).
R=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/walker-vidiyum-mun-shriram-a; REEL=$R/youtube/shriram-vidiyum-mun-a9-goap
cd $R
echo "revision: $(git rev-parse --short HEAD) $(git status --porcelain godot | grep -q . && echo '+ working tree')" > $REEL/evidence/capture_revision.txt
git status --porcelain godot >> $REEL/evidence/capture_revision.txt
timeout 600 godot --path godot --write-movie $REEL/capture/a9_goap.avi --fixed-fps 30 --resolution 1920x1080 -s $REEL/tools/capture_a9_goap.gd -- $REEL/evidence/a9_goap_frames.txt > $REEL/_qc/capture_a9_goap.log 2>&1
echo "exit $?"
git -C $R status --short godot/project.godot godot/default_bus_layout.tres
