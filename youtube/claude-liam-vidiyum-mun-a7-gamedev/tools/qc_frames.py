#!/usr/bin/env python3
"""Sample a film at 30 % and 80 % of every beat (beat windows from beat_sheet.json actual_duration_s) into
_qc/frames/<beat>_<pct>.png and contact sheets _qc/contact_<n>.png (12 tiles each). Usage: qc_frames.py <mp4>"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
REEL = Path(__file__).resolve().parents[1]
mp4 = Path(sys.argv[1])
beats = json.loads((REEL / 'beat_sheet.json').read_text())['beats']
out = REEL / '_qc/frames'; out.mkdir(parents=True, exist_ok=True)
t0, tiles = 0.0, []
for b in beats:
    d = float(b['actual_duration_s'])
    for pct in (0.3, 0.8):
        p = out / f"{b['beat_id']}_{int(pct * 100)}.png"
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{t0 + d * pct:.3f}', '-i', str(mp4), '-frames:v', '1',
                        '-vf', 'scale=1920:1080', str(p)], check=True)
        tiles.append((p, f"{b['beat_id']} {int(pct * 100)}%  t={t0 + d * pct:.1f}s"))
    t0 += d
f = ImageFont.load_default()
for n in range(0, len(tiles), 12):
    sheet = Image.new('RGB', (3 * 640, 4 * 380), (0, 0, 0)); dr = ImageDraw.Draw(sheet)
    for i, (p, lab) in enumerate(tiles[n:n + 12]):
        im = Image.open(p).resize((640, 360))
        x, y = (i % 3) * 640, (i // 3) * 380
        sheet.paste(im, (x, y)); dr.text((x + 6, y + 362), lab, fill=(255, 255, 255), font=f)
    sheet.save(REEL / f'_qc/contact_{n // 12}.png')
print('frames', len(tiles), 'total', round(t0, 2))
