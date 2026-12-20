extends SceneTree
## Look check stills (not gameplay): F9 open during Amma's call, then the pause menu.
func _initialize() -> void:
	call_deferred("_run")
func _snap(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + n + ".png"); print("saved ", n)
func _key(code: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = p
		Input.parse_input_event(e)
		for i in 3: await process_frame
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene); current_scene = scene
	for i in 40: await process_frame
	paused = false
	root.get_node("LoopState").test_hold_clock = true
	await _key(KEY_F9)
	for i in 30: await process_frame
	_snap("f9_with_dialogue")
	await _key(KEY_ESCAPE)
	for i in 30: await process_frame
	_snap("pause_menu")
	quit()
