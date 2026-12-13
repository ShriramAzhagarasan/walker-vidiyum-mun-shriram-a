#!/bin/bash
# One command: rewrite the beat sheet, regenerate narration only for changed/new beats, render the film.
#   youtube/shriram-vidiyum-mun-a9-goap/tools/make_a9_film.sh
set -e
PY=/opt/homebrew/opt/python@3.13/bin/python3.13
REEL="$(cd "$(dirname "$0")/.." && pwd)"
B=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/brutalist.art
$PY "$REEL/tools/write_beat_sheet.py"
MISSING=$($PY -c "import json;print(' '.join(b['beat_id'] for b in json.load(open('$REEL/beat_sheet.json'))['beats'] if 'actual_duration_s' not in b))")
if [ -n "$MISSING" ]; then (cd $B/runtime/scripts && $PY generate_audio_kokoro.py "$REEL" --no-gate --only $MISSING); fi
$PY "$REEL/tools/make_a9_film.py"
shasum -a 256 "$REEL/exports/shriram-vidiyum-mun-a9-goap.mp4"
