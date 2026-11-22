extends "res://tests/harness.gd"
## A7 state machine, authority and edges (CHANGE-BRIEF Parts E, F, G; Step 5 and Step 6 of the assignment).
## Drives res://scenes/slice.tscn through the real game loop and real keys (Input.parse_input_event, harness.key);
## never calls the adapter's functions. Reads the current clip with AnimationPlayer.current_animation.
##   S  structure: the state table (Story state -> clip) against Hari/Animator's library.
##   W  walk: WALK plays walk_right / walk_left by facing, speed_scale follows speed, the clip's phase follows _travel.
##   T  STARTLED: plays once from frame 0, the old Sprite is hidden, StartleRig mirrors with facing; the clip's end and
##      the flash's end agree within one frame (two clocks, Part F).
##   E  edges: at each phase boundary of the flinch (30 fps frames 6, 18, 36 = 60 fps frames 12, 36, 72), an input one
##      frame before, on, and after: E (dialogue advances underneath, the clip continues), D (movement locked, the
##      clip continues), P (pause freezes the clip and the flash timer; unpause resumes both, no restart).
## Run:  ./scripts/run-test.sh test_a7_state.gd 60      (frame counts assume --fixed-fps 60)

const SCENE := "res://scenes/slice.tscn"
const STATE_TABLE := {"WALK": [&"walk_right", &"walk_left"], "STARTLED": [&"startled"], "IDLE": [&"hidden"], "TALK": [&"hidden"],
	"PHONE": [&"hidden"], "NOTES": [&"hidden"], "OVERHEAR": [&"hidden"], "KEYS": [&"hidden"], "WHITEOUT": [&"hidden"], "RELIEF": [&"hidden"]}
const BOUNDARIES := {"active (30 fps frame 6)": 12, "recovery (frame 18)": 36, "end (frame 36)": 72}
const FRAME := 1.0 / 60.0

var slice: Node
var hari: CharacterBody3D
var animator: AnimationPlayer

func run() -> bool:
	ls.test_hold_clock = true
	slice = load(SCENE).instantiate()
	root.add_child(slice)
	await steps(1)
	hari = slice.get_node("Hari")
	animator = hari.get_node("Animator")
	_structure()
	await _walk()
	await _startled()
	for boundary: String in BOUNDARIES:
		for offset in [-1, 0, 1]:
			for input in [KEY_E, KEY_D, KEY_P]:
				await _edge(boundary, BOUNDARIES[boundary] + offset, offset, input)
	slice.queue_free()
	await steps(2)
	return true

func _structure() -> void:
	for state: String in STATE_TABLE:
		check("S state %s exists in Story.STATES" % state, state in story.STATES, story.STATES)
		for clip: StringName in STATE_TABLE[state]:
			check("S %s -> clip '%s' exists in Animator's library" % [state, clip], animator.has_animation(clip), animator.get_animation_list())
	check("S every Story state has a row in the state table", story.STATES.all(func(s: String) -> bool: return s in STATE_TABLE), story.STATES)
	check("S AnimState is the adapter script", hari.get_node("AnimState").get_script().resource_path == "res://scenes/hari_anim_state.gd", "")
	check("S load: PHONE shown -> 'hidden' assigned, old Sprite visible", animator.assigned_animation == &"hidden" and hari.get_node("Sprite").visible, [story.hari_state, animator.assigned_animation])

func _walk() -> void:
	await _close_dialogue()
	key(KEY_D, true)
	await steps(4)
	check("W D held -> WALK plays walk_right", story.hari_state == "WALK" and animator.current_animation == &"walk_right", [story.hari_state, animator.current_animation])
	check("W WalkSheet shown, old Sprite and StartleRig/Root hidden", hari.get_node("WalkSheet").visible and not hari.get_node("Sprite").visible and not hari.get_node("StartleRig/Root").visible, "")
	var worst_phase := 0.0
	var worst_scale := 0.0
	for i in 90:
		await steps(1)
		var speed := Vector2(hari.velocity.x, hari.velocity.z).length()
		worst_scale = maxf(worst_scale, absf(animator.speed_scale - speed / 2.2))
		var clip_m: float = animator.current_animation_position * 2.2
		var d := absf(clip_m - fmod(hari._travel, 1.68))
		worst_phase = maxf(worst_phase, minf(d, 1.68 - d))
	check("W speed_scale = speed / 2.2 every frame (within one frame's acceleration)", worst_scale < 0.16, worst_scale)
	check("W the clip's phase follows _travel (within 1.5 frames of walking, 0.055 m)", worst_phase < 0.055, worst_phase)
	var frame: int = hari.get_node("WalkSheet").frame
	check("W WalkSheet frame = int(_travel / 0.42) % 4 (Part C start phase)", frame == int(hari._travel / 0.42) % 4 or absf(fmod(hari._travel, 0.42)) < 0.04, [frame, hari._travel])
	key(KEY_D, false)
	key(KEY_A, true)
	await steps(20)
	check("W A held -> walk_left, flip_h true", animator.current_animation == &"walk_left" and hari.get_node("WalkSheet").flip_h, animator.current_animation)
	key(KEY_A, false)
	await steps(40)
	check("W released -> IDLE plays 'hidden', old Sprite visible again", story.hari_state == "IDLE" and animator.assigned_animation == &"hidden" and hari.get_node("Sprite").visible and not hari.get_node("WalkSheet").visible, [story.hari_state, animator.assigned_animation])

