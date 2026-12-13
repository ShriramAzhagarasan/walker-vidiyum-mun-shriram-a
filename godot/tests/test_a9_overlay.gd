extends "res://tests/harness.gd"
## A9 debug view in the real slice scene: hidden by default; F9 (sent as a key event through Input, like a
## player's key) shows it; its text names the goal, every plan step, the active step and the last replan;
## a second F9 hides it. Then loop 2's replan appears in the text after the 1:40 event.

func run() -> bool:
	var slice: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(5)
	ls.test_hold_clock = true
	var overlay: CanvasLayer = null
	for child in slice.get_children():
		if child is CanvasLayer and child.get_script() and child.get_script().resource_path.ends_with("goap_debug_overlay.gd"):
			overlay = child
	check("overlay is in the slice", overlay != null, slice.get_children().size())
	if overlay == null:
		return true
	check("hidden by default", not overlay.visible, overlay.visible)
	await tap(KEY_F9)
	check("F9 shows it", overlay.visible, overlay.visible)
	check("before midnight: says no plan yet", overlay.label.text.contains("none yet"), overlay.label.text)

	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	ls.test_advance_to(24 * 60 + 10)
	await steps(2)
	var t: String = overlay.label.text
	check("text: goal, all 3 steps, cost 4, active step, replan reason",
		t.contains("Drive off at dawn") and t.contains("WalkToCar") and t.contains("DemandKeysFromMani") and t.contains("Drive")
		and t.contains("cost 4") and t.contains("▶ WalkToCar") and t.contains("midnight"), t)

	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	ls.test_advance_to(25 * 60 + 30)
	ls.ask_about_selvam()
	ls.test_advance_to(ls.ADVAY_TIME)
	await steps(2)
	t = overlay.label.text
	check("after the refusal: fallback goal, SulkOnDeck, refusal reason", t.contains("Save face") and t.contains("SulkOnDeck") and t.contains("Manikandan refused"), t)

	await tap(KEY_F9)
	check("second F9 hides it", not overlay.visible, overlay.visible)
	slice.queue_free()
	await steps(2)
	return true
