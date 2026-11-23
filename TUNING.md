# Tuning log (Assignments 6 and 7)

*A7 entries are at the end. The A6 entries are unchanged.*

Every strip under `captures/` is a **fixture capture**: a preview scene (`godot/previews/`) rendered by Godot's Movie
Maker mode at 30 fps on the real renderer (Forward+, Apple M1 Pro), started by Shriram. Claude's reading of a strip is a
claim. Shriram's verdict in the running game, at the project's window size (1280×720), decides.

Each revision records Claude's prediction, the strips before and after, Claude's comparison and Shriram's verdict.

---

## 2026-11-08 — Effect A, revision r1

**Frame numbering.** Movie Maker numbers files from 0, and the preview counts its first `_process` as frame 1, so the
trigger the brief calls "frame 10" is **file `frame00000009.png`**. The strip is read at the trigger and 2, 5, 10, 20
and 40 frames after it: files 9, 11, 14, 19, 29, 49 (said once here, used throughout).

**What I saw** (Shriram, running preview, 1280×720, before reading any frame; screenshots in
`evidence/a6/effect-a-r0-first-look/`): "the size was pretty decent, but i feel the timing was way too fast, and yes i
was able to see it in the dark floor as well, maybe we chould let it be there for a little longer as it was way too
fast"

**Claude's reading of r0** (`captures/footstep_scuff/r0-dark/`, fixture, dark gate, seed 6):
- trig+0 (file 9): a compact cream puff appears at Hari's front foot at full strength on the first frame. It reads
  almost opaque, brighter than "moderate transparency"; the darker FineGrit grains aren't distinguishable from it.
- trig+2, +5: it widens a little (about one foot-length across) and stays at floor level; almost no rise.
- trig+10 (0.33 s): about the same size, starting to break into soft lumps, still dense.
- trig+20 (0.67 s): a faint grey ghost of the puff.
- trig+25 (0.83 s): gone. trig+40: gone.
- Against the intent: the timing matches the brief as written (SoftDust's ramp reaches alpha 0 at 70 % of 1.15 s =
  0.81 s, "mostly disappear by about 0.75 s"), so the strip agrees with the settings. Shriram's "too fast" is a change
  to the intent itself. The rise is lower than A.2's 0.10–0.18 m, as Claude estimated before building (about
  0.06–0.09 m).

**Change:** SoftDust `color_ramp` alpha at 50 % / 70 % of life: 0.18 / 0 → **0.30 / 0.15** (colours, offsets and every
other setting unchanged, so the overlap rule, at most 4 alive, and the 60-particle peak still hold). Proposed by Claude
after Shriram's verdict; **approved by Shriram** ("approve r1"). Claude did not propose `lifetime` 1.15 → 1.6, because
that would change the overlap count to 5, the peak to 75 and the cleanup time.

**Claude's prediction for r1** (same seed, so identical motion; only the fade changes): trig+0, +2, +5 identical to r0;
trig+10 almost identical, a touch denser; trig+20 a clearly visible soft puff, "about twice r0's opacity", where r0 was
a faint ghost; trig+25 still a faint puff where r0 was gone; trig+30 very faint; trig+40 gone. Visible for about 1.1 s
instead of 0.8 s.

**Claude's comparison of r1 with the prediction** (`captures/footstep_scuff/r1-dark/`; mean brightness change in the
scuff patch against the frame before the trigger, 0–255):

| | trig+0 | +2 | +5 | +10 | +15 | +20 | +25 | +30 | +40 |
|---|---|---|---|---|---|---|---|---|---|
| r0 | 70.9 | 73.5 | 76.7 | 74.1 | 64.5 | 47.7 | 2.2 | 1.5 | 1.0 |
| r1 | 70.9 | 73.5 | 76.7 | 75.8 | 71.4 | 64.8 | 52.5 | 36.9 | 1.0 |

- **Matches:** trig+0 to +5 are identical (trig+0 is pixel-identical); +10 is a touch denser; +40 is gone in both; the
  puff now lasts to about +30 (1.0 s) instead of +20 (0.67 s).
