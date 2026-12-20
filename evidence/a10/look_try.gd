extends SceneTree
## Look experiment (not gameplay): move the A3 fence/shrine instances to candidate z values and save stills.
func _initialize() -> void:
	call_deferred("_run")
func _models(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Node3D and String(c.scene_file_path).ends_with(".glb"):
			out.append(c)
		_models(c, out)
func _run() -> void:
	var scene: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 20: await process_frame
	paused = false
	root.get_node("LoopState").test_hold_clock = true
	var hari: Node3D = scene.get_node("Hari")
	hari.global_position = Vector3(22.0, 0, 3.2)
	var ms: Array = []
	_models(scene, ms)
	for z in [9.0, 12.0]:
		for m in ms:
			var p: String = m.scene_file_path
			if p.ends_with("fence_segment.glb"):
				m.global_position.z = z
			elif p.ends_with("rock_shrine.glb"):
				m.global_position = Vector3(18.0, -3.0, z + 1.5)
		for i in 60: await process_frame
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/try_z%d.png" % int(z))
		print("saved z", z)
	quit()
