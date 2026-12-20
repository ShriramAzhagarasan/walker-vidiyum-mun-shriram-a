#!/bin/bash
# Copy Film 1's same-build captures (byte-for-byte) into this reel and record their hashes and revision.
# Usage: tools/copy_captures.sh <expected game revision sha>
set -euo pipefail
REEL="$(cd "$(dirname "$0")/.." && pwd)"
WT="$REEL/../claude-liam-vidiyum-mun-a10-walkthrough"
EXPECT="${1:?expected game revision}"
GOT="$(sed -n 's/^godot last changed: \([0-9a-f]*\).*/\1/p' "$WT/evidence/capture-revision.txt")"
case "$GOT" in "$EXPECT"*) ;; *) echo "revision mismatch: walkthrough captured $GOT, expected $EXPECT" >&2; exit 1;; esac
mkdir -p "$REEL/capture" "$REEL/evidence"
for k in A B C D; do
  for ext in mp4 wav; do cp -p "$WT/capture/run-$k.$ext" "$REEL/capture/"; done
  cp -p "$WT/capture/run-$k-inputs.jsonl" "$REEL/capture/"
done
cp -p "$WT/evidence/capture-revision.txt" "$REEL/evidence/game-revision.txt"
cp -p "$WT/CAPTURE.md" "$REEL/evidence/FILM1-CAPTURE.md"
( cd "$REEL/capture" && shasum -a 256 run-* ) > "$REEL/evidence/capture-sha256.txt"
( cd "$WT/capture" && shasum -a 256 run-*.mp4 run-*.wav run-*-inputs.jsonl ) > "$REEL/evidence/film1-capture-sha256.txt"
diff <(sort -k2 "$REEL/evidence/capture-sha256.txt") <(sort -k2 "$REEL/evidence/film1-capture-sha256.txt") && echo "copies identical to Film 1's files"
