extends "res://tests/harness.gd"
## A9 rule tests (CHANGE-BRIEF D.1, D.3). Every scenario goes through the real timeline: LoopState.test_setup,
## then test_advance_to, which runs each clock event synchronously in order, exactly as play does. No test
## calls the planner directly; they read what Advay decided (LoopState.advay_ai) after the clock moved.
## seed() is set for the record; the planner uses no randomness.

func run() -> bool:
	seed(9)
	ls.test_hold_clock = true
	var ai: RefCounted = ls.advay_ai

	# --- R1 plans at midnight, not before ----------------------------------------------
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	ls.test_advance_to(23 * 60 + 59)
	check("R1 11:59 PM: no plan yet", ai.goal_id() == "" and ai.plan.is_empty(), ai.history)
	ls.test_advance_to(24 * 60)
	check("R1 12:00 AM: planned (goal drive_off)", ai.goal_id() == "drive_off" and ai.replans == 1, ai.history)

	# --- R2 loop 1: Walk > Demand > Drive, cost 4, decided and done inside the 1:40 event ----
	check("R2 midnight plan = WalkToCar > DemandKeysFromMani > Drive", ai.plan_names() == ["WalkToCar", "DemandKeysFromMani", "Drive"], ai.plan_names())
	check("R2 plan cost 4", is_equal_approx(ai.plan_cost(), 4.0), ai.plan_cost())
	ls.test_advance_to(ls.ADVAY_TIME)
	check("R2 next line after 1:40: keys with Advay, departure committed, plan finished",
		ls.keys_holder == "advay" and ai.departure_committed and ai.step == 3, "%s %s %d" % [ls.keys_holder, ai.departure_committed, ai.step])
	check("R2 no replan in loop 1", ai.replans == 1, ai.history)
	ls.test_advance_to(ls.DAWN_TIME)
	check("R2 dawn: crash", ls.phase == ls.Phase.CRASH, ls.phase)

	# --- R3 loop 2: Hari asks before 1:40; Advay doesn't know; demands, refused, replans, sulks --
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	ls.test_advance_to(25 * 60 + 30)
	check("R3 midnight plan unchanged (he can't see Hari's promise)", ai.plan_names() == ["WalkToCar", "DemandKeysFromMani", "Drive"], ai.plan_names())
	check("R3 ask about Selvam", ls.ask_about_selvam(), ls.flags)
	check("R3 keys moving car -> manikandan is not a reason to replan (still 'with Mani')", ai.replans == 1, ai.history)
	ls.test_advance_to(ls.ADVAY_TIME)
	check("R3 1:40: refused -> replanned to save_face [SulkOnDeck], cost 1",
		ai.goal_id() == "save_face" and ai.plan_names() == ["SulkOnDeck"] and is_equal_approx(ai.plan_cost(), 1.0), ai.history)
	check("R3 replan reason recorded", ai.replans == 2 and ai.last_replan_reason.begins_with("Manikandan refused"), ai.last_replan_reason)
	check("R3 keys stay with Manikandan, no departure", ls.keys_holder == "manikandan" and not ai.departure_committed, ls.keys_holder)
	check("R3 sulk carried out inside the same event", ai.step == 1 and ai.beliefs.get("saved_face", false), "%d %s" % [ai.step, ai.beliefs])
	ls.test_advance_to(ls.DAWN_TIME)
	check("R3 dawn: safe", ls.phase == ls.Phase.SAFE_DAWN, ls.phase)

	# --- R4 determinism: the same scenario, fresh loops, identical decisions ---------------
	var runs: Array = []
	for i in 5:
		ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
		ls.test_advance_to(25 * 60 + 30)
		ls.ask_about_selvam()
		ls.test_advance_to(ls.DAWN_TIME)
		runs.append(str(ai.history))
	var same := true
	for r in runs:
		same = same and r == runs[0]
	check("R4 5 fresh loop-2 runs give identical decision histories", same, runs[0])

	# --- R5 a world change that breaks the plan triggers a replan (the hook) ---------------
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	ls.test_advance_to(24 * 60 + 30)
	ai.on_world_changed("advay", "test: keys already with Advay", ls.clock_minutes)
	check("R5 plan invalidated by a visible change -> replanned", ai.replans == 2 and ai.last_replan_reason.begins_with("world changed"), ai.history)
	check("R5 new plan uses the new fact (Drive only, cost 1)", ai.plan_names() == ["Drive"], ai.plan_names())
	return true
