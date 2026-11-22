extends "res://tests/harness.gd"
## A7 Step 2 behaviour pins, written and committed before any clip is wired (CHANGE-BRIEF Part H: this change is
## presentation-only, so every pin here must pass unchanged after the wiring).
## Drives res://scenes/slice.tscn through the real game loop and real keys (Input.parse_input_event via harness.key):
##   P1  Hari's shown states, in order, for one scripted run: load, close Amma's call, walk, stop, loop 2.
##   P2  Walking: distance and _travel for 60 frames of D (movement, collision and the walk speed unchanged).
##   P3  STARTLED's timing: the flash lasts 72 frames at 60 fps (1.2 s), movement is locked throughout, E taps and
##       held D don't change the shown state, and the shown state stays STARTLED after the flash (line D8).
##   P4  Pause during STARTLED freezes the flash timer; unpause resumes it.
## Loop 2 is started with LoopState.start_loop(2), the call a crash makes 4 s after impact (loop_state.gd:60-63).
## Story._now() gates E on wall-clock, so dialogue taps are spaced with OS.delay_msec (as test_night_skip.gd does).
## Run:  ./scripts/run-test.sh test_a7_pins.gd 60      (frame counts assume --fixed-fps 60)

const SCENE := "res://scenes/slice.tscn"
const FLASH_FRAMES := 72          ## STARTLED 1.2 s (story.gd:17) at 60 fps

var _shown: Array[String] = []

func run() -> bool:
	ls.test_hold_clock = true
	story.hari_state_changed.connect(func(s: String) -> void: _shown.append(s))
	var slice: Node = load(SCENE).instantiate()
	root.add_child(slice)
	await steps(1)
	var hari: CharacterBody3D = slice.get_node("Hari")

	# --- P1/P2: loop 1 -----------------------------------------------------------------------------------------
	check("P1 load: Amma's call is open and Hari shows PHONE", story.dialogue_active and story.hari_state == "PHONE", story.hari_state)
	await _close_dialogue()
	check("P1 call closed with real E presses -> IDLE", not story.dialogue_active and story.hari_state == "IDLE", story.hari_state)
	var start := hari.global_position
	var travel0: float = hari._travel
	key(KEY_D, true)
	await steps(60)
	check("P1 holding D shows WALK", story.hari_state == "WALK", story.hari_state)
	key(KEY_D, false)
	var moved := hari.global_position - start
	# 9 m/s^2 to 2.2 m/s (hari.gd:9, hari_spec.gd:7): measured 1.949 m on the pre-A7 code (daf0219); pinned to 1 cm.
	check("P2 60 frames of D moves Hari 1.949 m +x (movement unchanged)", absf(moved.x - 1.949) < 0.01 and absf(moved.z) < 0.001, moved)
	check("P2 _travel advances with the distance walked", absf((hari._travel - travel0) - moved.length()) < 0.05, hari._travel - travel0)
	await steps(30)
	check("P1 releasing D returns to IDLE", story.hari_state == "IDLE", story.hari_state)
	check("P1 loop-1 shown states in order", _shown == ["PHONE", "IDLE", "WALK", "IDLE"], _shown)

	# --- P3: loop 2 opens with STARTLED ----------------------------------------------------------------------
	_shown.clear()
	ls.start_loop(2)
	await steps(1)
	check("P3 loop 2: STARTLED shown on the first frame", story.hari_state == "STARTLED" and story.flash_active(), story.hari_state)
	check("P3 loop 2: Amma's repeat call is open under the flash", story.dialogue_active and story.conversation_id == "amma_call_repeat", story.conversation_id)
	var pos := hari.global_position
	key(KEY_D, true)
	var frames := 1
	var states_ok := true
	while story.flash_active() and frames < 200:
		if frames == 20 or frames == 50:
			OS.delay_msec(200)                        # past MIN_LINE_SECONDS on the wall clock
			await tap(KEY_E)                          # advances D8 -> D8b -> D8c under the flash
			frames += 2
		await steps(1)
		frames += 1
		states_ok = states_ok and (story.hari_state == "STARTLED" or not story.flash_active())
	key(KEY_D, false)
	check("P3 the STARTLED flash lasts 72 frames at 60 fps (1.2 s, +/-1)", absi(frames - FLASH_FRAMES) <= 1, frames)
	check("P3 shown state stays STARTLED for the whole flash, through E taps", states_ok, _shown)
	check("P3 held D moves nothing while STARTLED (movement locked)", hari.global_position.distance_to(pos) < 0.001, hari.global_position - pos)
	await steps(2)
	check("P3 after the flash the base line keeps STARTLED shown (no new signal)", story.hari_state == "STARTLED" and _shown == ["STARTLED"], _shown)
	await _close_dialogue()
	check("P1 loop-2 shown states in order", _shown == ["STARTLED", "PHONE", "IDLE"], _shown)

	# --- P4: pause freezes the flash timer --------------------------------------------------------------------
	ls.start_loop(2)
	await steps(10)
	var left: float = story._flashes[0][1]
	await tap(KEY_P)
	check("P4 P pauses the tree during STARTLED", paused, paused)
	var frozen: float = story._flashes[0][1]
	await steps(30)
	check("P4 the flash timer doesn't move while paused", is_equal_approx(story._flashes[0][1], frozen), [left, frozen, story._flashes[0][1]])
	await tap(KEY_P)
	await steps(10)
	check("P4 unpause resumes the flash timer", not paused and story._flashes[0][1] < frozen, story._flashes[0][1])

	slice.queue_free()
	await steps(2)
	return true

func _close_dialogue() -> void:
	for i in 30:
		if not story.dialogue_active:
			break
		OS.delay_msec(400)
		await tap(KEY_E)
		await steps(2)
	await wait_until(func() -> bool: return not story.flash_active(), 5.0)
	await steps(2)
