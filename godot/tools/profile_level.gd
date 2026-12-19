extends SceneTree
## A10 whole-level profile (the A8 pitch's "will exist": a whole-level profile on the M1 Pro, with the machine and the
## numbers). WINDOWED run, so the GPU actually renders:
##   godot --path godot --script res://tools/profile_level.gd -- [seconds_per_phase] [out.csv]
## Loads slice.tscn directly (the save path stays empty, so nothing is saved) and plays one whole night at 1x through
## the normal input path: Hari walks a fixed square route with W/A/S/D action presses, so the A6 footstep scuffs, the
## A7 walk cycle and the moths are live. F9 opens the GOAP overlay for the last phase. Every frame it records:
##   frame_ms (wall clock between process frames), Performance TIME_PROCESS / TIME_PHYSICS_PROCESS (ms),
##   GPU render time of the main viewport (RenderingServer measured render time, ms), draw calls, primitives,
##   object count, video memory.
## Prints mean / p50 / p95 / p99 / max per phase of the night and writes every frame to a CSV.
## Not a test: no PASS/FAIL. Lives under tools/, which the export preset excludes.

const SLICE := "res://scenes/slice.tscn"
const ROUTE := ["move_up", "move_right", "move_down", "move_left"]
const LEG_SECONDS := 1.6

var _rows: Array = []
var _csv_path := "user://profile_level.csv"
var _t_prev := 0
var _vp_rid: RID

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 2:
		_csv_path = args[1]
	var ls: Node = root.get_node("LoopState")
	var scene: Node = load(SLICE).instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 30:
		await process_frame
	if paused:
		paused = false
	_vp_rid = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp_rid, true)
	print("PROFILE: %s | %s | %s | %s" % [OS.get_name(), OS.get_processor_name(), RenderingServer.get_video_adapter_name(),
		RenderingServer.get_video_adapter_api_version()])
	print("PROFILE: renderer=%s  window=%s  vsync=%s  Godot %s" % [ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		root.size, DisplayServer.window_get_vsync_mode(), Engine.get_version_info().string])
	_t_prev = Time.get_ticks_usec()
	var leg := 0
	var leg_t := 0.0
	var overlay_on := false
	Input.action_press(ROUTE[0])
	while ls.phase == 0 and ls.clock_minutes < ls.DAWN_TIME:     # Phase.NIGHT
		await process_frame
		var now := Time.get_ticks_usec()
		var frame_ms := (now - _t_prev) / 1000.0
		_t_prev = now
		leg_t += frame_ms / 1000.0
		if leg_t >= LEG_SECONDS:
			Input.action_release(ROUTE[leg % ROUTE.size()])
			leg += 1
			leg_t = 0.0
			Input.action_press(ROUTE[leg % ROUTE.size()])
		if not overlay_on and ls.clock_minutes >= ls.ADVAY_TIME:
			_tap_f9()
			overlay_on = true
		if ls.talking:                                            # a dialogue opened (walked into someone): close it
			_tap_key(KEY_E)
		_rows.append([ls.clock_minutes, frame_ms,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			RenderingServer.viewport_get_measured_render_time_gpu(_vp_rid),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			Performance.get_monitor(Performance.OBJECT_COUNT),
			Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	for a in ROUTE:
		Input.action_release(a)
	_report()
	quit()

func _tap_f9() -> void:
	_tap_key(KEY_F9)

func _tap_key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		Input.parse_input_event(e)

func _report() -> void:
	var f := FileAccess.open(_csv_path, FileAccess.WRITE)
	if f:
		f.store_line("clock_min,frame_ms,process_ms,physics_ms,gpu_ms,draw_calls,primitives,objects,vram_mb")
		for r in _rows:
			f.store_line(",".join(r.map(func(v): return "%.4f" % v)))
		f.close()
	print("PROFILE: %d frames recorded; CSV %s" % [_rows.size(), ProjectSettings.globalize_path(_csv_path)])
	var phases := [["8 PM - midnight", 20 * 60, 24 * 60], ["midnight - 1:40 AM", 24 * 60, 25 * 60 + 40],
		["1:40 AM - dawn (F9 overlay on)", 25 * 60 + 40, 30 * 60], ["whole night", 0, 99999]]
	var cols := [["frame_ms", 1], ["process_ms", 2], ["physics_ms", 3], ["gpu_ms", 4], ["draw_calls", 5],
		["primitives", 6], ["vram_mb", 8]]
	for ph in phases:
		var sel := _rows.filter(func(r): return r[0] >= ph[1] and r[0] < ph[2])
		print("PROFILE: --- %s: %d frames ---" % [ph[0], sel.size()])
		if sel.is_empty():
			continue
		for c in cols:
			var vals: Array = sel.map(func(r): return float(r[c[1]]))
			vals.sort()
			var mean := 0.0
			for v in vals:
				mean += v
			mean /= vals.size()
			print("PROFILE:   %-11s mean %9.3f  p50 %9.3f  p95 %9.3f  p99 %9.3f  max %9.3f" % [c[0], mean,
				_pct(vals, 0.5), _pct(vals, 0.95), _pct(vals, 0.99), vals[-1]])

func _pct(sorted_vals: Array, q: float) -> float:
	return sorted_vals[clampi(int(round(q * (sorted_vals.size() - 1))), 0, sorted_vals.size() - 1)]
