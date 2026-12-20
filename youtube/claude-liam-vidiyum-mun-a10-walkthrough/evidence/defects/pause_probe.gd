extends SceneTree
## Diagnosis only (scratch copy of godot/, default 1280x720 window): where does the pause menu draw?
func _initialize() -> void:
	_run()
func _run() -> void:
	var slice: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	current_scene = slice
	for i in 20: await process_frame
	var e := InputEventKey.new(); e.physical_keycode = KEY_P; e.keycode = KEY_P; e.pressed = true
	Input.parse_input_event(e)
	for i in 3: await process_frame
	e = InputEventKey.new(); e.physical_keycode = KEY_P; e.keycode = KEY_P; e.pressed = false
	Input.parse_input_event(e)
	for i in 20: await process_frame
	var pm: Control
	for c in slice.get_node("HUD").get_children():
		if c.get_script() and c.get_script().resource_path.ends_with("pause_menu.gd"): pm = c
	var box: Control = pm.get_node("VBox")
	print("paused=", paused, " menu size=", pm.size, " box pos=", box.position, " box size=", box.size, " window=", root.size)
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit(0)
