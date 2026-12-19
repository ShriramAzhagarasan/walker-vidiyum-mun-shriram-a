# Change brief: Assignment 9, teach one game-AI technique (A9): goal-oriented action planning for Advay

*Revision 1, 2026-12-11, committed before the first build prompt.*
*Authorship: Shriram chose the technique (GOAP for Advay) from options Claude laid out. Parts A–H are Shriram's,
written with ChatGPT's help (SOURCES.md, Assignment 9) and placed by Claude as noted under each part. Claude wrote §0
(project facts, each checked in the files), the headings and the notes marked as Claude's. Claude drafted D.2 and D.3
from Shriram's D.1, G and H, and Shriram approved them before this commit. Claude chose no objective, rule, exercise,
prediction or budget. Later changes go in dated revisions at the bottom; this text is not rewritten.*

The A7 brief is at tag `a7` and archived in `design/briefs/CHANGE-BRIEF-A7.md`; earlier briefs are in `design/briefs/`.

---

## 0. Project facts (Claude, checked 2026-12-11 at `1861179`)

**Engine and loop.**
- Godot 4.7.2.stable.official.ed1daf0bf, Forward+ (`godot/project.godot`); physics at the default 60 ticks/s.
- `LoopState` (autoload, `godot/autoload/loop_state.gd`) owns the phase, the clock, the keys and knowledge:
  - The night runs 8:00 PM to 5:55 AM in `NIGHT_REAL_SECONDS = 180` real seconds at 1×, ×8 while T is held
    (`:21-25`).
  - The clock advances in `LoopState._process`, the process tick, and stops while a dialogue is open (`:52-58`).
  - Timeline events fire inside `_set_clock()` in order (`:164-175`).
- `Story` (autoload) owns Hari's shown state and the dialogue (A7's authority table); it is not involved in Advay today.

**How Advay decides today: he doesn't.** Advay is a timer event.
- At `ADVAY_TIME` = 1:40 AM (`loop_state.gd:27`), `_set_clock()` sets `flags.ADVAY_DONE` and calls `_advay_arrives()`
  (`:166-168`).
- `_advay_arrives()` (`:177-185`): if `flags.KEYS_SAFE`, he is refused (`advay_arrived(false)`); otherwise
  `keys_holder` becomes `"advay"`, `advay_arrived(true)` and `keys_exchanged` are emitted, and Hari learns `KNOW_KEYS`.
- At `DAWN_TIME` = 5:50 AM, `_dawn()` (`:187-194`) checks one flag: `KEYS_SAFE` → `SAFE_DAWN`, otherwise `CRASH`.
- `KEYS_SAFE` is set only by `ask_about_selvam()` (`:134-143`), available in loop ≥ 2 with both clues and before
  1:40 (`:129-132`).
- Presentation: `slice.gd` shows Advay only after 1:40 (`advay_present()`, `loop_state.gd:101-102`), places him at
  the car on `advay_arrived` and shows the caption `advay_takes_keys` or `advay_refused` (`slice.gd:120-122`,
  `dialogue.json:247-282`), then walks him between `ADVAY_AT_CAR` and `ADVAY_ON_DECK` (`slice.gd:17-18,140-143`).
- Krishna and Manikandan stand in place. Manikandan's conversation is chosen by `manikandan_topic()` (`:107-119`).
- There is no randomness anywhere in Advay's path.

**Tests that pin Advay's behaviour today** (all must keep passing unchanged):
- `test_loop_logic.gd:18-20`: after `ls.test_advance_to(ls.ADVAY_TIME)`, on the very next line,
  `keys_holder == "advay"`, `KNOW_KEYS` is learned, and `manikandan_topic() == "mani_after_advay"`.
- `test_loop_logic.gd:26`: without `KEYS_SAFE`, 5:50 → crash. `:35-40`: with `KEYS_SAFE`, 1:40 → keys stay with
  Manikandan and dawn is safe.
- `test_sound_triggers.gd:84-86,131-132`: the same two outcomes, with exact per-event sound counts
  (`keys_exchanged` = 2 over the scripted two-loop run).
- **Consequence:** whatever decides for Advay must reach the same outcome *within the same clock event*: the tests
  read the result on the line after `test_advance_to(ADVAY_TIME)`, with no frames in between.

**The story the code leaves out** (`design/input/STORY-BIBLE-v1.md` §6–7: Shriram's story; the bible marks Advay's
details as drafted by Claude in A2, "name: Shriram; details Claude"):
- Advay, Vastav's cousin: "Wants: to be the big man at the party. His flaw: ego. After the village boys make him look
  small at midnight, he cannot let it go." (`:63-66`)
