# BUILD-PROMPT: rebuild "Vidiyum Mun: The Design, Against the Build" end to end

Paste-ready for a Claude Code session. Paths: `R=…/walker-vidiyum-mun-shriram-a`,
`REEL=$R/youtube/claude-liam-vidiyum-mun-a10-gdd`, `B=…/brutalist.art`. Never edit `$R/godot`, root docs or git from
this reel (the only outside write allowed is the reel's ignore lines in `$R/.gitignore`). Never publish. No paid calls.
Python: `PATH=<scratch>/bin:$PATH` where `bin/python3 → /opt/homebrew/opt/python@3.13/bin/python3.13`
(`/usr/bin/python3` is broken on this Mac; Homebrew's default lacks Pillow/kokoro, and GATE T silently skips without it).

```text
0. Wait for the final game revision SHA from the main session and for Film 1's CAPTURE.md to list run-A..D at it.
   tools/copy_captures.sh <sha>             # byte-for-byte copies + hashes; refuses a revision mismatch
1. python3 tools/make_figures.py logs/<final gate>     # figures + verbatim log images (SHA256.txt read NOW)
2. python3 tools/author_sheet.py                       # verbatim GDD excerpts by anchor, gameplay ranges from capture logs
3. cd $B && python3 runtime/scripts/generate_audio_kokoro.py $REEL [--only <changed beats>]
4. python3 tools/conform_timeline.py                   # exact 30 fps frames; gameplay real-time, held frames labelled
5. Inspect the gameplay clips (frames at 15/50/85 %) against RIFF.md; fix narration if a clip shows something else.
6. tools/render_remotion.sh <every non-GAMEPLAY beat>   # B00-B06 B08 B11 B14-B18 B20-B24 B26-B33
7. python3 tools/build_evidence.py logs/<final gate> && python3 tools/write_docs.py
   cd $B && ./art godot-gdd --check $REEL --gdd $R/GDD.md
8. cd $B && ./art final $REEL --height 2160 --fps 30 --out $REEL/exports/landscape
9. Gates on the master (as the A9 film): cd $B/runtime/scripts &&
   python3 master_check.py $REEL --mp4 <master> && python3 loudness_check.py $REEL --mp4 <master> && python3 sharpness_check.py $REEL
   then move MASTERCHECK.md LOUDNESS.md SHARPNESS.md into $REEL/_qc/gates/.
10. Frame QC: ffmpeg -i <master> -vf fps=1/4 _qc/frames/%04d.png + each beat at 15/50/85 %; read them; log in _qc/REPORT.md.
11. ./art godot-gdd --check again; shasum -a 256 the master.
```

## Re-render the capacities beat (when Shriram's text arrives)
1. Put Shriram's five moments **verbatim** into `tools/capacities.json` → `lines` (one per capacity, plus the
   AI/human line if he keeps it) and `narration`; set `status` to `"shriram"` and `heading` to his heading (or
   "Verdict: five Supervisory Capacities").
2. `python3 tools/author_sheet.py` → `generate_audio_kokoro.py $REEL --only B31` → `python3 tools/conform_timeline.py`
   → `tools/render_remotion.sh B31` → `build_evidence.py`/`write_docs.py` → `./art final …` → gates 9–11.
   (Re-running author_sheet resets Remotion durations for beats whose props changed; always run conform after it.)

## Story and fix switches (`tools/story_state.json`)
- `rev5_gated`: true once run 7 is gated and its captures are copied → B18 narrates the whole chain, `figures/story.png` shows six frames.
- `run7b_fixed`: true once run 7b is gated and the final footage shows the six fixes (inspect frames first) → B07/B13/B25 drop their
  defect lines and B15B says "fixed, test-first". `evidence/before-7b/` keeps the 73ff5e7 frames for the before side.
- Feature counts, CORE ratio, §18 and §19 are parsed from GDD.md; performance numbers from `evidence/a10/performance/` logs.

## Revision 4 (story pass) switch
`tools/story_state.json`: set `rev4_gated: true` after build run 6 is gated and GDD.md's D2/D5 rows are updated; point
`b18_anchor` at a line that exists exactly once in the updated GDD. Then regenerate Kokoro for B05/B18/B27 only, re-run
make_figures (§18 counts are parsed from the GDD), conform, and render B18 B27 B28.

## Refresh at final render (facts that move with the revision)
Run counts (`grep -c exit= logs/<gate>/SUMMARY.txt`), test check counts, `evidence/a10/export/SHA256.txt`,
PERFORMANCE.md numbers, `TEST-REPORT.md` A10 section (ledger row 5), GDD §18 counts. See FACTCHECK.md **REFRESH** rows.
