extends SceneTree
## Probe (not gameplay): fast-forward like a player with T, print NPC positions/visibility around each staged beat.
var ls: Node
var scene: Node
func _initialize() -> void:
	call_deferred("_run")
func _tap(code: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = p
		Input.parse_input_event(e)
		for i in 4: await process_frame
func _pr(tag: String) -> void:
	var a: Node3D = scene.get_node("Advay"); var k: Node3D = scene.get_node("Krishna"); var m: Node3D = scene.get_node("Manikandan")
	print("%s %.1f  advay %s vis=%s  krish %s vis=%s  mani %s  ff=%s" % [tag, ls.clock_minutes, a.position.snapped(Vector3.ONE*0.1), a.visible, k.position.snapped(Vector3.ONE*0.1), k.visible, m.position.snapped(Vector3.ONE*0.1), ls.fast_forward])
func _ff_until(minutes: float) -> void:
	Input.action_press("fast_forward")
	while ls.clock_minutes < minutes:
		if ls.talking: Input.action_release("fast_forward"); await _tap(KEY_E); Input.action_press("fast_forward")
		await process_frame
	Input.action_release("fast_forward")
func _watch(seconds: float, tag: String) -> void:
	var f := 0
	while f < int(seconds * 60):
		await process_frame
		f += 1
		if f % 120 == 0: _pr(tag)
func _run() -> void:
	scene = load("res://scenes/slice.tscn").instantiate()
	root.add_child(scene); current_scene = scene
	ls = root.get_node("LoopState")
	for i in 40: await process_frame
	paused = false
	for i in 12:
		if ls.talking: await _tap(KEY_E)
		for j in 20: await process_frame
	_pr("start")
	await _ff_until(23 * 60 + 58)
	await _watch(16.0, "midnight")
	await _ff_until(28 * 60 + 42)
	await _watch(14.0, "fire")
	await _ff_until(29 * 60 + 23)
	await _watch(16.0, "drive")
	quit()
