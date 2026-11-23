#!/bin/bash
# SCRIPTED INPUT capture for the A7 film (windowed, real renderer; never --rendering-driver). Writes only into the reel.
R=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/walker-vidiyum-mun-shriram-a; REEL=$R/youtube/claude-liam-vidiyum-mun-a7-gamedev
cd $R
timeout 600 godot --path godot --write-movie $REEL/capture/a7_play.avi --fixed-fps 30 --resolution 1920x1080 -s $REEL/tools/capture_a7_play.gd -- $REEL/evidence/a7_play_frames.txt > $REEL/_qc/capture_a7_play.log 2>&1
echo "exit $?"
git -C $R status --short godot/project.godot godot/default_bus_layout.tres
