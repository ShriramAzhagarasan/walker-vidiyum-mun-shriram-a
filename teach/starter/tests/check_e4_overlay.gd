extends "res://tests/harness.gd"
## Exercise 4: F9 toggles the GOAP debug overlay, and it shows the decision the other
## checks assert.

func run() -> bool:
	failure_message = "Debug overlay does not reflect the current planning state."
	hint = "in _process(), flip panel.visible when Input.is_action_just_pressed(\"debug_ai\"), " \
		+ "and while visible call refresh() to write goal, each plan step (mark the current one " \
		+ "with \">\"), the step number and the last replan reason into the label."

	var panel: Control = overlay.get_node("Panel")
	var label: Label = overlay.get_node("Panel/Label")
	new_night(1)
	world.test_advance_to(world.MIDNIGHT)
	await steps(2)
	check("E4.1 hidden by default", not panel.visible, panel.visible)
	await tap(KEY_F9)
	await steps(1)
	check("E4.2 F9 shows it", panel.visible, panel.visible)
	var text := label.text
	var has_all := text.contains("DriveOff")
	for step in ["WalkToCar", "DemandKeysFromMani", "Drive"]:
		has_all = has_all and text.contains(step)
	check("E4.3 it shows the goal (DriveOff) and every plan step", has_all, text.replace("\n", " | "))
	check("E4.4 it marks the current step (> 1. WalkToCar) and says Step: 1 of 3",
		text.contains("> 1. WalkToCar") and text.contains("Step: 1 of 3"), text.replace("\n", " | "))
	check("E4.5 it shows the last replan reason", text.contains("Last replan: Midnight"), text.replace("\n", " | "))

	world.test_advance_to(world.ADVAY_TIME)
	await steps(2)
	text = label.text
	check("E4.6 after 1:40 it follows the plan to the end (Step: done)", text.contains("Step: done"),
		text.replace("\n", " | "))

	new_night(2)
	world.test_advance_to(world.MIDNIGHT)
	world.test_advance_to(25 * 60)
	world.ask_about_selvam()
	world.test_advance_to(world.ADVAY_TIME)
	await steps(2)
	text = label.text
	check("E4.7 loop 2 after the refusal it shows SaveFace, SulkOnDeck and the refusal reason",
		text.contains("SaveFace") and text.contains("SulkOnDeck") and text.contains("refused"),
		text.replace("\n", " | "))

	await tap(KEY_F9)
	await steps(1)
	check("E4.8 F9 again hides it", not panel.visible, panel.visible)
	new_night(1)
	return true
