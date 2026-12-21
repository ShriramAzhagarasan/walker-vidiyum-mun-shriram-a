#!/usr/bin/env python3
"""Copy the small records the film cites into evidence/, hash them, and write gdd-evidence.json.

  python3 tools/build_evidence.py [gate dir, default logs/run5-gate]

Sections map to narrated beats (or a reasoned exclusion); excerpts come from work/excerpts.json, which
author_sheet.py writes from the verbatim GDD lines it placed on screen. Media (captures, figures) are hashed in place.
"""
import hashlib, json, shutil, sys
from pathlib import Path

R = Path(__file__).resolve().parents[1]
REPO = R.parents[1]
GATE = sys.argv[1] if len(sys.argv) > 1 else 'logs/run9c-gate'

def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for c in iter(lambda: f.read(1 << 20), b''):
            h.update(c)
    return h.hexdigest()

COPY = [  # (repo path, reel path, method, supports)
    (f'{GATE}/SUMMARY.txt', 'evidence/gate/SUMMARY.txt', 'copied from the repo; scripts/run-all-tests.sh output; exit= lines counted by the film',
     'test run count and PASS/FAIL per suite (B02, B06, B08, B11, B15, B20, B26)'),
    (f'{GATE}/godot_audit_goap_continue_60fps.log', 'evidence/gate/godot_audit_goap_continue_60fps.log', 'copied; headless audit output',
     'continue-vs-straight audit: 71 == lines, 0 != lines, (b)-(e) results (B14)'),
    (f'{GATE}/godot_test_a10_save_60fps.log', 'evidence/gate/godot_test_a10_save_60fps.log', 'copied; headless test output', 'save rules 132/132 (B11, B26)'),
    (f'{GATE}/godot_test_a10_menus_60fps.log', 'evidence/gate/godot_test_a10_menus_60fps.log', 'copied; headless test output', 'menus incl. Esc-on-title checks (B15)'),
    (f'{GATE}/godot_test_a9_goap_60fps.log', 'evidence/gate/godot_test_a9_goap_60fps.log', 'copied; headless test output', 'GOAP rules R1-R5 (B08)'),
    (f'{GATE}/godot_test_a9_pins_60fps.log', 'evidence/gate/godot_test_a9_pins_60fps.log', 'copied; headless test output', '1:40 outcome read on the next line (B08, B10)'),
    ('evidence/a10/export/SHA256.txt', 'evidence/export/SHA256.txt', 'copied; recorded by the main session with shasum -a 256', 'export SHA-256 (B22)'),
    ('evidence/a10/export/codesign.txt', 'evidence/export/codesign.txt', 'copied; codesign -dv output', 'universal, ad-hoc signed (B22)'),
    ('evidence/a10/export/gatekeeper.txt', 'evidence/export/gatekeeper.txt', 'copied; spctl -a -vv output', 'Gatekeeper rejects the app (B22, B24, B27)'),
    ('evidence/a10/export/launch-smoke.log', 'evidence/export/launch-smoke.log', 'copied; exported app launched windowed with scratch HOME', 'Metal 4.0 Forward+ launch on the M1 Pro (B22)'),
    ('evidence/a10/export/pack-listing.txt', 'evidence/export/pack-listing.txt', 'copied; unzip -l of the exported pack', 'dialogue.json shipped; 211 files (B22)'),
    ('evidence/a10/performance/profile_level.log', 'evidence/performance/profile_level.log', 'copied; windowed scripted whole-night profile', 'final-revision whole-night profile: p99 13.431 ms, max 125.061 ms, gpu_ms 0 (B23, B24)'),
    ('evidence/a10/performance/at-3be79e1/cost_goap_run3.log', 'evidence/performance/at-3be79e1/cost_goap_run3.log', 'copied; headless cost script at 3be79e1', 'worst decision step 2.21 ms, [FAIL] (B27)'),
    ('evidence/a10/performance/cost_goap_run1.log', 'evidence/performance/cost_goap_run1.log', 'copied; headless cost script at 647055e', 'final-revision GOAP cost (B23)'),
    ('evidence/a10/performance/cost_goap_run2.log', 'evidence/performance/cost_goap_run2.log', 'copied; headless cost script at 647055e', 'final-revision GOAP cost (B23)'),
    ('evidence/a10/performance/cost_goap_run3.log', 'evidence/performance/cost_goap_run3.log', 'copied; headless cost script at 647055e', 'final-revision GOAP cost (B23)'),
    ('evidence/a10/performance/at-3be79e1/cost_goap_run4.log', 'evidence/performance/at-3be79e1/cost_goap_run4.log', 'copied; headless cost script at 3be79e1', 'worst decision step 0.612 ms, [FAIL] (B27)'),
    ('PERFORMANCE.md', 'evidence/docs/PERFORMANCE.md', 'copied snapshot of the repo file at build time', 'profile and cost tables (B23)'),
    ('evidence/a10/look-run5/driveway_suv.png', 'evidence/look-run5/driveway_suv.png', "copied; Claude's look-check still, build run 5 (not footage)", 'A3 SUV in the slice (B03, B17)'),
    ('evidence/a10/look-run5/railing_fence_shrine.png', 'evidence/look-run5/railing_fence_shrine.png', "copied; Claude's look-check still, build run 5 (not footage)", 'shrine and fence visible only as paint (B03, B17; PA candidate)'),
    (f'{GATE}/godot_test_a10_story_60fps.log', 'evidence/gate/godot_test_a10_story_60fps.log', 'copied; headless test output', 'Revision 4 story beats and the Krish rename pinned (B18)'),
    ('evidence/a10/look-run6b/m2_wrapped.png', 'evidence/look-run6b/m2_wrapped.png', "copied; Claude's look-check still, build run 6b (not footage)", 'midnight caption M2 wraps; F9 midnight reason (B18; PA candidate)'),
    (f'{GATE}/godot_test_a10_layout_60fps.log', 'evidence/gate/godot_test_a10_layout_60fps.log', 'copied; headless test output', 'run 7b layout fixes pinned, 43/43 (B15B)'),
    ('logs/run7b-see-fail-a/SUMMARY.txt', 'evidence/gate/run7b-see-fail-a-SUMMARY.txt', 'copied; the layout test run before the fix', 'test_a10_layout failed first (B15B)'),
    ('logs/run7b-see-fail-bcef/SUMMARY.txt', 'evidence/gate/run7b-see-fail-bcef-SUMMARY.txt', 'copied; the layout test run before the fix', 'test_a10_layout failed first (B15B)'),
    ('logs/run7b-see-fail-d/SUMMARY.txt', 'evidence/gate/run7b-see-fail-d-SUMMARY.txt', 'copied; the layout test run before the fix', 'test_a10_layout failed first (B15B)'),
    ('design/concept/README.md', 'evidence/concept/README.md', 'copied; provenance of the AI concept art', 'concept art is AI-generated, proposed, not in the game (B21C)'),
    ('design/concept/a10-concept-fence-fight.png', 'evidence/concept/a10-concept-fence-fight.png', 'copied; AI concept art (FLUX.2 klein)', 'roadmap concept, labelled (B21C)'),
    ('design/concept/a10-concept-nets-fire.png', 'evidence/concept/a10-concept-nets-fire.png', 'copied; AI concept art (FLUX.2 klein)', 'roadmap concept, labelled (B21C)'),
    ('design/concept/a10-concept-hall-party.png', 'evidence/concept/a10-concept-hall-party.png', 'copied; AI concept art (FLUX.2 klein)', 'roadmap concept, labelled (B21C)'),
    ('evidence/a10/look-run9/guests_ingame.png', 'evidence/look-run9/guests_ingame.png', "copied; Claude's look-check still, run 9 (not footage)", 'four guests in game (B18B)'),
    ('TEST-REPORT.md', 'evidence/docs/TEST-REPORT.md', 'copied snapshot at build time', 'A10.1 clean-clone rehearsal 37/37; A10.13 Shriram playtest quotes (B18B, B26)'),
    ('README.md', 'evidence/docs/README.md', 'copied snapshot at build time', 'Gatekeeper open-anyway steps now in the README (B27)'),
    ('evidence/a10/sessions/session-2-excerpt.md', 'evidence/sessions/session-2-excerpt.md', 'copied; labelled excerpt of the run-2 claude -p transcript', 'run 2 tool calls (TO candidate, B31)'),
    ('CHANGE-BRIEF.md', 'evidence/docs/CHANGE-BRIEF.md', 'copied snapshot at build time', "Part E predictions (Shriram's), Part C, Revisions 2-4 (B11, B17, B18, B24, B26)"),
    ('pitch/PROJECT-BRIEF.md', 'evidence/docs/PROJECT-BRIEF.md', 'copied snapshot at build time', 'A8 "Will exist" list and "Out" (B24, B26)'),
    ('FRICTIONAL.md', 'evidence/docs/FRICTIONAL.md', 'copied snapshot at build time', 'gate findings tests missed; run-2 HOME denial (B15, B31)'),
]
ev = []
for src, dst, method, supports in COPY:
    s, d = REPO / src, R / dst
    if not s.exists():
        print('MISSING', src); continue
    d.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(s, d)
    ev.append({"path": dst, "sha256": sha(d), "method": method, "supports": supports, "source": src})
