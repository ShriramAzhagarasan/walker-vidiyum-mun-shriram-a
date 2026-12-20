# Final QC — claude-liam-vidiyum-mun-a10-gdd.mp4 (2026-12-20 ~16:15)

Master: `exports/landscape/claude-liam-vidiyum-mun-a10-gdd.mp4`, SHA-256
`9e7cad889b456dc060ac50e7683a5aec3dcb0f00bce6159921ede3279947b46a`, 753.47 s, 3840×2160, 30 fps, H.264 yuv420p + AAC.
Receipt `claude-liam-vidiyum-mun-a10-gdd.verified.json`: status ready, same SHA.

| Gate | Result | Record |
|---|---|---|
| `./art godot-gdd --check` (before and after render) | PASS: 24 sections, 17 excerpts, 54 evidence files | `_qc/check-pre-render.txt`, final run in the handoff |
| GATE V (compile.py final-frame QC) | 0 BLOCKER / 0 MAJOR on the review cut; final compile completed (exit 0, receipt ready) | `_qc/REPORT.md`, `_qc/compile-4k.log` |
| GATE T (type_check.py) | 9 FAIL beats, all inside captured game pixels or evidence images; the one film-text failure (B23 wordy note) fixed at the source | `_qc/TYPECHECK-final.md`, `_qc/GATE-T-OVERRIDE.md` (**human approval pending**) |
| master_check | PASS 3840×2160 30 fps yuv420p h264 753.5 s | `_qc/gates/MASTERCHECK.md` |
| loudness_check | PASS −24.69 LUFS, true peak −2.84 dBTP | `_qc/gates/LOUDNESS.md` |
| sharpness_check | PASS, 33 beats, median LV 828.2 | `_qc/gates/SHARPNESS.md` |

**Frame inspection** (`tools/qc_frames.py`: every beat at 15/50/85 %, `_qc/contact_0..5.png`, read by eye):
- Defect found and fixed: the first gameplay clip was full-range (yuvj420p) and every later graphic beat in the
  compiled master came out dimmed (cream 249 → 230). Gameplay clips are now conformed to TV range
  (`tools/conform_timeline.py`); re-checked: all graphic beats 249, gameplay 5 (dark frame border), verdict 239 by design.
- Status banners present on every body beat; excerpts verbatim with line ranges; reconstructions labelled (B00, B32);
  look-check stills labelled (B17); capture frames labelled with take and time; held frames labelled HELD FRAME.
- Run-7b fixes visible in the final footage: dialogue box clear of the F9 panel (B07), warning under the buttons (B13),
  full controls line (B25), Advay walking to the car (B10).
- Outro: exact title, @NikBearBrown, mascot, spoken title + "At Nik Bear Brown", no jingle.
- Known small issue left: B18 caption says "run-A" while one of its six frames is run-B (the frame label itself says
  run-B); fixed in `tools/author_sheet.py` for the next render.
