extends RefCounted
## The effects (src/level/fx/fx.gd), each as a strip that shows it start, peak and fade: at no combo, at x12 and
## at the top of the curve, on level 1 and on the zoomed level 3, with the CRT on, and the explosion once more
## with reduce flashing on. Compare them with docs/art.md ("Effects") and the level mockup.
##
## A strip is 8 pictures 4 frames apart unless it says otherwise: 0.47 s, which is an explosion from its first
## frame to its last. Each effect is set off by hand on the real level screen, on a round that is being played,
## so the ball and its trail are in the picture too.

const STRIP := {"settle": 0, "frames": 8, "every": 4}


func shots() -> Array[Dictionary]:
	var list: Array[Dictionary] = [
		# A brick broken by a ball, three times over, and two bricks hit that held.
		{"name": "break_x0", "crt": false, "setup": _breaks.bind(1, 0)},
		{"name": "break_x12", "save": "maxed", "crt": false, "setup": _breaks.bind(1, 12, true)},
		{"name": "break_top", "save": "maxed", "crt": false, "setup": _breaks.bind(1, Fx.COMBO_TOP, true)},
		{"name": "break_top_crt", "save": "maxed", "setup": _breaks.bind(1, Fx.COMBO_TOP, true)},
		# The combo's fire at a low, a middle and the full heat (x12 and the top are above): its mark on breaks and
		# on hits that hold, the count, the x N and the window's bar.
		{"name": "break_x72", "save": "maxed", "crt": false, "setup": _breaks.bind(1, 72, true)},
		{"name": "holds_x72", "save": "maxed", "crt": false, "setup": _holds.bind(72)},
		# Past the top the mark grows by doublings: five rings more at 640.
		{"name": "break_x640", "save": "maxed", "crt": false, "setup": _breaks.bind(1, 640, true)},
		{"name": "break_x640_crt", "save": "maxed", "setup": _breaks.bind(1, 640, true)},
		# A multiplier step: the plus that flares, low and hot. 10 is a milestone too, so its stamp shows as well.
		{"name": "step_x10", "save": "maxed", "crt": false, "setup": _step.bind(2)},
		{"name": "step_x45", "save": "maxed", "crt": false, "setup": _step.bind(9)},
		{"name": "step_x45_crt", "save": "maxed", "setup": _step.bind(9)},
		# A run of eight ball hits 4 frames apart, low and hot, and on level 3.
		{"name": "chain_x12", "save": "maxed", "crt": false, "setup": _chain.bind(1, 12)},
		{"name": "chain_top", "save": "maxed", "crt": false, "setup": _chain.bind(1, Fx.COMBO_TOP)},
		{"name": "l3_chain_top_crt", "save": "maxed", "setup": _chain.bind(3, Fx.COMBO_TOP)},
		# The chain from x6, whose hits reach 10, a milestone, so its stamp fades behind them; and on level 3 from x40,
		# the first doubling.
		{"name": "chain_x6", "save": "maxed", "crt": false, "setup": _chain.bind(1, 6)},
		{"name": "l3_chain_x40", "save": "maxed", "crt": false, "setup": _chain.bind(3, 40)},
		# One link of it, every 0.2 s from 0.07 s after its newer hit: its fade on screen (tests/cases/fx.gd, _chain).
		{"name": "chain_link_x12", "save": "maxed", "crt": false, "setup": _chain.bind(1, 12, 2), "settle": 0, "frames": 6, "every": 12},
		# The milestone stamp (item F), from the hit that reached it: low on level 1, high on level 3, and calm. The
		# first strip's frames are 0.02, 0.12 ... 1.02 s after the hit, the times of the mockup's table in _milestones.
		{"name": "milestone_x10", "save": "maxed", "crt": false, "setup": _milestone.bind(1, 10), "settle": 1, "frames": 11, "every": 6},
		{"name": "l3_milestone_x250_crt", "save": "maxed", "setup": _milestone.bind(3, 250), "settle": 0, "frames": 8, "every": 6},
		{"name": "milestone_x150_calm", "save": "maxed", "crt": false, "calm": true, "setup": _milestone.bind(1, 150), "settle": 0, "frames": 4, "every": 6},
		# The combo's fire under the bricks (fire.gd), 2.5 s after the combo got there with the ball held still: it
		# lights at BLAZING (x60), and at the top it is the field's height; then three ball breaks' flames going up.
		{"name": "fire_x60", "save": "maxed", "crt": false, "setup": _fire.bind(1, 60), "settle": 8, "frames": 1},
		{"name": "fire_x100", "save": "maxed", "crt": false, "setup": _fire.bind(1, 100), "settle": 8, "frames": 1},
		{"name": "fire_top", "save": "maxed", "crt": false, "setup": _fire.bind(1, Fx.COMBO_TOP), "settle": 8, "frames": 1},
		{"name": "fire_top_crt", "save": "maxed", "setup": _fire.bind(1, Fx.COMBO_TOP), "settle": 8, "frames": 1},
		{"name": "l3_fire_top_crt", "save": "maxed", "setup": _fire.bind(3, Fx.COMBO_TOP), "settle": 8, "frames": 1},
		{"name": "fire_flames_x100", "save": "maxed", "crt": false, "setup": _fire.bind(1, 100), "settle": 0, "frames": 6, "every": 10},
		# The fire at the top next to the abilities' lemon (a blast).
		{"name": "hot_vs_orange_red", "save": "maxed", "crt": false, "setup": _hot_beside},
		{"name": "hot_vs_orange_red_crt", "save": "maxed", "setup": _hot_beside},
		# The same on level 3's full wall, where the combo has to show too.
		{"name": "l3_break_x0", "save": "maxed", "setup": _breaks.bind(3, 0)},
		{"name": "l3_break_top", "save": "maxed", "setup": _breaks.bind(3, Fx.COMBO_TOP)},
		# The explosion, at the base blast size every time so the combo is the only difference.
		{"name": "blast_x0", "crt": false, "setup": _blast.bind(1, 0)},
		{"name": "blast_x12", "save": "maxed", "crt": false, "setup": _blast.bind(1, 12)},
		{"name": "blast_top", "save": "maxed", "crt": false, "setup": _blast.bind(1, Fx.COMBO_TOP)},
		{"name": "blast_x12_calm", "save": "maxed", "crt": false, "calm": true, "setup": _blast.bind(1, 12)},
		{"name": "blast_x12_crt", "save": "maxed", "setup": _blast.bind(1, 12)},
		# The special bricks as the round sets them off (gold, knockback), a charged ball's Blast at the bought size,
		# and a drop the paddle catches.
		{"name": "specials", "save": "maxed", "crt": false, "setup": _specials.bind(1)},
		{"name": "blast_charged_top", "save": "maxed", "crt": false, "setup": _charged_blast.bind(1, Fx.COMBO_TOP)},
		{"name": "catch", "save": "maxed", "crt": false, "setup": _catch},
		{"name": "catch_crt", "save": "maxed", "setup": _catch},
		# Zap Bricks a blast broke, lit and waiting to go off (Round, CHAINS), two frames apart.
		{"name": "fuses", "save": "maxed", "crt": false, "setup": _fuses, "every": 2},
		# A boosted ball, the paddle, a ball lost, the last brick, the field over the loss line.
		{"name": "boost", "save": "maxed", "crt": false, "setup": _boost, "settle": 0, "frames": 3, "every": 4},
		{"name": "paddle_lost", "crt": false, "setup": _paddle_lost},
		{"name": "paddle_lost_calm", "crt": false, "calm": true, "setup": _paddle_lost},
		{"name": "cleared", "save": "maxed", "setup": _cleared, "settle": 0, "frames": 8, "every": 6},
		# The boss (level 2, pulled into view): a ball's hit shoving it at 60% of its HP, two frames apart; the hit
		# near death, trembling; and the kill, from the hit through its slow motion and the explosion.
		{"name": "boss_shove", "save": "maxed", "crt": false, "setup": _boss.bind(0.6), "settle": 0, "every": 2},
		{"name": "boss_near", "save": "maxed", "crt": false, "setup": _boss.bind(0.08), "settle": 0, "frames": 4, "every": 3},
		{"name": "boss_kill", "save": "maxed", "setup": _boss.bind(0.0), "settle": 0, "frames": 12, "every": 7},
		{"name": "line_crossed", "setup": _line_crossed},
		# Level 3: smaller, and bursts. A charged ball's Zap along a 2 HP row and along a 1 HP row, its Blast, and
		# the worst burst there is: every brick at 1 HP, and a Zap and three Blasts in one step.
		{"name": "l3_break_x12", "save": "maxed", "crt": false, "setup": _breaks.bind(3, 12)},
		{"name": "l3_zap_hits", "save": "maxed", "crt": false, "setup": _zap.bind(4, 2)},
		{"name": "l3_zap_breaks_crt", "save": "maxed", "setup": _zap.bind(0, 1)},
		{"name": "l3_blast_x12", "save": "maxed", "crt": false, "setup": _charged_blast.bind(3, 12)},
		{"name": "l3_worst", "save": "maxed", "crt": false, "setup": _worst},
		{"name": "l3_worst_crt", "save": "maxed", "setup": _worst},
		# Real play, a paddle following the ball.
		{"name": "play_l1", "setup": _play.bind(1, 180), "settle": 0, "frames": 6, "every": 6},
		{"name": "play_l2_mid", "save": "mid", "setup": _play.bind(2, 150), "settle": 0, "frames": 8, "every": 8},
		{"name": "play_l3_maxed", "save": "maxed", "setup": _play.bind(3, 200), "settle": 0, "frames": 8, "every": 8},
	]
	for shot in list:
		shot.merge(STRIP)
	return list