- The night's chain (`:88-97`): 10:30 PM argument with Vastav → midnight bottles, Selvam humiliates him → 1:40 he
  takes the keys from Manikandan and sends him to sleep → 4:45 rockets, the fire, Krishna burned → 5:30 he grabs
  Krishna "to the hospital", drunk, on ECR → the crash. "One chain, not three tragedies."
- The slice plays only the 1:40 and dawn links of that chain, so Advay's motive never reaches the player. The A8
  review (instructor): "the game lives or dies on the story … Make the characters and what is at stake compelling
  enough that the player wants to do another loop."

**Input and debug keys.**
- Actions are defined in code (`godot/logic/input_setup.gd:4-17`); there is no AI debug action yet.
- Debug-only F10 (vsync) and F11 (A6 particles) exist (README "Controls").
- Observed 2026-11-25 (scripted run, not yet checked by hand): the Esc that skips the intro can also pause the first
  frame of the slice.

**Is GOAP built into Godot?** No. Godot 4.7.2 has no planner, behaviour tree or utility system. `AStarGrid2D` /
`AStar3D` search graphs of points, not world states, so the planner is written from scratch.

**Source to cite.** Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers Conference 2006
(paper and talk). Any other claim about a shipped game's AI is labelled as our own reading unless a source is cited.

**Test wrapper.** `scripts/run-test.sh` is now the course's A9 version, which takes the project from `GODOT_PROJECT`
(default `godot`) and names logs `logs/<project>_<test>_<rate>.log`. Baseline: `logs/a9-baseline/SUMMARY.txt`.

---

## Part A — The technique
*(Shriram's text, placed 2026-12-12 unchanged except one removal: "GDC Vault+1" after the reference, a citation label
left over from ChatGPT.)*

GOAP (Goal-Oriented Action Planning) is a way of making NPCs decide what to do based on what they want to achieve. Each
action has preconditions, effects and a cost. The AI finds the cheapest valid sequence of actions to achieve its goal.

Unlike a timer or a traditional state machine with predefined transitions, GOAP allows an NPC to adapt its decisions
when the world changes without hardcoding every possible situation.

I want Advay's behaviour to be driven by his ego. After being humiliated by Selvam at midnight, he wants to prove that
nobody can control him. Driving away is his way of reclaiming control. If Manikandan refuses to give him the keys,
Advay retreats to the deck to save face.

This makes his personality visible through his actions rather than just through the story.

Reference: Jeff Orkin, Three States and a Plan: The A.I. of F.E.A.R., GDC 2006.

