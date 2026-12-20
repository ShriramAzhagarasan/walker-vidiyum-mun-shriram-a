extends SceneTree
## Look check stills (not gameplay): the midnight caption strip with F9 open, and the crash card over the white-out.
func _initialize() -> void:
	call_deferred("_run")
func _snap(name: String) -> void:
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + name + ".png")
	print("saved ", name)
func _key(code: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = p
		Input.parse_input_event(e)
		await process_frame
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene); current_scene = scene
	for i in 20: await process_frame
	paused = false
	var ls: Node = root.get_node("LoopState")
	var story: Node = root.get_node("Story")
	ls.test_hold_clock = true
	for i in 12:                                   # close Amma's call
		if ls.talking: await _key(KEY_E)
		for j in 20: await process_frame
	scene.get_node("Hari").global_position = Vector3(20.0, 0, 3.0)
	await _key(KEY_F9)
	ls.test_advance_to(24 * 60 + 1)
	for i in 50: await process_frame
	_snap("midnight_caption_f9")
	for i in 240: await process_frame
	_snap("midnight_caption_later")
	ls.test_advance_to(29 * 60 + 50)
	for i in 70: await process_frame
	_snap("crash_card")
	quit()