## Level `number` in Play with seed 7, the combo standing at `combo` and the bloom settled there.
func _start(main: Main, number: int, combo := 0) -> Round:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	if combo > 0:
		_combo(round, combo - 1)
	for i in 20:
		await main.get_tree().process_frame
	return round


## Puts the combo at `count`, with a window that outlasts the strip.
func _combo(round: Round, count: int) -> void:
	round.combo.count = count
	@warning_ignore("integer_division")
	round.combo.multiplier = 1 + count / round.stats.combo_breaks_per_step
	round.combo.window = 60.0
	round.combo.time_left = 60.0
	round.combo_changed.emit(count, round.combo.multiplier)


## The standard bricks of the board with `hp`, top to bottom from the paddle side.
func _plain(round: Round, hp: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in round.board.bricks:
		var brick := round.board.brick(cell)
		if brick.kind == &"" and brick.hp == hp:
			out.append(cell)
	out.sort()
	return out


## Three 1 HP bricks broken as a ball would, each from another side, and a brick or two hit that held.
func _breaks(main: Main, number: int, combo: int, launched := false) -> void:
	var round := await _start(main, number, combo)
	if launched:
		round.launch()  # so the HUD shows the combo in place of the launch hint
	var soft := _plain(round, 1)
	var dirs: Array[Vector2] = [Vector2(1, 0.4).normalized(), Vector2(1, -0.6).normalized(), Vector2(-1, 0.5).normalized()]
	for i in 3:
		round.hit_brick(soft[i * (soft.size() - 1) / 2], Round.Cause.BALL, dirs[i])  # the first, the middle one, the last
	for hp: int in [2, 3, 4]:
		var hard := _plain(round, hp)
		if not hard.is_empty():
			round.hit_brick(hard[hard.size() / 3], Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, round.combo.count)  # a window that outlasts the strip: past x100 it is 0.1 s


func _blast(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.blast(Vector2i(48, 3), Board.BRICK.y)


## A ball charged with Blast hits a plain 1 HP brick in the middle of the wall.
func _charged_blast(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	var soft := _plain(round, 1)
	charged(round, soft[soft.size() / 2], &"blast")


## A charged ball's first hit on a level brick at `cell`, as the round plays it: the ball's hit, then the ability
## fired there (AbilityKind.fire). No ability reads the ball, so none is passed.
static func charged(round: Round, cell: Vector2i, ability: StringName) -> void:
	round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
	(Kinds.of(ability) as AbilityKind).fire(round, cell, Vector2.RIGHT, null)


## A drop just in front of the paddle's face, caught a few frames into the strip.
func _catch(main: Main) -> void:
	var round := await _start(main, 1, 6)
	round.launch()  # the round stands still until then
	var face := round.paddle.rect(round.board.size().y)
	round.drop(Vector2i(40, 5), &"zap").pos = Vector2(face.end.x + 40.0, face.get_center().y)


func _specials(main: Main, number: int) -> void:
	var round := await _start(main, number, 6)
	var soft := _plain(round, 1)  # the specials are rolled per round, so two plain bricks are made them
	round.board.brick(soft[0]).kind = &"gold"
	round.board.brick(soft[-1]).kind = &"knockback"
	round.hit_brick(soft[0], Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(soft[-1], Round.Cause.BALL, Vector2(1, 1).normalized())


## A blast over Zap Bricks: each is lit, its frame flares for Round.CHAIN_DELAY, then it drops.
func _fuses(main: Main) -> void:
	var round := await _start(main, 1, 6)
	var soft := _plain(round, 1)
	var cell := soft[soft.size() / 2]
	for c in round.board.bricks_in(round.board.cell_rect(cell).grow(Board.BRICK.y)):
		round.board.brick(c).kind = &"zap_brick"
	round.launch()  # the round stands still until then
	round.blast(cell, Board.BRICK.y)


## Two balls side by side, the lower one at three times the speed.
func _boost(main: Main) -> void:
	var round := await _start(main, 1)
	round.balls[0].put(Vector2(60, 150), Vector2(1, 0.15).normalized())
	round.set_boost(round.add_ball(Vector2(60, 300), Vector2(1, 0.15).normalized()), 3.0)
	for i in 10:
		await main.get_tree().physics_frame


## The field crosses the loss line with two balls in play.
func _line_crossed(main: Main) -> void:
	var round := await _start(main, 1)
	round.add_ball(Vector2(500, 380), Vector2(1, 0.5).normalized())
	round._end(Round.End.LINE)
	await main.get_tree().physics_frame


## Four of level 1's bricks, given 3 HP, hit once each by a ball in a combo of `combo`: hits that hold, no break.
func _holds(main: Main, combo: int) -> void:
	var round := await _start(main, 1, combo)
	round.launch()
	var soft := _plain(round, 1)
	for i in 4:
		var cell := soft[i * (soft.size() - 1) / 3]
		round.board.brick(cell).hp = 3
		round.hit_brick(cell, Round.Cause.BALL, Vector2(1, 0.3 * (i - 1.5)).normalized())
	_combo(round, round.combo.count)


## A ball's break that steps the multiplier from `step` to `step` + 1.
func _step(main: Main, step: int) -> void:
	var round := await _start(main, 1)
	round.launch()
	_combo(round, step * round.stats.combo_breaks_per_step - 1)
	for i in 20:
		await main.get_tree().process_frame
	var soft := _plain(round, 1)
	round.hit_brick(soft[soft.size() / 4], Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, round.combo.count)


## `hits` ball hits on bricks across the board, 4 frames apart, at a combo of `combo` and up: their marks, from
## the oldest, fading, to the newest. The bricks hold, as in play.
func _chain(main: Main, number: int, combo: int, hits := 8) -> void:
	var round := await _start(main, number, combo)
	round.launch()
	var soft := _plain(round, 1)
	for i in hits:
		@warning_ignore("integer_division")
		var cell := soft[(i * 5 + (0 if i % 2 == 0 else soft.size() / 2)) % soft.size()]
		round.board.brick(cell).hp = 3
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		_combo(round, round.combo.count)
		for j in 4:
			await main.get_tree().process_frame


## A ball's hit takes the combo to `combo`, a milestone; the strip runs from that frame through the stamp's fade.
func _milestone(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.launch()
	var cell := _plain(round, 1)[0]
	round.board.brick(cell).hp = 3
	round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, round.combo.count)


## At the top of the curve: breaks in the fire and a blast in the abilities' lemon. (A lost ball's red bar is in
## paddle_lost.)
func _hot_beside(main: Main) -> void:
	var round := await _start(main, 1, Fx.COMBO_TOP)
	round.launch()
	var soft: Array[Vector2i] = []  # the specials seed 7 rolls leave too few plain bricks, so four on screen are made plain
	for cell: Vector2i in round.board.bricks:
		if cell.x < round.board.cols and round.board.brick(cell).kind != &"boss":
			soft.append(cell)
	soft.sort()
	soft = [soft[0], soft[2], soft[4], soft[-1]]
	for cell in soft:
		var brick := round.board.brick(cell)
		brick.kind = &""
		brick.hp = 1
		brick.max_hp = 1
	for i in 3:
		round.hit_brick(soft[i], Round.Cause.BALL, Vector2(1, 0.4).normalized())
	charged(round, soft[3], &"blast")
	_combo(round, round.combo.count)


## The launch into the paddle, and a second ball that goes out past it.
func _paddle_lost(main: Main) -> void:
	var level := Main.show_level(1)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.add_ball(Vector2(110, 60), Vector2(-1, 0.25).normalized())
	await main.get_tree().process_frame


## Level 1 down to its last brick, and that brick.
func _cleared(main: Main) -> void:
	var round := await _start(main, 1, 20)
	var cells := round.board.bricks.keys()
	cells.sort()
	for cell: Vector2i in cells:  # plain bricks, so no blast takes the last one early
		round.board.brick(cell).kind = &""
	for i in cells.size():
		if i == cells.size() - 1:
			for j in 60:
				await main.get_tree().process_frame
		while round.board.brick(cells[i]) and not round.over:
			round.hit_brick(cells[i], Round.Cause.BALL, Vector2.RIGHT)


## A charged ball's Zap on brick row `row` of level 3, at the bought range and damage, with the row's bricks at `hp`
## (the level has only 1 HP bricks, so the 2 HP row is set here). Column 48 holds a brick on the even rows.
func _zap(main: Main, row: int, hp: int) -> void:
	var round := await _start(main, 3, 12)
	for at: Vector2i in round.board.bricks:
		if at.y == row:
			round.board.brick(at).hp = hp
	var cell := Vector2i(48, row)
	var brick := round.board.brick(cell)
	brick.kind = &""
	brick.hp = 1
	charged(round, cell, &"zap")


## The worst burst: every brick of level 3 at 1 HP, and a Zap and three Blasts in one step.
func _worst(main: Main) -> void:
	var round := await _start(main, 3, Fx.COMBO_TOP)
	worst(round)


## Also what tests/cases/fx.gd measures. Nothing chains, so the most one step can hold is one ability per charged
## ball, and a round has no more charges than power bricks: four charged balls landing at once, at the round's
## own ranks (maxed, in every caller), is past anything play makes.
static func worst(round: Round) -> void:
	for cell: Vector2i in round.board.bricks:
		var brick := round.board.brick(cell)
		brick.hp = 1
		brick.kind = &""
	charged(round, Vector2i(47, 0), &"zap")
	for cell: Vector2i in [Vector2i(38, 3), Vector2i(57, 3), Vector2i(47, 7)]:
		charged(round, cell, &"blast")


## Starts level `number` and lets a paddle that follows the nearest incoming ball play it for `ticks` physics
## ticks before the strip starts, and on through it.
func _play(main: Main, number: int, ticks: int) -> void:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	_follow(main, level, round)
	for i in ticks:
		await main.get_tree().physics_frame


func _follow(main: Main, level: Control, round: Round) -> void:
	while is_instance_valid(level) and level.get("round") == round and not round.over:
		var ball := round.balls[0]
		for other in round.balls:
			if other.dir.x < 0.0 and (ball.dir.x >= 0.0 or other.pos.x < ball.pos.x):
				ball = other
		var event := InputEventMouseMotion.new()
		event.position = LevelArena.ORIGIN + ball.pos * round.board.zoom()
		event.global_position = event.position
		main.view.push_input(event, true)
		await main.get_tree().physics_frame


## The combo at `combo` for 2.5 s with the round held still, so the fire has risen, then three 1 HP bricks broken
## by a ball: their flames go up from the strip's first frame.
func _fire(main: Main, number: int, combo: int) -> void:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	(level.get("fx") as Fx).frozen = true  # the ball stands still; the fire burns on
	_combo(round, combo)
	for i in 150:
		await main.get_tree().process_frame
	var soft := _plain(round, 1)
	for i in 3:
		@warning_ignore("integer_division")
		round.hit_brick(soft[i * (soft.size() - 1) / 2], Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, round.combo.count)


## Level 2 with the boss pulled into view, `left` of its HP left (0: its last 1), and a ball's hit on the middle of
## its face, the ball leaving it.
func _boss(main: Main, left: float) -> void:
	var round := await _start(main, 2)
	var board := round.board
	round.launch()
	while round.boss_rect().end.x > board.size().x - 4 * Board.BRICK.x:
		for c: Vector2i in board.bricks.keys():
			if c.x < 16 and board.brick(c) != round.boss:
				board.bricks.erase(c)
		if not round.call("_shift", 0, 1):
			break
	for i in 45:  # the squares of its moves fade
		await main.get_tree().process_frame
	round.boss.hp = maxi(roundi(round.boss.max_hp * left), 1)
	var face := round.boss_rect()
	var cell := board.cell_at(Vector2(face.position.x + 1.0, face.get_center().y))
	var ball: Ball = round.balls[0]
	ball.pos = Vector2(face.position.x - ball.size, face.get_center().y + 20.0)
	ball.dir = Vector2(-1, 0.3).normalized()
	round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
