extends SceneTree
## Look check stills (not gameplay): the four guests, Hari placed beside each, E opens their first line.
func _initialize() -> void:
	call_deferred("_run")
func _snap(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + n + ".png"); print("saved ", n)
func _tap(code: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = p
		Input.parse_input_event(e)
		for i in 4: await process_frame
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene); current_scene = scene
	var ls: Node = root.get_node("LoopState")
	for i in 40: await process_frame
	paused = false
	ls.test_hold_clock = true
	for i in 12:
		if ls.talking: await _tap(KEY_E)
		for j in 20: await process_frame
	var hari: Node3D = scene.get_node("Hari")
	for g in ["Nila", "KK", "Lakshmi", "Disha"]:
		var n: Node3D = scene.get_node(g)
		hari.global_position = n.global_position + Vector3(-1.0, 0, 0.6)
		for i in 60: await process_frame
		await _tap(KEY_E)
		for i in 30: await process_frame
		_snap("guest_" + g)
		for k in 5:
			if ls.talking: await _tap(KEY_E)
			for j in 10: await process_frame
	quit()
