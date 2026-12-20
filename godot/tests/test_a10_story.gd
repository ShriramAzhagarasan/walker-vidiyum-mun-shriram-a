extends "res://tests/harness.gd"
## CHANGE-BRIEF Revision 4: the story pass. Beat 1 (midnight humiliation M1-M4) shows once per
## loop after midnight (both loops). Beat 2 (crash card title/line/Tamil) is shown on dawn_crash
## and cleared on the next loop_started. Beat 3 (Hari's thought) shows after loop-2 amma_call_repeat
## closes and selects the Selvam or Advay variant from knowledge.KNOW_SELVAM; never in loop 1.
## "Krishna" is renamed to "Krish" in every player-shown string. SoundBank.trigger_counts and
## LoopState signals are both unchanged across the new silent midnight event.

const StoryData = preload("res://logic/story_data.gd")
const Cards = preload("res://ui/screen_cards.gd")
const LOOP_STATE_SIGNALS := ["advay_arrived", "clue_saved", "dawn_crash", "fire_glow",
	"keys_exchanged", "loop_started", "pause_changed", "phone_buzz", "safe_dawn", "slice_ended"]

var slice: Node
var cards: Control
var sig_log: Array = []

func run() -> bool:
	ls.test_hold_clock = true
	_check_loop_state_signal_list()
	_check_krish_rename()
	_check_caption_widths()
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(5)
	cards = slice.get_node("HUD/ScreenCards")
	check("ScreenCards present in slice", cards != null, cards)
	check("loop 1 opens with amma_call_first", ls.loop_index == 1 and story.conversation_id == "amma_call_first", "%s %s" % [ls.loop_index, story.conversation_id])
	_connect_signal_recorder()

	await _test_loop1_beats()
	await _test_loop2_beat3_selvam()
	await _test_loop2_beat3_advay()
	await _test_loop1_no_beat3_second_pass()
	await _test_crash_card()

	slice.queue_free()
	await steps(2)
	return true

# ---------- caption helpers ---------------------------------------------------------

func _all_captions() -> Array:
	var out: Array = []
	if cards.caption_line is Dictionary and cards.caption_line.has("id"):
		out.append(cards.caption_line)
	out.append_array(cards.caption_queue)
	return out

func _beat1_count() -> int:
	var want := ["M1", "M2", "M3", "M4"]
	var n := 0
	for c in _all_captions():
		if String(c.get("id", "")) in want:
			n += 1
	return n

func _beat1_ids() -> Array:
	var want := ["M1", "M2", "M3", "M4"]
	var seen: Array = []
	for c in _all_captions():
		var id := String(c.get("id", ""))
		if id in want:
			seen.append(id)
	return seen

func _has_beat3_caption() -> bool:
	for c in _all_captions():
		if String(c.get("speaker", "")) == "hari_thought":
			return true
	return false

func _beat3_variant() -> String:
	for c in _all_captions():
		if String(c.get("speaker", "")) == "hari_thought":
			var text := String(c.get("text", ""))
			if "Selvam" in text:
				return "selvam"
			return "advay"
	return ""

## Wall-clock wait so Story.MIN_LINE_SECONDS (0.15 s, read from Time.get_ticks_msec) is met
## between taps under --fixed-fps 60, where `steps(10)` can elapse in microseconds of wall time.
func _wait_wall(ms: int) -> void:
	var deadline := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < deadline:
		await steps(1)

## Drive the currently-open conversation to normal close, honouring MIN_LINE_SECONDS in wall clock.
func _close_conv(max_taps := 20) -> void:
	for i in max_taps:
		if not story.dialogue_active:
			break
		await _wait_wall(170)
		await tap(KEY_E)
	await wait_until(func() -> bool: return not story.flash_active(), 5.0)
	await steps(5)

func _snapshot() -> String:
	var ids: Array = []
	for c in _all_captions():
		ids.append(String(c.get("id", "?")))
	return "captions=%s crash_shown=%s" % [ids, cards.crash_shown]

# ---------- Krish rename ------------------------------------------------------------

func _check_krish_rename() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	check("dialogue.json parses to a Dictionary", parsed is Dictionary, typeof(parsed))
	if parsed is Dictionary:
		for section in ["speakers", "conversations", "captions", "clues", "end_card", "crash_card"]:
			var hits := _krishna_strings_in(parsed.get(section, null))
			check("dialogue.json '%s' contains no 'Krishna'" % section, hits.is_empty(), hits)
	check("speakers.krishna value is 'Krish'", StoryData.speaker_name("krishna") == "Krish", StoryData.speaker_name("krishna"))
	var intro_script := load("res://scenes/intro.gd") as Script
	var panels: Array = intro_script.get_script_constant_map().get("PANELS", [])
	var intro_hits: Array = []
	for row in panels:
		for field in row:
			if field is String and String(field).contains("Krishna"):
				intro_hits.append(field)
	check("intro.gd PANELS contain no 'Krishna'", intro_hits.is_empty(), intro_hits)

