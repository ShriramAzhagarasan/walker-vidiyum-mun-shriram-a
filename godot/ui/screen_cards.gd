extends Control
## Screen-space cards: caption strip, incoming-call card, pause overlay, end card.

const StoryData = preload("res://logic/story_data.gd")
const CAPTION_SECONDS := 3.2            ## per caption line
const PHONE_SECONDS := 2.2
## Run 9b (CHANGE-BRIEF Revision 7 amendment): a caption sequence remembers the game minute its
## beat started. Each line in the queue carries its own `scheduled_clock` (beat_start + i * line
## duration at 1x). When a line would come up more than CAPTION_LATE_WINDOW_MIN game minutes
## after that scheduled time, it is dropped instead of being shown late. Under 1x play every
## line still shows (natural pop aligns with its schedule); under ×8 fast-forward 3.2 real
## seconds covers ~84 game minutes, so the stale tail of a beat is dropped within one frame of
## the current line's end. The 1:40 hold on Advay (slice._advay_arrival_captions_pending) reads
## caption_line.id and the queue, so caption_line is cleared when the queue drains.
const CAPTION_LATE_WINDOW_MIN := 15.0
const MINUTES_PER_SECOND := 595.0 / 180.0         ## mirrors LoopState.MINUTES_PER_SECOND (=(NIGHT_END - NIGHT_START) / NIGHT_REAL_SECONDS)
const LINE_DURATION_MIN := CAPTION_SECONDS * MINUTES_PER_SECOND
const TAMIL_FONT_NAMES := ["Tamil Sangam MN", "Tamil MN", "Noto Sans Tamil", "Nirmala UI", "Latha"]
const TAMIL_FONT_FILES := ["/System/Library/Fonts/Supplemental/Tamil Sangam MN.ttc", "/System/Library/Fonts/Supplemental/Tamil MN.ttc"]
## Caption strip measurements. test_a10_story.gd reads these to measure every caption line.
const CAPTION_STRIP_WIDTH := 860.0       ## drawable text width inside the strip
const CAPTION_BODY_FONT_SIZE := 17
const CAPTION_GLOSS_FONT_SIZE := 14
const CAPTION_MAX_BODY_LINES := 2        ## Run 6b: wrap long bodies (M2, T1s) with draw_multiline_string

var caption_queue: Array = []            ## caption lines waiting (Tanglish text + English gloss)
var caption_line := {}
var caption_time := 0.0
var tamil_font: Font
var phone_time := 0.0
var paused := false
var end_alpha := 0.0
var _end_target := 0.0
var crash_shown := false                 ## Rev 4 Beat 2: dawn-crash card, visible until the next loop starts

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	tamil_font = make_tamil_font()

## Default UI font with a system Tamil font as fallback (HarfBuzz shapes the Tamil line).
static func make_tamil_font() -> Font:
	var tamil := SystemFont.new()
	tamil.font_names = PackedStringArray(TAMIL_FONT_NAMES)
	var fallbacks: Array[Font] = [tamil]
	for path in TAMIL_FONT_FILES:
		if FileAccess.file_exists(path):
			var file := FontFile.new()
			if file.load_dynamic_font(path) == OK:
				fallbacks.append(file)
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.fallbacks = fallbacks
	return font

func show_caption(id: String) -> void:
	# Run 9b: each line in a caption sequence carries its scheduled 1x game-minute. show_caption
	# appends (existing sequences are left to drain or be dropped by the stale check in _process),
	# so test_a10_story's Beat A/B/C queue-contents assertions and caption widths are unchanged.
	var now := _clock_minutes()
	var i := 0
	for line in StoryData.caption(id):
		var l: Dictionary = line.duplicate()
		l["scheduled_clock"] = now + float(i) * LINE_DURATION_MIN
		caption_queue.append(l)
		i += 1

func _clock_minutes() -> float:
	var ls := get_node_or_null("/root/LoopState")
	return float(ls.clock_minutes) if ls != null else 0.0

func show_phone() -> void:
	phone_time = PHONE_SECONDS

func hide_phone() -> void:
	phone_time = 0.0

func set_paused(value: bool) -> void:
	paused = value
	queue_redraw()

func show_end_card(value: bool) -> void:
	_end_target = 1.0 if value else 0.0
	if value:
		caption_queue.clear()                       # nothing from the night may sit on top of the end card
		caption_time = 0.0
	if not value:
		end_alpha = 0.0

## Rev 4 Beat 2: slice.gd calls show_crash_card(true) on dawn_crash; clear() on the next loop hides it.
func show_crash_card(value: bool) -> void:
	crash_shown = value
	queue_redraw()

func clear() -> void:
	caption_time = 0.0
	caption_queue.clear()
	caption_line = {}
	phone_time = 0.0
	crash_shown = false
	show_end_card(false)
	queue_redraw()

## Run 7b: slice.gd calls this on dawn_crash and safe_dawn so a night's caption queue never
## bleeds into the crash card or the safe-dawn sunrise (footage showed "Advay: Anna, keys." at
## 5:55 AM after a safe dawn). The crash card and end-card state are untouched.
func clear_captions() -> void:
	caption_time = 0.0
	caption_queue.clear()
	caption_line = {}
	queue_redraw()

