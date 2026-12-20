extends "res://tests/harness.gd"
## CHANGE-BRIEF Revision 7 amendment: stale story captions are dropped instead of being
## shown late under fast-forward. Under T-held play (×8), each caption line is 3.2 real
## seconds long and the game clock moves ~84 game minutes while it is shown. The amendment:
## a line that would come up more than 15 game minutes after its natural time is dropped,
## along with the rest of its sequence. At 1×, every line still shows.
##
## Headless simulation: test_hold_clock stops the natural advance; each test frame bumps the
## clock by MINUTES_PER_SECOND * speed / 60 to stand in for Phase.NIGHT's _process at that
## speed. Caption timing (CAPTION_SECONDS = 3.2 s) still ticks in real seconds through
## screen_cards._process, so a line's natural end is governed by the fps and CAPTION_SECONDS
## exactly as it would be in game.

const MIDNIGHT_IDS := ["M1", "M2", "M3", "M4"]
const ARRIVAL_IDS := ["D4a", "D4b", "D4c", "D7a", "D7b", "D7c"]
const BEAT_B_IDS := ["B1", "B2", "B3"]
const MINUTES_PER_SECOND := 595.0 / 180.0          ## = (29*60+55 - 20*60) / 180, mirrors LoopState
const BUMP_8X_PER_FRAME := MINUTES_PER_SECOND * 8.0 / 60.0
const BUMP_1X_PER_FRAME := MINUTES_PER_SECOND / 60.0

var slice: Node
var cards: Control
var advay: Node3D

func run() -> bool:
	ls.test_hold_clock = true
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(5)
	cards = slice.get_node("HUD/ScreenCards")
	advay = slice.get_node("Advay")

	await _test_fast_forward_drops_midnight_and_140()
	await _test_fast_forward_drops_beat_B()
	await _test_normal_speed_midnight_shows_all_four()

	slice.queue_free()
	await steps(2)
	return true

func _close_amma() -> void:
	for i in 30:
		if not story.dialogue_active:
			break
		await steps(12)
		await tap(KEY_E)
	await steps(5)

func _bump_to(target_minutes: float, per_frame: float, max_frames: int = 20000) -> void:
	var frames := 0
	while ls.clock_minutes < target_minutes and frames < max_frames and ls.phase == ls.Phase.NIGHT:
		ls.test_advance_to(ls.clock_minutes + per_frame)
		await steps(1)
		frames += 1

func _all_cap_ids() -> Array:
	var out: Array = []
	if cards.caption_line is Dictionary and cards.caption_line.has("id"):
		out.append(String(cards.caption_line.get("id", "")))
	for c in cards.caption_queue:
		out.append(String(c.get("id", "")))
	return out

func _visible(want: Array) -> Array:
	var out: Array = []
	for id in _all_cap_ids():
		if id in want:
			out.append(id)
	return out

func _test_fast_forward_drops_midnight_and_140() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	await _close_amma()
	ls.test_advance_to(23 * 60 + 50)
	await steps(3)
	key(KEY_T, true)                                               # hold T: ls.fast_forward = true, enabling the current-line cut
	await steps(2)
	await _bump_to(26 * 60 + 30, BUMP_8X_PER_FRAME)                # bump to 2:30 AM through midnight and 1:40
	key(KEY_T, false)
	await steps(2)

	check("8x: no midnight caption (M1-M4) visible once clock is past 1:00 AM",
		_visible(MIDNIGHT_IDS).is_empty(),
		"clock=%.1f cap=%s" % [ls.clock_minutes, _all_cap_ids()])
	check("8x: no 1:40 arrival caption (D4a-c / D7a-c) visible past 2:10 AM",
		_visible(ARRIVAL_IDS).is_empty(),
		"clock=%.1f cap=%s" % [ls.clock_minutes, _all_cap_ids()])
	check("8x: Advay not held at the car by pending captions past 2:10",
		not slice._advay_arrival_captions_pending(),
		"pending=%s line=%s queue=%d" % [slice._advay_arrival_captions_pending(), cards.caption_line, cards.caption_queue.size()])

func _test_fast_forward_drops_beat_B() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	await _close_amma()
	ls.test_advance_to(28 * 60 + 30)                               # 4:30 AM, before fire_glow
	await steps(3)
	key(KEY_T, true)
	await steps(2)
	await _bump_to(29 * 60 + 40, BUMP_8X_PER_FRAME)                # 5:40 AM, just before dawn
	key(KEY_T, false)
	await steps(2)

	check("8x: no Beat B line (B1-B3) visible past 5:15 AM",
		_visible(BEAT_B_IDS).is_empty(),
		"clock=%.1f cap=%s" % [ls.clock_minutes, _all_cap_ids()])

func _test_normal_speed_midnight_shows_all_four() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	await _close_amma()
	ls.test_advance_to(23 * 60 + 50)
	await steps(3)
	# 1x: T is not held, so cards never cuts a currently-shown line. Captions pop and end naturally.
	var seen_order: Array = []
	var frames := 0
	var max_frames := 4000           # ~67 s at --fixed-fps 60; 4 * 3.2 s captions = 12.8 s, with margin
	while ls.clock_minutes < 25 * 60 and frames < max_frames and ls.phase == ls.Phase.NIGHT:
		ls.test_advance_to(ls.clock_minutes + BUMP_1X_PER_FRAME)
		await steps(1)
		var id := String(cards.caption_line.get("id", ""))
		if id in MIDNIGHT_IDS and (seen_order.is_empty() or seen_order[-1] != id):
			seen_order.append(id)
		frames += 1
	check("1x: all four midnight lines (M1, M2, M3, M4) shown in order",
		seen_order == MIDNIGHT_IDS, seen_order)
