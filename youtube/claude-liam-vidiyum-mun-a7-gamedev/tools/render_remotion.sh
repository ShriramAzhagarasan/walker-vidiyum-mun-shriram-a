#!/bin/bash
# Renders the Remotion beats one at a time through the toolkit wrapper (foreground per beat), logging to _qc/.
B=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/brutalist.art
REEL=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/walker-vidiyum-mun-shriram-a/youtube/claude-liam-vidiyum-mun-a7-gamedev
cd $B
for b in "$@"; do
  python3 runtime/scripts/remotion_scenes.py $REEL --only $b --force > $REEL/_qc/remotion-$b.log 2>&1
  echo "$b: $(grep -E 'ok:|FAIL|rror' $REEL/_qc/remotion-$b.log | head -1)"
done
