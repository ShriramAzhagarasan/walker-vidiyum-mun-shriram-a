#!/usr/bin/env python3
"""Write gamedev-evidence.json (schema 1, teaching_contract code-then-result-v1) from the CURRENT
godot/ tree, beat_sheet.json and the rendered media. Adapted from the A6 reel for A7.

  python3 tools/build_evidence.py          # fails if paired media is missing
  python3 tools/build_evidence.py --draft  # skeleton: missing media hashes left empty (pre-render)

Every inventoried file (all of godot/ except .godot/ and *.uid, as verify_gamedev.py counts them) is mapped to an
A7 component by the RULES below; files with no rule are listed as exclusions (earlier assignments, unchanged by A7).
"""
import fnmatch, hashlib, json, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
GODOT = REEL.parents[1] / 'godot'
REV = (REEL / 'evidence/source-revision.txt').read_text().split()[0]

COMPONENTS = {
    'walk': ("The sprite clip (loops): Hari/WalkSheet, a Sprite3D on walk_sheet.png (4 x 1 cells of 286 x 692, packed by "
             "scripts/pack_hari_walk.py from walk_1..4.png, Hari's FLUX.2 [klein] art from A2); clips walk_right / walk_left "
             "baked by tools/bake_hari_clips.gd: 5.2381 fps, step 0.19091 s, LOOP_LINEAR, discrete frame keys 0-3, flip_h per "
             "facing, continuous bob; the library hari_clips.tres on Hari/Animator in slice.tscn.",
             ['B02', 'B10', 'B11']),
    'flinch': ("The rig clip (commits): StartleRig/Root with flat Sprite3D parts Legs and Waist/Torso (startled_legs.png / "
               "startled_torso.png cut by scripts/split_hari_startled.py); clip startled baked from CHANGE-BRIEF Part D by "
               "tools/bake_hari_clips.gd: 36 frames at 30 fps, LOOP_NONE, keys on frames 0/6/18/36, transitions 0.4/1/0.5/1 "
               "after tuning r1; the FIXTURE preview previews/hari_anim_preview.* that Shriram captured the strips from.",
               ['B02', 'B08', 'B09', 'B14', 'B15']),
    'state': ("State machine, authority and clocks: Story (autoload/story.gd) owns the shown state and the 1.2 s flash timer "
              "on the process tick; scenes/hari_anim_state.gd (Hari/AnimState) is the only play() caller and sets "
              "speed_scale; hari.gd hides its legacy Sprite in WALK/STARTLED and mirrors StartleRig; slice.gd tints the "
              "sprites' modulate (a second, non-keyed writer); clip 'hidden' for every other state.",
              ['B05', 'B06', 'B07', 'B12', 'B13']),
    'tests': ("The A7 tests: test_a7_clips_readback.gd (track_problems, key times, loop modes, seams; 147 checks), "
              "test_a7_state.gd (state table, authority, edges in each phase; 102), test_a7_pins.gd (19 pins before and "
              "after), all on the harness base class; the three mutations and the empty-cache run.",
              ['B03', 'B04', 'B16']),
}

RULES = [
    ('assets/art/hari/walk_sheet.png*', ['walk'], 'the 4 x 1 walk sheet (packed by scripts/pack_hari_walk.py)'),
    ('assets/art/hari/walk_[1-4].png*', ['walk'], "the sheet's source frames, Hari's FLUX.2 [klein] art (A2)"),
    ('animations/walk_right.tres', ['walk'], 'sprite clip, facing right (baked)'),
    ('animations/walk_left.tres', ['walk'], 'sprite clip, facing left (baked)'),
    ('animations/hari_clips.tres', ['walk', 'flinch'], "Hari/Animator's library (baked)"),
    ('assets/art/hari/startled_legs.png*', ['flinch'], 'rig part: legs (cut by scripts/split_hari_startled.py)'),
    ('assets/art/hari/startled_torso.png*', ['flinch'], 'rig part: torso (cut by scripts/split_hari_startled.py)'),
    ('assets/art/hari/startled.png*', ['flinch'], "the rig parts' source art (A2)"),
    ('animations/startled.tres', ['flinch'], 'rig clip, one-shot (baked)'),
    ('tools/bake_hari_clips.gd', ['flinch', 'walk'], "bakes every clip from the brief's tables"),
    ('previews/hari_anim_preview.*', ['flinch'], 'FIXTURE preview for the frame strips'),
    ('animations/hidden.tres', ['state'], "clip for every state the clips don't cover"),
    ('scenes/hari_anim_state.gd', ['state'], 'the adapter: only play() caller, speed_scale'),
    ('scenes/hari.gd', ['state'], 'hides the legacy Sprite in WALK/STARTLED; mirrors StartleRig'),
    ('autoload/story.gd', ['state'], 'shown state, hari_state_changed, flash timer on the process tick'),
    ('scenes/slice.gd', ['state'], "modulate tint of Hari's sprites (second, non-keyed writer)"),
    ('scenes/slice.tscn', ['state', 'walk', 'flinch'], 'Hari/WalkSheet, StartleRig, Animator, AnimState nodes'),
    ('tests/test_a7_clips_readback.gd', ['tests'], 'read-back of every clip (track_problems)'),
    ('tests/test_a7_state.gd', ['tests'], 'state table, authority and edges'),
    ('tests/test_a7_pins.gd', ['tests'], 'behaviour pins before and after A7'),
    ('tests/harness.gd', ['tests'], 'test base class: keys via Input.parse_input_event, steps(n)'),
]
EXCLUDE_REASON = ("Earlier-assignment file (A2 runtime, art, audio, UI; A3; A5 shaders and materials; A6 particles; "
                  "earlier tests), unchanged by A7 except where listed in a component; explained in the earlier films.")

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def inventory():
    return sorted(p.relative_to(GODOT).as_posix() for p in GODOT.rglob('*')
                  if p.is_file() and not any(x in ('.godot', '.git') for x in p.relative_to(GODOT).parts) and p.suffix != '.uid')

