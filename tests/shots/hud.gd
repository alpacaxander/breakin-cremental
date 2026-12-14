extends RefCounted
## The level HUD's combo column (docs/art.md, "HUD numbers"; docs/combo-effects.md, Big ×N, B and G2): no combo, a low
## one, each tier, the widest numbers, a step's slam, the window's bar blinking off, and the cash-out. Level 1 with every upgrade,
## the ball launched and the round held still (Level.paused, without the pause panel), so the numbers rest. Then the
## boss's drop of keys and its lump sum, on level 2.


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
		{"name": "hud_slam", "save": "maxed", "crt": false, "setup": _combo.bind(40), "settle": 0, "frames": 4, "every": 4},
		{"name": "hud_running_out", "save": "maxed", "crt": false, "setup": _combo.bind(30, 0, 0.5), "settle": 20},
		# The cash-out, at a low heat and at the top: grow, the smash's ring, the number with a new combo faint
		# behind it, in flight, and the landing's squares.
		{"name": "cash_low_1_grow", "save": "maxed", "crt": false, "setup": _cash.bind(8, 0.2), "settle": 0},
		{"name": "cash_low_2_smash", "save": "maxed", "crt": false, "setup": _cash.bind(8, 0.53), "settle": 0},
		{"name": "cash_low_3_number", "save": "maxed", "crt": false, "setup": _cash.bind(8, 0.7, true), "settle": 0},
		{"name": "cash_low_4_fly", "save": "maxed", "crt": false, "setup": _cash.bind(8, 0.95, true), "settle": 0},
		{"name": "cash_low_5_land", "save": "maxed", "crt": false, "setup": _cash.bind(8, 1.6, true), "settle": 0},
		{"name": "cash_top_1_grow", "save": "maxed", "crt": false, "setup": _cash.bind(160, 0.2), "settle": 0},
		{"name": "cash_top_2_smash", "save": "maxed", "crt": false, "setup": _cash.bind(160, 0.53), "settle": 0},
		{"name": "cash_top_3_number", "save": "maxed", "crt": false, "setup": _cash.bind(160, 0.7, true), "settle": 0},
		{"name": "cash_top_4_fly", "save": "maxed", "crt": false, "setup": _cash.bind(160, 0.95, true), "settle": 0},
		{"name": "cash_top_5_land", "save": "maxed", "crt": false, "setup": _cash.bind(160, 1.6, true), "settle": 0},
		{"name": "cash_top_3_number_crt", "save": "maxed", "setup": _cash.bind(160, 0.7, true), "settle": 0},
		# The boss's drop: the keys hanging over it and its lump sum slammed in, the first key in flight, one landed
		# and the lump sum in flight, all landed.
		{"name": "drop_1_hang", "crt": false, "setup": _drop.bind(1.2), "settle": 0},
		{"name": "drop_2_fly", "crt": false, "setup": _drop.bind(1.75), "settle": 0},
		{"name": "drop_3_land", "crt": false, "setup": _drop.bind(2.1), "settle": 0},
		{"name": "drop_4_landed", "setup": _drop.bind(2.5), "settle": 0},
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
	round.combo.multiplier = times if times else 1 + count / round.stats.combo_breaks_per_step
	round.combo.window = 2.0 if count else 0.0
	round.combo.time_left = (left if left else 2.0) if count else 0.0
	round.combo_changed.emit(count, round.combo.multiplier)


## The cash-out (G2) of a real combo of `count` hits on one brick, `at` seconds after it ended: the HUD and Fx are
## run by hand to that moment, the round held still. With `again`, a new combo of 12 has started at 0.5 s, so it
## shows faint behind the number and comes back as the number flies.
func _cash(main: Main, count: int, at: float, again := false) -> void:
	var level := Main.show_level(1)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	level.set("paused", true)
	await main.get_tree().process_frame
	var hud: LevelHud = level.get_node("Hud")
	var fx: Fx = level.get("fx")
	var cell: Vector2i = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"")[0]
	round.board.brick(cell).hp = 100000
	for i in count:
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
	hud._process(1.0 / 60.0)
	round.combo.tick(99.0)
	round.combo_changed.emit(0, 1)
	var dt := 1.0 / 60.0
	var age := 0.0
	hud._process(0.0)
	while age < at - dt * 1.5:  # the shot's own frame adds the last
		if again and age >= 0.5 and round.combo.count == 0:
			for i in 12:
				round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		hud._process(dt)
		fx._process(dt)
		age += dt


## The boss's drop (plan/063) on level 2's first clear, which pays 3 keys to the 1 level 1 paid, `at` seconds
## after the kill: the boss is pulled well into view and killed, then the HUD and Fx are run by hand to that moment.
func _drop(main: Main, at: float) -> void:
	Progress.unlocked = 2
	var level := Main.show_level(2)
	level.call("start", 7)
	var round: Round = level.get("round")
	var board := round.board
	round.launch()
	while round.boss_rect().end.x > board.size().x - 16 * Board.BRICK.x:
		for c: Vector2i in board.bricks.keys():
			if c.x < 16 and board.brick(c) != round.boss:
				board.bricks.erase(c)
		if not round.call("_shift", 0, 1):
			break
	level.set("paused", true)
	await main.get_tree().process_frame
	var hud: LevelHud = level.get_node("Hud")
	var fx: Fx = level.get("fx")
	var face := round.boss_rect()
	round.boss.hp = 1
	round.hit_brick(board.cell_at(Vector2(face.position.x + 1.0, face.get_center().y)), Round.Cause.BLAST, Vector2.RIGHT)
	round.step(1.0 / 120.0, round.paddle.y)
	var dt := 1.0 / 60.0
	var age := 0.0
	while age < at - dt * 1.5:  # the shot's own frame adds the last
		hud._process(dt)
		fx._process(dt)
		age += dt
