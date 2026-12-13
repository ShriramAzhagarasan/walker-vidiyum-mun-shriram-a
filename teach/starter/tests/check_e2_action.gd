extends "res://tests/harness.gd"
## Exercise 2: DemandKeysFromMani's preconditions and effects.

func run() -> bool:
	failure_message = "Advay acquired the keys despite Manikandan being loyal, or failed to acquire available keys."
	hint = "DemandKeysFromMani needs Advay at the car, the keys with Manikandan, and Manikandan " \
		+ "NOT loyal (mani_loyal: false). Its effects give Advay the keys and take them from Manikandan."

	# Loop 1: the keys are in Manikandan's charge and Advay believes he will hand them over.
	new_night(1)
	world.test_advance_to(world.MIDNIGHT)
	check("E2.1 loop 1 midnight plan is WalkToCar > DemandKeysFromMani > Drive",
		agent.plan_names() == ["WalkToCar", "DemandKeysFromMani", "Drive"], agent.plan_names())
	check("E2.2 loop 1 plan costs 4", agent.plan_cost() == 4.0, agent.plan_cost())
	world.test_advance_to(world.ADVAY_TIME)
	check("E2.3 loop 1, the line after 1:40: Advay holds the keys", world.facts.keys_holder == "advay",
		world.facts.keys_holder)
	world.test_advance_to(world.DAWN_TIME)
	check("E2.4 loop 1 dawn: crash", world.outcome == "crash", world.outcome)

	# If Advay already believed Manikandan was loyal, demanding the keys must not be in any plan.
	new_night(2, [], {"mani_loyal": true})
	world.test_advance_to(world.MIDNIGHT)
	check("E2.5 believing Manikandan is loyal, Advay never plans DemandKeysFromMani",
		not ("DemandKeysFromMani" in agent.plan_names()), agent.plan_names())

	# Loop 2: Hari asked; at 1:40 the keys stay with Manikandan.
	new_night(2)
	world.test_advance_to(world.MIDNIGHT)
	world.test_advance_to(25 * 60)
	check("E2.6 Hari can ask about Selvam in loop 2 before 1:40", world.ask_about_selvam(), world.facts)
	world.test_advance_to(world.ADVAY_TIME)
	check("E2.7 loop 2, the line after 1:40: keys stay with Manikandan", world.facts.keys_holder == "manikandan",
		world.facts.keys_holder)

	new_night(1)
	return true
