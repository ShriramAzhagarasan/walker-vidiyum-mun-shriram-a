extends RefCounted
## One GOAP action (Orkin 2006): what must be true before it (preconditions), what it makes true (effects),
## and what it costs the agent to choose it. Facts are plain bool entries in a Dictionary world state.

var name: String
var preconditions: Dictionary
var effects: Dictionary
var cost: float

func _init(action_name: String, pre: Dictionary, eff: Dictionary, action_cost: float) -> void:
	name = action_name
	preconditions = pre
	effects = eff
	cost = action_cost

func usable_in(state: Dictionary) -> bool:
	for fact in preconditions:
		if state.get(fact, false) != preconditions[fact]:
			return false
	return true

## A new state: the old one with this action's effects applied. The input is never changed.
func applied_to(state: Dictionary) -> Dictionary:
	var next := state.duplicate()
	for fact in effects:
		next[fact] = effects[fact]
	return next
