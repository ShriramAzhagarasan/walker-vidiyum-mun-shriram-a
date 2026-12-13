extends "res://tests/harness.gd"
## A9 Step 2, written and run BEFORE the GOAP change: pins Advay's observable behaviour today, so the
## planner must reproduce it exactly (CHANGE-BRIEF D.2). Records every LoopState signal Advay can cause,
## in order, through the real timeline (test_advance_to runs each clock event synchronously).

var log_: Array[String] = []

func run() -> bool:
	ls.test_hold_clock = true
	ls.keys_exchanged.connect(func(f: String, t: String) -> void: log_.append("keys_exchanged %s->%s" % [f, t]))
	ls.advay_arrived.connect(func(took: bool) -> void: log_.append("advay_arrived %s" % took))
	ls.dawn_crash.connect(func() -> void: log_.append("dawn_crash"))
	ls.safe_dawn.connect(func() -> void: log_.append("safe_dawn"))
	ls.clue_saved.connect(func(id: String) -> void: log_.append("clue_saved %s" % id))

	# --- Loop 1: no KEYS_SAFE ------------------------------------------------------------
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	ls.test_advance_to(23 * 60 + 59)
	log_.clear()
	ls.test_advance_to(24 * 60 + 1)
	check("midnight emits nothing today (a new midnight event must stay silent)", log_.is_empty(), log_)
	ls.test_advance_to(ls.ADVAY_TIME - 1)
	check("keys in the car before 1:40", ls.keys_holder == "car", ls.keys_holder)
	log_.clear()
	ls.test_advance_to(ls.ADVAY_TIME)
	check("L1 1:40 signals, in order, on the very next line", log_ == ["advay_arrived true", "keys_exchanged car->advay", "clue_saved KNOW_KEYS"], log_)
	check("L1 1:40 keys with Advay, KNOW_KEYS learned", ls.keys_holder == "advay" and ls.knowledge.KNOW_KEYS, "%s %s" % [ls.keys_holder, ls.knowledge])
	log_.clear()
	ls.test_advance_to(ls.DAWN_TIME)
	check("L1 dawn: crash only", log_ == ["dawn_crash"], log_)

	# --- Loop 2: Hari asks about Selvam before 1:40 --------------------------------------
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	ls.test_advance_to(25 * 60 + 30)
	log_.clear()
	check("L2 ask about Selvam succeeds", ls.ask_about_selvam(), ls.flags)
	check("L2 ask: keys car->manikandan", log_.size() >= 1 and log_[0] == "keys_exchanged car->manikandan", log_)
	log_.clear()
	ls.test_advance_to(ls.ADVAY_TIME)
	check("L2 1:40 signals: refused only, keys stay", log_ == ["advay_arrived false"] and ls.keys_holder == "manikandan", "%s %s" % [log_, ls.keys_holder])
	log_.clear()
	ls.test_advance_to(ls.DAWN_TIME)
	check("L2 dawn: safe only", log_ == ["safe_dawn"], log_)
	return true
