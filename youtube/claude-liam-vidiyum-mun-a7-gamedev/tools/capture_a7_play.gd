## SCRIPTED INPUT capture for the A7 film (not played by hand): the real slice (real Story, real AnimState adapter, real
## Animator and clips), with E / D / A / P pressed and released through Input.parse_input_event, recorded frame by frame
## by Godot's Movie Maker. Loop 2 is started by a script call, LoopState.start_loop(2), as a crash does 4 s after impact
## (loop_state.gd:60-63); that call is the only non-key action. Nothing is saved to the project.
##   godot --path godot --write-movie <out.avi> --fixed-fps 30 --resolution 1920x1080 -s <this file> -- <log.txt>
## Writes one line per recorded frame: frame, event, keys, paused, shown state, clip, clip position, clip frame,
## flash time left, dialogue line id, Hari x, facing, which presentation is visible.
## Interrupts (CHANGE-BRIEF Part D phases). In this script the clip already reads clip frame 1 on loop frame 0, and a P
## sent on a row freezes the clip at the clip frame logged on that row; the per-frame log is the record:
##   run 1 (facing left):  E on loop frame 1, P on loop frame 3 (paused 20 frames)      -> both in startup (0-5)
##   run 2 (facing right): E on loop frame 9, P on loop frame 13 (paused 20 frames)     -> both in active (6-17)
##   run 3 (facing right): E on loop frame 21, D held 24-29, P on loop frame 31 (paused 20) -> recovery (18-35)
extends SceneTree

var log_lines := PackedStringArray()
var ls: Node
var story: Node
var slice: Node
var hari: CharacterBody3D
var animator: AnimationPlayer
var held := ""
var event := ""
var frame := 0
var loop_frame := -1

func _initialize() -> void:
	_run()

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)

func _visible_rep() -> String:
	if hari.get_node("StartleRig/Root").visible:
		return "StartleRig"
	if hari.get_node("WalkSheet").visible:
		return "WalkSheet"
	return "Sprite" if hari.get_node("Sprite").visible else "none"

func _record() -> void:
	var clip: StringName = animator.assigned_animation
	var pos: float = animator.current_animation_position if animator.current_animation != &"" else (animator.get_animation(clip).length if clip != &"" else 0.0)
	var per_s := 30.0 if clip == &"startled" else 2.2 / 0.42
	var flash: float = story._flashes[0][1] if story.flash_active() else -1.0
	var line: Dictionary = story.current_line()
	var cols := [str(frame), ("L+%d" % loop_frame) if loop_frame >= 0 else "-", event if event != "" else "-",
		held if held != "" else "-", str(paused), story.hari_state, str(clip), "%.4f" % pos, "%.1f" % (pos * per_s),
		"%.3f" % flash, str(line.get("id", "-")), "%.3f" % hari.global_position.x, "L" if hari._facing_left else "R",
		str(hari.get_node("WalkSheet").frame), _visible_rep()]
	log_lines.append("\t".join(PackedStringArray(cols)))
	event = ""

func _step(n: int) -> void:
	for i in n:
		await process_frame
		_record()
		frame += 1
		if loop_frame >= 0:
			loop_frame += 1

func _tap(code: Key, label: String) -> void:
	if code == KEY_E:
		OS.delay_msec(220)                       # wall clock past MIN_LINE_SECONDS (story.gd:20,134), as a real player's gap
	event = label
	_key(code, true)
	await _step(1)
	_key(code, false)

func _hold(code: Key, label: String, n: int) -> void:
	held = label
	event = label + " down"
	_key(code, true)
	await _step(n)
	_key(code, false)
	held = ""
	event = label + " up"

func _until_loop_frame(k: int) -> void:
	while loop_frame < k:
		await _step(1)

func _close_dialogue() -> void:
	for i in 40:
		if not story.dialogue_active:
			break
		OS.delay_msec(420)
		await _tap(KEY_E, "E (close call)")
		await _step(2)
	while story.flash_active():
		await _step(1)

func _loop2(label: String) -> void:
	event = "LoopState.start_loop(2) [script call] " + label
	ls.start_loop(2)
	loop_frame = 0

func _run() -> void:
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	ls = root.get_node("LoopState")
	story = root.get_node("Story")
	hari = slice.get_node("Hari")
	animator = hari.get_node("Animator")
	log_lines.append("frame\tloop_frame\tevent\tkeys_held\tpaused\tstate\tclip\tclip_pos_s\tclip_frame\tflash_left_s\tline\thari_x\tfacing\tsheet_frame\tvisible")
	await _step(15)
	await _close_dialogue()                        # Amma's 8 PM call, closed with real E presses
	await _step(10)
	# walk: right under the string lights, then turn left (walk_right -> walk_left at the same position), stop
	await _hold(KEY_D, "D", 75)
	await _hold(KEY_A, "A", 45)
	await _step(20)
	# run 1, startup interrupts, facing left
	_loop2("run 1 (startup)")
	await _until_loop_frame(1)
	await _tap(KEY_E, "E (startup)")
	await _until_loop_frame(3)
	await _tap(KEY_P, "P pause (startup)")
	await _step(20)
	await _tap(KEY_P, "P unpause")
	await _step(45)
	await _close_dialogue()
	await _step(5)
	loop_frame = -1
	await _hold(KEY_D, "D", 15)                    # face right again
	await _step(15)
	# run 2, active interrupts, facing right
	_loop2("run 2 (active)")
	await _until_loop_frame(9)
	await _tap(KEY_E, "E (active)")
	await _until_loop_frame(13)
	await _tap(KEY_P, "P pause (active)")
	await _step(20)
	await _tap(KEY_P, "P unpause")
	await _step(45)
	await _close_dialogue()
	await _step(5)
	loop_frame = -1
	await _step(10)
	# run 3, recovery interrupts, facing right
	_loop2("run 3 (recovery)")
	await _until_loop_frame(21)
	await _tap(KEY_E, "E (recovery)")
	await _until_loop_frame(24)
	await _hold(KEY_D, "D (recovery, locked)", 6)
	await _until_loop_frame(31)
	await _tap(KEY_P, "P pause (recovery)")
	await _step(20)
	await _tap(KEY_P, "P unpause")
	await _step(45)
	await _close_dialogue()
	loop_frame = -1
	await _step(10)
	await _hold(KEY_D, "D", 30)                    # free to walk again
	await _step(15)
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0] if args.size() > 0 else "user://a7_play.txt", FileAccess.WRITE)
	f.store_string("\n".join(log_lines) + "\n")
	f.close()
	quit(0)