for p in sorted((R / 'figures').glob('*.png')):
    ev.append({"path": f"figures/{p.name}", "sha256": sha(p), "method": "drawn by tools/make_figures.py from the named repo files (explanatory figure, not engine output)",
               "supports": "the relation printed on the figure and its caption"})
for p in sorted((R / 'capture').glob('run-*.mp4')) + sorted((R / 'capture').glob('run-*-inputs.jsonl')):
    ev.append({"path": f"capture/{p.name}", "sha256": sha(p), "method": "copied byte-for-byte from the A10 walkthrough reel's capture/ (scripted-input Movie Maker take, same build)",
               "supports": "gameplay beats B07, B09, B10, B12, B13, B19, B25"})

SECTIONS = {
    '1. Metadata and decision status': ['B02'], '2. Vision': ['B03'], '3. Pillars': ['B03'], '4. Core loop': ['B04'],
    '5. Player-experience goals': ['B05'], '6. Mechanics': ['B06', 'B07', 'B08', 'B09', 'B10', 'B11', 'B12', 'B13', 'B14', 'B15'],
    '7. Systems and the Godot implementation contract': ['B16'], '8. Progression': ['B04'], '9. World': ['B17'],
    '10. Narrative': ['B18', 'B18B'], '11. Characters': ['B18', 'B18B'], '12. Art direction': ['B19'], '13. Sound and music': ['B19'],
    '14. Features (per-feature status table)': ['B20', 'B26B'], '15. Scope and out of scope': ['B21'], '16. Technical constraints': ['B27', 'B22'],
    '17. Risks': ['B27'], '18. Open questions and human decisions pending': ['B28'], 'Appendix A — Acceptance tests': ['B29'],
    'Appendix B — Traceability': ['B05'], 'Appendix C — Provenance': ['B30'], 'Appendix D — Revision history': ['B30'],
}
lines = (REPO / 'GDD.md').read_text().splitlines()
heads = [l[3:].strip() for l in lines if l.startswith('## ')]
secs = []
for h in heads:
    if h in SECTIONS:
        secs.append({"heading": h, "beat_ids": SECTIONS[h]})
    elif h.startswith('19. Roadmap'):
        secs.append({"heading": h, "beat_ids": ['B21B', 'B21C']})
    elif h.startswith('Correction note'):
        secs.append({"heading": h, "beat_ids": ['B30']})
    else:
        raise SystemExit(f'unmapped GDD section: {h!r}')
gdd = REPO / 'GDD.md'
led = {"schema_version": 1,
       "document": {"path": "GDD.md", "sha256": sha(gdd), "revision": "GDD r1 + correction note (approval: human decision pending)"},
       "sections": secs, "excerpts": json.loads((R / 'work/excerpts.json').read_text()), "evidence": ev}
(R / 'gdd-evidence.json').write_text(json.dumps(led, indent=1, ensure_ascii=False) + '\n')
print(f'gdd-evidence.json: {len(secs)} sections, {len(led["excerpts"])} excerpts, {len(ev)} evidence files, GDD sha {led["document"]["sha256"][:12]}')