OBSERVATIONS = {
    'B03': "Recorded mutation 1 (logs/a7-mutations/subname.*): Waist:rotation spelt rotaton; only track_problems fails; the track still passes 'is a value track'; exit 1; no engine line names it.",
    'B06': "Shriram's FIXTURE frame log (clip frame 0 on capture frames 10 and 11), the state test's [71, 71] clip/flash end, and this film's capture rows across a pause.",
    'B08': "CHANGE-BRIEF Part D table and keys beside startled.tres key times (0, 0.2, 0.6, 1.2) and the read-back lines; the two committed rig parts; Shriram's r0 FIXTURE strip at the phase boundaries.",
    'B10': "The committed sheet with the film's cell lines (4 x 1, 286 x 692), then the SCRIPTED INPUT capture: walk_right with D held, walk_left with A held.",
    'B12': "SCRIPTED INPUT capture of the real slice: loop 2 by script call, E/P in startup, E/P in active, E/D/P in recovery; the flinch freezes on pause and holds its end pose; per-frame log rows.",
    'B14': "Shriram's FIXTURE comparison strip r0/r1, Claude's prediction and the r0/r1 log values (82 % at clip frame 3), the overruled hop reading and Shriram's verdict.",
}

def main():
    draft = '--draft' in sys.argv
    sheet = json.loads((REEL / 'beat_sheet.json').read_text())
    beats = {b['beat_id']: b for b in sheet['beats']}
    files, comp_files, unmatched = [], {c: [] for c in COMPONENTS}, []
    for rel in inventory():
        rule = next((r for r in RULES if fnmatch.fnmatch(rel, r[0])), None)
        if not rule:
            unmatched.append(rel); continue
        files.append({'path': rel, 'sha256': sha(GODOT / rel), 'role': rule[2], 'component_ids': list(rule[1])})
        for c in rule[1]:
            comp_files[c].append(rel)
    exclusions = [{'path': u, 'reason': EXCLUDE_REASON} for u in unmatched]
    components = [{'id': c, 'explanation': e, 'beat_ids': [b for b in bids if b in beats and beats[b].get('narration_text')],
                   'files': comp_files[c]} for c, (e, bids) in COMPONENTS.items() if comp_files[c]]
    excerpts, code_beats = [], []
    for bid, b in beats.items():
        rem = b.get('shot', {}).get('remotion') or {}
        if rem.get('pattern', '').startswith('GodotDevWorkbench') and rem.get('props', {}).get('code'):
            p = rem['props']
            rel = p['path'].removeprefix('godot/')
            n = p['code'].count('\n') + 1
            excerpts.append({'beat_id': bid, 'path': rel, 'start_line': p['startLine'], 'end_line': p['startLine'] + n - 1, 'text': p['code']})
            code_beats.append(bid)
    order = list(beats)
    pairs = []
    for cb in code_beats:
        rb = order[order.index(cb) + 1]
        media = beats[rb].get('shot', {}).get('evidence_media', f'media/{rb}.mp4')
        mp = REEL / media
        if not mp.exists() and not draft:
            sys.exit(f'paired media missing for {cb}->{rb}: {media}')
        pairs.append({'code_beat': cb, 'result_beat': rb, 'observation': OBSERVATIONS.get(cb, ''),
                      'media': {'path': media, 'sha256': sha(mp) if mp.exists() else ''}})
    data = {'schema_version': 1, 'teaching_contract': 'code-then-result-v1',
            'game': {'project': 'godot/', 'build_id': sheet['metadata']['game']['build_id'], 'git': REV},
            'files': files, 'components': components, 'excerpts': excerpts, 'exclusions': exclusions,
            'code_result_pairs': pairs}
    (REEL / 'gamedev-evidence.json').write_text(json.dumps(data, indent=1, ensure_ascii=False) + '\n')
    print(f"wrote gamedev-evidence.json · {len(files)} files · {len(components)} components · {len(excerpts)} excerpts · "
          f"{len(pairs)} pairs · {len(exclusions)} exclusions{' (DRAFT)' if draft else ''}")

if __name__ == '__main__':
    main()