- **Doesn't match:** at +20 the puff is 1.36× r0's brightness change, not "about twice"; at +25 and +30 it is clearly
  visible, not "faint" and "very faint". **Explanation:** ten SoftDust quads overlap at the centre, so their alphas stack;
  the predicted per-particle alpha (0.24 at +20, 0.07 at +30) understates the stacked coverage, and the brightness
  change is not linear in alpha. The scuff outlasts the prediction, in the direction Shriram asked for.
- **Under the bulbs** (`r1-lit/`, captured after the change): the cream puff is lighter than the warm deck and reads
  against it from trig+0 to about +30; gone by +40. In both strips the darker FineGrit grains are not distinguishable
  from the puff (Claude's claim; Shriram to judge in play).

**My verdict** (Shriram, running preview, 1280×720): **kept** — "keep it", because "the puff now lingers about a second,
long enough to notice each step, and doesn't build up." *(This wording is the example Claude offered when asking for
a reason; Shriram adopted it as their verdict. "Doesn't build up" can only be judged with repeated steps, so it is
re-checked in normal play once the trigger is wired: TEST-REPORT A6 human checks.)*

**Strips:** `captures/footstep_scuff/r0-dark/`, `r0-retrigger/` (before); `r1-dark/`, `r1-lit/` (after). All fixture
captures.


---

## 2026-11-08 — Effect A, revision r2 (observation-driven, from normal play)

**What I saw** (Shriram, the real game, 1280×720, after r1; screenshot `evidence/a6/effect-a-play/r1-walking-by-pool.png`):
"the scuff is kinda unnatural ... it doesn't look natural, and the scuff only appears in the backward leg - left leg.
other than that walking through darkest stretches and lightest stretches i see it clearly and yes it is ankle size at
normal window size and yes everything feels the same as before"

