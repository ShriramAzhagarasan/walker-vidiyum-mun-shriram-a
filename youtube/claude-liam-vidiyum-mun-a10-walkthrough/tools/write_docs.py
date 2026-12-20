#!/usr/bin/env python3
"""Write SHOTLIST.md and RIFF.md from beat_sheet.json + coverage.json (re-run after any sheet change)."""
import json
from pathlib import Path

R = Path(__file__).resolve().parents[1]
sheet = json.loads((R / 'beat_sheet.json').read_text())
cov = json.loads((R / 'coverage.json').read_text())
beats = sheet['beats']
md = sheet['metadata']

def dur(b):
    return b.get('render_duration_s') or b.get('estimated_duration_s') or 0

rows = ["# SHOTLIST — " + md['title'], "",
        f"Game revision `{md['game']['git_revision']}`, source snapshot `{md['game']['build_id'][:16]}…`. "
        f"{len(beats)} beats, {sum(dur(b) for b in beats):.1f} s. Gameplay = real engine capture (scripted keyboard input), "
        "exact frames, normal speed, reframed at 85 % with a caption band; a narration overrun is a labelled HELD FRAME.", "",
        "| Beat | Act | Visual | Source / range | Dur (s) | Hold (s) | What the viewer watches |", "|---|---|---|---|---|---|---|"]
for b in beats:
    s = b['shot']
    if s.get('type') == 'GAMEPLAY':
        c = s['capture']
        vis, src = 'GAMEPLAY', f"{c['id']} {c['start_s']:.2f}–{c['end_s']:.2f} s · {s['game_audio_db']} dB game audio"
    else:
        vis, src = s['remotion']['pattern'], 'Remotion (toolkit)'
    show = '; '.join(f"{e['at']}: {e['event']}" for e in s.get('show', []))
    rows.append(f"| {b['beat_id']} | {b['act']} | {vis} | {src} | {dur(b):.2f} | {b.get('hold_s', '')} | {show} |")
(R / 'SHOTLIST.md').write_text('\n'.join(rows) + '\n')

by_beat = {}
for f in cov['features']:
    for e in f['evidence']:
        by_beat.setdefault(e['beat_id'], []).append((f['id'], e))
out = ["# RIFF — " + md['title'], "",
       "Riff pass (skill `riff`): each gameplay beat was inspected (frames sampled from the actual capture, the input/event "
       "log read) before its narration was written. Observation = what the capture shows (log-backed); interpretation = "
       "the narration's reading, with its source when it is a source-code fact. Scripted input, not a human playtest; "
       "fun, feel and readability for a first-time player are not judged here.", "",
       "| Beat | Capture + range | Visible observation (feature) | Interpretation / source | Narration | Next experiment |",
       "|---|---|---|---|---|---|"]
NEXT = {
    'title-menu': 'Try the menu with a mouse and a screen reader (accessibility names exist; not exercised here).',
    'goap-debug-overlay': 'Ask a first-time player what the overlay tells them before you explain it.',
    'goap-refusal-replan-sulk': 'Does a player without F9 read the sulk as ego? Only a playtest answers that.',
    'save-continue-across-relaunch': 'Quit mid-night after 1:40 and continue; HANDOFF audit (d) says it matches.',
    'dawn-crash-failure': 'Play it with sound off: is the failure still readable?',
}
for b in beats:
    s = b['shot']
    if s.get('type') != 'GAMEPLAY':
        continue
    c = s['capture']
    feats = by_beat.get(b['beat_id'], [])
    obs = ' / '.join(f"{e['observation']} (`{fid}`)" for fid, e in feats) or s.get('note', '')
    interp = ' / '.join(e['riff'] for _, e in feats)
    nxt = ' '.join(NEXT[fid] for fid, _ in feats if fid in NEXT)
    out.append(f"| {b['beat_id']} | {c['id']} {c['start_s']:.2f}–{c['end_s']:.2f} | {obs} | {interp} | {b['narration_text']} | {nxt} |")
(R / 'RIFF.md').write_text('\n'.join(out) + '\n')
print('wrote SHOTLIST.md, RIFF.md')
