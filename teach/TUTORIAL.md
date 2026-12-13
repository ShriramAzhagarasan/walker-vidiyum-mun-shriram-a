# Goal-Oriented Action Planning in Vidiyum Mun

In this tutorial, you will turn Advay from a character who follows a fixed timer into one who makes decisions based on what is happening around him. You will build the missing parts of his AI in four exercises and test each part inside the game.

You should be comfortable with functions, if-statements and dictionaries. You do not need to know Godot, GDScript or GOAP before starting.

## 1. What GOAP is

GOAP stands for Goal-Oriented Action Planning. Instead of telling a character exactly what to do in every situation, we give it something to achieve and a collection of actions it can use. The planner works out which actions will get it there.

There are four main concepts:

- **World state:** A dictionary of facts represented by `true` or `false`. For example, `{"door_open": false, "light_on": false}` describes a room with a closed door and the light switched off.
- **Action:** Something the character can do. An action has preconditions (what must already be true or false), effects (what changes after it happens) and a cost (how expensive we consider that action).
- **Goal:** A set of facts that we want to be true in the world state. A goal does not need to describe every fact in the world.
- **Plan:** The sequence of valid actions with the lowest total cost that achieves the goal. The actions must be possible in that order, not just individually possible.

Imagine a character whose goal is to turn on the light in a room. If the door is closed, it might need to open the door, enter the room and then switch on the light. If the door is already open, the first action is unnecessary. The goal is the same, but the plan changes depending on the world state.

### Why use GOAP?

A timer works well when something must happen at a specific time. A state machine works well when a character has a known set of behaviours and clear transitions between them. Neither is a bad approach. However, as more conditions and possible actions are added, maintaining a separate transition for every situation can become difficult.

GOAP separates what a character wants from how it achieves it. We can introduce another action without manually describing every possible sequence involving that action. The planner can consider it alongside the existing actions. The trade-off is that searching for a plan uses CPU time, so we need to control when the search runs.

In *Vidiyum Mun*, the timer is still useful for controlling the night. GOAP is responsible for choosing Advay's behaviour within that timeline, rather than replacing the clock.

### Thinking of planning as a graph

If you have never worked with graph search, think of a graph as a collection of points connected by paths. Each path can have a different cost.

In GOAP, each node represents a possible world state. An action is an edge connecting one state to another, and the action's cost is the weight of that edge. We start at the current world state and search until we reach a state satisfying the goal.

For example, imagine two routes to the same destination. One has two steps costing 5 each, while the other has three steps costing 1 each. The first route costs 10 and the second costs 3. The second route is better for a lowest-cost planner even though it contains more steps.

The planner explores possible states without changing the real game world. Only when the agent executes an action should its effects change the actual world.

### Where GOAP comes from

Jeff Orkin's 2006 GDC presentation, *Three States and a Plan: The A.I. of F.E.A.R.*, describes how GOAP techniques were applied in the real-time action game *F.E.A.R.*.

My interpretation for this project is that the same planning idea can work for a small narrative game, not just a combat game. Here, the interesting decision is how a character responds when another person prevents him from getting what he wants. This tutorial uses a simplified planning domain designed for that situation.

