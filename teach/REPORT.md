# A9 pedagogical report: teaching GOAP with Advay

*Sections 1 and 3 quote Shriram's brief (CHANGE-BRIEF.md Parts B, C and F, written with ChatGPT's help; see
SOURCES.md). Claude drafted section 2 from the code and the measured logs. Section 3's "observed" column records
only what actually happened.*

## 1. Learner, objectives and why this order

**Learner** (Part B, Shriram): "someone who has basic programming experience and understands functions, conditions
and data structures. They should have a basic understanding of graph search but do not need experience implementing
A*. The tutorial assumes no prior knowledge of GOAP, GDScript or Godot's process tick."

**Objectives** (Part C), each mapped to one exercise and one check:

| # | After the tutorial, the learner can … | Exercise | Check (`teach/*/tests/`) |
|---|---|---|---|
| C1 | implement a planner that selects the lowest-cost valid action sequence. | E1 Planner search | `check_e1_planner.gd` |
| C2 | define an action using preconditions and effects. | E2 Action definition | `check_e2_action.gd` |
| C3 | trigger replanning when a relevant world-state fact changes. | E3 Replanning | `check_e3_replan.gd` |
| C4 | display and inspect an NPC's planning decisions using a debug overlay. | E4 Debug overlay | `check_e4_overlay.gd` |

**Why this order:** *(Shriram: your rationale for the progression, in your words. The tutorial's order and this
order should match.)*

## 2. Implementation analysis

**Architecture (game, `godot/`):**
- `ai/goap_action.gd`: one action, holding its preconditions, effects (both Dictionaries of bool facts) and cost.
  `usable_in(state)` checks the preconditions, and `applied_to(state)` returns a new state.
- `ai/goap_planner.gd`: forward uniform-cost search (Dijkstra) over world states.
  - Nodes are states, and edges are usable actions, weighted by cost.
  - The visited set is keyed on the sorted true facts, and only cheaper revisits are kept.
  - Equal-cost ties go to the node pushed first, which is the earlier action in the list. This makes the search
    deterministic without randomness (Part H3).
  - With uniform costs and no heuristic, this is A* with h = 0. It is the search family Orkin describes for F.E.A.R.
    (GDC 2006); the heuristic is left out because the space is tiny.
- `ai/advay_ai.gd`: Advay's beliefs, goals, plan and step.
  - **Goals**, tried in order: `drive_off` {departure_committed}, then the fallback `save_face` {saved_face}.
  - **Actions**: the five in D.1, with the costs Shriram set.
  - **`observe()`**: reads what he can see. `keys_holder` "car" or "manikandan" counts as *keys with Mani* (D.1
    decision 1). Manikandan's loyalty is never visible to him.
  - **`act()`**: carries out the plan synchronously. A refusal sets the belief `mani_loyal`, and Advay replans.
- **Wiring in `LoopState`**, with no new autoload:
  - A silent midnight event (`ADVAY_PLAN_TIME`) makes the first plan.
  - The 1:40 event calls `advay_ai.act(self)`.
  - The keys move and Advay's signals fire only in `advay_takes_keys()` and `advay_refused()`, in the same order as
    before A9 (`test_a9_pins.gd`, written and passing before the change).
  - `_dawn()` reads `departure_committed`.
- `ui/goap_debug_overlay.gd`: the F9 view. It reads `debug_text()` every frame while visible and never writes.

**What the player sees:**
- **Loop 1:** Advay walks to the car and demands the keys (`dialogue.json` D4). The keys go to him, and dawn ends in
  the crash.
- **Loop 2:** Hari has asked about Selvam. Advay still demands the keys, is refused (D7: "Boss order" / "Whatever,
  bro."), replans to SulkOnDeck, and turns away to the deck 4 game minutes after 1:40 instead of 12. Dawn is safe.

**Measured cost** (`tests/cost_goap.gd`; 3 runs in fresh processes, at `--fixed-fps 60`, on an Apple M1 Pro with
macOS; logs in `logs/a9/cost_goap_run{1,2,3}.log`). Other headless Godot runs were going at the same time, so these
figures are an upper bound.

| Measure | Run 1 | Run 2 | Run 3 | Budget (D.4) |
|---|---|---|---|---|
| Real game, worst decision step (loop 2: midnight plan + 1:40 demand, refusal, replan and sulk in one clock step), max | 0.217 ms | 0.158 ms | 0.191 ms | 0.5 ms per agent |
| 4 agents deciding in the same frame, total max | 0.512 ms | 0.557 ms | 0.601 ms | 2 ms combined |
| … per agent (max ÷ 4) | 0.128 ms | 0.139 ms | 0.150 ms | 0.5 ms |
| F9 overlay text rebuild per frame, mean | 0.003 ms | 0.003 ms | 0.003 ms | (debug only) |

On every other frame, the AI's cost is zero: Advay decides only on clock events and world changes, and does nothing
per frame (Part H2).

**Limits:**
- The search space is tiny: 5 actions and about 6 facts. The plain linear "pop the cheapest" step would need a
  priority queue at a larger scale.
- Advay acts within one clock event. The walk to the car is presentation (`slice.gd`), not a timed action, so the
  plan doesn't model durations or interruptions mid-walk.
- His knowledge is one boolean belief (`mani_loyal`). There is no general belief model or memory across loops.
- The 4-agent figure comes from 4 planner instances against a stub world, not 4 characters in the scene. The game
  has one agent.
- Whether the motive reads to a player can't be tested headless. That's a human check (TEST-REPORT, A9).

## 3. Predicted learner challenges against what happened

*(Shriram's statement, placed verbatim on 2026-12-12:)* No learner tryout was observed or recorded before the
submission deadline. Therefore, all claims about the tutorial's effectiveness are predictions rather than findings
supported by actual learner feedback.

| Predicted (Part F, Shriram) | Tryout (TRYOUT-RECORD.md) | Fresh-clone walkthrough |
|---|---|---|
| 1. Confusing preconditions with effects and changing the world state before an action executes. | *(after the tryout)* | *(after the walkthrough)* |
| 2. Choosing the shortest plan by action count instead of total cost. | | |
| 3. Treating an unreachable goal as an error instead of selecting a fallback goal. | | |