func _krishna_strings_in(v: Variant) -> Array:
	var out: Array = []
	if v is Dictionary:
		for k in v:
			out.append_array(_krishna_strings_in(v[k]))
	elif v is Array:
		for e in v:
			out.append_array(_krishna_strings_in(e))
	elif v is String and String(v).contains("Krishna"):
		out.append(v)
	return out

# ---------- Caption strip width (Run 6b: Selvam's M2 is clipped at 860 px) ----------
## Every caption line's body ("Speaker: text") and gloss, as screen_cards.gd draws them with the same
## Font object and font sizes, must fit inside the strip's drawable width at the reference viewport
## (1280x720). The strip is a fixed 880 px band centered horizontally; `canvas_items` stretch keeps the
## coordinate system at 1280x720 for every window size, so no 3840x2160 measurement is needed. Measured
## with get_string_size (natural single-line width, what draw_string drew pre-fix) and
## get_multiline_string_size (wrap at the strip width, what draw_multiline_string draws post-fix).

func _check_caption_widths() -> void:
	var strip_w: float = Cards.CAPTION_STRIP_WIDTH
	var body_size: int = Cards.CAPTION_BODY_FONT_SIZE
	var gloss_size: int = Cards.CAPTION_GLOSS_FONT_SIZE
	var max_body_lines: int = Cards.CAPTION_MAX_BODY_LINES
	var font: Font = Cards.make_tamil_font()
	var body_line_h: float = font.get_height(body_size)
	var gloss_line_h: float = font.get_height(gloss_size)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	check("caption-width check: dialogue.json parses", parsed is Dictionary, typeof(parsed))
	var captions: Dictionary = (parsed as Dictionary).get("captions", {}) if parsed is Dictionary else {}
	check("caption-width check: non-empty captions block", captions.size() > 0, captions.size())
	var all_fit := true
	var seen_lines := 0
	for cap_id in captions:
		for line in captions[cap_id]:
			seen_lines += 1
			var who: String = StoryData.speaker_name(line.get("speaker", ""))
			var body: String = (who + ": " + str(line.get("text", ""))) if who != "" else str(line.get("text", ""))
			var gloss: String = str(line.get("gloss", ""))
			var body_1: float = font.get_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, -1, body_size).x
			var body_wrap_y: float = font.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_CENTER, strip_w, body_size).y
			var body_lines: int = maxi(1, ceili(body_wrap_y / body_line_h - 0.05))
			var gloss_1: float = font.get_string_size(gloss, HORIZONTAL_ALIGNMENT_LEFT, -1, gloss_size).x if gloss != "" else 0.0
			var gloss_wrap_y: float = font.get_multiline_string_size(gloss, HORIZONTAL_ALIGNMENT_CENTER, strip_w, gloss_size).y if gloss != "" else 0.0
			var gloss_lines: int = maxi(1, ceili(gloss_wrap_y / gloss_line_h - 0.05)) if gloss != "" else 0
			print("[WIDTH] %s/%s body=%d/%d px (wraps to %d at %d px) gloss=%d/%d px (wraps to %d)" % [
				cap_id, line.get("id", "?"), int(body_1), int(strip_w), body_lines, int(strip_w),
				int(gloss_1), int(strip_w), gloss_lines])
			var body_ok: bool = body_lines <= max_body_lines
			var gloss_ok: bool = gloss_lines <= 1
			check("caption %s/%s body fits in %d line(s) at %d px (wraps to %d)" % [cap_id, line.get("id", "?"), max_body_lines, int(strip_w), body_lines],
				body_ok, "single-line width=%d px" % int(body_1))
			check("caption %s/%s gloss fits in 1 line at %d px (wraps to %d)" % [cap_id, line.get("id", "?"), int(strip_w), gloss_lines],
				gloss_ok, "single-line width=%d px" % int(gloss_1))
			if not body_ok or not gloss_ok:
				all_fit = false
	check("every caption line fits as the strip draws it (%d lines checked)" % seen_lines,
		all_fit, all_fit)

# ---------- signal shape and recorder (test_a9_pins pattern) ------------------------

func _check_loop_state_signal_list() -> void:
	var names: Array = []
	for sig in (ls.get_script() as Script).get_script_signal_list():
		names.append(String(sig.name))
	names.sort()
	check("LoopState declares exactly the 10 known signals (no new signal for Beat 1)",
		names == LOOP_STATE_SIGNALS, names)

func _connect_signal_recorder() -> void:
	ls.loop_started.connect(func(i: int) -> void: sig_log.append("loop_started:%d" % i))
	ls.phone_buzz.connect(func() -> void: sig_log.append("phone_buzz"))
	ls.clue_saved.connect(func(id: String) -> void: sig_log.append("clue_saved:%s" % id))
	ls.keys_exchanged.connect(func(f: String, t: String) -> void: sig_log.append("keys_exchanged:%s->%s" % [f, t]))
	ls.advay_arrived.connect(func(took: bool) -> void: sig_log.append("advay_arrived:%s" % took))
	ls.fire_glow.connect(func() -> void: sig_log.append("fire_glow"))
	ls.dawn_crash.connect(func() -> void: sig_log.append("dawn_crash"))
	ls.safe_dawn.connect(func() -> void: sig_log.append("safe_dawn"))
	ls.slice_ended.connect(func() -> void: sig_log.append("slice_ended"))
	ls.pause_changed.connect(func(p: bool) -> void: sig_log.append("pause_changed:%s" % p))

