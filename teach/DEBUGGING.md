# Debugging guide: GOAP for Advay

*Drafted by Claude from failures that actually happened in this assignment. Each entry gives the symptom, the
output or observation that revealed it, and the fix, and says where it happened: building the game, the teaching
projects, the tryout or the fresh-clone walkthrough. Entries made on purpose (a wrong answer tried against the
checks) are labelled as such.*

## 1. The plan costs 3, not 4, and Advay never asks Manikandan
- **Where:** the design, caught by Claude's fact check on 2026-12-12, before any code (CHANGE-BRIEF D.1, decision 1).
- **Symptom:** read literally, the domain gives Advay the plan WalkToCar → TakeKeysFromCar → Drive (cost 3), but the
  brief expects Walk → Demand → Drive (cost 4).
- **What revealed it:** the code starts every loop with `keys_holder = "car"` (`godot/autoload/loop_state.gd:41`).
  Mapping "car" to the fact `keys_in_car` makes TakeKeysFromCar usable, and the planner correctly picks the cheaper
  plan. Meanwhile, Advay's 1:40 line asks Manikandan for the keys (`dialogue.json` D4a).
- **Fix:** decide what each world fact means *before* writing actions. Here, `"car"` means *keys with Mani*, because
  he is the driver. If your plan is cheaper or shorter than you expected, print the start state: the planner is
  usually right about the facts it was given.

## 2. Advay sulks without ever asking (the refusal scene never fits)
- **Where:** the design, from the same fact check (D.1, decision 2).
- **Symptom:** if the planner reads `KEYS_SAFE` directly, DemandKeysFromMani is never usable in loop 2, so Advay
  picks SulkOnDeck at midnight. But the existing scene has him ask and be refused ("Anna, keys." / "Boss's orders.").
- **What revealed it:** comparing loop 2's plan with `dialogue.json` D7a–c.
- **Fix:** plan from *beliefs*, not from the true world. Advay doesn't know about Hari's promise, so he plans to
  demand the keys. The refusal sets his belief `mani_loyal = true`, his plan breaks, and he replans (`advay_ai.gd`,
  `act()`). This is also the replan the player can see.

## 3. Mani's loyalty left out of DemandKeysFromMani's preconditions (Exercise 2) [tried on purpose]
- **Where:** a wrong answer tried against `teach/solution` while building the checks (re-run by the main session in a scratch copy; same line, 1 of 9 failed).
- **Check output:**
  `[FAIL] E2.5 believing Manikandan is loyal, Advay never plans DemandKeysFromMani   ["WalkToCar", "DemandKeysFromMani", "Drive"]`
- **Why loop 1 still passed:** in loop 1 Mani isn't loyal anyway, so the missing condition never matters there. Only
  a scenario where it *should* block the action catches it.
- **Fix:** add `"mani_loyal": false` to the preconditions. A precondition is something that must be true *before* the
  action; the planner uses it to rule actions out.

## 4. The belief is stored but no replan happens (Exercise 3) [tried on purpose]
- **Where:** a wrong answer tried against `teach/solution`.
- **Check output:** E3.2, E3.3, E3.5 and E3.6 fail, for example `refused true, replans 1 -> 1`.
- **Symptom:** Advay "knows" Mani is loyal but carries on with Walk → Demand → Drive.
- **Fix:** after changing a belief the plan depends on, check whether the remaining steps still hold. If they don't,
  call `_replan()`, and let `_replan()` try each goal in order so it falls back to SaveFace.

## 5. A lambda declared `-> void` that returns a value; milliseconds printed as microseconds (cost script)
- **Where:** Claude's first draft of `godot/tests/cost_goap.gd`, caught by Claude on reading it back, before the
  first run.
- **Symptom:**
  - The timing lambdas were written `func() -> void:` but returned a value.
  - `_stats()` returned microseconds while the print labels said "ms", so every figure would have been shown 1000×
    too large.
- **Fix:** drop the `-> void`, keep every figure in microseconds inside `_stats()`, and divide by 1000 only when
  printing. Before quoting a cost figure, check its units against a hand estimate. A 5-action search should take
  microseconds, not milliseconds.

## 6. The intro's Esc also pauses the slice (scripted runs)
- **Where:** observed on 2026-11-25 in a scripted screenshot run of the game (CHANGE-BRIEF §0), not yet checked by
  hand.
- **Symptom:** a scripted run that skips the intro with Esc stops advancing, because the dialogue never moves and
  the clock never runs.
- **What revealed it:** `get_tree().paused` was true on the slice's first frames.
- **Fix for capture scripts:** detect `paused` and tap P to unpause. Don't use Esc to skip the intro in a driver.

## From the tryout and the fresh-clone walkthrough
*(Added after they happen, with the learner's actual check output. Nothing is added here that didn't happen.)*
