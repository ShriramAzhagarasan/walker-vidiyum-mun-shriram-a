extends RefCounted
## Forward search from the current state to any state that satisfies the goal.
## Exercise 1 is the body of plan().

## True if every condition holds in the state (a missing fact counts as false).
static func satisfies(state: Dictionary, conditions: Dictionary) -> bool:
	for fact in conditions:
		if state.get(fact, false) != conditions[fact]:
			return false
	return true

## A copy of the state with the effects applied. Never changes the state passed in.
static func apply(state: Dictionary, effects: Dictionary) -> Dictionary:
	var next := state.duplicate()
	for fact in effects:
		next[fact] = effects[fact]
	return next

## Two states with the same facts get the same key, whatever order the facts were added in.
static func state_key(state: Dictionary) -> String:
	var keys := state.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		if state[k] != false:
			parts.append("%s=%s" % [k, state[k]])
	return ",".join(parts)

static func plan_cost(plan: Array) -> float:
	var total := 0.0
	for action in plan:
		total += action.cost
	return total

const MAX_DEPTH := 6   ## the placeholder search has no visited set, so it needs a depth limit

## Returns the cheapest list of actions that turns `start` into a state satisfying `goal`,
## or [] if no list exists. Equal-cost plans resolve by the order of `actions`.
##
## STARTER PLACEHOLDER: this is breadth-first search. It returns the plan with the FEWEST
## STEPS, which is not always the cheapest, and it expands the same state again and again.
## TODO (Exercise 1): make it a lowest-cost search.
##   1. Give each node a running total "cost" (parent's cost + action.cost).
##   2. Always expand the cheapest node in `open` next; on a tie, the one added first
##      (keep an insertion counter) so the result is deterministic.
##   3. Keep a `visited` Dictionary keyed by state_key(state); skip states already expanded.
##   4. Return node.path when the node you just took out satisfies the goal.
static func plan(start: Dictionary, goal: Dictionary, actions: Array) -> Array:
	var open: Array = [{"state": start, "cost": 0.0, "path": []}]
	while not open.is_empty():
		var node: Dictionary = open.pop_front()
		if satisfies(node.state, goal):
			return node.path
		if node.path.size() >= MAX_DEPTH:
			continue
		for action in actions:
			if satisfies(node.state, action.preconditions):
				open.append({"state": apply(node.state, action.effects),
					"cost": node.cost + action.cost, "path": node.path + [action]})
	return []
