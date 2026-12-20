#!/usr/bin/env python3
"""Sample each beat of a master at 15/50/85 % of its span and build contact sheets (_qc/contact_<n>.png).

  python3 tools/qc_frames.py <master.mp4>
"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

R = Path(__file__).resolve().parents[1]
mp4 = Path(sys.argv[1])
sheet = json.loads((R / 'beat_sheet.json').read_text())
out = R / '_qc/frames'
out.mkdir(parents=True, exist_ok=True)
t, shots = 0.0, []
for b in sheet['beats']:
    d = b.get('actual_duration_s', 0)
    for f in (0.15, 0.5, 0.85):
        ts = t + d * f
        p = out / f"{b['beat_id']}_{int(f * 100):02d}.png"
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{ts:.3f}', '-i', str(mp4), '-frames:v', '1', '-vf', 'scale=960:-1', str(p)], check=True)
        shots.append((b['beat_id'], f, ts, p))
    t += d
font = ImageFont.load_default()
per = 18
for n in range(0, len(shots), per):
    grp = shots[n:n + per]
    sheet_im = Image.new('RGB', (960 * 3, 560 * ((len(grp) + 2) // 3)), 'white')
    for i, (bid, f, ts, p) in enumerate(grp):
        im = Image.open(p)
        x, y = (i % 3) * 960, (i // 3) * 560
        sheet_im.paste(im, (x, y))
        ImageDraw.Draw(sheet_im).text((x + 8, y + 542), f'{bid} {int(f * 100)}% t={ts:.1f}s', fill='black', font=font)
    sheet_im.save(R / f'_qc/contact_{n // per}.png')
print('frames:', len(shots), 'total', round(t, 2), 's')
