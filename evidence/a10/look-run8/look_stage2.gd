extends SceneTree
## Look check stills (not gameplay): close Amma's call with E, fast-forward with T to just before each beat, then 1x.
var ls: Node
func _initialize() -> void:
	call_deferred("_run")
func _snap(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + n + ".png"); print("saved ", n, " at ", ls.clock_text() if ls.has_method("clock_text") else ls.clock_minutes)
func _tap(code: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = p
		Input.parse_input_event(e)
		for i in 4: await process_frame
func _ff_until(minutes: float) -> void:
	Input.action_press("fast_forward")
	while ls.clock_minutes < minutes:
		if ls.talking: Input.action_release("fast_forward"); await _tap(KEY_E); Input.action_press("fast_forward")
		await process_frame
	Input.action_release("fast_forward")
func _wait_s(s: float) -> void:
	var t := 0.0
	while t < s:
		await process_frame
		t += 1.0 / 60.0
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene); current_scene = scene
	ls = root.get_node("LoopState")
	for i in 40: await process_frame
	paused = false
	for i in 12:
		if ls.talking: await _tap(KEY_E)
		await _wait_s(0.3)
	var hari: Node3D = scene.get_node("Hari")
	hari.global_position = Vector3(19.0, 0, 3.0)
	await _ff_until(23 * 60 + 56)
	await _wait_s(2.0); _snap("s2_midnight_a")
	await _wait_s(4.0); _snap("s2_midnight_b")
	await _wait_s(6.0); _snap("s2_midnight_c")
	hari.global_position = Vector3(19.0, 0, 3.0)
	await _ff_until(28 * 60 + 42)
	await _wait_s(3.0); _snap("s2_445_a")
	await _wait_s(6.0); _snap("s2_445_b")
	hari.global_position = Vector3(7.5, 0, 2.0)
	await _ff_until(29 * 60 + 23)
	await _wait_s(4.0); _snap("s2_525_a")
	await _wait_s(5.0); _snap("s2_525_b")
	quit()