Reference: [Jeff Orkin, Three States and a Plan: The A.I. of F.E.A.R., Game Developers Conference, 2006](https://gdcvault.com/play/1013459/Three-States-and-a-Plan).

## 2. The story and Advay's actions

In *Vidiyum Mun*, Hari experiences the same night repeatedly, from 8:00 PM to 5:55 AM. Each night lasts three real minutes unless the player fast-forwards.

Advay is humiliated by Selvam at midnight. His ego makes him want to prove that other people cannot control him. Getting the car keys and driving away is his way of trying to regain that control. If he cannot get the keys, he retreats to the deck rather than continue embarrassing himself.

His primary goal is `DriveOff`. His fallback goal is `SaveFace`.

These are the actions available to the planner:

| Action | Cost |
| --- | ---: |
| `WalkToCar` | 1 |
| `TakeKeysFromCar` | 1 |
| `DemandKeysFromMani` | 2 |
| `Drive` | 1 |
| `SulkOnDeck` | 1 |

The numbers are planning costs, not seconds or distances. Lower costs make a valid route more attractive to the planner.

In loop 1, Advay's plan is `WalkToCar` → `DemandKeysFromMani` → `Drive`. The total cost is 1 + 2 + 1 = 4. He obtains the keys and the night ends with a crash at dawn.

In loop 2, Hari can use the information learned from the previous night to change the outcome. If Manikandan refuses Advay's demand, the planned route to `DriveOff` becomes invalid. Advay must replan and switch to `SaveFace` if he cannot find another route. He sulks on the deck and dawn is safe.

The key decision must be resolved during the 1:40 AM clock event. Planning a departure does not mean that the car crashes immediately; the story still resolves at dawn.

## 3. Understanding the plans visually

### Diagram 1: Possible routes through the planning graph

```mermaid
flowchart LR
    A[Start state] -->|WalkToCar: 1| B[at_car]
    B -->|DemandKeysFromMani: 2| C[Has keys]
    B -->|TakeKeysFromCar: 1 - E1 fixture only| D[Has keys]
    C -->|Drive: 1| E[DriveOff goal]
    D -->|Drive: 1| E
    A -->|SulkOnDeck: 1| F[SaveFace goal]
```

The nodes show the important facts for understanding each step, rather than every fact in the full world-state dictionary. The separate key-acquisition branches illustrate alternative paths.

The normal story route through `DemandKeysFromMani` costs 4. The alternative route through `TakeKeysFromCar` costs 3 and is available in the controlled E1 test fixture, not as an alternative escape route in the normal story.

A cheaper route is only useful if its actions are valid in the current world state. Also, notice that `SulkOnDeck` costs only 1, but it reaches a different goal. Advay does not choose to sulk just because it is cheaper than driving. He first tries to achieve his primary goal and only considers the fallback when that goal cannot be reached.

### Diagram 2: Replanning in loop 2

```mermaid
flowchart TD
    A[Existing DriveOff plan] --> B[Advay demands keys]
    B --> E[Manikandan refuses]
    E --> D[Advay learns mani_loyal = true]
    D --> F[Discard old plan and replan]
    F --> G[DriveOff unreachable]
    G --> H[Select SaveFace]
    H --> I[SulkOnDeck]
    I --> J[Safe dawn]
```

This is the difference between planning once and reacting to the world. Advay does not know that Manikandan has become loyal to Hari until his demand is refused. Once he learns this fact, he must stop relying on the old plan and replan without taking the keys.

## 4. Getting started

You need Godot 4.7.2 and the `godot` command available on your PATH. You also need Git to clone the repository.

Clone the repository using its Git URL:

```bash
git clone https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a.git
```

Change into the cloned repository directory. To check that your terminal can find Godot, run:

```bash
godot --version
```

Open the `teach/starter` project in Godot by importing its `project.godot` file. Run the game and spend a little time observing how the night works before changing anything.

| Key | Purpose |
| --- | --- |
| Space | Ask about Selvam when available |
| T (hold) | Fast-forward time by 8× |
| R | Start the next loop |
| F9 | Toggle the GOAP debug overlay (completed in E4) |

### How the exercises work

The starter has most of the game infrastructure already in place. Your task is to implement the missing AI behaviour marked by TODO comments, not rebuild the whole game.

All file paths in the exercise headings are relative to `teach/starter/`. For example, `ai/goap_planner.gd` means `teach/starter/ai/goap_planner.gd`.

Complete E1 through E4 in order for the full tutorial. E2 can also be completed independently of E1. E3 depends on E2, and E4 depends on E2 and E3.

Run all exercise test commands from the repository root, not from inside `teach/starter`. The checks are expected to fail before you implement the corresponding exercise. A useful workflow is to run the check once, read the failure, make your changes and run it again.

The checks execute the real game loop and control the game clock so that the outcome is repeatable. You do not have to sit through a complete night every time you test. Do not modify the checks to make them pass; use their feedback to fix your implementation.

## 5. Exercises

### Exercise 1: Find the lowest-cost plan (C1)

**Objective:** After this exercise, you can implement a planner that selects the lowest-cost valid action sequence.

**File to edit:** `ai/goap_planner.gd`, the `plan()` body (TODO around line 42).

#### What the starter gives you

The starter contains the world-state structure, a search implementation and basic action definitions. However, its planner prefers the sequence with the fewest actions rather than the lowest total cost.

#### What you need to write

Change the search so that it considers the accumulated cost of a plan. Each candidate needs to keep track of its simulated world state, the actions taken so far and their combined cost.

Think about which candidate you should explore next. If you always choose the cheapest candidate so far, you can find a lowest-cost route when the action costs are non-negative. This is the idea behind uniform-cost search.

Use a visited set to prevent repeatedly expanding the same states. Be careful about when you mark a state as visited: discovering a state does not necessarily mean that you have found its cheapest route. A state should be considered finished when it is removed from the frontier at its lowest cost, or you can keep a record of the best cost found for each state.

The search is finished when you remove a candidate that satisfies the goal. If there are no candidates left, the goal is unreachable from the current state with the available actions.

#### Run the check

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh check_e1_planner.gd 60
```

The starter is expected to fail with a message such as:

> Planner did not select the lowest-cost valid action sequence.

A PASS means the planner selected the expected lower-cost valid plan in the controlled game scenario. The important part is choosing based on total cost, not just how many actions appear in the sequence.

### Exercise 2: Define an action (C2)

**Objective:** After this exercise, you can define a GOAP action using preconditions and effects.

**File to edit:** `ai/advay_actions.gd`, the `DemandKeysFromMani` action (TODO around line 12).

#### What the starter gives you

The action already exists in Advay's action list, but its preconditions and effects are both empty dictionaries (`{}`).

#### What you need to write

Complete those two dictionaries according to the TODO in the file. Use your understanding of preconditions and effects from Section 1. Leave the rest of the action definition unchanged.

#### Run the check

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh check_e2_action.gd 60
```

The starter is expected to fail with a message such as:

> Advay acquired the keys despite Manikandan being loyal, or failed to acquire available keys.

A PASS means the action behaves as expected in the tested game scenarios. You can run this exercise's check even if you have not completed E1.

### Exercise 3: React when the world changes (C3)

**Objective:** After this exercise, you can trigger replanning when a relevant world-state fact changes.

**File to edit:** `ai/advay_agent.gd`, `on_fact_changed()` (TODO around line 91), then `_replan()` (TODO around line 78).

#### What the starter gives you

The starter contains the agent structure and a hook that receives world-state changes. It also provides a function responsible for replanning, but the required behaviour is incomplete.

#### What you need to write

A plan is based on the facts that were available when it was created. Those facts can change before the agent finishes executing its plan. Your job is to make the agent respond to a relevant change rather than continue with an outdated decision.

Start with `on_fact_changed()`. When a relevant fact changes, invalidate the old plan and trigger replanning. The new search must use the updated world state.

Next, complete `_replan()`. Try to find a valid plan for `DriveOff`. If the primary goal cannot be achieved, switch to `SaveFace` and plan for that instead. Clear any obsolete plan progress and keep track of the reason for replanning so that the debug overlay can show it later.

A goal that is already satisfied is different from an unreachable goal. Check how the planner represents these cases before treating every empty plan as a failure.

Godot calls `_process()` during its frame updates. In the starter, the clock advances through `World._process()` in `world.gd`. Do not postpone the 1:40 AM decision until another frame: the game needs the resulting key ownership immediately within that clock event. Replanning also should not run continuously when nothing relevant has changed.

#### Run the check

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh check_e3_replan.gd 60
```

The starter is expected to fail with a message such as:

> Advay continued using an invalid plan after the world state changed.

A PASS means the tested change in the game world caused Advay to abandon the invalid plan and select the expected fallback behaviour. Complete E2 before attempting this check.

### Exercise 4: Make the AI visible (C4)

**Objective:** After this exercise, you can display and inspect an NPC's planning decisions using a debug overlay.

**File to edit:** `ui/goap_debug_overlay.gd`, `_process()` (TODO around line 14), then `refresh()` (TODO around line 19).

#### What the starter gives you

The starter provides the overlay structure and the F9 input binding. The missing pieces are the visibility behaviour and the display of the agent's planning information.

#### What you need to write

In `_process()`, handle the F9 input so that one key press toggles the overlay. The overlay should be hidden during ordinary gameplay unless it is explicitly opened.

In `refresh()`, display the agent's current goal, the sequence of actions in its plan, its current step and the reason for the most recent replan. Read this information from the agent's actual state rather than hardcoding text for each loop. Handle cases where there is no active plan or the previous plan has already finished.

The overlay is a way of observing the AI. It should not change the world state, execute an action or cause the agent to replan just because you opened it.

#### Run the check

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh check_e4_overlay.gd 60
```

The starter is expected to fail. Read the `[FAIL]` lines in the test output. A known harness bug prevents the expected failure message from being printed; see entry 10 in [`teach/DEBUGGING.md`](DEBUGGING.md).

A PASS means the overlay toggles correctly and its displayed information matches the planning state in the tested scenarios. Complete E2 and E3 before attempting this check.

Afterwards, play both story outcomes and use F9 to compare what Advay is trying to achieve in each one. Try explaining his choice in your own words without looking at the planner code.

## 6. Challenge: Make the search more efficient

The planner currently uses a linear approach to selecting the cheapest candidate from its frontier. As the number of possible world states grows, repeatedly scanning all candidates becomes more expensive.

Try replacing that step with a priority queue, such as a min-heap, where candidates are ordered by their accumulated planning cost. A priority queue lets you remove the lowest-cost candidate without scanning the entire collection each time.

Before writing code, predict whether this change should affect the selected plan, its total cost or only the search performance. Think about how you will handle two candidates with the same cost so that the result remains deterministic.

Run the four exercise checks again after your change. Compare the plans before and after the change. If you want to investigate performance, measure repeated searches using a larger set of possible states rather than relying on one timing from this small game.

The challenge is optional. The goal is to improve the search without changing Advay's story behaviour or breaking the existing tests.

## 7. When it breaks

If a check fails and you cannot work out why, see [`teach/DEBUGGING.md`](DEBUGGING.md) for troubleshooting guidance.
