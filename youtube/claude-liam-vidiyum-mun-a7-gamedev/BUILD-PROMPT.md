# BUILD-PROMPT: rebuild this film end to end

Paths: `R=…/walker-vidiyum-mun-shriram-a`, `REEL=$R/youtube/claude-liam-vidiyum-mun-a7-gamedev`, `B=…/brutalist.art`,
`godot` on PATH (4.7.2). Never edit `$R/godot`, root docs or git. Never publish. No paid calls.
Homebrew's `python3` is 3.15 without Pillow/numpy/kokoro on this machine; every step ran with
`PATH=<scratchpad>/bin:$PATH`, where `bin/python3` is a symlink to `/opt/homebrew/bin/python3.13`.

```text
0. git -C $R log -1 --format=%h -- godot scripts > $REEL/evidence/source-revision.txt   # b50089b
1. $REEL/tools/run_captures.sh        # SCRIPTED INPUT capture, windowed Movie Maker 30 fps (no --rendering-driver)
   $REEL/tools/rerun_a7_tests.sh      # the three A7 suites, headless, logs into evidence/rerun/
2. python3 tools/author_sheet.py      # verbatim anchored excerpts, narration
3. cd $B && python3 runtime/scripts/generate_audio_kokoro.py $REEL
4. python3 tools/make_media.py        # log/table stills, sheet + rig annotations, own media, conformed audio, cues
5. tools/render_remotion.sh B00 B01 B02 B03 B05 B06 B08 B10 B12 B14 B17 B18 B19 B20 B21
6. python3 tools/build_evidence.py && cd $B && ./art godot-gamedev --check $REEL --game $R/godot
7. cd $B && ./art final $REEL --height 2160 --fps 30 --out $REEL/exports/landscape     # GATE T, then compile
8. QC frames across every beat; log in _qc/REPORT.md.
```
Re-running author_sheet.py resets Remotion durations for beats whose props changed; always run make_media.py after it.
