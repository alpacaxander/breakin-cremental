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
		# The milestone stamp, from the hit that reached it: low on level 1, high on level 3, and calm. The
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
		# Chain Lightning (073 round 3), five jumps a CHAIN_DELAY apart.
		{"name": "arc_x0", "crt": false, "setup": _arc.bind(1, 0), "every": 6},
		{"name": "arc_top", "save": "maxed", "crt": false, "setup": _arc.bind(1, Fx.COMBO_TOP), "every": 6},
		{"name": "arc_x0_calm", "crt": false, "calm": true, "setup": _arc.bind(1, 0), "every": 6},
		{"name": "l3_arc_x12_crt", "save": "maxed", "setup": _arc.bind(3, 12), "every": 6},
		# Frag (225's D), five shards round the ball 0.1 s after it broke a brick, its charge's pips and corner marks first.
		{"name": "frag_x0", "crt": false, "setup": _frag.bind(1, 0), "settle": 2, "frames": 4, "every": 4},
		{"name": "frag_top", "save": "maxed", "crt": false, "setup": _frag.bind(1, Fx.COMBO_TOP), "settle": 2, "frames": 4, "every": 4},
		{"name": "frag_x0_calm", "crt": false, "calm": true, "setup": _frag.bind(1, 0), "settle": 2, "frames": 4, "every": 4},
		{"name": "l3_frag_x12_crt", "save": "maxed", "setup": _frag.bind(3, 12), "settle": 2, "frames": 4, "every": 4},
		# The Black hole (278's look, 281's Spaghetti): two balls more wind into it and go round; then, cut short, its
		# exit at the back fires the three out one by one.
		{"name": "hole_take", "crt": false, "setup": _hole.bind(false), "settle": 0, "frames": 8, "every": 6},
		{"name": "hole_exit", "crt": false, "setup": _hole.bind(true), "settle": 45, "frames": 12, "every": 6},
		# Burn (073's C): a whole brick and a holed one smoulder, and a third breaks and spreads, through a tick.
		{"name": "burn_x0", "crt": false, "setup": _burn.bind(1, 0), "settle": 0, "frames": 12, "every": 3},
		{"name": "burn_x0_calm", "crt": false, "calm": true, "setup": _burn.bind(1, 0), "settle": 0, "frames": 12, "every": 3},
		{"name": "l3_burn_x12_crt", "save": "maxed", "setup": _burn.bind(3, 12), "settle": 0, "frames": 12, "every": 3},
		# A crit (073's A) beside a plain hit, both on bricks that hold.
		{"name": "crit", "crt": false, "setup": _crit},
		# A boosted ball, the paddle, a ball lost, the last brick, the field over the loss line.
		{"name": "boost", "save": "maxed", "crt": false, "setup": _boost, "settle": 0, "frames": 3, "every": 4},
		# The Return Lane (075's B): its dashed edge, a fast ball slowed past it on its way in and one leaving at full speed.
		{"name": "return_lane", "save": "maxed", "crt": false, "setup": _return_lane, "settle": 0, "frames": 3, "every": 4},
		# The Shield (076's C): a ball the paddle missed breaks the face layer, one layer up and the next half grown back.
		{"name": "shield", "save": "maxed", "crt": false, "setup": _shield, "settle": 0, "frames": 3, "every": 3},
		# The Cannon (279): five cannons behind the Shield, those behind the paddle lit; a paddle hit fires them, each a Rail.
		{"name": "cannon", "crt": false, "setup": _cannon, "settle": 0, "frames": 8, "every": 3},
		{"name": "paddle_lost", "crt": false, "setup": _paddle_lost},
		{"name": "paddle_lost_calm", "crt": false, "calm": true, "setup": _paddle_lost},
		{"name": "cleared", "save": "maxed", "setup": _cleared, "settle": 0, "frames": 8, "every": 6},
		# The boss (level 2, pulled into view): a ball's hit shoving it at 60% of its HP, two frames apart; the hit
		# near death, trembling; and the kill, from the hit through its slow motion and the explosion.
		{"name": "boss_shove", "save": "maxed", "crt": false, "setup": _boss.bind(0.6), "settle": 0, "every": 2},
		{"name": "boss_near", "save": "maxed", "crt": false, "setup": _boss.bind(0.08), "settle": 0, "frames": 4, "every": 3},
		{"name": "boss_kill", "save": "maxed", "setup": _boss.bind(0.0), "settle": 0, "frames": 12, "every": 7},
		{"name": "line_crossed", "setup": _line_crossed},
		# Level 3: smaller, and bursts. A blast, and the worst burst there is: every brick at 1 HP, and four blasts
		# in one step.
		{"name": "l3_break_x12", "save": "maxed", "crt": false, "setup": _breaks.bind(3, 12)},
		{"name": "l3_blast_x12", "save": "maxed", "crt": false, "setup": _blast.bind(3, 12)},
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
	soften(round)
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