func _startled() -> void:
	ls.start_loop(2)
	await steps(1)
	check("T loop 2: STARTLED plays 'startled' from its start", story.hari_state == "STARTLED" and animator.current_animation == &"startled" and animator.current_animation_position <= 2 * FRAME, [animator.current_animation, animator.current_animation_position])
	check("T StartleRig/Root shown, old Sprite and WalkSheet hidden", hari.get_node("StartleRig/Root").visible and not hari.get_node("Sprite").visible and not hari.get_node("WalkSheet").visible, "")
	check("T StartleRig mirrors with facing (left after walking left: scale.x = -1)", hari._facing_left and is_equal_approx(hari.get_node("StartleRig").scale.x, -1.0), hari.get_node("StartleRig").scale)
	var clip_end := -1
	var flash_end := -1
	for f in range(1, 100):
		await steps(1)
		if clip_end < 0 and animator.current_animation != &"startled":
			clip_end = f
		if flash_end < 0 and not story.flash_active():
			flash_end = f
	check("T the clip ends and the flash ends within one frame of each other (two clocks)", clip_end > 0 and flash_end > 0 and absi(clip_end - flash_end) <= 1, [clip_end, flash_end])
	check("T after the clip, the recovered pose holds while STARTLED stays shown", story.hari_state == "STARTLED" and animator.assigned_animation == &"startled" and hari.get_node("StartleRig/Root").visible and hari.get_node("StartleRig/Root").position.is_equal_approx(Vector3.ZERO), hari.get_node("StartleRig/Root").position)
	await _close_dialogue()
	check("T leaving STARTLED (to PHONE) plays 'hidden'", animator.assigned_animation == &"hidden" and hari.get_node("Sprite").visible, [story.hari_state, animator.assigned_animation])

## One edge: start loop 2, send `input` on 60-fps frame `at`, and check the clip against the brief's rule.
func _edge(boundary: String, at: int, offset: int, input: Key) -> void:
	ls.start_loop(2)
	await steps(1)
	var label := "E %s %+d frame, %s" % [boundary, offset, OS.get_keycode_string(input)]
	await steps(at - 1)
	var before: float = animator.current_animation_position
	var pos := hari.global_position
	match input:
		KEY_E:
			OS.delay_msec(200)                        # past MIN_LINE_SECONDS, so the tap really advances a line
			await tap(KEY_E)
			check(label + ": shown state stays STARTLED", story.hari_state == "STARTLED", story.hari_state)
			check(label + ": clip not restarted (position advanced 2 frames)", _advanced(before, 2), [before, animator.current_animation_position])
		KEY_D:
			key(KEY_D, true)
			await steps(3)
			key(KEY_D, false)
			check(label + ": Hari doesn't move (locked)", hari.global_position.distance_to(pos) < 0.001, hari.global_position - pos)
			check(label + ": clip not restarted (position advanced 3 frames)", _advanced(before, 3), [before, animator.current_animation_position])
		KEY_P:
			await tap(KEY_P)
			var held: float = animator.current_animation_position
			var flash: float = story._flashes[0][1] if story.flash_active() else -1.0
			await steps(10)
			var flash_now: float = story._flashes[0][1] if story.flash_active() else -1.0
			check(label + ": paused, the clip holds its frame", paused and is_equal_approx(animator.current_animation_position, held), [held, animator.current_animation_position])
			check(label + ": paused, the flash timer holds", is_equal_approx(flash_now, flash), [flash, flash_now])
			await tap(KEY_P)
			check(label + ": unpaused, the clip continues from where it held (no restart)", not paused and _advanced(held, 1, 1), [held, animator.current_animation_position])
	await _close_dialogue()

## The clip moved forward by about `frames` frames, or (past its end) holds the recovered pose without restarting.
func _advanced(from: float, frames: int, slack := 1) -> bool:
	var length := animator.get_animation(&"startled").length
	if animator.current_animation != &"startled":
		return animator.assigned_animation == &"startled" and from >= length - (frames + slack) * FRAME
	var now := animator.current_animation_position
	return now > from and absf(now - from - frames * FRAME) <= slack * FRAME + 0.0001

func _close_dialogue() -> void:
	for i in 40:
		if not story.dialogue_active:
			break
		OS.delay_msec(400)
		await tap(KEY_E)
		await steps(2)
	await wait_until(func() -> bool: return not story.flash_active(), 5.0)
	await steps(2)
