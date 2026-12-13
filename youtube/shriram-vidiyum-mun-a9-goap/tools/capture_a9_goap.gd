## SCRIPTED-INPUT capture for the A9 film (not played by hand). The real slice scene, the real LoopState timeline and
## Advay's real planner (LoopState.advay_ai), recorded frame by frame by Godot's Movie Maker at 30 fps.
## Keys (E to close Amma's call, F9 for the debug view, D to walk, T to fast-forward) go through Input.parse_input_event.
## Script calls, logged on the frame they happen: LoopState.test_advance_to (jumps the clock, running each timeline
## event in order, as play does), LoopState.test_setup(2, both clues) to start loop 2 with Hari's clues, and
## LoopState.ask_about_selvam() (the "Ask about Selvam" dialogue choice's effect). Nothing is saved to the project.
##   godot --path godot --write-movie <out.avi> --fixed-fps 30 --resolution 1920x1080 -s <this file> -- <log.txt>
extends SceneTree

var log_lines := PackedStringArray()
var ls: Node
var story: Node
var slice: Node
var overlay: CanvasLayer
var event := ""
var frame := 0

func _initialize() -> void:
	_run()

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)

func _record() -> void:
	var ai: RefCounted = ls.advay_ai
	var cols := [str(frame), event if event != "" else "-", "%.2f" % ls.clock_minutes, str(ls.loop_index), str(ls.phase),
		str(paused), ls.keys_holder, ai.goal_id(), " > ".join(ai.plan_names()), str(ai.step), str(ai.replans),
		ai.last_replan_reason, str(overlay.visible if overlay else false), story.hari_state]
	log_lines.append("\t".join(PackedStringArray(cols)))
	event = ""

func _step(n: int) -> void:
	for i in n:
		await process_frame
		if paused:
			event += " [paused: tap P]"
			_key(KEY_P, true)
			await process_frame
			_key(KEY_P, false)
		_record()
		frame += 1

func _tap(code: Key, label: String) -> void:
	event = label
	_key(code, true)
	await _step(1)
	_key(code, false)

func _hold(code: Key, label: String, n: int) -> void:
	event = label + " down"
	_key(code, true)
	await _step(n)
	_key(code, false)
	event = label + " up"

func _close_dialogue() -> void:
	for i in 40:
		if not story.dialogue_active:
			break
		OS.delay_msec(420)                       # wall clock past the per-line minimum, as a real player's gap
		await _tap(KEY_E, "E (close call)")
		await _step(2)
	while story.flash_active():
		await _step(1)

func _call(label: String, f: Callable) -> void:
	event = "[script call] " + label
	f.call()

func _hold_until(code: Key, label: String, cond: Callable, max_frames: int) -> void:
	event = label + " down"
	_key(code, true)
	var n := 0
	while not cond.call() and n < max_frames:
		await _step(1)
		n += 1
	_key(code, false)
	event = label + " up"

func _run() -> void:
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	ls = root.get_node("LoopState")
	story = root.get_node("Story")
	log_lines.append("frame\tevent\tclock_min\tloop\tphase\tpaused\tkeys_holder\tgoal\tplan\tstep\treplans\tlast_replan_reason\toverlay\thari_state")
	await _step(15)
	for c in slice.get_children():               # the overlay is added in slice._ready, so look after a few frames
		if c is CanvasLayer and c.get_script() and c.get_script().resource_path.ends_with("goap_debug_overlay.gd"):
			overlay = c
	if overlay == null:
		push_error("A9 capture: no goap_debug_overlay in the slice")
		quit(1)
		return
	await _close_dialogue()                      # Amma's 8 PM call
	await _step(10)
	await _tap(KEY_F9, "F9 (debug view on)")
	await _step(75)                               # 8 PM: "none yet"
	await _hold(KEY_D, "D", 50)                   # walk toward the car
	await _step(10)
	# ---- loop 1 ----
	_call("test_advance_to(11:59 PM)", func() -> void: ls.test_advance_to(23 * 60 + 59))
	await _step(45)
	_call("test_advance_to(12:00 AM) midnight plan; clock held", func() -> void: ls.test_advance_to(24 * 60); ls.test_hold_clock = true)
	await _step(150)                              # the plan: Walk > Demand > Drive, cost 4
	_call("test_advance_to(1:37 AM); clock released (1x)", func() -> void: ls.test_advance_to(25 * 60 + 37); ls.test_hold_clock = false)
	await _step(30)
	await _step(60)                               # clock runs at 1x: 1:37 -> 1:40 is ~0.9 s
	await _step(120)                              # 1:40: Advay takes the keys (caption), overlay shows done
	await _close_dialogue()
	await _hold_until(KEY_T, "T (fast-forward)", func() -> bool: return ls.clock_minutes >= ls.ADVAY_TIME + 14.0, 300)
	await _step(60)                               # Advay walks to the deck
	_call("test_advance_to(5:50 AM) dawn", func() -> void: ls.test_advance_to(ls.DAWN_TIME))
	await _step(150)                              # crash at dawn (sequence runs 4 s before the reset)
	# ---- loop 2 ----
	_call("test_setup(2, both clues)", func() -> void: ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true}))
	await _step(15)
	await _close_dialogue()
	await _step(10)
	if not overlay.visible:
		await _tap(KEY_F9, "F9 (debug view on)")
	await _hold(KEY_D, "D", 50)
	_call("test_advance_to(12:00 AM) midnight plan; clock held", func() -> void: ls.test_advance_to(24 * 60); ls.test_hold_clock = true)
	await _step(90)
	_call("test_advance_to(1:30 AM)", func() -> void: ls.test_advance_to(25 * 60 + 30))
	await _step(20)
	_call("ask_about_selvam() (dialogue choice effect)", func() -> void: ls.ask_about_selvam())
	await _step(150)                              # Hari's promise; Advay's plan unchanged: he can't see it
	await _close_dialogue()
	_call("test_advance_to(1:39 AM); clock released (1x)", func() -> void: ls.test_advance_to(25 * 60 + 39); ls.test_hold_clock = false)
	await _step(45)                               # 1:39 -> 1:40 at 1x
	await _step(150)                              # 1:40: demand, refused, replan -> SulkOnDeck
	await _close_dialogue()
	await _hold_until(KEY_T, "T (fast-forward)", func() -> bool: return ls.clock_minutes >= ls.ADVAY_TIME + 6.0, 300)
	await _step(90)                               # Advay retreats to the deck
	_call("test_advance_to(5:50 AM) dawn", func() -> void: ls.test_advance_to(ls.DAWN_TIME))
	await _step(150)                              # safe dawn, end card
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0] if args.size() > 0 else "user://a9_capture.txt", FileAccess.WRITE)
	f.store_string("\n".join(log_lines) + "\n")
	f.close()
	quit(0)
