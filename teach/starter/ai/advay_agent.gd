extends Node
## Advay's planner-driven brain. He plans at midnight from what he believes, acts at 1:40,
## and replans when he learns something that breaks his plan. Exercise 3 is
## on_fact_changed() and the goal loop in _replan().

const GoapPlanner := preload("res://ai/goap_planner.gd")
const AdvayActions := preload("res://ai/advay_actions.gd")

## In priority order: the first goal with a plan wins.
const GOALS := [
	{"name": "DriveOff", "state": {"departure_committed": true}},
	{"name": "SaveFace", "state": {"saved_face": true}},
]
## The beliefs that the plan can depend on; a change to any other fact never replans.
const RELEVANT := ["at_car", "has_keys", "keys_in_car", "keys_with_mani", "mani_loyal"]
const HOME := Vector3(-1.0, 0.9, 0.0)
const CAR_SPOT := Vector3(3.2, 0.9, 0.0)
const DECK_SPOT := Vector3(-4.0, 0.9, -1.0)

@export var body_path: NodePath

var actions: Array = []
var beliefs := {}
var current_goal := "none"
var plan: Array = []               ## GoapAction objects
var step_index := 0
var last_replan_reason := ""
var replan_count := 0
var refused := false
var fixture_actions: Array = []    ## tests may swap in their own actions...
var fixture_beliefs := {}          ## ...and starting beliefs
var _plan_id := 0
var _target := HOME
var _body: Node3D

func _ready() -> void:
	_body = get_node_or_null(body_path)
	World.agent = self
	reset()

func use_fixture(test_actions: Array, test_beliefs: Dictionary) -> void:
	fixture_actions = test_actions
	fixture_beliefs = test_beliefs

func reset() -> void:
	actions = fixture_actions if not fixture_actions.is_empty() else AdvayActions.all()
	beliefs = {"at_car": false, "has_keys": false, "keys_in_car": false, "keys_with_mani": false,
		"mani_loyal": false, "departure_committed": false, "saved_face": false}
	current_goal = "none"
	plan = []
	step_index = 0
	last_replan_reason = ""
	replan_count = 0
	refused = false
	_target = HOME
	if _body:
		_body.position = HOME

func plan_names() -> Array:
	var names := []
	for action in plan:
		names.append(action.name)
	return names

func plan_cost() -> float:
	return GoapPlanner.plan_cost(plan)

## Midnight: read what Advay can see, then plan.
func plan_now(reason: String) -> void:
	# He sees the keys in Manikandan's charge (in the car or in his pocket: CHANGE-BRIEF D.1,
	# decision 1). He doesn't see Hari's private talk, so mani_loyal stays what he believes.
	var holder: String = World.facts.keys_holder
	beliefs.keys_with_mani = holder == "car" or holder == "manikandan"
	for fact in fixture_beliefs:
		beliefs[fact] = fixture_beliefs[fact]
	_replan(reason)

func _replan(reason: String) -> void:
	_plan_id += 1
	replan_count += 1
	step_index = 0
	last_replan_reason = reason
	# TODO (Exercise 3, part 2): try each goal in GOALS in order (DriveOff, then SaveFace)
	# and keep the first one the planner finds a plan for. If none has a plan, set
	# current_goal = "none" and plan = []. For now only the first goal is tried.
	current_goal = GOALS[0].name
	plan = GoapPlanner.plan(beliefs, GOALS[0].state, actions)

## The world-state update hook: World.set_fact() calls this for facts Advay witnesses,
## and the refusal at 1:40 calls it when he learns Manikandan is loyal.
func on_fact_changed(fact: String, value: Variant, why := "") -> void:
	# TODO (Exercise 3, part 1): ignore facts not in RELEVANT and values Advay already
	# believes. Otherwise store the new belief, and if _remaining_plan_valid() says the rest
	# of the plan no longer works, call _replan() with `why` (or, if `why` is empty, a reason
	# that names the fact, e.g. "Learned mani_loyal = true; the plan no longer works").
	pass

## Walks the rest of the plan against the current beliefs.
func _remaining_plan_valid() -> bool:
	if plan.is_empty():
		return false
	var state := beliefs.duplicate()
	for i in range(step_index, plan.size()):
		if not GoapPlanner.satisfies(state, plan[i].preconditions):
			return false
		state = GoapPlanner.apply(state, plan[i].effects)
	return GoapPlanner.satisfies(state, _goal_state())

func _goal_state() -> Dictionary:
	for goal in GOALS:
		if goal.name == current_goal:
			return goal.state
	return {}

## 1:40: carry out the plan, all inside this one clock event.
func execute_plan() -> void:
	var guard := 0
	while step_index < plan.size() and guard < 16:   # guard: a refuse/replan cycle can't loop forever
		guard += 1
		var id_before := _plan_id
		var ok := _perform(plan[step_index])
		if _plan_id != id_before:
			continue                                   # replanned during the step: start the new plan
		if not ok:
			break                                      # blocked, and no new plan
		step_index += 1

func _perform(action) -> bool:
	if not GoapPlanner.satisfies(beliefs, action.preconditions):
		return false
	match action.name:
		"WalkToCar":
			_target = CAR_SPOT
		"DemandKeysFromMani":
			if World.facts.mani_loyal:
				refused = true
				on_fact_changed("mani_loyal", true, "Manikandan refused: loyal to Hari")
				return false
			World.give_keys("advay")
		"TakeKeysFromCar":
			World.give_keys("advay")
		"Drive":
			World.facts.departure_committed = true
		"SulkOnDeck":
			_target = DECK_SPOT
	for fact in action.effects:
		beliefs[fact] = action.effects[fact]
	return true

func _process(delta: float) -> void:
	if _body:
		_body.position = _body.position.move_toward(_target, delta * 3.0)
