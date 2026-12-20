#!/bin/sh
# Refresh the isolated capture copy from the game, apply the harness-only project overrides, add the driver, import.
# The game in ../../godot is never modified.   sh tools/prepare_capture_copy.sh
set -e
REEL="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$REEL/../.." && pwd)"
export HOME=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/scratch-home-film
mkdir -p "$REEL/capture-project" "$REEL/capture"
rsync -a --delete --exclude .godot --exclude .DS_Store --exclude capture_driver.gd "$REPO/godot/" "$REEL/capture-project/"
cp "$REEL/tools/capture_driver.gd" "$REEL/capture-project/capture_driver.gd"
/opt/homebrew/opt/python@3.13/bin/python3.13 - "$REEL/capture-project/project.godot" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
s = s.replace('window/size/viewport_height=720\n', 'window/size/viewport_height=720\nwindow/size/window_width_override=3840\n'
              'window/size/window_height_override=2160\nwindow/size/no_focus=true\n', 1)
s += '\n[editor]\n\nmovie_writer/mjpeg_quality=0.85\n'
open(p, 'w').write(s)
PY
godot --headless --path "$REEL/capture-project" --import > "$REEL/capture/import.log" 2>&1 || true
echo "--- diff game vs capture copy (expected: project.godot overrides + capture_driver.gd only)"
diff -rq -x .godot -x .DS_Store -x '*.uid' "$REPO/godot" "$REEL/capture-project" || true
diff "$REPO/godot/project.godot" "$REEL/capture-project/project.godot" || true
