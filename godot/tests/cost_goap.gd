extends "res://tests/harness.gd"
## A9 cost script (CHANGE-BRIEF D.4: at most 0.5 ms per agent per frame, 4 agents, 2 ms combined, 60 fps).
## Advay does no per-frame work: he decides only on clock events (midnight plan, 1:40 act, world changes).
## So the frame that costs most is a decision frame. Measured here, with Time.get_ticks_usec():
##  A. the real game: the single clock step that crosses midnight AND 1:40 in loop 2 (the worst path:
##     plan, demand, refusal, replan, sulk), through LoopState.test_advance_to, including LoopState's own
##     signal emission and every listener (Story, SoundBank). 300 timed runs after 60 warm-up runs.
##  B. 4 agents deciding in the same frame: 4 separate advay_ai instances, each doing the same worst path
##     against a stub world (no signals), timed together as one frame. 300 runs after 60 warm-up.
##  C. the F9 overlay's per-frame text rebuild (debug only), 300 runs.
## Run 3 times in fresh processes (A6 method): scripts/run-test.sh cost_goap.gd 60

const AdvayAI := preload("res://ai/advay_ai.gd")

class StubWorld:
	var keys_holder := "car"
	var loyal := true
	func manikandan_refuses() -> bool: return loyal
	func advay_refused() -> void: pass
	func advay_takes_keys() -> void: keys_holder = "advay"

func run() -> bool:
	ls.test_hold_clock = true
	var a := _stats(func():
		ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
		ls.test_advance_to(23 * 60 + 59)
		ls.flags.KEYS_SAFE = true            # Hari's promise, set directly so the timed step is Advay's alone
		ls.keys_holder = "manikandan"
		var t0 := Time.get_ticks_usec()
		ls.test_advance_to(ls.ADVAY_TIME)    # midnight plan + 1:40 demand/refusal/replan/sulk, one step
		return Time.get_ticks_usec() - t0)
	print("A real game, worst decision step (loop 2, midnight+1:40 in one step), 1 agent: mean %.4f ms  max %.4f ms" % [a.mean / 1000.0, a.max / 1000.0])
	check("A real worst decision step within 0.5 ms per agent (max)", a.max <= 500.0, "%.1f us" % a.max)

	var agents: Array = []
	for i in 4:
		agents.append(AdvayAI.new())
	var b := _stats(func():
		var t0 := Time.get_ticks_usec()
		for ai in agents:
			var w := StubWorld.new()
			ai.reset()
			ai.observe(w.keys_holder)
			ai.replan("midnight", 1440.0)
			ai.act(w, 1540.0)
		return Time.get_ticks_usec() - t0)
	print("B 4 agents deciding in one frame: total mean %.4f ms  max %.4f ms; per agent mean %.4f ms  max %.4f ms" % [b.mean / 1000.0, b.max / 1000.0, b.mean / 4000.0, b.max / 4000.0])
	check("B 4 agents within 2 ms combined (max)", b.max <= 2000.0, "%.1f us" % b.max)
	check("B per agent within 0.5 ms (max/4)", b.max / 4.0 <= 500.0, "%.1f us" % (b.max / 4.0))

	var c := _stats(func():
		var t0 := Time.get_ticks_usec()
		var _s: String = ls.advay_ai.debug_text()
		return Time.get_ticks_usec() - t0)
	print("C F9 overlay text rebuild per frame: mean %.4f ms  max %.4f ms" % [c.mean / 1000.0, c.max / 1000.0])
	print("Frame budget at 60 fps: 16.667 ms; AI budget 2 ms (12%%). Machine: %s, %s" % [OS.get_processor_name(), OS.get_name()])
	return true

## mean/max in microseconds over 300 timed runs after 60 warm-up runs.
func _stats(body: Callable) -> Dictionary:
	for i in 60:
		body.call()
	var total := 0.0
	var worst := 0.0
	for i in 300:
		var us: float = body.call()
		total += us
		worst = maxf(worst, us)
	return {"mean": total / 300.0, "max": worst}
