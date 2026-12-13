extends "res://tests/harness.gd"
## Exercise 3: when a fact Advay relies on changes, his plan is invalidated and he replans,
## falling back to SaveFace when DriveOff has no plan.

func run() -> bool:
	failure_message = "Advay continued using an invalid plan after the world state changed."
	hint = "in on_fact_changed(), update the belief, check whether the rest of the plan still " \
		+ "works, and if not call _replan(); _replan() must try each goal in GOALS in order."

	# A: a witnessed change at 1:00 AM. Suppose Advay sees Manikandan side with Hari.
	new_night(2)
	world.test_advance_to(world.MIDNIGHT)
	var before: Array = agent.plan_names()
	world.test_advance_to(25 * 60)
	world.set_fact("mani_loyal", true)   # witnessed: calls agent.on_fact_changed()
	check("E3.1 the hook updates Advay's belief (mani_loyal = true)", agent.beliefs.get("mani_loyal") == true,
		agent.beliefs)
	check("E3.2 the old plan is replaced, with a reason", agent.plan_names() != before \
		and agent.last_replan_reason.contains("mani_loyal"), "%s -> %s, reason '%s'" % [before,
		agent.plan_names(), agent.last_replan_reason])
	check("E3.3 no plan reaches DriveOff, so he falls back to SaveFace: [SulkOnDeck]",
		agent.current_goal == "SaveFace" and agent.plan_names() == ["SulkOnDeck"],
		"%s %s" % [agent.current_goal, agent.plan_names()])

	# B: the brief's loop 2. Advay doesn't see Hari ask, so he finds out when he is refused.
	new_night(2)
	world.test_advance_to(world.MIDNIGHT)
	world.test_advance_to(25 * 60)
	world.ask_about_selvam()             # not witnessed
	check("E3.4 Advay didn't see Hari ask: his belief is unchanged", agent.beliefs.get("mani_loyal") == false,
		agent.beliefs)
	var count_before: int = agent.replan_count
	world.test_advance_to(world.ADVAY_TIME)
	check("E3.5 the line after 1:40: refused, and he replanned in the same event",
		agent.refused and agent.replan_count > count_before and agent.last_replan_reason.contains("refused"),
		"refused %s, replans %d -> %d, reason '%s'" % [agent.refused, count_before, agent.replan_count,
		agent.last_replan_reason])
	check("E3.6 after the refusal: goal SaveFace, plan [SulkOnDeck], carried out",
		agent.current_goal == "SaveFace" and agent.plan_names() == ["SulkOnDeck"] \
		and agent.step_index == agent.plan.size(),
		"%s %s step %d" % [agent.current_goal, agent.plan_names(), agent.step_index])
	check("E3.7 the refuse -> replan cycle ran a bounded number of times", agent.replan_count <= 3,
		agent.replan_count)
	world.test_advance_to(world.DAWN_TIME)
	check("E3.8 keys with Manikandan, dawn safe", world.facts.keys_holder == "manikandan" \
		and world.outcome == "safe", "%s %s" % [world.facts.keys_holder, world.outcome])

	new_night(1)
	return true
