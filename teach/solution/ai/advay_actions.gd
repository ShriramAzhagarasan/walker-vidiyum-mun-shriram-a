extends RefCounted
## Advay's actions (CHANGE-BRIEF D.1). Exercise 2 is DemandKeysFromMani.

const GoapAction := preload("res://ai/goap_action.gd")

static func all() -> Array:
	return [
		GoapAction.new("WalkToCar", {}, {"at_car": true}, 1.0),
		GoapAction.new("TakeKeysFromCar",
			{"at_car": true, "keys_in_car": true},
			{"has_keys": true, "keys_in_car": false}, 1.0),
		GoapAction.new("DemandKeysFromMani",
			{"at_car": true, "keys_with_mani": true, "mani_loyal": false},
			{"has_keys": true, "keys_with_mani": false}, 2.0),
		GoapAction.new("Drive", {"has_keys": true}, {"departure_committed": true}, 1.0),
		GoapAction.new("SulkOnDeck", {}, {"saved_face": true}, 1.0),
	]
