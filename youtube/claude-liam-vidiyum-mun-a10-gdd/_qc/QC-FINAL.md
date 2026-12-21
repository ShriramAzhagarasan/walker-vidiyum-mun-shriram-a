# Final QC — claude-liam-vidiyum-mun-a10-gdd.mp4 (2026-12-20 ~21:35, game 797cd84)

Master: `exports/landscape/claude-liam-vidiyum-mun-a10-gdd.mp4`, SHA-256
`916b0dea9ec556ec9131faa3e974152394f396031ea3d2401ca5a92a84a8cf7b`, 829.63 s (13:50), 3840×2160, 30 fps, H.264 yuv420p + AAC.
Receipt `claude-liam-vidiyum-mun-a10-gdd.verified.json`: status ready, same SHA. 39 beats, 39/39 filled.

| Gate | Result | Record |
|---|---|---|
| `./art godot-gdd --check` (final GDD.md, SHA e7c44a1b…) | PASS: 24 sections, 18 excerpts, 62 evidence files | `_qc/check-pre-render.txt`, `_qc/check-final.txt` |
| compile.py (final-frame QC, decode, receipt) | exit 0, receipt ready | `_qc/compile-4k.log` |
| GATE T | captured-pixel / evidence-image flags only; override **approved by Shriram 17:30** (relayed) | `_qc/GATE-T-OVERRIDE.md`, `_qc/typecheck-final.log`, `TYPECHECK.md` |
| master_check | PASS 3840×2160 30 fps yuv420p h264 829.6 s | `_qc/gates/MASTERCHECK.md` |
| loudness_check | PASS −24.64 LUFS, true peak −2.74 dBTP | `_qc/gates/LOUDNESS.md` |
| sharpness_check | PASS, median LV 806.0 | `_qc/gates/SHARPNESS.md` |

Frame inspection (`tools/qc_frames.py`, every beat at 15/50/85 %, `_qc/contact_*.png`): all graphic beats at cream 249
(no range dimming; gameplay conformed to TV range), gameplay 5 (frame border), verdict 239 by design. Checked by eye:
new beats B18B (Shriram's playtest, look-check still labelled), B21C (concept art, every frame labelled "AI CONCEPT ART ·
PROPOSED · NOT IN THE GAME"), B26B (Sajeev's words, hint disclosed), B31 (Shriram's capacities, "worded with ChatGPT's
help"), ledger rows (row 1 DELIVERED, row 5 rehearsal), story frames at 797cd84 showing the Revision 6 staging and the
four guests; run-7b fixes visible in the gameplay beats. Outro: exact title, @NikBearBrown, mascot, spoken, no jingle.
