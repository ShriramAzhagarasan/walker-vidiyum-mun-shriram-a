extends SceneTree
## Look check stills (not gameplay): place Hari, let the camera rig settle, save the viewport.
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 20: await process_frame
	paused = false
	root.get_node("LoopState").test_hold_clock = true
	var hari: Node3D = scene.get_node("Hari")
	var shots := {"driveway_suv": Vector3(4.5, 0, 1.0), "railing_fence_shrine": Vector3(22.0, 0, 3.2), "mid_deck": Vector3(12.0, 0, 2.5)}
	for name in shots:
		hari.global_position = shots[name]
		for i in 90: await process_frame
		var img := root.get_texture().get_image()
		img.save_png(OS.get_cmdline_user_args()[0] + "/" + name + ".png")
		print("saved ", name)
	quit()
