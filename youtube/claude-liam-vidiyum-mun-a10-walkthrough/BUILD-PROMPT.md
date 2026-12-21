# BUILD-PROMPT — rebuild this film end to end

Paths: `R=…/walker-vidiyum-mun-shriram-a`, `REEL=$R/youtube/claude-liam-vidiyum-mun-a10-walkthrough`,
`B=…/brutalist.art`, `godot` on PATH (4.7.2; never `--rendering-driver`). Python: `/opt/homebrew/opt/python@3.13/bin/python3.13`
(`/usr/bin/python3` is broken; Homebrew's `python3` is 3.15 without Pillow/kokoro), so every toolkit step runs with
`PATH=<dir with python3 -> python3.13>:$PATH`. Never edit `$R/godot`, root docs, or git; never publish.
Every Godot run: `HOME=…/virtualenvironments/scratch-home-film` (the scripts set it).

```text
0. Read CAPTURE.md. Confirm git -C $R status --porcelain godot is empty at 797cd84 (final game revision).
   Evidence images: python3 tools/make_evidence_images.py logs/run9c-gate (needs capture/export-title.avi still).
1. Dry-run each route headless (6 s each):
   HOME=<scratch> godot --headless --path $REEL/capture-project --script res://capture_driver.gd --fixed-fps 30 -- take=dry-A route=A
   (prepare the copy first: sh $REEL/tools/prepare_capture_copy.sh; routes B, C, D need the save the previous one left)
2. $REEL/tools/run_capture.sh            # four windowed 4K Movie Maker launches A B C D (~20 min), transcode, hashes
3. python3 tools/author_sheet.py          # ranges from the run-X logs, coverage.json with capture hashes
4. cd $B && python3 runtime/scripts/generate_audio_kokoro.py $REEL
5. python3 $REEL/tools/conform_timeline.py   # exact-frame gameplay media + game audio under narration, labelled holds
6. python3 runtime/scripts/remotion_scenes.py $REEL --only <each GRAPHIC beat> --force   (sequential)
7. python3 $REEL/tools/write_docs.py ; ./art godot-waikthrough --check $REEL
8. ./art final $REEL --height 2160 --fps 30 --out $REEL/exports/landscape
   GATE T flagged only game footage / verbatim log images (see _qc/GATE-T-OVERRIDE.md; approved by Shriram 2026-12-20 17:30), so
   the master was compiled with the command art final runs after GATE T:
   python3 runtime/scripts/compile.py $REEL --height 2160 --fps 30 --out $REEL/exports/landscape
9. Gates (as the A9 film): cd $B/runtime/scripts; M=$REEL/exports/landscape/claude-liam-vidiyum-mun-a10-walkthrough.mp4
   python3 master_check.py $REEL --mp4 $M ; python3 loudness_check.py $REEL --mp4 $M ; python3 sharpness_check.py $REEL
   then ./art godot-waikthrough --check $REEL again.
10. Visual QC: frames at 2 fps + 15/50/85 % of each beat; read them; log in _qc/REPORT.md.
```
