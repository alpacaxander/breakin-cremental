extends RefCounted
## The level HUD's combo column (docs/art.md, "HUD numbers"; docs/combo-effects.md, Big ×N and B): no combo, a low
## one, each tier, the widest numbers, a step's slam, and the window's bar blinking off. Level 1 with every upgrade,
## the ball launched and the round held still (Level.paused, without the pause panel), so the numbers rest.


func shots() -> Array[Dictionary]:
	return [
		{"name": "hud_none", "save": "maxed", "crt": false, "setup": _combo.bind(0), "settle": 20},
		{"name": "hud_low", "save": "maxed", "crt": false, "setup": _combo.bind(3), "settle": 20},
		{"name": "hud_warm", "save": "maxed", "crt": false, "setup": _combo.bind(12), "settle": 20},
		{"name": "hud_hot", "save": "maxed", "crt": false, "setup": _combo.bind(30), "settle": 20},
		{"name": "hud_blazing", "save": "maxed", "crt": false, "setup": _combo.bind(80), "settle": 20},
		{"name": "hud_meltdown", "save": "maxed", "crt": false, "setup": _combo.bind(160), "settle": 20},
		{"name": "hud_meltdown_crt", "save": "maxed", "setup": _combo.bind(160), "settle": 20},
		{"name": "hud_widest", "save": "maxed", "crt": false, "setup": _combo.bind(999, 200), "settle": 20},
		{"name": "hud_widest_crt", "save": "maxed", "setup": _combo.bind(999, 200), "settle": 20},
		{"name": "hud_slam", "save": "maxed", "crt": false, "setup": _combo.bind(41), "settle": 0, "frames": 4, "every": 4},
		{"name": "hud_running_out", "save": "maxed", "crt": false, "setup": _combo.bind(30, 0, 0.5), "settle": 20},
	]


## Level 1 in Play at a combo of `count`, ×`times` (0: the round's own multiplier for it), with `left` of a 2 s
## window left (0: all of it).
func _combo(main: Main, count: int, times := 0, left := 0.0) -> void:
	var level := Main.show_level(1)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()  # so the HUD shows the combo in place of the launch hint
	level.set("paused", true)
	await main.get_tree().process_frame
	round.combo.count = count
	@warning_ignore("integer_division")
	round.combo.multiplier = times if times else 1 + maxi(count - 1, 0) / round.stats.combo_breaks_per_step
	round.combo.window = 2.0 if count else 0.0
	round.combo.time_left = (left if left else 2.0) if count else 0.0
	round.combo_changed.emit(count, round.combo.multiplier)
