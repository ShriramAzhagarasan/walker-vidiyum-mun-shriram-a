# BUILD-PROMPT: rebuild the A9 film

Made by a Claude Code (Opus 5.5) fork of the main A9 session, 2026-12-12, on the A8 pattern (`pitch/tools/make_film.py`):
Pillow cards, Kokoro `am_onyx` narration (local, via Brutalist's `generate_audio_kokoro.py`), a windowed Movie Maker
capture, ffmpeg. The full Brutalist `godot-waikthrough` reel pipeline (`./art final`, GATE T, render integrity) was not
used, because of the deadline; Brutalist's standalone master, loudness and sharpness gates were run on the master.

```bash
# 0. Python: /opt/homebrew/opt/python@3.13/bin/python3.13 (kokoro-onnx, Pillow). /usr/bin/python3 fails on this Mac.
# 1. Capture (windowed, real renderer, never --rendering-driver): writes capture/a9_goap.avi + evidence/a9_goap_frames.txt
youtube/shriram-vidiyum-mun-a9-goap/tools/run_capture.sh
# 2. Edit narration in tools/write_beat_sheet.py (TRY / TRYOUT placeholders), then one command:
youtube/shriram-vidiyum-mun-a9-goap/tools/make_a9_film.sh   # sheet -> Kokoro for new/changed beats -> render -> SHA-256
# 3. Gates (B = brutalist.art checkout), reports into gates/
cd $B/runtime/scripts && PY=/opt/homebrew/opt/python@3.13/bin/python3.13 && M=$REEL/exports/shriram-vidiyum-mun-a9-goap.mp4
$PY master_check.py $REEL --mp4 $M && $PY loudness_check.py $REEL --mp4 $M && $PY sharpness_check.py $REEL
mv $REEL/{MASTERCHECK,LOUDNESS,SHARPNESS}.md $REEL/gates/
```

A beat whose `visual.kind` is `terminal` renders the last lines of real log files (`visual.files`, `visual.tail`), for
the TRY beat's FAIL → fix → PASS. A changed narration line drops that beat's timing, so step 2 regenerates only it.
