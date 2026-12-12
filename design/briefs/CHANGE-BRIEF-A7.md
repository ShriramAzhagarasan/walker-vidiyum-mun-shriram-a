# Change brief: Assignment 7, two animations (A7)

*Revision 1, 2026-11-21, committed before the first setup prompt.*
*Authorship: Parts A–L are Shriram's. In Shriram's words: "Parts A–L drafted with ChatGPT assistance, subject to my
review and approval. Claude prepared §0 and the section headings. I will record ChatGPT's assistance in `SOURCES.md`."
Shriram pasted them in the chat on 2026-11-22, and Claude placed them unchanged except for:
- four edits Shriram approved after Claude's engine check, marked **[E1]–[E5]** in the text: E1, flat rig parts; E2,
  facing through two walk clips and `StartleRig.scale.x`; E3, the adapter node as the authority; E4, the flash ends at
  frame 36; E5, the Part G row for `StartleRig` means `Root` and its children;
- two choices Shriram made from options Claude laid out (the step bob and the walk's start phase, end of Part C);
- Part D's reference status, replaced with wording Claude proposed and Shriram chose.

Shriram also chose the two clips (Hari's walk cycle as the sprite loop, a STARTLED flinch as the cutout-rig action)
from options Claude laid out. Claude wrote §0 (project facts, each checked in the files or in the engine) and the
headings, and chose no value, rule, prediction or frame count. Later changes go in dated revisions at the bottom; this
text is not rewritten.*

The A6 brief is at tag `a6` and archived in `design/briefs/CHANGE-BRIEF-A6.md`; earlier briefs are in `design/briefs/`.

---

## 0. Project facts (Claude, checked 2026-11-21)

**Engine.** Godot 4.7.2.stable.official.ed1daf0bf, Forward+ (`godot/project.godot:38`), viewport 1280×720
(`project.godot:31-32`). Physics runs at the default 60 ticks/s (no `physics_ticks_per_second` in `project.godot`;
read back as 60) with `physics/common/physics_interpolation=true` (`project.godot:43`). Both clips play in the 3D
game scene `res://scenes/slice.tscn`. Today there is no `AnimationPlayer`, `AnimationTree` or `Skeleton3D` anywhere in
`godot/`.

**The player's state machine.** `Story` (autoload, `godot/autoload/story.gd`) owns Hari's shown state:
- `STATES` = IDLE, WALK, TALK, PHONE, NOTES, OVERHEAR, STARTLED, KEYS, WHITEOUT, RELIEF (`story.gd:16`).
- `hari_state` is a held base state with an optional queued "flash" shown on top (`story.gd:25,122-131`).
  `hari_state_changed(state)` is emitted only when the shown state changes (`story.gd:127-131`).
- Flash lengths: `FLASH_SECONDS = {NOTES: 1.5, STARTLED: 1.2, KEYS: 1.5}` (`story.gd:17`). The flash timer counts down
  with `delta` in `Story._process`, the process tick (`story.gd:45-56`). Story is pausable (it sets no `process_mode`).
- WALK/IDLE come from `set_moving()` (`story.gd:58-60`), which Hari calls every physics tick (`hari.gd:62`).
- Movement is locked during dialogue, during any flash, and outside NIGHT (`story.gd:62-63`).

**When STARTLED shows.** On every loop from loop 2 on (`story.gd:176-183`):
1. `flash_state("STARTLED")` queues a 1.2 s flash. The shown state becomes STARTLED and the signal fires once.
2. `start_conversation("amma_call_repeat")` opens. Its first three lines, D8, D8b and D8c, also set the base state to
   STARTLED (`godot/data/dialogue.json:42,49,56`).
3. So the shown state stays STARTLED from the loop start until the flash has ended **and** D8c has been advanced past.
   The signal doesn't fire again when the flash ends, because base and shown are both STARTLED.
4. E advances a line no sooner than `MIN_LINE_SECONDS = 0.15` s after it shows (`story.gd:19,134`). While the flash
   is up, advancing lines doesn't change the shown state, because the flash is on top. Moving is locked throughout.
5. A new loop starts 4 s after a crash (`loop_state.gd:60-63`). Hari is teleported to `HARI_START = (7.5, 0, 1.0)`
   (`godot/scenes/slice.gd:16,101-103`), which is under the string lights: the lit stretch of the deck.

**Hari's sprite today.** `Hari` is a `CharacterBody3D` (`slice.tscn:239`, start `position = (7.5, 0, 1)`) with:
- a `Sprite` child of type `Sprite3D` (`slice.tscn:246`), script `godot/scenes/billboard_art.gd`
  (`extends Sprite3D`, fixed-Y billboard, unshaded, `pixel_size = height_m / texture height`, `:1-35`);
- a `StateLabel` (`Label3D`, `slice.tscn:253`).

**Writers to `Hari/Sprite` today: only `hari.gd`.**
- The texture, through `set_art()`: the distance-driven walk swap (`hari.gd:72-73`) and the per-state image
  (`hari.gd:83-88`, connected at `:39`).
- `position.y` (step bob, `hari.gd:76`).
- `flip_h` (facing, `hari.gd:80`).
- `scale` (idle breath and turn squash, `hari.gd:81`).

The rest of `hari.gd` is movement (`_physics_process`, `hari.gd:42-63`), which is out of scope.

**Walk today.**
- One frame per `STRIDE_M = 0.42` m of travel: `frame = int(_travel / STRIDE_M) % 4` (`hari.gd:11,72`), over
  `walk_1..4.png`.
- At `WALK_SPEED = 2.2` m/s (`godot/logic/hari_spec.gd:7`), a 4-frame cycle is 1.68 m = 0.764 s, i.e. 5.24 frames/s.
- The bob is lowest (foot contact) at `_travel / STRIDE_M = 2k + 0.5`, the middle of frames 1 and 3 (`hari.gd:74-75`).
- **A6 dependency:** the A6 footstep scuff reads `hari._travel` with its own `STRIDE_M = 0.42`
  (`godot/effects/footstep_scuff_trigger.gd:3,9-21`). As long as `_travel` is unchanged, the scuff is unchanged.

**The walk frames (the sheet's source).** All are FLUX.2 [klein] 4B reference edits made under A2's rules, recorded in
`ASSET-LOG.md:25,31,180` and `SOURCES.md:20`.
- `walk_1.png` is byte-identical to `walk.png`: a contact pose, 282×692 px.
- `walk_3.png` is a second contact pose, 286×692 px.
- `walk_2.png` and `walk_4.png` are both byte-identical to `idle.png`: the passing pose, 252×692 px.
- Every frame was "padded, centred on legs, feet 4 px above bottom" (`ASSET-LOG.md:25,31,180`).
- The widths differ, so a sheet needs a uniform cell at least 286 px wide, with each frame centred in it.
- The raw FLUX outputs aren't in git; the committed PNGs are the originals.

**Other art and sprite facts.**
- `startled.png` is 296×692 px.
- In 4.7.2, `Sprite3D` has `hframes`, `vframes`, `frame` and `frame_coords` (read back).
- `billboard_art.gd:33` takes `pixel_size` from the whole texture's height. That's correct for a one-row sheet and
  wrong when `vframes > 1`.

**Input and tests.**
- `Controls` polls actions in `_process` with `Input.is_action_just_pressed` and `Input.get_vector`
  (`godot/autoload/controls.gd:11-41`).
- Interact is E or Space, pause is Esc or P (`godot/logic/input_setup.gd:9,13`).
- The test harness injects keys with `Input.parse_input_event` (`godot/tests/harness.gd:47-53`). `steps(n)` waits for
  n pairs of physics frame and process frame (`harness.gd:42-45`).

**Animation API in 4.7.2** (read back headless on this machine):
- `Animation.step` defaults to 0.0333333 (1/30 s) and `length` to 1.0.
- `loop_mode` defaults to `LOOP_NONE` (0); `LOOP_LINEAR` = 1 and `LOOP_PINGPONG` = 2. There is **no** boolean `loop`
  property on `Animation`.
- `UPDATE_CONTINUOUS` = 0, `UPDATE_DISCRETE` = 1, `UPDATE_CAPTURE` = 2.
- `AnimationPlayer.callback_mode_process` defaults to `ANIMATION_CALLBACK_MODE_PROCESS_IDLE` (the process tick);
  `ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS` is the physics tick.
- `AnimationPlayer` has `speed_scale`, `current_animation`, `root_node` and `autoplay`, and no `playback_speed`.

**Background.**
- The deck at night: the darkest stretch is the gate end (x < 5). The lightest is under the string lights, between
  x ≈ 4 and 21 (`godot/scenes/slice.gd:208`).
- STARTLED always begins at `HARI_START`, x = 7.5, in the lit stretch. The walk can be seen anywhere on the deck.

---

## Part A — The two clips

### A.1 — Walk cycle (sprite, loops)

The walk cycle communicates Hari's movement through alternating foot-contact and passing poses. It should make his steps feel connected to how quickly he moves, rather than looking like an animation running independently.

- **Object:** `Hari/WalkSheet`, a `Sprite3D`.
- **Route:** Four-frame sprite sheet animated by `AnimationPlayer`. **[E2: two clips, `walk_right` and `walk_left`, identical except that each keys `flip_h` (false / true) beside the frame.]**
- **Authority:** **[E3: the presentation adapter `Hari/AnimState` (`godot/scenes/hari_anim_state.gd`), reading]** `Story.hari_state_changed`, with movement speed read from Hari.
- **Behavior:** Loops while WALK is shown, stops when Hari changes state.

I chose a sprite sheet because the existing artwork already provides four usable frames. It avoids creating unnecessary geometry for ordinary walking.

### A.2 — Startled flinch (cutout rig, commits)

The flinch communicates Hari's sudden reaction at the beginning of a repeated loop. I want a quick upward jolt, a backward lean, and a slower recovery. It should look involuntary rather than like a deliberate movement.

- **Object:** `Hari/StartleRig`.
- **Route:** A cutout rig with separate legs and torso.
- **Authority:** **[E3: the presentation adapter `Hari/AnimState`, reading]** `Story.hari_state_changed("STARTLED")`.
- **Behavior:** Plays once on entry, completes its 1.2-second action, and holds its ending pose until the shown state changes.

The cutout route allows the upper body to move independently of the legs, which a single flat sprite cannot demonstrate.

## Part B — The sheet

**Source:** The existing `walk_1.png`, `walk_2.png`, `walk_3.png`, and `walk_4.png`, originally created using FLUX.2 [klein] 4B reference edits for A2.

**Author and rights:** My project artwork, created with AI assistance under the A2 asset rules. The model and provenance are recorded in `ASSET-LOG.md` and `SOURCES.md`. Checked against the project records dated November 21, 2026.

| Setting | Value |
|---|---|
| Cell size | 286 × 692 px |
| Grid | 4 horizontal × 1 vertical |
| Output dimensions | 1144 × 692 px |
| `hframes` | 4 |
| `vframes` | 1 |
| Frame order | walk_1, walk_2, walk_3, walk_4 |
| Horizontal offsets | 2, 17, 0, 17 px |

I will retain the four committed PNGs as source assets. A committed `scripts/pack_hari_walk.py` script will generate the new sheet beside the source artwork, centering each frame within its cell without resizing it.

The one-row layout preserves the existing billboard sizing behavior, because the sheet's height stays at 692 pixels. The frame sequence is contact, passing, contact, passing.

## Part C — Cycle spec, walk

- **Frames:** 4.
- **Base rate:** \(2.2 / 0.42 = 5.2381\) frames/s.
- **Frame interval:** approximately 0.19091 seconds.
- **Cycle duration:** approximately 0.76364 seconds.
- **Loop mode:** `Animation.LOOP_LINEAR`.
- **Frame-track update mode:** `Animation.UPDATE_DISCRETE`.
- **Animation.step:** approximately 0.19091 seconds.

The frame keys are placed at 0.00000, 0.19091, 0.38182 and 0.57273 seconds. The final frame remains visible until the animation ends at 0.76364 seconds.

The gap between the last key and the loop boundary is one frame interval. No extra first-frame key is placed at the end.

**Speed decision:** The cycle follows Hari's movement speed.

While WALK is active:

`speed_scale = horizontal_speed / 2.2`

This makes the animation run at its baseline rate when Hari moves at 2.2 m/s. The adapter resets `speed_scale` to 1.0 before STARTLED or other non-walk animations.

This should reduce foot sliding while preserving the existing `_travel` calculation used by the A6 footstep scuff.

*(Added 2026-11-22 before commit, Shriram's choices from options Claude laid out:)*
- **Step bob.** Each walk clip also keys a bob on `WalkSheet:position:y`. It's a continuous track that reproduces
  `hari.gd`'s bob (`BOB_M = 0.035` m, `hari.gd:12,74-76`): lowest in the middle of the contact frames (0.5 and 2.5
  intervals), highest in the middle of the passing frames (1.5 and 3.5 intervals), half-way at 0 and at length. Its
  seam rule is the continuous-track rule: the value at 0 equals the value at length.
- **Start phase.** On entering WALK, the adapter seeks the walk clip to `fmod(_travel, 1.68) / 2.2` s. The frame shown
  is then the frame today's `int(_travel / 0.42) % 4` would show, so the A6 scuffs stay on the contact frames. The
  adapter reads `_travel`; it never writes it.

## Part D — Phase table, startled flinch

**Reference plan:** I will use a side-on, 30 fps recording of my own startled movement, counting from the first visible recoil to the recovered stance.

**Reference status:** *(Replaced 2026-11-22 before commit, Shriram's choice of the wording Claude proposed:)*
I tried a found clip (https://www.youtube.com/watch?v=-VEN64Wzg5U, ViralHog, 30 fps). It is a top-down doorbell view.
The reaction onset (head turn, about frame 300) to hand-at-chest (about frame 318) is about 18 frames, but there is
no side-on lean and the recovery leaves the shot, so it could not be measured. The counts below are design targets,
not measurements; the frame strip and play will test them. (The clip is not committed or shown; only its link is
cited. The frame numbers are Claude's reading of contact sheets.)

**Animation frame rate:** 30 fps.

**Animation.step:** `1.0 / 30.0` seconds.

**Total duration:** 36 frames = 1.2 seconds.

| Phase | Frames (begins on) | What the player may do | What the game reads |
|---|---|---|---|
| Startup | 0–5 (frame 0) | No movement; E may advance dialogue under the flash | STARTLED remains shown; flash timer counts down |
| Active | 6–17 (frame 6) | Same restrictions | STARTLED remains shown; movement stays locked |
| Recovery | 18–35 (frame 18) | E may advance dialogue; movement stays locked while blocked by Story | **[E4: The flash ends at frame 36 (1.2 s), when the clip ends;]** the base dialogue state can keep STARTLED shown |

### Rig hierarchy

```text
Hari
└── StartleRig
    └── Root (Node3D, feet pivot)
        ├── Legs (Sprite3D)
        └── Waist (Node3D)
            └── Torso (Sprite3D)
```

**[E1: `Legs` and `Torso` are flat `Sprite3D`s with billboard disabled, facing +z. A billboarded sprite ignores its
parent's rotation, so the Waist's rotation would move the torso without tilting it. At loop start (x = 7.5) the camera
is the "deck" preset, straight in front of Hari along +z (`godot/scenes/camera_rig.gd:7`).]**

A committed `scripts/split_hari_startled.py` script will split my existing `startled.png` into upper and lower images at the waist. The script will preserve their alignment, scale, and transparency.

**Motion keys (proposed):**

| Frame | Root position / scale | Waist rotation |
|---|---|---|
| 0 | Original position, scale 1.0 | 0° |
| 6 | Upward jolt of 0.05 character heights, Y scale 0.93 | 11° backward |
| 18 | Height 0.04 character heights, Y scale 0.96 | 8° backward |
| 36 | Original position, scale 1.0 | 0° |

The Root also expands slightly in X, reaching 1.04 at frame 6 and 1.02 at frame 18. Transform values interpolate smoothly between keys.

The legs and torso move together during the jolt, while the torso also rotates independently around the waist. This makes it a two-part rig rather than a single sliding image.

After frame 36, the rig holds the recovered geometry. Hari still displays the startled artwork if Story's shown state remains STARTLED. The animation does not change Story's state or shorten the dialogue.

## Part E — State machine

`Story` remains the only owner of Hari's gameplay state. The animation adapter only presents what Story reports.

| Shown state | Presentation |
|---|---|
| WALK | Play looping `walk` **[E2: `walk_right` or `walk_left`, by Hari's facing]** |
| STARTLED | Play one-shot `startled` |
| IDLE | Show existing Sprite |
| TALK, PHONE, NOTES, OVERHEAR, KEYS, WHITEOUT, RELIEF | Show existing per-state Sprite artwork |

The adapter responds to `Story.hari_state_changed` rather than inventing another gameplay state machine.

A transition into WALK starts the cycle. A transition into STARTLED stops the walk and starts the flinch from the beginning. A transition into any legacy state hides the new animation objects and returns presentation to the existing Sprite.

The adapter must not restart STARTLED when the flash timer expires if the shown state is still STARTLED because of dialogue.

**Interrupt rules:** During STARTLED, movement and ordinary state changes remain governed by Story. E may advance dialogue underneath without interrupting the clip. Pause freezes playback and the Story flash timer. A repeated request that does not produce a new shown-state transition must not restart the clip.

## Part F — Two clocks

The shared `Hari/Animator` uses:

`AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE`

Both clips therefore advance on the process tick.

The STARTLED flash timer also advances in `Story._process`, so the committing animation and its gameplay timer use the same kind of tick.

Movement and velocity updates occur on the physics tick at 60 Hz, or approximately 0.01667 seconds per tick.

A state signal and animation update may still be observed one process frame apart because of callback ordering. At 30 fps, that is up to approximately 0.03333 seconds; at 60 fps, 0.01667 seconds; at 144 fps, 0.00694 seconds.

Using the same process clock avoids cumulative drift between the STARTLED timer and animation. Tests should still check their boundary alignment.

## Part G — One authority

| Animated node or property | Sole writer |
|---|---|
| `Hari/WalkSheet` frame, visibility, transforms | `Hari/Animator` |
| `Hari/StartleRig` visibility and keyed transforms | `Hari/Animator` |
| Existing `Hari/Sprite` artwork, scale, facing, bob and visibility | `hari.gd` |
| Story gameplay state and flash timer | `Story` |
| Animation selection and `speed_scale` | New presentation adapter |

Only the presentation adapter calls `Animator.play()`.

`hari.gd` stops performing its old distance-driven sprite swap. During WALK and STARTLED, it hides the old Sprite but retains ownership of its existing properties.

**[E2: Facing. A billboarded sprite also discards the sign of its parent's scale, so a mirrored pivot can't flip
`WalkSheet`. `WalkSheet:flip_h` is keyed in `walk_right` (false) and `walk_left` (true), so `Hari/Animator` stays its
only writer. The adapter picks the clip by Hari's facing; when facing flips mid-walk, it switches clips at the same
playback position. `StartleRig`'s parts are flat (E1), so they mirror through `StartleRig.scale.x = -1`, written only
by `hari.gd`, the facing owner. `Hari/Animator` keys `Root`, `Waist` and their children, never `StartleRig` itself.]**
**[E5: so the table's "`Hari/StartleRig` visibility and keyed transforms" row means `Root` (where visibility is keyed)
and its children.]**

No other script should directly change the WalkSheet's animation frame or the rig's keyed transforms.

## Part H — Boundaries

This change is presentation-only.

I will preserve movement and collision behavior, `WALK_SPEED`, `_travel`, `STRIDE_M`, Story transitions, dialogue timing, input bindings, pause rules and the existing A6 footstep scuff behavior.

I will not change the 1.2-second STARTLED flash or move its timer into the animation system.

The older per-state Sprite artwork must continue working for all states outside WALK and STARTLED.

The A5 shader files, existing particle effects and unrelated scenes remain untouched.

Generated sprite and cutout assets must be reproducible from committed scripts and the committed original images.

## Part I — Evidence split

| Rule | Read-back / pin / strip / my eyes, and how |
|---|---|
| Sheet dimensions and frame order | Read-back of the generated image and Sprite3D properties |
| Walk loop and seam | Animation key read-back plus frame strip across the wrap |
| Speed matching | Pin at zero, half and full movement speed; inspect walking |
| STARTLED phase timing | Read-back of keys; 30 fps strip at phase boundaries |
| Rig has two independently moving parts | Read-back of node hierarchy and transform tracks; visual inspection |
| STARTLED is not restarted by E | State pin test with repeated dialogue input |
| Pause freezes the animation and timer | Pin timer and playback position before, during and after pause |
| Footstep scuff unchanged | State test plus comparison in the running game |
| Facing and artwork alignment | Visual inspection in both directions |
| Readability under different lighting | My eyes, using the dark and lit deck stretches |

Headless tests establish property values and state behavior. Rendered strips and direct inspection establish visual quality.

## Part J — Frame strip

The main STARTLED strip will use Hari's loop-start position, x = 7.5, under the string lights.

**Trigger frame:** The first process frame on which STARTLED becomes the shown state.

At 30 fps, capture:

| Frame | Expected visual |
|---|---|
| 0 | Starting startled pose |
| 3 | Upward recoil developing |
| 6 | Peak jolt and backward lean |
| 12 | Upper body still leaning back |
| 18 | Recovery begins |
| 27 | Mostly recovered |
| 35 | Almost neutral |
| 36 | Recovered pose held if STARTLED remains shown |

For WALK, capture one complete cycle and the first frame of the next cycle. Check the contact/passing sequence, the wrap interval and the feet.

I will inspect walking in both the dark gate-end stretch and the brighter string-light area.

The first visual pass must also confirm that the cutout seam is invisible and neither character representation unexpectedly overlaps the other.

## Part K — Predicted failures

| Predicted problem | Check that should catch it |
|---|---|
| Unequal original widths cause a shifted or cropped walk frame | Generated-sheet dimension read-back and four-frame strip |
| Duplicate frame or incorrect timing causes a hitch at the loop seam | Strip across the final-to-first-frame transition |
| Continuous frame interpolation causes unexpected sprite changes | Track update-mode read-back and frame-by-frame capture |
| STARTLED restarts when dialogue advances or the flash expires | State pin across E inputs and flash expiration |
| Animation progresses while Story is paused | Compare flash time and animation position throughout pause |
| Torso and legs separate visibly at the waist | Frame strips at maximum lean and maximum squash |
| Walk animation and A6 footstep scuff become misaligned | Gameplay capture and `_travel`/scuff regression test |
| Facing reverses the wrong image or the lean direction | Left/right visual comparison |

I expect the seam and waist alignment to be the most important visual checks because the source images were not originally prepared as cutout rig pieces.

## Part L — Seven short answers

**1. Which route does each clip use?**

WALK uses the sprite-sheet route. Its read-back checks the frame count, sheet layout, discrete track, loop mode and seam timing. STARTLED uses the cutout-rig route, whose read-back additionally checks the hierarchy, separate transform tracks and pose keys.

**2. What happens with continuous frame updates?**

The integer sprite frame can be evaluated through interpolation rather than being held unchanged between keys. This can produce early or unintended frame changes. A discrete track holds each image until its next key.

**3. What is `Animation.step`?**

WALK uses approximately 0.19091 seconds to match its frame spacing. STARTLED uses 1/30 second for measured frame boundaries. Leaving the default 1/30-second editor grid for WALK could cause newly inserted keys to snap away from the intended stride intervals. Existing stored key times must be checked explicitly.

**4. Who owns each animated node?**

`Hari/Animator` owns the WalkSheet and StartleRig animation properties. The presentation adapter selects clips. `hari.gd` still owns the original Sprite. The old distance-based texture swap is removed to prevent conflicting presentation systems.

**5. Which clocks are used?**

Both animations advance on the idle process tick. Story's STARTLED timer also runs on the process tick. Movement is read from the 60 Hz physics tick. The process-tick boundary disagreement may reach one process frame, approximately 0.0333 seconds at 30 fps.

**6. What is the loop seam rule?**

The gap from the last frame key to animation length equals one normal frame interval. There must be no duplicate first-frame key at the end. Otherwise, a contact pose can appear to pause at the wrap instead of cycling naturally.

**7. What about imported rigs and loop settings?**

My cutout rig is constructed from project-owned artwork, not imported as a skeletal animation. Its loop mode lives on the Godot `Animation` resources: WALK uses `LOOP_LINEAR` and STARTLED uses `LOOP_NONE`.

Instead of checking an imported animation library, I will verify a clean checkout with an empty `.godot` cache, regenerate the derived artwork, run the Godot import, and read back the node hierarchy, animation resources, tracks and loop modes.

---

## Revision 2, 2026-11-22 (Startled flinch tuning r1, approved by Shriram; the text above is unchanged)
- **§D motion keys, transitions** (not stated in Part D; Claude had chosen them in the bake tool): the start key on
  frame 0 eases **out** (transition 0.4, fastest at frame 0) instead of in (2.0). Active (1.0) and Recovery (0.5) are
  unchanged, as are the key frames 0/6/18/36, their values and the 36-frame length. Reason: Shriram in play, "the
  flinch felt like a pendulum, he flinched back and then came forward … a bit unnatural and robotic". Record:
  TUNING.md, A7 r0–r1. Verdict pending at the time of this revision.
- *(Added 2026-11-22 after the r1 strip and play:)* Shriram's verdict: "now i feel this is much more natural way of
  startling, when he's shocked". Kept.
