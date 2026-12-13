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

## Returns the cheapest list of actions that turns `start` into a state satisfying `goal`,
## or [] if no list exists. Equal-cost plans resolve by the order of `actions`.
static func plan(start: Dictionary, goal: Dictionary, actions: Array) -> Array:
	var open: Array = [{"state": start, "cost": 0.0, "order": 0, "path": []}]
	var visited := {}
	var counter := 0
	while not open.is_empty():
		# Take the cheapest node; on a tie, the one added first.
		var best := 0
		for i in range(1, open.size()):
			var n: Dictionary = open[i]
			var b: Dictionary = open[best]
			if n.cost < b.cost or (n.cost == b.cost and n.order < b.order):
				best = i
		var node: Dictionary = open.pop_at(best)
		if satisfies(node.state, goal):
			return node.path
		var key := state_key(node.state)
		if visited.has(key):
			continue
		visited[key] = true
		for action in actions:
			if not satisfies(node.state, action.preconditions):
				continue
			var next := apply(node.state, action.effects)
			if visited.has(state_key(next)):
				continue
			counter += 1
			open.append({"state": next, "cost": node.cost + action.cost, "order": counter,
				"path": node.path + [action]})
	return []
