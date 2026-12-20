#!/bin/bash
# SCRIPTED-INPUT capture for the A10 walkthrough: four separate windowed launches of the real game (isolated copy),
# Movie Maker at native 3840x2160, 30 fps. HOME points at a scratch folder, so saves never touch the player's real
# user:// folder. Usage: tools/run_capture.sh [A B C D]   (default: all four, in order; B/C/D need the save A/B/C left)
set -u
REEL="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$REEL/../.." && pwd)"
export HOME=/Users/shriramalagarasan/Desktop/NortheasternUniversity/Fall2026/virtualenvironments/scratch-home-film
U="$HOME/Library/Application Support/Godot/app_userdata/Vidiyum Mun"
ROUTES="${*:-A B C D}"
mkdir -p "$REEL/evidence/saves" "$REEL/capture"
cd "$REPO"
{ echo "HEAD $(git rev-parse HEAD)"; echo "godot last changed: $(git log -1 --format='%H %s' -- godot)";
  echo "godot/ working tree changes (must be empty):"; git status --porcelain godot; } > "$REEL/evidence/capture-revision.txt"
if [ -n "$(git status --porcelain godot)" ]; then echo "REFUSING: godot/ has uncommitted changes"; exit 2; fi
sh "$REEL/tools/prepare_capture_copy.sh" > "$REEL/evidence/capture-copy-diff.txt" 2>&1
for r in $ROUTES; do
  case $r in
    A) rm -rf "$U" ;;                                   # fresh scratch user data: no save
    D) cp "$U/progress.json" "$REEL/evidence/saves/progress-before-corruption.json"
       printf '{"version": 1, "loop": ' > "$U/progress.json"     # SETUP outside the game: truncated JSON
       cp "$U/progress.json" "$REEL/evidence/saves/progress-corrupted-for-D.json" ;;
  esac
  [ -f "$U/progress.json" ] && cp "$U/progress.json" "$REEL/evidence/saves/progress-before-$r.json"
  echo "=== launch $r $(date)"
  ( cd "$REEL" && timeout 1500 godot --path capture-project --script res://capture_driver.gd \
      --write-movie "$REEL/capture/run-$r.avi" --fixed-fps 30 -- take=run-$r route=$r > "capture/run-$r.log" 2>&1 )
  code=$?
  echo "exit $code"; grep -E "CAPTURE|Metal" "$REEL/capture/run-$r.log"
  [ -f "$U/progress.json" ] && cp "$U/progress.json" "$REEL/evidence/saves/progress-after-$r.json"
  grep -q "CAPTURE OK" "$REEL/capture/run-$r.log" && [ $code -eq 0 ] || { echo "launch $r FAILED"; exit 1; }
  ffmpeg -v error -y -i "$REEL/capture/run-$r.avi" -map 0:a -c:a pcm_s16le "$REEL/capture/run-$r.wav"
  ffmpeg -v error -y -i "$REEL/capture/run-$r.avi" -map 0:v -c:v libx264 -preset fast -crf 12 -pix_fmt yuv420p -r 30 "$REEL/capture/run-$r.mp4"
  shasum -a 256 "$REEL/capture/run-$r.avi" "$REEL/capture/run-$r.mp4" "$REEL/capture/run-$r-inputs.jsonl" >> "$REEL/capture/SHA256.txt"
done
ls -la "$U" > "$REEL/evidence/scratch-userdata-after.txt"
{ date; ls -la "/Users/shriramalagarasan/Library/Application Support/Godot/app_userdata/Vidiyum Mun/"; } > "$REEL/evidence/real-userdata-after.txt"
echo "ALL LAUNCHES OK"