**Claude's reading of the play screenshot and r1:** each scuff reads as a solid white "cotton ball" with a clean, lumpy
outline. Cause proposed: SoftDust's texture is fully opaque out to 60 % of its radius, so ten stacked quads make a solid
shape. The back-leg position follows from A.4 (scuffs at Hari's centre; no per-foot positions exist): Shriram chose to
**keep** it and record it as a known limitation. Shriram's "floating" refers to Hari's sprite against the floor (A3 art),
out of scope.

**Change:** SoftDust `albedo_texture` gradient: offsets 0 / 0.6 / 1, alpha 1.0 / 0.4 / 0 → **0 / 0.45 / 1, alpha
0.85 / 0.3 / 0**. Proposed by Claude, **approved by Shriram** ("approve r2"). Config test now reads the gradient (128/128).

**Claude's prediction for r2:** every frame dimmer and softer; the solid lumpy outline at trig+2 to +5 becomes a hazy
patch with the floor showing through the edges; peak brightness down "by roughly a third to a half"; the tail fainter
than r1 but still there; risk: harder to see under the bulbs.

**Claude's comparison** (`r2-dark/` vs `r1-dark/`, same brightness measure as r1):

| | trig+0 | +2 | +5 | +10 | +15 | +20 | +25 | +30 | +40 |
|---|---|---|---|---|---|---|---|---|---|
| r1 | 70.9 | 73.5 | 76.7 | 75.8 | 71.4 | 64.8 | 52.5 | 36.9 | 1.0 |
| r2 | 61.4 | 64.4 | 67.3 | 65.6 | 60.4 | 53.7 | 42.0 | 28.3 | 1.0 |

- **Matches:** dimmer and softer at every frame; at trig+5 and +10 the puff separates into soft round blobs instead of
  one solid lump; the tail is still there at +30 and gone at +40.
- **Doesn't match:** brightness fell by **about 13–14 %**, not a third to a half. Explanation: the dense centre of the
  stacked quads still saturates; the softer falloff mainly changed the edges, which is what changed the look.

**My verdict** (Shriram, running preview, 1280×720): **kept** — "they look like dust now and not like cotton balls and
i can see them on dark and lit floors, let's keep this".

**Strips:** `captures/footstep_scuff/r1-dark/`, `r1-lit/` (before); `r2-dark/`, `r2-lit/` (after). Fixture captures.

---

## 2026-11-08 — Effect B, revision r1

**Frame numbering** as for Effect A: the preview's "frame 10" (moths switched on) is file 9; "frame 70" (condition ends)
is file 69. The strip keeps files 8 (before), 9, 29, 69, 84 and 144 (the brief's 10, 30, 70, 85, 145).

**What I saw** (Shriram, running preview, 1280×720, before reading any frame; screenshots in
`evidence/a6/effect-b-r0-first-look/`): "this is what i see ... do you see dots there" — Shriram could not see the moths.

**Claude's reading of r0** (`captures/string_light_moths/r0/`, fixture, Hari under the middle span, seeds 101/202/303):
- A difference against file 8 finds three small clusters on the bulb line, one per span, from file 9 on: the effect is
  there and placed as the brief says.
- Zoomed (`evidence/a6/effect-b-r0-first-look/claude-zoom-frame8-vs-30-middle-span.png`), each moth is a **1–3 px
  speck**. The brief's real-world wingspan (0.05–0.08 m) is about 3 px at the camera's ~8 m from the bulbs.
- **Background:** from the deck camera the bulbs hang in front of the pale villa wall and the lit amber windows, not the
  near-black sky that B.2 planned for. Pale cream on pale is the weakest contrast.
- Against the intent: placement and timing as briefed; size and contrast don't read.

**Change r1:** moth `QuadMesh` size 0.07 × 0.045 m → **0.21 × 0.135 m** (3×). Proposed by Claude, **approved by
Shriram** ("approve B r1").

**Claude's prediction for r1:** 1–3 px specks become 6–10 px shapes whose two-wing outline starts to show; the clusters
become noticeable at normal size; expected to stay weak against the pale wall (cream on pale).

**Claude's comparison of r1:** changed pixels against file 8 rose from 1242 to 1730 (file 29) and 2587 to 3096 (file
69), far less than a 3× size would suggest. Zoomed 4× (`evidence/a6/effect-b-r0-first-look/claude-zoom-r1-frame29-middle-span.png`)
each moth shows two pale wing dots and a body line, as predicted, but only the bright core is visible. Shriram, live:
still could not see them (`evidence/a6/effect-b-r0-first-look/3-r1-live-shriram.png`). Claude blamed contrast (cream on
pale) and proposed r2.

**Verdict on r1:** kept underneath r2 (Shriram approved r2 on top of it rather than reverting).

---

## 2026-11-08 — Effect B, revisions r2 and r3

**Change r2:** moth `color_ramp` colours cream (#D8CAB0, #E9DFC9, #EFE6D2) → **dark umber (#3B2F25, #4A3B2E)**, alphas
unchanged. Proposed by Claude, **approved by Shriram** ("approve br2").

**Claude's prediction for r2:** each moth a dark flickering shape that stands out clearly against the windows and the
wall; vanishes where it crosses the dark poles.

**Process note:** the first r2 capture was written at 18:40:33, before the change landed at 18:41:19, and stopped at
frame 91; Claude discarded it and Shriram recaptured.

**Claude's comparison of r2** (`r2/`): the moths are darker than r1 but just as faint, grey smudges, not dark shapes
(`evidence/a6/effect-b-tuning/claude-zoom-r0-r1-r2-file29.png`); changed pixels 1379 at file 29. **The prediction
failed.** Shriram, live: still no visible moths (`evidence/a6/effect-b-tuning/r2-live-shriram-*.png`).

**Root cause, found by Claude after r2:** the moth texture the Step 5 agent generated
(`godot/tools/moth_texture.gd`) squared its wing falloff, so the "wings" were mostly haze: **16 of 2560 texels above
0.8 alpha** (`evidence/a6/effect-b-tuning/claude-moth-texture-before-r3-6x.png`). Size (r1) and colour (r2) were
multiplying an almost transparent image. Claude's readings of r0 and r1 blamed size and contrast and missed this; it
took three observations from Shriram that the moths could not be seen.

**Change r3:** the moth texture: solid wings and body with a narrow soft edge (`smoothstep` instead of the squared
falloff), regenerated by `godot/tools/write_moth_texture.gd`: **794 texels above 0.8 alpha**
(`evidence/a6/effect-b-tuning/claude-moth-texture-r3-6x.png`). Proposed by Claude, **approved by Shriram** ("approve
Br3"). The config test now counts the solid texels (255/255).

**Claude's prediction for r3:** each moth a solid two-wing silhouette about 10–14 px wide, clearly visible against the
windows and the wall, reading as a moth; flutter now visible; harder to see against the dark poles.

**Claude's comparison of r3** (`r3/`; this run stopped at frame 114, so the strip ends at file 84): changed pixels
against file 8: file 9 **1313** (r2: 170), file 29 **5108** (r2: 1379), file 69 6404, file 84 6493. The moths show as
two-winged shapes in clusters around all three spans (`evidence/a6/effect-b-tuning/r3-live-shriram.png`).
- **Matches:** visible two-wing shapes at normal size, around the bulbs, fluttering.
- **Doesn't match:** they read as **pale grey**, not dark umber: the solid wing texels are near-white and the umber
  ramp darkens them less than predicted against the bright wall. They are visible because they are now solid, not
  because they are dark.
- The fade after the condition ends was checked on r0 and r2: the bulb band at file 144 differs from file 8 only by a
  one-pixel camera settle, so the moths are gone, as §E predicts.

**My verdict** (Shriram, running preview, 1280×720): **kept** — "it reads as moths".

**Strips:** `captures/string_light_moths/r0/`, `r1/`, `r2/`, `r3/`. All fixture captures.

---

# Assignment 7 — the startled flinch (cutout rig, `startled` clip)

Strips are fixture captures of `godot/previews/hari_anim_preview.tscn` (the real slice, HUD hidden; loop 2 starts on
log frame 10, so clip frame k is log frame 11 + k; the one-frame hold at log frames 10–11 is the callback-order lag
CHANGE-BRIEF Part F predicts). Movie Maker, 30 fps, Forward+, Apple M1 Pro, started by Shriram. Only the trigger and
phase-boundary frames are kept (`captures/startled/r<N>/`), with the preview's per-frame log in `logs/`.

**Correction (Claude, 2026-11-22 ~19:10).** Movie Maker's file `frameN.png` shows **log frame N + 1** (a 60-frame run
writes files 0–59), as A6 already recorded above ("frame 10" is `frame00000009.png`). Claude first labelled the PNGs
as if file N were log frame N, so the files kept for r0 and r1 show clip frames **one later** than first labelled:
file 10 + k is clip frame k. The kept files 9, 10, 11, 14, 17, 23, 29, 38, 46, 47 show clip frames 0 (the trigger
frame), 0, 1, 4, 7, 13, 19, 28, 36, 36 (held). The phase boundaries 6 and 18 themselves weren't kept in r0. The strip
images were relabelled. Every number quoted from the logs below was right, because the logs are per log frame. The
final r1 strip at the exact boundaries is `captures/startled/r1b/` (files 10, 13, 16, 22, 28, 37, 45, 46 = clip frames
0, 3, 6, 12, 18, 27, 35, 36).

## 2026-11-22 — r0 (as built from the brief)

- **Strip:** `captures/startled/r0/` (files 9–11, 14, 17, 23, 29, 38, 46, 47 = clip frames 0, 0, 1, 4, 7, 13, 19, 28,
  36, 36; `strip_FIXTURE.png`), log
  `logs/startled_r0_frames.log`. Commit `874d180`.
- **Shriram's first verdict (preview, before Claude read anything):** "it works exactly as expected".
- **Shriram in play, after watching both facings:** "everything is perfect and exactly the way it should be, i tried
  both facing right and left, the startle worked as expected". Then, asked whether anything would make it better:
  **"the flinch felt like a pendulum, he flinched back and then came forward, the motion of him going back like this
  felt a bit unnatural and robotic and not very natural."**
- **Claude's reading of r0 (a claim):** the lean shows (11° at clip frame 6, still back at 12 and 18), no gap at the
  waist at this size, mostly recovered by 27, neutral and held at 36; every logged value matches Part D's keys. Two
  possible disagreements with the table: the feet leave the floor by ~9 cm at frames 6–18 (the 0.05-height jolt reads
  as a small hop), and the startup eases in — at clip frame 3 Hari is only 25 % of the way to the peak (jolt 0.022 of
  0.0875 m, lean 2.8° of 11°), because the startup key's transition is 2.0, a value Claude chose in the bake tool,
  not one from the brief.
- **Where motion and table disagree (Claude, after Shriram's observation):** Part D calls the startup a "quick upward
  jolt". With transition 2.0 the body accelerates all the way into frame 6 and reverses there: speeding into the
  turnaround and swinging back out is a pendulum's motion. A startle is fastest on its first frame and brakes into
  the tense pose.

## 2026-11-22 — r1 (observation-driven: "felt like a pendulum")

- **Change (one, approved by Shriram: "Approve 0.4"):** the startup key's transition (frame 0, on the Root position,
  Root scale and Waist rotation tracks) 2.0 → **0.4** (eases out: fastest at frame 0). Key frames 0/6/18/36, their
  values, the 36-frame length and the other transitions are unchanged. Made in `godot/tools/bake_hari_clips.gd`
  (`FLINCH_TRANSITIONS`), re-baked; the read-back now pins the transitions. CHANGE-BRIEF Revision 2.
- **Claude's prediction, before the capture:** clip frame 3 (first labelled "png 14"; it is file 13) ≈ 82 % of the way to the peak (jolt ≈ 0.072 m,
  lean ≈ 9°) against 25 % in r0; clip frame 1 (file 11) ≈ 37 % (r0 ≈ 3 %); frames 6–36 (file 16 on) identical to r0. In
  play: a snap back that settles into the held pose instead of a swing through it. If the pendulum feel comes from the
  recovery rather than the startup, this won't remove it.
- **Strip:** `captures/startled/r1/` (files 9–14, 17, 23, 29, 38, 46, 47 = clip frames 0, 0–4, 7, 13, 19, 28, 36, 36;
  `strip_FIXTURE.png`; `compare_r0_r1_FIXTURE.png`, r0 on top, r1 below, files 10/11/14/17/29 = clip frames
  0/1/4/7/19), log `logs/startled_r1_frames.log`.
  Captured by Shriram, Movie Maker 30 fps.
- **Claude's comparison with the prediction (a claim):** as predicted. The r1 log reads jolt 0.0320 m / lean 4.0° at
  clip frame 1 (37 %) and 0.0720 m / 9.1° at clip frame 3 (82 %), against 0.0219 m / 2.8° at frame 3 in r0. Frames 6,
  12, 18, 27, 35 and 36 log the same values as r0. In the comparison strip, r1 at clip frame 4 (file 14; first
  labelled "clip 3", see the correction above) already shows most of the lean and lift, where r0 is still nearly
  upright; clip frames 7 and 19 look the same in both.
- **Shriram's verdict in play:** "now i feel this is much more natural way of startling, when he's shocked". **Kept.**
- **Final strip at the exact boundaries:** `captures/startled/r1b/` (files 9, 10, 13, 16, 22, 28, 37, 45, 46 = the
  trigger and clip frames 0, 3, 6, 12, 18, 27, 35, 36; `strip_FIXTURE.png`), log `logs/startled_r1b_frames.log`,
  recaptured by Shriram with the kept r1 clip. The log matches every Part D key and the r1 transitions (clip 3: 0.0720
  m, 9.1°). Claude's reading (a claim): neutral at 0; already lifted and leaning at 3; peak lean at 6 (Active); still
  back at 12; easing at 18 (Recovery); nearly neutral at 27; neutral and held at 35–36.