# ---------- Beat 1 and the silent midnight ------------------------------------------

func _test_loop1_beats() -> void:
	# Loop 1 amma_call_first closes: Beat 3 must not fire (loop 1 is not _repeat).
	await _close_conv()
	await steps(3)
	check("loop 1 close of amma_call_first does not fire Beat 3", not _has_beat3_caption(), _snapshot())

	# Beat 1 not shown before midnight.
	ls.test_advance_to(23 * 60 + 59)
	await steps(3)
	check("loop 1: Beat 1 not shown before midnight (clock=23:59)", _beat1_count() == 0, _snapshot())

	# Midnight is silent: no LoopState signal, no SoundBank trigger.
	sig_log.clear()
	var counts_before: Dictionary = sound.trigger_counts.duplicate()
	ls.test_advance_to(24 * 60 + 1)
	check("midnight: LoopState emits no signal (recorder pattern)", sig_log.is_empty(), sig_log)
	check("midnight: SoundBank.trigger_counts unchanged",
		sound.trigger_counts == counts_before, "before=%s after=%s" % [counts_before, sound.trigger_counts])

	# Beat 1 shows exactly once per loop, M1..M4 in order.
	await steps(3)
	check("loop 1: Beat 1 shown after midnight (M1, M2, M3, M4 in order)",
		_beat1_ids() == ["M1", "M2", "M3", "M4"], _snapshot())
	ls.test_advance_to(25 * 60)
	await steps(3)
	check("loop 1: Beat 1 not re-added when clock keeps advancing (still 4 lines)",
		_beat1_count() == 4, _snapshot())

# ---------- Beat 3 (loop 2) ---------------------------------------------------------

func _test_loop2_beat3_selvam() -> void:
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	await steps(5)
	check("loop 2 selvam: amma_call_repeat open", story.conversation_id == "amma_call_repeat", story.conversation_id)
	check("loop 2 selvam: cards cleared on loop start (no Beat 1 yet)", _beat1_count() == 0, _snapshot())
	await _close_conv()
	await steps(3)
	check("loop 2 selvam: amma_call_repeat is closed before Beat 3 check",
		not story.dialogue_active, "active=%s id=%s" % [story.dialogue_active, story.conversation_id])
	check("loop 2 selvam: Beat 3 Selvam variant shown after Amma closes",
		_beat3_variant() == "selvam", _snapshot())

	# Beat 1 still works in loop 2 after midnight.
	ls.test_advance_to(24 * 60 + 1)
	await steps(3)
	check("loop 2: Beat 1 shown after midnight (M1, M2, M3, M4 in order)",
		_beat1_ids() == ["M1", "M2", "M3", "M4"], _snapshot())

func _test_loop2_beat3_advay() -> void:
	ls.test_setup(2, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	check("loop 2 no-selvam: amma_call_repeat open",
		story.conversation_id == "amma_call_repeat", story.conversation_id)
	await _close_conv()
	await steps(3)
	check("loop 2 no-selvam: Beat 3 Advay variant shown after Amma closes",
		_beat3_variant() == "advay", _snapshot())

func _test_loop1_no_beat3_second_pass() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	check("loop 1 (again): conversation is amma_call_first (not _repeat)",
		story.conversation_id == "amma_call_first", story.conversation_id)
	await _close_conv()
	await steps(3)
	check("loop 1 (again): Beat 3 never shown", not _has_beat3_caption(), _snapshot())

# ---------- Beat 2 (crash card) -----------------------------------------------------

func _test_crash_card() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	await _close_conv()
	check("pre-crash: cards.crash_shown is false", not cards.crash_shown, cards.crash_shown)
	var card: Dictionary = StoryData.crash_card()
	check("crash card title matches brief (verbatim)",
		String(card.get("title", "")) == "5:50 AM. The casuarina bend on ECR.", card.get("title"))
	check("crash card line matches brief (verbatim)",
		String(card.get("line", "")) == "Advay was driving. Krish was in the passenger seat.", card.get("line"))
	check("crash card tamil matches brief (verbatim)",
		String(card.get("tamil", "")) == "Advay dhaan ottinaan. Pakkathu seat-la Krish.", card.get("tamil"))
	ls.test_advance_to(ls.DAWN_TIME)
	await steps(3)
	check("crash: cards.crash_shown true after dawn_crash", cards.crash_shown, cards.crash_shown)
	ls.test_setup(2, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	check("next loop_started: cards.crash_shown cleared", not cards.crash_shown, cards.crash_shown)