func _process(delta: float) -> void:
	if paused:
		return
	caption_time = maxf(caption_time - delta, 0.0)
	var clock_now := _clock_minutes()
	# Run 9b: while fast-forward is held, cut a currently-shown line as soon as the clock has
	# drifted more than CAPTION_LATE_WINDOW_MIN game minutes past its scheduled 1x start. At 1x
	# gameplay a line's 3.2 s show advances the clock ~10.6 game min (< 15), so no cut fires;
	# at ×8 the 3.2 s show advances ~84 game min, so the line is cut after ~0.58 s of real play.
	# Gated on LoopState.fast_forward so test_a10_story's test_advance_to jumps (which are not
	# fast-forward play) don't cut the lines those assertions still expect on the strip.
	if caption_time > 0.0 and caption_line is Dictionary and caption_line.has("id") and _in_fast_forward():
		var cur_sched: float = float(caption_line.get("scheduled_clock", clock_now))
		if clock_now - cur_sched > CAPTION_LATE_WINDOW_MIN:
			caption_line = {}
			caption_time = 0.0
	if caption_time <= 0.0 and not caption_queue.is_empty():
		# Run 9b: drop stale heads, then pop the first fresh line. A head is stale when the clock
		# has moved more than CAPTION_LATE_WINDOW_MIN game minutes past its scheduled 1x time.
		while not caption_queue.is_empty():
			var head: Dictionary = caption_queue[0]
			var sched: float = float(head.get("scheduled_clock", clock_now))
			if clock_now - sched > CAPTION_LATE_WINDOW_MIN:
				caption_queue.pop_front()
			else:
				caption_line = caption_queue.pop_front()
				caption_time = CAPTION_SECONDS
				break
	# Run 9b: with nothing fresh on screen, clear the identity so slice._advay_arrival_captions_pending
	# doesn't keep Advay held at the car by a line that has already finished (or was dropped stale).
	if caption_time <= 0.0 and caption_line is Dictionary and caption_line.has("id"):
		caption_line = {}
	phone_time = maxf(phone_time - delta, 0.0)
	end_alpha = move_toward(end_alpha, _end_target, delta / 1.2)
	queue_redraw()

func _in_fast_forward() -> bool:
	var ls := get_node_or_null("/root/LoopState")
	return ls != null and bool(ls.fast_forward)

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var w := size.x
	if phone_time > 0.0:   # visual twin of the phone_buzz sound
		var jitter := Vector2(sin(phone_time * 60.0) * 4.0, 0)
		var card := Rect2(Vector2(w / 2 - 150, 64) + jitter, Vector2(300, 64))
		draw_rect(card, Color(0.08, 0.09, 0.12, 0.92))
		draw_rect(Rect2(card.position + Vector2(14, 12), Vector2(24, 40)), Color("4cc9e0"), false, 3.0)
		draw_string(font, card.position + Vector2(52, 28), "Amma", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(font, card.position + Vector2(52, 50), "incoming call...", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("9fe7ff"))
	if caption_time > 0.0:
		var a := minf(caption_time * 2.0, 1.0)
		var who := StoryData.speaker_name(caption_line.get("speaker", ""))
		var body := (who + ": " + str(caption_line.get("text", ""))) if who != "" else str(caption_line.get("text", ""))
		# Run 6b: long bodies wrap to at most CAPTION_MAX_BODY_LINES at CAPTION_STRIP_WIDTH; the strip
		# rect and the gloss baseline move down by the extra body line so short captions look identical.
		var body_line_h := font.get_height(CAPTION_BODY_FONT_SIZE)
		var body_h := maxf(font.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_CENTER, CAPTION_STRIP_WIDTH, CAPTION_BODY_FONT_SIZE, CAPTION_MAX_BODY_LINES).y, body_line_h)
		var extra_h := body_h - body_line_h
		draw_rect(Rect2(w / 2 - 440, 200, 880, 62 + extra_h), Color(0, 0, 0, 0.6 * a))
		draw_multiline_string(font, Vector2(w / 2 - 430, 226), body, HORIZONTAL_ALIGNMENT_CENTER, CAPTION_STRIP_WIDTH, CAPTION_BODY_FONT_SIZE, CAPTION_MAX_BODY_LINES, Color(1, 1, 1, a))
		draw_string(font, Vector2(w / 2 - 430, 250 + extra_h), str(caption_line.get("gloss", "")), HORIZONTAL_ALIGNMENT_CENTER, CAPTION_STRIP_WIDTH, CAPTION_GLOSS_FONT_SIZE, Color(0.75, 0.75, 0.78, a))
	if crash_shown:
		# Rev 4 Beat 2: drawn over the whiteout, above the caption strip so Beat 1/3 can't peek through.
		var card := StoryData.crash_card()
		draw_rect(Rect2(w / 2 - 440, 70, 880, 110), Color(0.05, 0.03, 0.03, 0.78))
		draw_string(font, Vector2(w / 2 - 430, 100), str(card.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, 860, 22, Color(1, 0.93, 0.85))
		draw_string(font, Vector2(w / 2 - 430, 132), str(card.get("line", "")), HORIZONTAL_ALIGNMENT_CENTER, 860, 18, Color(1, 1, 1))
		draw_string(tamil_font, Vector2(w / 2 - 430, 160), str(card.get("tamil", "")), HORIZONTAL_ALIGNMENT_CENTER, 860, 16, Color(0.9, 0.92, 1))
	if end_alpha > 0.0:
		var card := StoryData.end_card()
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.06, 0.08, 0.8 * end_alpha))
		draw_string(font, Vector2(0, size.y / 2 - 10), str(card.get("title", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 44, Color(1, 0.93, 0.85, end_alpha))
		draw_string(tamil_font, Vector2(0, size.y / 2 + 44), str(card.get("tamil", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(1, 0.93, 0.85, 0.9 * end_alpha))
		draw_string(font, Vector2(0, size.y / 2 + 100), str(card.get("hint", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, 0.7 * end_alpha))
	# A10 run 2: the drawn "PAUSED" overlay was replaced by res://ui/pause_menu.gd (real Buttons with focus).
	# set_paused is still called to freeze caption processing; the overlay itself is now that Control.
