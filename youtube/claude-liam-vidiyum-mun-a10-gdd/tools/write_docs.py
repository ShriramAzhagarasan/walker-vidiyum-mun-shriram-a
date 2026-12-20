#!/usr/bin/env python3
"""Regenerate SHOTLIST.md and GDD-COVERAGE.md from beat_sheet.json and gdd-evidence.json (no hand-typed timings)."""
import json
from pathlib import Path

R = Path(__file__).resolve().parents[1]
sheet = json.loads((R / 'beat_sheet.json').read_text())
led = json.loads((R / 'gdd-evidence.json').read_text())
m = sheet['metadata']
beats = {b['beat_id']: b for b in sheet['beats']}

def dur(b):
    return b.get('actual_duration_s') or 0.0

rows, t = [], 0.0
for b in sheet['beats']:
    sh = b['shot']
    if sh.get('type') == 'GAMEPLAY':
        c = sh['capture']
        vis = f"GAMEPLAY {c['id']} {c['start_s']:.2f}–{c['end_s']:.2f} s (real time; held final frame labelled if narration is longer)"
    else:
        r = sh['remotion']
        vis = r['pattern'] + (f" · {sh.get('image_source')}" if sh.get('image_source') else '')
    status = b.get('design_status', '—')
    rows.append(f"| {b['beat_id']} | {t:6.1f} | {dur(b):5.1f} | {b['act']} | {status} | {vis} | {b['role_note']} |")
    t += dur(b)
(R / 'SHOTLIST.md').write_text(
    f"# SHOTLIST — {m['title']}\n\n"
    f"godot-gdd, walker mode · Liam (Kokoro am_onyx) · 3840×2160, 30 fps · total {t:.1f} s · "
    f"planning_only={m.get('planning_only')} · capacities={m.get('capacities_status')} · story_rev4_gated={m.get('story_rev4_gated')}\n\n"
    "Status column = the beat's `design_status` (proposed / implemented / observed / pending / comparison); each beat also shows "
    "its status banner on screen. Gameplay beats are same-build scripted-input captures reused from Film 1 (see SOURCES.md).\n\n"
    "| Beat | Start s | Dur s | Act | Status | Visual | Role |\n|---|---|---|---|---|---|---|\n" + "\n".join(rows) + "\n")

ex_by = {e['beat_id']: e for e in led['excerpts']}
crow = []
for s in led['sections']:
    ids = s.get('beat_ids', [])
    exs = [f"L{ex_by[i]['start_line']}–{ex_by[i]['end_line']} ({i})" for i in ids if i in ex_by]
    crow.append(f"| {s['heading']} | {', '.join(ids) or '—'} | {', '.join(exs) or 'narrated; no on-screen excerpt'} | "
                f"{'; '.join(sorted({beats[i].get('design_status', '—') for i in ids}))} |")
(R / 'GDD-COVERAGE.md').write_text(
    f"# GDD-COVERAGE — {m['title']}\n\n"
    f"Document: `GDD.md` ({led['document']['revision']}), SHA-256 `{led['document']['sha256']}` at build time. "
    "Shriram's approval of this revision is **pending** (GDD §1, H1); nothing in the film calls it approved.\n\n"
    f"Every top-level section ({len(led['sections'])}) maps to at least one narrated beat; there are no exclusions. "
    f"{len(led['excerpts'])} verbatim excerpts are shown on screen (`shot.remotion.props.excerpt`), each with its line range in the caption. "
    "Coverage is structural: `verify_gdd.py` checks hashes, headings, excerpts and evidence files, not explanatory truth.\n\n"
    "| GDD section | Beats | On-screen excerpt | Status labels used |\n|---|---|---|---|\n" + "\n".join(crow) + "\n\n"
    "**Grouped sections:** §2+§3 (B03), §4+§8 (B04), §5+Appendix B (B05), §10+§11 (B18), §12+§13 (B19), §16+§17 (B27), "
    "Appendices C+D+Correction note (B30). §6 Mechanics carries the technique (B06–B15) and its gameplay evidence.\n")
print('wrote SHOTLIST.md, GDD-COVERAGE.md', f'{t:.1f} s')
