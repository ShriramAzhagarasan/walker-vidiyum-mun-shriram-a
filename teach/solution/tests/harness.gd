extends SceneTree
## Shared helpers for the exercise checks. Each check loads main.tscn, stops the clock,
## and moves it with World.test_advance_to(), so every event runs through the real
## timeline in World._set_clock(). Run:
##   GODOT_PROJECT=teach/starter ./scripts/run-test.sh check_e1_planner.gd 60

var world: Node
var main: Node
var agent: Node
var overlay: Node
var checks := 0
var failures := 0
var failure_message := ""   ## the exercise's message, printed once if anything failed
var hint := ""

func _initialize() -> void:
	call_deferred("_run_and_report")

func _run_and_report() -> void:
	seed(9)   # no randomness is used; seeded anyway so a future random tie-break stays repeatable
	await process_frame
	world = root.get_node_or_null("World")
	var scene: PackedScene = load("res://main.tscn")
	if scene:
		main = scene.instantiate()
		root.add_child(main)
		await steps(2)
		agent = main.get_node_or_null("AdvayAgent")
		overlay = main.get_node_or_null("DebugOverlay")
	check("setup: World autoload, main.tscn, AdvayAgent and DebugOverlay found",
		world != null and agent != null and overlay != null, [world, agent, overlay])
	var completed: Variant = false
	if world and agent and overlay:
		world.test_hold_clock = true
		completed = await run()
	check("check script ran to completion", completed == true, completed)
	print("")
	var verdict := "PASS" if failures == 0 else "FAIL"
	print("%s: %d checks, %d failed -> %s" % [get_script().resource_path.get_file(), checks, failures, verdict])
	if failures > 0 and failure_message != "":
		print("")
		print(failure_message)
		if hint != "":
			print("Hint: " + hint)
	quit(0 if failures == 0 else 1)

func run() -> bool:
	return true

func check(id: String, passed: bool, observed: Variant = "") -> void:
	checks += 1
	if not passed:
		failures += 1
	print("[%s] %s   %s" % ["PASS" if passed else "FAIL", id, str(observed)])

func steps(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: Key) -> void:
	key(code, true)
	await steps(1)
	key(code, false)
	await steps(1)

## Start a fresh night with the given loop number, using the game's own actions unless a
## fixture is passed.
func new_night(loop: int, fixture_actions: Array = [], fixture_beliefs: Dictionary = {}) -> void:
	agent.use_fixture(fixture_actions, fixture_beliefs)
	world.start_loop(loop)