## Makes every level brick 1 HP worth 1 point whatever its column's (Round, BRICK HP), with no halves to leave, so a hit
## breaks one, as these strips and tests/cases/fx.gd and level.gd need.
static func soften(round: Round) -> void:
	for brick: Brick in round.board.bricks:
		if not brick.boss:
			brick.hp = 1.0
			brick.max_hp = 1.0
			brick.halves = false


## The level bricks of the board with `hp` (not the boss), top to bottom from the paddle side.
func _plain(round: Round, hp: int) -> Array[Brick]:
	var out: Array[Brick] = []
	for brick in round.board.bricks:
		if not brick.boss and brick.hp == hp:
			out.append(brick)
	out.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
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


## Chain Lightning of 5 jumps from the front column's fourth brick, as a ball's hit on it sets one off.
func _arc(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.stats.lightning_chance = 1.0
	round.stats.arc_jumps = 5.0
	round.launch()  # the round's clock, which the jumps keep, stands still while the ball waits
	var struck := _plain(round, 1)[3]
	round._roll(round.balls[0], struck, 2.0, struck.rect().get_center())  # a ball's hit of 2: jumps of 1


## Frag of 5 shards from a ball that broke the front column's fourth brick going left, spending one of its 2 Frag
## charges, with no other proc: thrown 0.1 s on, wherever the ball is then.
func _frag(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.stats.explosion_chance = 0.0
	round.stats.lightning_chance = 0.0
	round.stats.frag_shards = 5.0
	round.launch()  # the shards move only while the ball is in play
	round.balls[0].frag_charges = 2
	var struck := _plain(round, 1)[3]
	round.hit_brick(struck, Round.Cause.BALL, Vector2.LEFT)
	round.balls[0].put(struck.rect().position + Vector2(-8.0, struck.rect().size.y * 0.5), Vector2(-1.0, -0.6).normalized())
	round._roll(round.balls[0], struck, 2.0, struck.rect().get_center())  # a ball's hit of 2: shards of 1


## A Black hole opened by hand in the open space before level 1's front columns, as the first ball's streak would,
## with two more balls sent into it; `short` sets its end on so its exit opens within the strip's settle.
func _hole(main: Main, short: bool) -> void:
	var round := await _start(main, 1)
	round.stats.black_hole = 1.0
	round.launch()  # the hole keeps the round's clock, which stands still while the ball waits
	var front := _plain(round, 1)[3].rect()
	var ball := round.balls[0]
	ball.put(Vector2(front.position.x - 90.0, front.get_center().y), Vector2(1.0, -0.5).normalized())
	round._open_hole(ball, 2.0)
	for k in 2:
		var from := round.hole.pos + Vector2(-110.0, -70.0 + 140.0 * k)
		var more := round.add_ball(from, from.direction_to(round.hole.pos).rotated(0.3))
		if short:  # taken at once, so the end set below stands
			round._take(more)
	if short:
		round.hole.ends = round.clock + 0.5


## Burn on three plain bricks of the front columns: a whole one, one at half its HP, and one in the middle that a
## ball's hit breaks as it burns, so it spreads to the bricks beside it. Their ticks come 0.5 s on.
func _burn(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.stats.burn_damage = 0.5
	round.launch()  # the round's clock, which the burn keeps, stands still while the ball waits
	var soft := _plain(round, 1)
	var holed := soft[4]
	holed.hp = holed.max_hp * 0.5
	for brick: Brick in [soft[1], soft[4], soft[soft.size() / 2]]:
		round._ignite(brick, 1.0)
	round._hit(soft[soft.size() / 2], Round.Cause.BALL, Vector2.LEFT, 1.0, 0.0, true)


func _blast(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	var front := _plain(round, 1)[3]
	round.blast(Vector2i(front.at.x, front.at.y >> 2), Board.BRICK.y)  # the front column's fourth brick



## A plain hit and a crit (073's A, Heavy) on two bricks that hold, the ball on the crit's face.
func _crit(main: Main) -> void:
	var round := await _start(main, 1)
	round.launch()
	var soft := _plain(round, 1)  # the front column first, top to bottom
	var plain := soft[1]
	var crit := soft[4]
	for brick: Brick in [plain, crit]:
		brick.hp = 10.0
		brick.max_hp = 10.0
	round.hit_brick(plain, Round.Cause.BALL, Vector2.RIGHT)
	var ball := round.balls[0]
	var face := crit.rect()
	ball.put(Vector2(face.position.x - ball.size / 2, face.get_center().y), Vector2(-1, 0.3).normalized())
	round.crit.emit(ball, crit)
	round.hit_brick(crit, Round.Cause.BALL, Vector2.RIGHT, 4.0)

## Two balls side by side, the lower one at three times the speed.
func _boost(main: Main) -> void:
	var round := await _start(main, 1)
	round.balls[0].put(Vector2(60, 150), Vector2(1, 0.15).normalized())
	round.add_ball(Vector2(60, 300), Vector2(1, 0.15).normalized(), 2.0 * round.stats.ball_speed)
	for i in 10:
		await main.get_tree().physics_frame


## On a maxed save (all three Shield layers), with two up and the third half grown: a ball the paddle missed reaches
## the face, high above the paddle.
func _shield(main: Main) -> void:
	var round := await _start(main, 1)
	round.stats.multiball = 0.0
	round.launch()
	round.shield = 2
	round.shield_charge = round.stats.shield_recharge * 0.5
	round.balls[0].put(Vector2(round.shield_face(1) + 30.0, 10.0), Vector2(-1, 0.3).normalized())
	for i in 3:
		await main.get_tree().physics_frame


## On a maxed save (every Ball Speed and Return Lane copy): one ball just in the lane on its way in, one leaving it.
func _return_lane(main: Main) -> void:
	var round := await _start(main, 1)
	round.stats.multiball = 0.0  # no volley after it
	round.launch()
	round.balls[0].put(Vector2(round.return_edge() + 70.0, 150), Vector2(-1, 0.15).normalized())
	round.add_ball(Vector2(round.return_edge() - 20.0, 300), Vector2(1, 0.15).normalized())
	for i in 10:
		await main.get_tree().physics_frame


## Five cannons with three Shield layers (owned for the round alone: no web node sells them yet), the ball on its way
## into the paddle's middle, so the cannons behind it fire.
func _cannon(main: Main) -> void:
	Progress.ranks.merge({&"cannon": 5, &"shield": 3} as Dictionary[StringName, int], true)
	var round := await _start(main, 1)
	Progress.ranks.clear()
	round.stats.multiball = 0.0
	round.launch()
	round.balls[0].put(Vector2(round.paddle.x + 40.0, round.paddle.y), Vector2.LEFT)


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
		var brick := soft[i * (soft.size() - 1) / 3]
		brick.hp = 3
		round.hit_brick(brick, Round.Cause.BALL, Vector2(1, 0.3 * (i - 1.5)).normalized())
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
		var brick := soft[(i * 5 + (0 if i % 2 == 0 else soft.size() / 2)) % soft.size()]
		brick.hp = 3
		round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
		_combo(round, round.combo.count)
		for j in 4:
			await main.get_tree().process_frame


## A ball's hit takes the combo to `combo`, a milestone; the strip runs from that frame through the stamp's fade.
func _milestone(main: Main, number: int, combo: int) -> void:
	var round := await _start(main, number, combo)
	round.launch()
	var brick := _plain(round, 1)[0]
	brick.hp = 3
	round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, round.combo.count)


## At the top of the curve: breaks in the fire and a blast in its lemon. (A lost ball's red bar is in
## paddle_lost.)
func _hot_beside(main: Main) -> void:
	var round := await _start(main, 1, Fx.COMBO_TOP)
	round.launch()
	var soft := round.board.bricks.filter(func(b: Brick) -> bool: return b.at.x < round.board.cols and not b.boss)  # four bricks on screen, made 1 HP
	soft.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	soft = [soft[0], soft[2], soft[4], soft[-1]]
	for brick: Brick in soft:
		brick.hp = 1
		brick.max_hp = 1
	for i in 3:
		round.hit_brick(soft[i], Round.Cause.BALL, Vector2(1, 0.4).normalized())
	round.hit_brick(soft[3], Round.Cause.BALL, Vector2.RIGHT)
	round.blast(Vector2i(soft[3].at.x, soft[3].at.y >> 2), Board.BRICK.y)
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
	var cells := round.board.bricks.duplicate()
	cells.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	for i in cells.size():
		if i == cells.size() - 1:
			for j in 60:
				await main.get_tree().process_frame
		while round.board.holds(cells[i]) and not round.over:
			round.hit_brick(cells[i], Round.Cause.BALL, Vector2.RIGHT)


## The worst burst: every brick of level 3 at 1 HP, and four blasts in one step.
func _worst(main: Main) -> void:
	var round := await _start(main, 3, Fx.COMBO_TOP)
	worst(round)


## Also what tests/cases/fx.gd measures. Nothing chains, so four balls' hits each setting off a blast in one step
## is past anything play makes.
static func worst(round: Round) -> void:
	for brick in round.board.bricks:
		brick.hp = 1
	for cell: Vector2i in [Vector2i(47, 0), Vector2i(38, 3), Vector2i(57, 3), Vector2i(47, 7)]:
		round.hit_brick(round.board.brick(cell), Round.Cause.BALL, Vector2.RIGHT)
		round.blast(cell, Board.BRICK.y * 3.0)  # 3 squares, the most a blast reached before the cut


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
	soften(round)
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
		for b in board.bricks.duplicate():
			if b.at.x < 16 and b != round.boss:
				board.take(b)
		if not round.call("_push", 1):
			break
	for i in 45:  # the squares of its moves fade
		await main.get_tree().process_frame
	var face := round.boss_rect()
	round.hit_brick(round.boss, Round.Cause.BLAST, Vector2.RIGHT, round.boss.hp - maxf(roundf(round.boss.max_hp * left), 1.0))  # through the rules, so Fx sees the HP it had
	var ball: Ball = round.balls[0]
	ball.pos = Vector2(face.position.x - ball.size, face.get_center().y + 20.0)
	ball.dir = Vector2(-1, 0.3).normalized()
	round.hit_brick(round.boss, Round.Cause.BALL, Vector2.RIGHT)