## Part B — The learner
*(Shriram's text, placed 2026-12-12 unchanged.)*

My intended learner is someone who has basic programming experience and understands functions, conditions and data
structures. They should have a basic understanding of graph search but do not need experience implementing A*.

The tutorial assumes no prior knowledge of GOAP, GDScript or Godot's process tick.

*Open (Shriram): confirm your friend's actual programming language, Godot experience and graph-search knowledge here.*

## Part C — Learning objectives
*(Shriram's four objectives, placed 2026-12-12 unchanged, in the order given. Claude copied the Exercise and Check
columns from Part E, matching each objective to the exercise with the same number.)*

| # | After the tutorial, the learner can … | Exercise | Check |
|---|---|---|---|
| C1 | implement a planner that selects the lowest-cost valid action sequence. | E1 Planner search | Cheapest valid plan is selected |
| C2 | define an action using preconditions and effects. | E2 Action definition | Keys are acquired only when Manikandan is not loyal |
| C3 | trigger replanning when a relevant world-state fact changes. | E3 Replanning | Changing loyalty invalidates the existing plan |
| C4 | display and inspect an NPC's planning decisions using a debug overlay. | E4 Debug overlay | F9 toggles the overlay and displays the correct planning state |

## Part D — Implementation specification

### D.1 Observable rules
*(Shriram's text, placed 2026-12-12 unchanged; the tables and lists were tab-separated lines and are now Markdown.)*

I accept the proposed domain with one addition: SulkOnDeck as an explicit fallback action.

| Action | Preconditions | Effects | Cost |
|---|---|---|---|
| WalkToCar | None | At car | 1 |
| TakeKeysFromCar | At car, keys in car | Has keys | 1 |
| DemandKeysFromMani | At car, keys with Mani, Mani not loyal | Has keys | 2 |
| Drive | Has keys | Departure committed | 1 |
| SulkOnDeck | None | Saved face | 1 |

The key acquisition actions must also update the previous ownership of the keys.

Advay initially plans after his humiliation at midnight and replans whenever a relevant fact changes. His key
acquisition decision and its effects must complete within the 1:40 AM clock event. Driving is committed at that point,
but the actual departure and crash remain at dawn.

**Loop 1**
1. Walk to car
2. Demand keys
3. Commit to driving
4. Crash at dawn

Total action cost: 4

**Loop 2 (KEYS_SAFE)**
1. Evaluate world state
2. Demand unavailable
3. Fallback: sulk
4. Safe dawn

Fallback action cost: 1

The player sees Advay approach the car, demand the keys or retreat in frustration. F9 displays his current goal, plan,
active step and last replanning reason.

**Shriram's decisions on two conflicts from Claude's fact check (2026-12-12; Shriram chose, Claude worded the
options).** These take precedence over the lists above where they differ.
1. **Where the keys are.** The code starts every loop with `keys_holder = "car"` (`loop_state.gd:41`), and Advay's
   1:40 line asks Manikandan for them (`dialogue.json` D4a). Decision: the planner reads `"car"` as *keys with Mani*
   (he is the driver, and the keys are in his car). The loop-1 plan (Walk → Demand → Drive, cost 4) stands.
   TakeKeysFromCar appears only in Exercise 1's fixture, as the competing route. `keys_holder` and its values are
   unchanged.
2. **What Advay knows.** Decision: Advay plans from what he believes, and he doesn't know that Manikandan is loyal
   until he asks. In loop 2, at 1:40, he demands the keys and is refused (`dialogue.json` D7a–c). He learns that
   Manikandan is loyal, his plan is invalidated, and he replans to SulkOnDeck. All of this happens within the 1:40
   clock event, and dawn is safe. Loop 2 therefore reads: Walk to car → Demand → refused → replan → sulk → safe dawn.

*Claude's note on the code (fact, not a rule):* no timeline event exists at midnight today. The events in
`loop_state.gd:26-30` are at 1:20, 1:40, 3:00, 4:45 and 5:50. Planning "after his humiliation at midnight" therefore
needs a new 12:00 AM event in `_set_clock()` that emits no sound or caption, so the existing per-event sound counts
hold. `test_advance_to(ADVAY_TIME)` passes midnight first, so Advay's plan exists before the 1:40 event runs.

### D.2 Boundaries
*(Drafted by Claude on 2026-12-12 from Shriram's D.1 and G and the project's standing rules in CLAUDE.md; approved by
Shriram on 2026-12-12.)*

- All 19 existing baseline test runs (`logs/a9-baseline/SUMMARY.txt`) stay unchanged and pass (Part G).
- `keys_holder` and its values (`car` / `manikandan` / `advay`) stay as they are. The 1:40 and dawn outcomes in §0
  hold. `advay_arrived` and `keys_exchanged` are emitted as today, with the same per-event counts.
- The `dialogue.json` lines D4a–c (`advay_takes_keys`) and D7a–c (`advay_refused`) stay unchanged.
- The following stay untouched:
  - Hari's movement, collision and input;
  - `Story`'s state machine;
  - the A7 authority table and its nodes (`WalkSheet`, `StartleRig`, `Animator`, `AnimState`).
- `git diff --stat godot/shaders/` stays empty. A5 materials and A6 particle scenes stay untouched.
- `scripts/run-test.sh` stays unchanged, as do the renderer, display, physics and autoload settings in
  `project.godot`.
- No randomness is added. The debug overlay is off by default, and F10 and F11 keep their current jobs.

### D.3 Evidence split
*(Drafted by Claude on 2026-12-12 from Shriram's D.1, G and H; approved by Shriram on 2026-12-12.)*

| Rule | Headless test or my eyes, and how |
|---|---|
| Loop 1: plan Walk → Demand → Drive, cost 4, keys to Advay | Headless test. Read on the line after `test_advance_to(ADVAY_TIME)`. |
| Loop 2: demand refused → replan → SulkOnDeck inside the 1:40 event; keys stay with Manikandan; safe dawn | Headless test, same pattern, then advance to dawn. |
| Advay plans at midnight | Headless test. A plan exists at 12:00 AM and none at 11:59 PM. |
| Each replan records its reason | Headless test. Read the recorded reason after each fact change. |
| Equal-cost plans resolve the same way every time | Headless test. Run the same scenario N times in fresh loops and compare the action lists. |
| The midnight event adds no sound | Headless test. The existing `test_sound_triggers.gd` counts hold unchanged. |
| F9 overlay: hidden by default, toggles, shows goal, plan, step and reason | Headless test. Send the key through `harness.gd` and read the label's `visible` and text. |
| Budget: at most 0.5 ms per agent per frame with 4 agents (D.4) | Headless cost script using A6's method (`cost_effects.gd`). |
| Advay approaches, demands and retreats, and reads as ego-driven | My eyes. Windowed play of loops 1 and 2, and the film capture. |
| The overlay is readable at 4K | My eyes. The film capture. |

### D.4 Budget
*(Shriram's text, placed 2026-12-12 unchanged.)*

- Current agents: 1
- Maximum supported agents: 4
- CPU budget per agent per frame: 0.5 ms
- Combined AI budget: 2 ms
- Target frame rate: 60 FPS

Planning should happen when needed rather than every frame. This is a proposed budget, not a measured result.

## Part E — Exercise plan
*(Shriram's text, placed 2026-12-12 unchanged; the failure messages, given as a separate list, are placed in the last
column.)*

| Exercise | Starter provides | Learner writes | Check asserts | Failure message for a typical wrong answer |
|---|---|---|---|---|
| 1. Planner search | World-state structure, search skeleton and basic action definitions | Lowest-cost search with visited-state tracking | Cheapest valid plan is selected | "Planner did not select the lowest-cost valid action sequence." |
| 2. Action definition | Empty DemandKeysFromMani definition | Preconditions and effects | Keys are acquired only when Manikandan is not loyal | "Advay acquired the keys despite Manikandan being loyal, or failed to acquire available keys." |
| 3. Replanning | World-state update hook | Plan invalidation, replanning and fallback selection | Changing loyalty invalidates the existing plan | "Advay continued using an invalid plan after the world state changed." |
| 4. Debug overlay | UI container and F9 input binding | Planning information display and visibility logic | F9 toggles the overlay and displays the correct planning state | "Debug overlay does not reflect the current planning state." |

All checks run through the actual game loop using the pinned clock. The first exercise can use a controlled action-data
fixture with competing valid routes to verify cost selection. Each check must fail on the unfinished starter and pass on
the completed solution.

## Part F — Predicted learner challenges (at least three)
*(Shriram's text, placed 2026-12-12 unchanged.)*

1. Confusing preconditions with effects and changing the world state before an action executes.
2. Choosing the shortest plan by action count instead of total cost.
3. Treating an unreachable goal as an error instead of selecting a fallback goal.

## Part G — Predicted implementation failures (at least three, each with the check that would catch it)
*(Shriram's text, placed 2026-12-12 unchanged; the table was tab-separated.)*

| Potential breakage | Check |
|---|---|
| Advay takes an additional frame to complete his decision. | Assert key ownership immediately after advancing to 1:40 AM. |
| Equal-cost plans produce inconsistent results. | Repeat identical scenarios and verify deterministic action ordering. |
| The debug overlay appears during normal gameplay. | Verify that it is hidden by default and toggles correctly with F9. |

All 19 existing baseline test runs must remain unchanged and pass.

## Part H — Short answers
*(Shriram's answers, placed 2026-12-12 unchanged under the brief's questions. Shriram's message gave each question a
shorter title.)*

1. **Is the technique built into Godot? If so, what will the tutorial show underneath?**
   No. The planner, action definitions, goal selection and replanning logic must be implemented manually.
2. **On which clock does the AI decide, and what does that cost at your agent count?**
   LoopState._process() because Advay's decisions depend on the existing game clock. The 1:40 AM decision must execute
   synchronously within the clock event.
   *Cost (Claude's cross-reference, approved by Shriram on 2026-12-12): see D.4. The budget is 0.5 ms per agent and
   4 agents, 2 ms in total, at 60 fps; Advay plans only when needed.*
3. **What makes the behaviour deterministic enough to test?**
   Advay's planning uses no randomness, equal-cost plans use consistent action ordering, and tests control the clock
   using test_advance_to.
4. **Which objectives can a headless check verify, and which can only a real learner show?**
   Automated tests can verify the functional outcomes of all four learning objectives. However, only the friend's
   tryout can demonstrate whether the learner genuinely understands GOAP, can explain why a plan was chosen and can
   independently apply the concepts to another NPC.
