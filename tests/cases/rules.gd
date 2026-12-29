extends RefCounted
## The rules lane's case: src/sim/, on boards built by hand. It reads no level file, no save and
## no autoload's state, so it passes while the lanes beside it are still stubs.

const TICK := 1.0 / 120.0
## Units. Positions are 32-bit floats, so "the same place" is within this.
const NEAR := 0.01
## A brick the ball cannot break, so a round with one on the board never counts as cleared.
const SOLID := 1000000
const FAR := Vector2i(59, 0)
## What a break pays on a board built here: a brick's 4 squares, at level 0 (Coins.worth).
const PAY := 4
## The numbers the checks are written against: data/balance.tres as it was when they were written. A copy, so
## that tuning that file moves no check here. _shipped() is the one check that reads the file itself.
const NUMBERS := {
	&"paddle_speed": 360.0, &"paddle_size": 96.0, &"ball_speed": 560.0, &"combo_rank": 0.0,
	&"ball_size": 12.0, &"launch_gap": 48.0, &"min_angle_vertical": 20.0, &"min_angle_horizontal": 8.0,
	&"paddle_thickness": 12.0, &"paddle_inset": 24.0, &"paddle_max_angle": 60.0,
	&"combo_window": 1.6, &"combo_window_per_rank": 0.5, &"combo_breaks_per_step": 4, &"combo_window_shrink": 0.9, &"combo_window_min": 0.5,
	&"coins_per_brick": 1.0, &"launch_sway": 2.0,
	&"multiball_gap": 0.15, &"respawn_time": 5.0, &"explosion_chance": 0.0, &"explosion_reach": 64.0, &"explosion_damage": 0.5, &"lightning_damage": 0.5, &"frag_damage": 0.5,
	&"lightning_chance": 0.0, &"static_growth": 0.02, &"static_cap": 0.1, &"arc_jumps": 3.0, &"frag_charges": 0.0, &"frag_shards": 3.0,
	&"damage": 1.0, &"damage_percent": 0.0,
	&"crit_chance": 0.0, &"crit_damage": 2.0, &"combo_damage": 0.0,
}

var t: Node


func run(p_t: Node) -> void:
	t = p_t
	_shipped()
	_build()
	_speed()
	_return_lane()
	_shield()
	_paddle()
	_angles()
	_tunnelling()
	_fuzz()
	_wedge()
	_tick_rates()
	_determinism()
	_brick_hits()
	_blasts()
	_moving()
	_waves()
	_knockback()
	_slides()
	_boosters()
	_splitters()
	_explosives()
	_vaults()
	_shapes()
	_arena()
	_repeating()
	_balls()
	_combo()
	_coins()
	_damage()
	_bonuses()
	_procs()
	_black_hole()
	_cannon()
	_ends()
	_boss()
	_timing()
	_launch()
	_multiball()
	_guide()
	_new_293()


## Round.hold and Round.launch: the ball rides on the paddle and nothing else moves, then leaves within
## LAUNCH_ANGLE of level, the same way for the same seed.
func _launch() -> void:
	var stats := _stats()
	var round := Round.new(_board(), stats, 1)
	round.hold()
	for i in 10:
		round.step(0.05, INF)
	var ball := round.balls[0]
	t.check(round.held and ball.pos == Vector2(round.paddle.x + stats.ball_size * 0.5, round.paddle.y) and round.paddle.y > 256.0
			and round.clock == 0.0, "a held ball rides on the paddle's face as it moves, and the clock waits")
	var angles := []
	for seed in 200:
		var r := Round.new(_board(), stats, seed)
		r.hold()
		r.launch()
		angles.append(rad_to_deg(r.balls[0].dir.angle()))
	t.check(angles.all(func(a: float) -> bool: return absf(a) <= Round.LAUNCH_ANGLE + 0.001 and absf(a) >= stats.min_angle_horizontal - 0.001)
			and angles.min() < -30.0 and angles.max() > 30.0, "the launch goes toward the board within 45 degrees of level either way, minimum angle kept")
	var dirs := []
	for i in 2:
		var r := Round.new(_board(), stats, 7)
		r.hold()
		r.launch()
		dirs.append(r.balls[0].dir)
	t.check(dirs[0] == dirs[1], "the same seed launches the same way")
	var aim := func(sway: float) -> float:
		var r := Round.new(_board(), stats, 1)
		r.hold()
		r.sway = sway
		return rad_to_deg(r.launch_dir().angle())
	t.check(is_equal_approx(aim.call(0.5), 45.0) and is_equal_approx(aim.call(1.5), -45.0) and is_equal_approx(aim.call(0.0), stats.min_angle_horizontal),
			"the aim sways to 45 degrees either way and skips the minimum angle at level")
	round = Round.new(_board({FAR: 1}), stats, 1)  # a brick, so the round does not end on its first step
	round.hold()
	round.sway = 0.5
	var down := round.launch_dir()
	round.step(1.0, round.paddle.y)
	t.check(down.y > 0.0 and round.launch_dir().y < 0.0 and round.held, "holding the ball sways its aim")


## Multiball: the first launch is followed by int(stats.multiball) more balls, multiball_gap s apart, each from
## where the first left and the same way, announced by ball_added.
func _multiball() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"multiball": 2.0})
	var round := Round.new(board, stats, 3)
	round.hold()
	var from := round.waiting.pos
	var dir := round.launch_dir()
	round.launch()
	var added := []
	var steps := [0]
	round.ball_added.connect(func(b: Ball) -> void: added.append([steps[0], b.pos, b.dir, b.boost]))
	for i in 60:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	t.check(added == [[18, from, dir, 0.0], [36, from, dir, 0.0]] and round.balls.size() == 3,
			"two more balls follow the first, 0.15 s apart, from where it left and the same way (%s)" % [added])
	var first := round.balls[0]
	var third := round.balls[2]
	t.check(third.pos.is_equal_approx(from + dir * stats.ball_speed * 24 * TICK) and first.dir == dir, "each starts moving on the next step, on the first ball's line")

	# The round stays alive while a volley ball is still to come.
	stats = _stats({&"multiball": 1.0, &"multiball_gap": 0.5})
	round = Round.new(board, stats, 1)
	round.hold()
	round.launch()
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.step(0.1, round.paddle.y)
	t.check(round.balls.is_empty() and not round.over, "with every ball lost and one still to come, the round goes on")
	_run(round, 0.4)
	t.check(round.balls.size() == 1 and not round.over, "and the last one comes")
	round = Round.new(board, _stats(), 1)
	round.hold()
	round.launch()
	round.step(TICK, round.paddle.y)
	t.check(round.balls.size() == 1, "with no Multiball the first ball goes alone")

	# RESPAWN: a ball lost while another is in play comes back on the paddle respawn_time s later, to be fired alone.
	stats = _sealed(board, {&"multiball": 1.0, &"respawn_time": 2.0})
	round = Round.new(board, stats, 1)
	round.hold()
	round.launch()
	_run(round, 0.5)
	var came: Array[Ball] = []
	round.ball_added.connect(func(b: Ball) -> void: came.append(b))
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	_run(round, 1.9)
	t.check(round.balls.size() == 1 and round.waiting == null and came.is_empty(), "a ball lost while another plays is not back before respawn_time")
	_run(round, 0.2)
	var back := round.waiting
	t.check(came.size() == 1 and back == came[0] and round.balls.size() == 2 and not round.held
			and back.pos == Vector2(round.paddle.x + stats.ball_size * 0.5, round.paddle.y), "then a new ball waits on the paddle's face, announced by ball_added")
	var clock := round.clock
	_run(round, 1.0)
	t.check(round.waiting == back and back.pos == Vector2(round.paddle.x + stats.ball_size * 0.5, round.paddle.y) and round.clock > clock + 0.9
			and came.size() == 1, "it rides the paddle while play goes on, and no second one comes while it waits")
	var way := round.launch_dir()
	round.launch()
	_run(round, 1.0)
	t.check(round.waiting == null and round.balls.size() == 2 and came.size() == 1 and back.dir.x > 0.0 and way.x > 0.0,
			"launch() fires it along the aim, alone: no volley follows")
	stats = _sealed(board, {&"respawn_time": 2.0})
	round = Round.new(board, stats, 1)
	round.hold()
	round.launch()
	round.add_ball(round.balls[0].pos, Vector2(1, 1))
	_run(round, 0.1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	_run(round, 5.0)
	t.check(round.balls.size() == 1 and round.waiting == null, "with no Multiball a lost ball never comes back")
	stats = _stats({&"multiball": 1.0, &"respawn_time": 2.0})
	round = Round.new(board, stats, 1)
	round.hold()
	round.launch()
	_run(round, 0.5)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.balls[1].put(Vector2(-50, 300), Vector2(-0.8, 0.6))
	_run(round, 0.1)
	t.check(round.over and round.reason == Round.End.BALL_LOST, "losing the last ball ends the round, with one still to come back")


## The Guide: with a copy the aim sways as steep as the minimum angles allow, and guide() traces the waiting ball's
## way, stats.guide units long; with Guide Bounces it bounces on to the paddle or the open side.
func _guide() -> void:
	var board := _board({FAR: SOLID})
	var round := Round.new(board, _stats(), 1)
	round.hold()
	t.check(round.guide().is_empty(), "with no Guide there is no line")
	round = Round.new(board, _stats({&"guide": 250.0}), 1)
	round.hold()
	round.sway = round.stats.launch_sway * 0.25
	t.check(is_equal_approx(rad_to_deg(round.launch_dir().angle()), 90.0 - round.stats.min_angle_vertical), "with the Guide the aim sways to 70 degrees")
	round.sway = 0.0
	var line := round.guide()
	t.check(line.size() == 2 and line[0] == round.waiting.pos and is_equal_approx(line[0].distance_to(line[1]), 250.0) and round.launch_dir() == Vector2.RIGHT,
			"a level aim launches flat, and the line runs 250 units along it from the ball")
	round = Round.new(board, _stats({&"guide": 5000.0}), 1)
	round.hold()
	round.sway = round.stats.launch_sway * 0.1
	line = round.guide()
	t.check(line.size() == 2 and line[0].distance_to(line[1]) < 5000.0, "without Guide Bounces it ends at the first thing the ball touches")
	round = Round.new(board, _stats({&"guide": 5000.0, &"guide_bounces": 1.0}), 1)
	round.hold()
	round.sway = round.stats.launch_sway * 0.1
	var bounced := round.guide()
	t.check(bounced.size() > 2 and bounced[1] == line[1], "with Guide Bounces it bounces on from there")
	round.launch()
	t.check(round.guide().is_empty(), "with no ball waiting there is no line")


# --- helpers ---------------------------------------------------------------------------------------------------

## NUMBERS as a stats snapshot a check may change, with `stats` set on top: {&"multiball": 2.0}.
func _stats(stats := {}) -> Balance:
	var s := Balance.new()
	for stat: StringName in NUMBERS:
		s.set(stat, NUMBERS[stat])
	for stat: StringName in stats:
		s.put(stat, stats[stat])
	return s


## The same, for a round that ends only when the check wants: the paddle covers the whole open side, so no ball
## is lost and the paddle never moves.
func _sealed(board: Board, stats := {}) -> Balance:
	var s := _stats(stats)
	s.paddle_size = board.size().y
	return s


## A board with a standard brick at each cell given, {cell: hp}.
func _board(bricks := {}, rows := 16) -> Board:
	var b := Board.new(rows)
	for cell: Vector2i in bricks:
		b.put(Brick.new(bricks[cell]), Board.square(cell))
	return b


## The brick cell a brick's top square is in (Board, SQUARES AND BODIES): where a painted brick was painted.
static func _cell(b: Brick) -> Vector2i:
	return Vector2i(b.at.x, b.at.y >> 2)


## As a ball's hit of `base` on the brick at `cell` rolls its procs (Round._bounce), struck at its centre.
func _roll(round: Round, ball: Ball, cell: Vector2i, base: float) -> void:
	var b := round.board.brick(cell)
	round._roll(ball, b, base, b.rect().get_center())


func _run(round: Round, seconds: float, dt := TICK) -> void:
	for i in roundi(seconds / dt):
		round.step(dt, round.paddle.y)


## A direction's angle from level, in degrees: 0 to 90.
func _angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(absf(dir.y), absf(dir.x)))


## Everything a round emits from now on, as text, in order.
func _events(round: Round) -> Array[String]:
	var log: Array[String] = []
	round.brick_hit.connect(func(brick: Brick, hp: float, cause: Round.Cause) -> void: log.append("hit %s %d %d" % [_cell(brick), hp, cause]))
	round.brick_broken.connect(func(brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void: log.append("broke %s %d %s %d" % [_cell(brick), cause, var_to_str(dir), coins]))
	round.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void: log.append("bounce %d %d %s %s" % [ball.id, hit.surface, var_to_str(hit.point), var_to_str(ball.dir)]))
	round.ball_added.connect(func(ball: Ball) -> void: log.append("added %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.ball_lost.connect(func(ball: Ball) -> void: log.append("lost %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.exploded.connect(func(pos: Vector2, reach: float, cells: Array[Brick]) -> void: log.append("exploded %s %s %d" % [pos, reach, cells.size()]))
	round.combo_changed.connect(func(count: int, multiplier: int) -> void: log.append("combo %d %d" % [count, multiplier]))
	round.ended.connect(func(reason: Round.End) -> void: log.append("ended %d" % reason))
	return log


## Steps a one-ball round for `seconds` and returns the most any step's path differed from speed x time, in
## units. The path runs through every point the ball bounced at. A step in which the boost changed is skipped.
func _speed_error(round: Round, seconds: float, dt: float) -> float:
	var ball := round.balls[0]
	var path: Array[Vector2] = []
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: path.append(hit.point))
	round.brick_hit.connect(func(_c: Brick, _hp: float, _cause: Round.Cause) -> void: path.append(ball.pos))
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: path.append(ball.pos))
	var worst := 0.0
	for i in roundi(seconds / dt):
		path.clear()
		var at := ball.pos
		var boost := ball.boost
		round.step(dt, round.paddle.y)
		path.append(ball.pos)
		if ball.boost != boost:
			continue
		var length := 0.0
		for point in path:
			length += at.distance_to(point)
			at = point
		worst = maxf(worst, absf(length - round.speed_of(ball) * dt))
		worst = maxf(worst, absf(ball.dir.length() - 1.0))
	return worst


# --- the shipped numbers ---------------------------------------------------------------------------------------

## What the rules need of data/balance.tres, whatever it is tuned to.
func _shipped() -> void:
	var s: Balance = load("res://data/balance.tres")
	for stat: StringName in NUMBERS:
		t.check(s.get(stat) != null, "Balance has the number %s" % stat)
	t.check(s.min_angle_horizontal <= s.paddle_max_angle and s.paddle_max_angle <= 90.0 - s.min_angle_vertical, "the paddle's steepest angle is a legal angle")
	t.check(s.paddle_inset - Round.SHIELD_GAP - Round.SHIELD_PITCH * (Round.SHIELD_LAYERS - 1) - Round.SHIELD_STRIP
			>= Round.CANNON_X + Round.CANNON_SIZE.x * 0.5 + Round.CANNON_DRIFT, "the cannons fit behind the Shield's three layers")
	t.check(s.launch_gap >= 0.0 and s.paddle_inset >= 0.0 and s.paddle_size > 0.0 and s.ball_speed > 0.0 and s.combo_breaks_per_step >= 1 and s.launch_sway > 0.0, "the ball starts in front of the paddle and moves, and its aim sways")


# --- building and the first step -------------------------------------------------------------------------------

func _build() -> void:
	var board := _board({FAR: SOLID})
	var stats := _stats()
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	t.check(round.paddle.x == -22.0 and round.paddle.y == 256.0 and round.paddle.length == 96.0 and round.paddle.thickness == 12.0,
			"the paddle starts centred, its face 36 units in from the open side")
	t.check(round.balls.size() == 1 and ball.id == 0 and ball.pos == Vector2(32, 256) and ball.dir == Vector2.LEFT and ball.boost == 0.0 and ball.size == 12.0,
			"one ball rests launch_gap to the right of the paddle's face, level with it, facing it")
	t.check(ball.pos == Round.ball_start(board, stats), "Round.ball_start is where the ball rests")
	t.check(round.clock == 0.0 and round.coins == 0 and not round.over, "a new round has no time played, no coins and is not over")

	var hits: Array[Hit] = []
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
	round.step(TICK, round.paddle.y)
	t.check(ball.dir == Vector2.LEFT and is_equal_approx(ball.pos.x, 32.0 - stats.ball_speed * TICK) and ball.pos.y == 256.0,
			"the first step sends the ball straight left at ball_speed")
	_run(round, 0.1)
	t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].normal == Vector2.RIGHT and hits[0].point == Vector2(-16, 256),
			"the launched ball lands on the paddle's face")
	t.check(ball.dir.is_equal_approx(Vector2.from_angle(deg_to_rad(stats.min_angle_horizontal))),
			"off the dead centre of the paddle the ball leaves at the minimum angle, not back along its line")


# --- constant speed --------------------------------------------------------------------------------------------

func _speed() -> void:
	var board := _board({FAR: SOLID, Vector2i(40, 2): 3, Vector2i(40, 3): 2, Vector2i(41, 5): 1, Vector2i(52, 6): 4, Vector2i(30, 0): 2})
	var stats := _sealed(board)
	for dt: float in [TICK, 1.0 / 60.0, 1.0 / 37.0]:
		var round := Round.new(board, stats, 1)
		var bounces := {Hit.Surface.WALL: 0, Hit.Surface.PADDLE: 0}
		round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: bounces[hit.surface] += 1)
		var worst := _speed_error(round, 30.0, dt)
		t.check(bounces.values().min() > 0 and round.board.bricks.size() < 6, "the speed check's round bounces off walls, the paddle and bricks (%s)" % [bounces])
		t.check(worst < NEAR, "a ball covers exactly speed x time in every step, through every bounce (off by %f at %d steps a second)" % [worst, roundi(1.0 / dt)])
		t.check(round.balls[0].boost == 0.0, "nothing but a boost changes a ball's speed")

	# Boosted: a boost is flat and has no cap, and a boosted ball covers its boosted speed x time.
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	ball.boost = 4000.0
	ball.put(Vector2(300, 200), Vector2(0.8, 0.6))
	t.check(round.speed_of(ball) == stats.ball_speed + 4000.0, "a boost adds its units a second to ball_speed, with no cap")
	var worst := _speed_error(round, 5.0, TICK)
	t.check(worst < NEAR, "a boosted ball covers exactly its boosted speed x time (off by %f)" % worst)


# --- the paddle ------------------------------------------------------------------------------------------------

func _paddle() -> void:
	var board := _board({FAR: SOLID})
	var stats := _stats()
	for where: float in [-1.0, -0.5, 0.0, 0.25, 1.0, 1.1]:
		var out: Array[Vector2] = []
		for coming: float in [20.0, -45.0]:
			var round := Round.new(board, stats, 1)
			var ball := round.balls[0]
			var dir := Vector2.LEFT.rotated(deg_to_rad(coming))
			var land := Vector2(round.paddle.x + 6.0, round.paddle.y + where * 48.0)
			ball.put(land - dir * 40.0, dir)
			ball.boost = 600.0
			var hits: Array[Hit] = []
			round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
			_run(round, 0.05)
			t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].normal == Vector2.RIGHT and hits[0].point.distance_to(land) < NEAR,
					"a ball aimed %.2f of the way along the paddle lands there" % where)
			t.check(ball.boost == 600.0, "touching the paddle keeps a boost")
			out.append(ball.dir)
		var want := Vector2.RIGHT.rotated(deg_to_rad(clampf(where, -1.0, 1.0) * stats.paddle_max_angle))
		if where == 0.0:
			want = Vector2.from_angle(deg_to_rad(stats.min_angle_horizontal))
		t.check(out[0] == out[1], "the angle off the paddle does not depend on the angle the ball came in at")
		t.check(out[0].is_equal_approx(want), "%.2f of the way along the paddle sends the ball off at %.0f degrees" % [where, rad_to_deg(want.angle())])

	# Past the end of the paddle is a miss.
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	ball.put(Vector2(20, round.paddle.y + 48.0 + 6.5), Vector2.LEFT.rotated(deg_to_rad(-10.0)))
	_run(round, 0.3)
	t.check(round.balls.is_empty() and round.over and round.reason == Round.End.BALL_LOST, "a ball that passes the paddle's end is lost")

	# A paddle at 0 (Round, THE PADDLE'S HP) catches nothing, even dead centre.
	round = Round.new(board, stats, 1)
	round.paddle.length = 0.0
	round.balls[0].put(Vector2(20, round.paddle.y), Vector2.LEFT)
	_run(round, 0.3)
	t.check(round.over and round.reason == Round.End.BALL_LOST, "a paddle at 0 catches nothing: the ball is lost")

	# The paddle's end is solid too.
	round = Round.new(board, stats, 1)
	ball = round.balls[0]
	var hits: Array[Hit] = []
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
	ball.put(Vector2(round.paddle.x - 3.0, round.paddle.y - 48.0 - 6.0 - 20.0), Vector2(-cos(deg_to_rad(70.0)), sin(deg_to_rad(70.0))))
	_run(round, 0.1)
	t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].normal == Vector2.UP and ball.dir.is_equal_approx(Vector2.RIGHT.rotated(deg_to_rad(-stats.paddle_max_angle))),
			"a ball that comes down on the paddle's top end is sent back up and toward the board")

	# The paddle moving onto a ball beside it bounces the ball once and lets it out.
	round = Round.new(board, stats, 1)
	ball = round.balls[0]
	hits.clear()
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
	ball.put(Vector2(round.paddle.x - 6.0, round.paddle.y - 48.0 - 6.0 - 1.0), Vector2.LEFT.rotated(deg_to_rad(-10.0)))
	for i in 120:
		round.step(TICK, -INF)
	t.check(hits.size() >= 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].travel == 0.0, "a paddle that moves onto a ball bounces it where it is")
	t.check(hits.filter(func(h: Hit) -> bool: return h.surface == Hit.Surface.PADDLE).size() == 1 and round.balls.size() == 1 and ball.pos.x > 0.0,
			"and the ball leaves the paddle with one bounce, not one a step")

	# The paddle itself: it chases its target at paddle_speed and stays inside the walls.
	round = Round.new(board, stats, 1)
	round.step(0.1, INF)
	t.check(is_equal_approx(round.paddle.y, 256.0 + stats.paddle_speed * 0.1), "the paddle moves toward its target at paddle_speed")
	round.step(0.01, round.paddle.y - 1.0)
	t.check(is_equal_approx(round.paddle.y, 256.0 + stats.paddle_speed * 0.1 - 1.0), "the paddle stops on a target it can reach")
	round = Round.new(board, stats, 1)
	round.step(10.0, -INF)
	t.check(round.paddle.y == 0.0, "the paddle stops with its centre at the top wall")


# --- minimum angles --------------------------------------------------------------------------------------------

func _angles() -> void:
	var bricks := {FAR: SOLID}
	for column in range(36, 44):
		for row in 8:
			bricks[Vector2i(column, row)] = 1 + (column + row) % 3
	var board := _board(bricks)
	var stats := _sealed(board)
	var round := Round.new(board, stats, 5)
	round.add_ball(Vector2(200, 400), Vector2(0.6, 0.8))
	var low := stats.min_angle_horizontal - 0.01
	var high := 90.0 - stats.min_angle_vertical + 0.01
	var bad: Array[float] = []
	var seen := [0]
	var look := func(ball: Ball) -> void:
		seen[0] += 1
		if _angle(ball.dir) < low or _angle(ball.dir) > high:
			bad.append(_angle(ball.dir))
	round.ball_bounced.connect(func(ball: Ball, _h: Hit) -> void: look.call(ball))
	var balls := round.balls  # not `round` itself: a round that holds a lambda that holds the round is never freed
	round.brick_hit.connect(func(_c: Brick, _hp: float, _cause: Round.Cause) -> void: balls.map(look))
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: balls.map(look))
	_run(round, 60.0)
	t.check(seen[0] > 200 and round.balls.size() == 2, "the angle check's round has its second ball and its bounces (%d balls, %d)" % [round.balls.size(), seen[0]])
	t.check(bad.is_empty(), "after every bounce and throw a ball is at least %.0f degrees from level and %.0f from upright (saw %s)" % [stats.min_angle_horizontal, stats.min_angle_vertical, bad.slice(0, 5)])

	# A bounce that needs no nudge is an exact mirror.
	round = Round.new(_board({FAR: SOLID}), _sealed(board), 1)
	var ball := round.balls[0]
	ball.put(Vector2(300, 30), Vector2(0.6, -0.8))
	_run(round, 0.1)
	t.check(ball.dir == Vector2(0.6, 0.8), "a wall mirrors a ball's direction exactly")


# --- no tunnelling ---------------------------------------------------------------------------------------------

func _tunnelling() -> void:
	# A solid column of bricks: the ball stays between it and the paddle, inside the walls.
	var bricks := {}
	for row in 8:
		bricks[Vector2i(40, row)] = SOLID
	var board := _board(bricks)
	for speed: float in [560.0, 1680.0, 6000.0]:
		for dt: float in [1.0 / 240.0, 1.0 / 60.0, 1.0 / 20.0, 0.3]:
			var stats := _sealed(board)
			stats.ball_speed = speed
			var round := Round.new(board, stats, 1)
			var ball := round.balls[0]
			ball.put(Vector2(100, 200), Vector2(0.8, 0.6))
			var out := 0
			for i in 600:
				round.step(dt, round.paddle.y)
				if ball.pos.x < round.paddle.x + 6.0 - NEAR or ball.pos.x > 40 * 16 - 6.0 + NEAR or ball.pos.y < 6.0 - NEAR or ball.pos.y > 512.0 - 6.0 + NEAR:
					out += 1
			t.check(out == 0 and round.balls.size() == 1, "a ball at %d units a second and %d steps a second stays between the paddle, the walls and a brick" % [speed, roundi(1.0 / dt)])

	# The back wall, with no brick in the way.
	var round := Round.new(_board({FAR: SOLID}), _sealed(board), 1)
	round.stats.ball_speed = 6000.0
	round.balls[0].put(Vector2(100, 200), Vector2(0.8, 0.6))
	var past := 0
	for i in 600:
		round.step(1.0 / 30.0, round.paddle.y)
		if round.balls[0].pos.x > 1024.0 - 6.0 + NEAR:
			past += 1
	t.check(past == 0, "a fast ball stays in front of the back wall")


# --- the same, on boards made at random ------------------------------------------------------------------------

## Rounds on random boards with random balls, speeds and step sizes. Every ball's whole path, through each point
## it bounced at, is cut into points 1.5 units apart, and each point is tested for overlap the slow way, with none
## of the sweep's own geometry. Thinner than anything on the board, so nothing is passed through unseen.
func _fuzz() -> void:
	var wrong: Array[String] = []
	var seen := {&"points": 0, &"contacts": 0, &"balls": 0, &"open": 0}
	for trial in 16:
		_fuzz_round(trial, wrong, seen)
	t.check(seen.points > 100000 and seen.contacts > 3000 and seen.balls >= 3 and seen.open >= 3, "the random rounds cover ground (%s)" % seen)
	t.check(wrong.is_empty(), "on random boards a ball's path never overlaps a brick, a wall or the paddle, its speed holds and its angles are legal (%d wrong, first: %s)" % [wrong.size(), wrong.slice(0, 3)])


func _fuzz_round(p_seed: int, wrong: Array[String], seen: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	var board := Board.new([16, 18][rng.randi() % 2])
	var density := rng.randf_range(0.03, 0.5)
	for column in range(4, board.cols):
		for row in board.rows / 2:
			if rng.randf() < density:
				board.put(Brick.new([1, 1, 2, 3, SOLID][rng.randi() % 5]), Board.square(Vector2i(column, row)))
	var stats := _stats({&"combo_rank": rng.randi() % 4, &"ball_speed": rng.randf_range(300.0, 1700.0)})
	var sealed := rng.randf() < 0.6
	if sealed:
		stats.paddle_size = board.size().y
	else:
		seen.open += 1
	var round := Round.new(board, stats, p_seed)
	for i in rng.randi() % 4:  # more balls, in the lane, where no brick is
		round.add_ball(Vector2(32, rng.randf_range(20.0, board.size().y - 20.0)), Vector2.from_angle(rng.randf() * TAU))
	var dt: float = [1.0 / 240.0, 1.0 / 120.0, 1.0 / 60.0, 1.0 / 30.0, 0.1][rng.randi() % 5]
	# Not `round` itself in the lambdas: a round that holds a lambda that holds the round is never freed.
	var live := round.board
	var balls := round.balls
	var left := round.paddle.x if sealed else -INF
	var low := stats.min_angle_horizontal - 0.01
	var high := 90.0 - stats.min_angle_vertical + 0.01
	var at := {}  # by ball id: the last point of its path that was tested
	var length := {}  # by ball id: how far it has come this step
	var boost := {}
	var skip := {}  # balls whose boost changed this step, or that were made in it
	var say := func(what: String) -> void: wrong.append("seed %d, %d steps a second: %s" % [p_seed, roundi(1.0 / dt), what])
	# Balls move one at a time and a signal comes at the moment of a contact, so at every signal each ball is at a
	# corner of its path or has not moved since the last one.
	var follow := func() -> void:
		seen.contacts += 1
		for ball: Ball in balls:
			if not at.has(ball.id):
				at[ball.id] = ball.pos
				length[ball.id] = 0.0
				boost[ball.id] = ball.boost
				skip[ball.id] = true
			var from: Vector2 = at[ball.id]
			var cuts := ceili(from.distance_to(ball.pos) / 1.5)
			for i in cuts + 1:
				seen.points += 1
				var what := _overlap(from.lerp(ball.pos, float(i) / maxi(cuts, 1)), ball.size * 0.5, live, left)
				if what:
					say.call(what)
			length[ball.id] += from.distance_to(ball.pos)
			at[ball.id] = ball.pos
			if ball.boost != boost[ball.id]:
				boost[ball.id] = ball.boost
				skip[ball.id] = true
			if (_angle(ball.dir) < low or _angle(ball.dir) > high) and ball.dir != Vector2.LEFT:
				say.call("a ball at %.2f degrees" % _angle(ball.dir))
			if absf(ball.dir.length() - 1.0) > 0.00001:
				say.call("a direction %f long" % ball.dir.length())
	round.ball_bounced.connect(func(_b: Ball, _h: Hit) -> void: follow.call())
	round.brick_hit.connect(func(_c: Brick, _hp: float, _cause: Round.Cause) -> void: follow.call())
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: follow.call())
	round.ball_added.connect(func(_b: Ball) -> void: follow.call())
	follow.call()
	for i in roundi(8.0 / dt):
		if round.over:
			break
		for id: int in length:
			length[id] = 0.0
		skip.clear()
		var target := round.paddle.y  # a sealed paddle stays put: one that moved would open a gap past its end
		for ball in balls:
			if ball.dir.x < 0.0 and not sealed:
				target = ball.pos.y + sin(i * 0.3) * 40.0
		round.step(dt, target)
		follow.call()
		seen.balls = maxi(seen.balls, balls.size())
		for ball in balls:
			if not skip.has(ball.id) and absf(length[ball.id] - round.speed_of(ball) * dt) > 0.02:
				say.call("a ball went %f in a step, not %f" % [length[ball.id], round.speed_of(ball) * dt])


## What a ball centred on `point` is inside of by more than a rounding error, or "" for nothing.
func _overlap(point: Vector2, half: float, board: Board, left: float) -> String:
	var slack := 0.02
	var size := board.size()
	if point.y < half - slack or point.y > size.y - half + slack or point.x > size.x - half + slack:
		return "through a wall at %s" % point
	if point.x < left + half - slack:
		return "into the paddle at %s" % point
	var square := Rect2(point, Vector2.ZERO).grow(half - slack)
	var first := Board.square_at(square.position)
	var last := Board.square_at(square.end)
	for column in range(first.x, last.x + 1):
		for row in range(first.y, last.y + 1):
			var brick: Brick = board.squares.get(Vector2i(column, row))
			if brick:
				return "into the brick %s at %s" % [_cell(brick), point]
	return ""


# --- a ball in a gap that closes -------------------------------------------------------------------------------

func _wedge() -> void:
	# A slot: the paddle's end stops 0.03 more than a ball's width from the bottom wall, with a ball between them
	# heading for the board. Zigzagging out at 45 degrees would take some 400 bounces.
	var board := _board({FAR: SOLID})
	var stats := _stats()
	var round := Round.new(board, stats, 1)
	var bounces := [0]
	round.ball_bounced.connect(func(_b: Ball, _h: Hit) -> void: bounces[0] += 1)
	var ball := round.balls[0]
	var bottom := board.size().y
	round.paddle.y = bottom - stats.ball_size - 0.03 - stats.paddle_size * 0.5
	ball.put(Vector2(round.paddle.x - 6.0, bottom - 6.0), Vector2(1, 1).normalized())
	var most := [0]
	for i in 24:
		bounces[0] = 0
		round.step(TICK, round.paddle.y)
		most[0] = maxi(most[0], bounces[0])
	t.check(round.balls.size() == 1 and ball.pos.x > round.paddle.x + 50.0 and most[0] <= Round.WEDGED + 1,
			"a ball in a slot barely wider than itself, between the paddle's end and a wall, slides out along it (%d bounces in a step, now at %s)" % [most[0], ball.pos])


# --- the same round at any tick rate ---------------------------------------------------------------------------

func _tick_rates() -> void:
	var bricks := {}
	for column in range(30, 38):
		for row in 8:
			bricks[Vector2i(column, row)] = 1 + (column * 3 + row) % 3
	var board := _board(bricks)
	var stats := _sealed(board, {&"combo_rank": 1})
	var logs := []
	for rate: int in [60, 120, 240]:
		var round := Round.new(board, stats, 9)
		var log := _events(round)
		for i in rate * 600:
			if round.over:
				break
			round.step(1.0 / rate, round.paddle.y)
		t.check(round.over and round.reason == Round.End.CLEARED, "the tick-rate round is cleared at %d steps a second" % rate)
		# Coins and combos depend on the clock, so only what was hit, in what order, is compared.
		logs.append(log.filter(func(line: String) -> bool: return line.begins_with("hit") or line.begins_with("broke")).map(
				func(line: String) -> String: return line.get_slice(")", 0)))
	t.check(logs[0].size() >= 64 and logs[0] == logs[1] and logs[1] == logs[2], "a round stepped at 60, 120 and 240 steps a second hits and breaks the same bricks in the same order")


# --- determinism -----------------------------------------------------------------------------------------------

func _determinism() -> void:
	var bricks := {}
	for column in range(14, 40):
		for row in 8:
			if (column + row) % 4 != 0:
				bricks[Vector2i(column, row)] = 1 + (column + row) % 2
	var board := _board(bricks)
	var stats := _stats({&"combo_rank": 2, &"paddle_speed": 900.0})
	var play := func(p_seed: int) -> Array[String]:
		var round := Round.new(board, stats, p_seed)
		var log := _events(round)
		round.hold()
		round.launch()  # the seed picks its way
		round.add_ball(Vector2(32, 400), Vector2(0.6, 0.8))
		for i in 12000:
			# The paddle follows the last ball that is coming back, with a wobble so it also misses.
			var target := round.paddle.y + sin(i * 0.05) * 56.0
			for ball in round.balls:
				if ball.dir.x < 0.0:
					target = ball.pos.y + sin(i * 0.05) * 56.0
			round.step(TICK, target)
		log.append("coins %d left %d balls %d" % [round.coins, round.board.bricks.size(), round.balls.size()])
		return log
	var log: Array[String] = play.call(5)
	var seen := {}
	for line in log:
		seen[line.get_slice(" ", 0)] = true
	t.check(log.size() > 100 and seen.has_all(["hit", "broke", "bounce", "added", "lost", "combo", "ended"]),
			"the determinism round does a bit of everything (%d events: %s)" % [log.size(), seen.keys()])
	t.check(play.call(5) == log, "the same board, stats, seed and paddle input give the same events, to the last digit")
	t.check(play.call(79) != log, "another seed gives another round")


# --- one brick hit ---------------------------------------------------------------------------------------------

func _brick_hits() -> void:
	var cell := Vector2i(20, 3)  # its rectangle is (320, 192) to (336, 256)
	var board := _board({FAR: SOLID, cell: 3})
	var stats := _sealed(board)
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	var log := _events(round)
	var gone_when_told := [false]
	var live := round.board
	round.brick_broken.connect(func(brick: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void:
		gone_when_told[0] = not live.holds(brick) and brick.hp == 0)
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	for hp_left: int in [2, 1, 0]:
		log.clear()
		ball.put(Vector2(264, 215), coming)
		_run(round, 0.2)
		t.check(ball.dir == Vector2(-coming.x, coming.y), "a hit on a brick's side face turns the ball back and leaves its up and down alone")
		if hp_left > 0:
			t.check(log == ["hit (20, 3) %d 0" % hp_left] and round.board.brick(cell).hp == hp_left, "a hit takes 1 HP and says what is left (%d)" % hp_left)
		else:
			t.check(log.size() == 1 and log[0].begins_with("broke (20, 3) 0 %s %d" % [var_to_str(coming), PAY]), "the last hit breaks the brick and passes on the ball's direction of travel")
			t.check(gone_when_told[0] and round.board.brick(cell) == null, "a broken brick is off the board by the time brick_broken is heard")
	t.check(board.brick(cell).hp == 3, "the round plays on its own copy of the board")

	# The top face.
	round = Round.new(board, stats, 1)
	ball = round.balls[0]
	coming = Vector2.from_angle(deg_to_rad(60.0))
	ball.put(Vector2(328, 186) - coming * 30.0, coming)
	_run(round, 0.1)
	t.check(ball.dir == Vector2(coming.x, -coming.y) and round.board.brick(cell).hp == 2, "a hit on a brick's top face turns the ball up and leaves its left and right alone")

	# Dead on a corner, and a hair to either side of it: one edge, one hit.
	for off: float in [0.0, 0.004, -0.004]:
		round = Round.new(board, stats, 1)
		ball = round.balls[0]
		log = _events(round)
		coming = Vector2(1, 1).normalized()
		ball.put(Vector2(314, 186 + off) - coming * 30.0, coming)
		_run(round, 0.1)
		var turned := int(ball.dir.x == -coming.x) + int(ball.dir.y == -coming.y)
		t.check(turned == 1 and log.size() == 1 and round.board.brick(cell).hp == 2, "a hit on a brick's corner picks one edge and takes one HP (%+.3f off the corner)" % off)
		# A hair low, the ball is level with the brick before it reaches it: the side. A hair high: the top.
		t.check((ball.dir.y < 0.0) == (off < 0.0), "the edge a corner hit picks is the one the ball reaches, and dead on the corner it is the side")

	# Across two bricks at once: one of them takes the hit, the one more of the ball is on.
	var pair := _board({FAR: SOLID, Vector2i(20, 3): 3, Vector2i(20, 4): 3})
	for case: Array in [[258.0, Vector2i(20, 4)], [254.0, Vector2i(20, 3)]]:
		round = Round.new(pair, stats, 1)
		ball = round.balls[0]
		log = _events(round)
		coming = Vector2.from_angle(deg_to_rad(10.0))
		ball.put(Vector2(314, case[0]) - coming * 30.0, coming)
		_run(round, 0.1)
		t.check(log == ["hit %s 2 0" % case[1]], "a ball that lands across two bricks hits only the one more of it is on")

	# A seam in a floor of bricks is not an edge: a ball that reaches it exactly still bounces off the top.
	var floor_board := _board({FAR: SOLID, Vector2i(20, 3): 3, Vector2i(21, 3): 3})
	round = Round.new(floor_board, stats, 1)
	ball = round.balls[0]
	log = _events(round)
	coming = Vector2(1, 1).normalized()
	ball.put(Vector2(330, 186) - coming * 30.0, coming)
	_run(round, 0.1)
	t.check(ball.dir == Vector2(coming.x, -coming.y) and log == ["hit (20, 3) 2 0"], "the seam between two bricks side by side is never hit as an edge")


# --- explosions ------------------------------------------------------------------------------------------------

func _blasts() -> void:
	var bricks := {}
	for column in 64:
		for row in 8:
			bricks[Vector2i(column, row)] = 5
	var full := _board(bricks)
	var hit_cells := func(round: Round) -> Array:
		return round.board.bricks.filter(func(b: Brick) -> bool: return b.hp == 4).map(_cell)
	# reach in units: [columns hit to each side, brick rows hit above and below]
	var reaches := {64.0: [4, 1], 96.0: [6, 1], 97.0: [6, 2], 128.0: [8, 2], 72.0: [4, 1], 73.0: [5, 1]}
	for reach: float in reaches:
		var round := Round.new(full, _stats(), 1)
		var told := []
		var live := round.board
		round.exploded.connect(func(pos: Vector2, r: float, cells: Array[Brick]) -> void:
			told.append([pos, r, cells.map(_cell), cells.all(func(c: Brick) -> bool: return live.holds(c) and c.hp == 5)]))
		round.blast(Vector2i(30, 4), reach)
		var want := []
		for column in range(30 - reaches[reach][0], 30 + reaches[reach][0] + 1):
			for row in range(4 - reaches[reach][1], 4 + reaches[reach][1] + 1):
				want.append(Vector2i(column, row))
		var got: Array = hit_cells.call(round)
		got.sort()
		t.check(got == want, "a blast reaching %d units hits %d columns to each side and %d brick rows above and below, each brick once" % [reach, reaches[reach][0], reaches[reach][1]])
		t.check(told.size() == 1 and told[0][0] == Vector2(488, 288) and told[0][1] == reach and told[0][2] == want and told[0][3],
				"exploded gives the brick's centre, the reach in units and the bricks about to be hit, while they are still untouched")

	# A brick a blast breaks is thrown away from the blast's centre, and sets nothing off.
	var board := _board({FAR: SOLID, Vector2i(30, 4): 1, Vector2i(33, 4): 1})
	var round := Round.new(board, _stats(), 1)
	var log := _events(round)
	round.blast(Vector2i(30, 4), 64.0)
	var dirs := log.filter(func(line: String) -> bool: return line.begins_with("broke (33, 4)"))
	t.check(dirs.size() == 1 and var_to_str(Vector2.RIGHT) in dirs[0], "a brick broken by a blast is thrown away from the blast's centre")
	t.check(log.filter(func(line: String) -> bool: return line.begins_with("exploded")).size() == 1, "a blast sets off no other blast")


# --- several balls ---------------------------------------------------------------------------------------------

func _balls() -> void:
	var board := _board({FAR: SOLID})
	var round := Round.new(board, _stats(), 1)
	var log := _events(round)
	var second := round.add_ball(Vector2(0, 100), Vector2(-0.8, 0.6), 9.0)
	t.check(second.id == 1 and round.balls == [round.balls[0], second] and second.boost == 9.0 and second.size == 12.0 and log == ["added 1 %s" % var_to_str(Vector2(0, 100))],
			"add_ball makes the next ball, with its boost, and says so once")
	_run(round, 0.3)
	t.check(round.balls.size() == 1 and not round.over and log.count("lost 1 %s" % var_to_str(second.pos)) == 1, "losing a ball that is not the last does not end the round")
	t.check(absf(second.pos.x - (-58.0 - 6.0)) < NEAR, "a ball is lost where the whole of it is past the open side")
	round.balls[0].put(Vector2(0, 400), Vector2(-0.8, 0.6))
	_run(round, 0.3)
	t.check(round.balls.is_empty() and round.over and round.reason == Round.End.BALL_LOST and log[-1] == "ended %d" % Round.End.BALL_LOST and log[-2].begins_with("lost 0"),
			"losing the last ball ends the round, after ball_lost")


# --- combos ----------------------------------------------------------------------------------------------------

func _combo() -> void:
	var bricks := {FAR: SOLID}
	for column in range(20, 60):
		bricks[Vector2i(column, 6)] = 1
	var board := _board(bricks)
	var break_next := func(round: Round, n: int) -> void:
		for i in n:
			var column := 20
			while round.board.brick(Vector2i(column, 6)) == null:
				column += 1
			round.hit_brick(round.board.brick(Vector2i(column, 6)), Round.Cause.BALL, Vector2.RIGHT)

	var round := Round.new(board, _stats(), 1)
	var log := _events(round)
	break_next.call(round, 9)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and not log.any(func(line: String) -> bool: return line.begins_with("combo")),
			"at combo rank 0 there is no combo")
	t.check(round.coins == 9 * PAY and round.tally.combos.is_empty() and round.tally.best_combo == 0, "with combos off every brick pays once")

	var stats := _sealed(board, {&"combo_rank": 1})
	stats.ball_speed = 1.0  # the ball stays out of this
	round = Round.new(board, stats, 1)
	log = _events(round)
	break_next.call(round, 1)
	t.check(round.combo.count == 1 and round.combo.multiplier == 1 and round.combo.window == stats.combo_window and round.combo.time_left == stats.combo_window and log[0] == "combo 1 1",
			"at combo rank 1 a broken brick starts a combo with the full window, and combo_changed comes before brick_broken")
	break_next.call(round, 2)
	t.check(round.combo.count == 3 and round.combo.multiplier == 1, "the multiplier holds below combo_breaks_per_step breaks")
	log.clear()
	break_next.call(round, 1)
	t.check(round.combo.multiplier == 2 and is_equal_approx(round.combo.window, stats.combo_window * stats.combo_window_shrink) and log[0] == "combo 4 2" and log[1].ends_with(" %d" % (5 * PAY)),
			"the break that raises the multiplier pays the rise on the whole combo (4 + 4 - 3 breaks), and the window shrinks")
	break_next.call(round, 4)
	t.check(round.combo.multiplier == 3 and is_equal_approx(round.combo.window, stats.combo_window * stats.combo_window_shrink ** 2) and round.coins == 8 * PAY * 3, "multiplier and window follow balance.tres, and the combo pays its 8 bricks x3")
	break_next.call(round, 1)
	_run(round, 1.0)
	t.check(is_equal_approx(round.combo.time_left, round.combo.window - 1.0) and round.combo.count == 9, "the window counts down while nothing breaks")
	log.clear()
	_run(round, 1.5)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and round.combo.time_left == 0.0 and log == ["combo 0 1"], "when the window runs out the combo resets, once")
	t.check(round.tally.best_combo == 9, "the tally keeps the best combo")
	break_next.call(round, 1)
	t.check(round.combo.count == 1 and round.combo.multiplier == 1 and round.coins == 28 * PAY, "after a reset the next combo starts from 1")
	var first: Tally.Run = round.tally.combos[0] if round.tally.combos else null
	t.check(round.tally.combos.size() == 2 and first.count == 9 and first.multiplier == 3 and first.worth == 9 * PAY, "the tally lists each combo: its count, multiplier and the worth of its level bricks")
	var combo := Combo.new()
	for i in 200:
		combo.add(stats)
	t.check(combo.multiplier == 51 and combo.window == stats.combo_window_min and combo.time_left == stats.combo_window_min, "the window never shrinks below combo_window_min")

	round = Round.new(board, _stats({&"combo_rank": 3}), 1)
	break_next.call(round, 1)
	t.check(is_equal_approx(round.combo.window, round.stats.combo_window + 2.0 * round.stats.combo_window_per_rank), "each combo rank above 1 widens the window")


# --- the tally and coins ---------------------------------------------------------------------------------------

func _coins() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 0): 1, Vector2i(11, 0): 2, Vector2i(12, 0): 1, Vector2i(20, 0): 1})
	var stats := _stats()
	var round := Round.new(board, stats, 1)
	var paid: Array[int] = []
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	var after: Array[int] = []
	for cell: Vector2i in [Vector2i(10, 0), Vector2i(11, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(20, 0)]:
		round.hit_brick(round.board.brick(cell), Round.Cause.BALL, Vector2.RIGHT)
		after.append(round.coins)
	t.check(round.tally.broken == 4 and round.tally.combos.is_empty() and round.tally.scored == 4 * PAY,
			"the tally counts the bricks broken and the points their breaks scored")
	t.check(paid == [PAY, PAY, PAY, PAY] and after == [PAY, PAY, 2 * PAY, 3 * PAY, 4 * PAY] and round.coins == 4 * PAY and Coins.total(round.tally, stats) == 4 * PAY,
			"a hit that breaks nothing scores nothing and a break its size, whatever its HP, so a 2 HP brick scores as a 1 HP one (%s)" % [after])
	board.level = 3
	t.check(Coins.worth(Brick.new(50.0), board, stats) == 7 and Coins.worth(Brick.new(1.0, Vector2i(1, 2)), board, stats) == 5 and Coins.worth(Brick.new(1.0, Vector2i(4, 4)), board, stats) == 7,
			"a break scores its size in squares, at most 4, plus the level")
	var bounty := Round.new(_board({FAR: SOLID, Vector2i(10, 0): 1}), _stats({&"brick_coins": 2.0}), 1)
	bounty.hit_brick(bounty.board.brick(Vector2i(10, 0)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(bounty.tally.scored == PAY + 2 and bounty.coins == PAY + 2, "two Bounty copies add 2 to a break's score and pay (%d)" % bounty.coins)

	var tally := Tally.new()
	tally.scored = 6
	var run := Tally.Run.new()
	run.multiplier = 3
	run.worth = 4
	tally.combos.append(run)
	stats.coins_per_brick = 0.5
	t.check(Coins.total(tally, stats) == floori(0.5 * (6 + 4 * 2)),
			"Coins.total is coins_per_brick times the points, plus each combo's worth times its multiplier - 1, rounded down")
	t.check(Coins.total(Tally.new(), stats) == 0, "an empty tally pays nothing")

	# A combo pays all its bricks at the multiplier it has reached.
	var bricks := {FAR: SOLID}
	for column in range(20, 30):
		bricks[Vector2i(column, 6)] = 1
	board = _board(bricks)
	round = Round.new(board, _stats({&"combo_rank": 1}), 1)
	paid.clear()
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	for column in range(20, 26):
		round.hit_brick(round.board.brick(Vector2i(column, 6)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.tally.broken == 6 and paid == [PAY, PAY, PAY, 5 * PAY, 2 * PAY, 2 * PAY] and round.coins == 12 * PAY,
			"the break that raises the combo to x2 pays itself x2 and the rise on the three before it, and all six are paid x2")

	# A hit that breaks nothing scores nothing but grows the combo as a break does.
	board = _board({FAR: SOLID, Vector2i(20, 6): 1, Vector2i(21, 6): 1, Vector2i(22, 6): 1, Vector2i(23, 6): 1, Vector2i(30, 6): 3})
	round = Round.new(board, _stats({&"combo_rank": 1}), 1)
	round.hit_brick(round.board.brick(Vector2i(30, 6)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.coins == 0 and round.combo.count == 1 and round.combo.time_left == round.stats.combo_window and round.tally.combos.size() == 1,
			"a hit with no combo running scores nothing and starts one with the full window")
	for column in range(20, 22):
		round.hit_brick(round.board.brick(Vector2i(column, 6)), Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(round.board.brick(Vector2i(30, 6)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 4 and round.combo.multiplier == 2 and round.coins == 2 * PAY * 2,
			"a hit during a combo grows it as a break does: the one that takes it to x2 pays the two breaks before it x2 (%d)" % round.coins)
	for column in range(22, 24):
		round.hit_brick(round.board.brick(Vector2i(column, 6)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 6 and round.tally.scored == 4 * PAY and round.tally.combos.size() == 1 and round.tally.combos[0].count == 6 and round.tally.combos[0].worth == 4 * PAY and round.coins == 4 * PAY * 2,
			"the tally's combo has the two hits and four breaks, and pays the four breaks x2 (%d)" % round.coins)

	# A clear pays the bricks and nothing more: no end-of-round bonuses.
	round = Round.new(_board({Vector2i(20, 6): 1}), _stats(), 1)
	round.hit_brick(round.board.brick(Vector2i(20, 6)), Round.Cause.BALL, Vector2.RIGHT)
	round.step(0.01, round.paddle.y)  # short of the paddle
	t.check(round.reason == Round.End.CLEARED and round.tally.cleared and round.tally.score == PAY and round.coins == PAY,
			"a clear with every brick broken and time left pays its one brick only (%d)" % round.coins)


## Round.ball_damage, hit_brick's damage and BRICK HP (docs/design/bricks.md, "Brick HP" and "Damage").
func _damage() -> void:
	var round := Round.new(_board({FAR: SOLID, Vector2i(20, 6): 3}), _stats({&"damage": 2.0, &"damage_percent": 0.25}), 1)
	t.check(round.ball_damage() == 2.5, "a ball's hit deals damage x (1 + damage_percent) (%s)" % round.ball_damage())
	round.hit_brick(round.board.brick(Vector2i(20, 6)), Round.Cause.BALL, Vector2.RIGHT, round.ball_damage())
	t.check(round.board.brick(Vector2i(20, 6)).hp == 0.5 and round.tally.scored == 0.0 and round.coins == 0,
			"a hit takes its damage off, unrounded, and pays nothing while the brick stands (%s)" % round.coins)
	round.hit_brick(round.board.brick(Vector2i(20, 6)), Round.Cause.BALL, Vector2.RIGHT, round.ball_damage())
	t.check(round.board.brick(Vector2i(20, 6)) == null and round.tally.scored == PAY and round.coins == PAY,
			"the break pays the brick's size, whatever its HP (%s)" % round.coins)

	# HP grows from the pattern's front to its last column, the same factor each column, rounded; a copy takes its own.
	var board := _board({Vector2i(10, 0): 1, Vector2i(12, 0): 1, Vector2i(14, 0): 1, Vector2i(12, 1): 2})
	board.front_hp = 2.0
	board.back_hp = 8.0
	var hp := func(r: Round, c: Vector2i) -> float: return r.board.brick(c).hp
	round = Round.new(board, _stats(), 1)
	t.check([hp.call(round, Vector2i(10, 0)), hp.call(round, Vector2i(12, 0)), hp.call(round, Vector2i(14, 0)), hp.call(round, Vector2i(12, 1))] == [2.0, 4.0, 8.0, 8.0]
			and round.board.brick(Vector2i(12, 0)).max_hp == 4.0, "a brick's HP is its painted HP times its column's, front_hp to back_hp")
	board.advance = LevelMove.new()
	board.repeat = 2
	board.length = 24  # the pattern ends at column 19, before the moat
	board.boss_hp = 1
	round = Round.new(board, _stats(), 1)
	t.check(is_equal_approx(hp.call(round, Vector2i(10, 0)), 2.0) and hp.call(round, Vector2i(14, 0)) == roundf(2.0 * pow(4.0, 4.0 / 9.0))
			and hp.call(round, Vector2i(18, 0)) == roundf(2.0 * pow(4.0, 8.0 / 9.0)),
			"with a length the pattern runs to the moat, and each copy takes its own column's HP")

	# Combo Damage reads the running combo's multiplier as it stands before the hit.
	round = Round.new(_board({FAR: SOLID}), _stats({&"damage": 2.0, &"combo_damage": 0.1}), 1)
	round.combo.multiplier = 6
	t.check(is_equal_approx(round.ball_damage(), 3.0), "Combo Damage at x6 raises damage by 10%% of 5, x1.5 (%s)" % round.ball_damage())

	# A crit deals crit_damage times the hit and is announced first; with no chance the rng is left alone.
	for chance: float in [1.0, 0.0]:
		var wall := {}
		for r in 8:
			wall[Vector2i(20, r)] = SOLID
		round = Round.new(_board(wall), _stats({&"damage": 2.0, &"crit_chance": chance, &"crit_damage": 2.5}), 1)
		var hits := []
		round.crit.connect(func(_b: Ball, _c: Brick) -> void: hits.append("crit"))
		round.brick_hit.connect(func(_c: Brick, left: float, _cause: Round.Cause) -> void: hits.append(SOLID - left))
		var draws := round.rng.state
		for i in 1200:
			if hits and hits[-1] is float:
				break
			round.step(TICK, round.paddle.y)
		t.check(hits == (["crit", 5.0] if chance else [2.0]) and (chance or round.rng.state == draws),
				"with a %d%% crit chance the first hit is %s (%s)" % [chance * 100, "a crit, then 2 x 2.5" if chance else "2 and draws no number", hits])


## Round, A BALL'S HIT: Opener, Execute, Deep Strike and Boss Damage raise a ball's hit, each tallied apart; Boss Slow
## holds the field's cycle, once a cycle.
func _bonuses() -> void:
	var round := Round.new(_board({FAR: SOLID, Vector2i(20, 6): 10}), _stats({&"damage": 2.0, &"opener": 0.5}), 1)
	var brick := round.board.brick(Vector2i(20, 6))
	var took := [_strike(round, brick), _strike(round, brick)]
	t.check(took == [3.0, 2.0] and round.tally.damage == {&"opener": 1.0, &"ball": 4.0},
			"Opener raises only the first hit on a brick at its full HP, and tallies its extra apart (%s, %s)" % [took, round.tally.damage])

	round = Round.new(_board({FAR: SOLID, Vector2i(20, 6): 10}), _stats({&"damage": 2.0, &"execute": 0.5}), 1)
	brick = round.board.brick(Vector2i(20, 6))
	took = [_strike(round, brick), _strike(round, brick), _strike(round, brick), _strike(round, brick)]
	t.check(took == [2.0, 2.0, 2.0, 3.0] and is_equal_approx(round.tally.damage.execute, 1.0),
			"Execute raises a hit on a brick below half its HP (%s, %s)" % [took, round.tally.damage])

	round = Round.new(_board({FAR: SOLID, Vector2i(10, 0): 100, Vector2i(14, 0): 100}), _stats({&"deep_strike": 0.1}), 1)
	took = [_strike(round, round.board.brick(Vector2i(10, 0))), _strike(round, round.board.brick(Vector2i(14, 0)))]
	t.check(took[0] == 1.0 and is_equal_approx(took[1], 1.4) and is_equal_approx(round.tally.damage.deep_strike, 0.4),
			"Deep Strike raises a hit by its share for each column from the pattern's front (%s)" % [took])

	var board := _board({FAR: SOLID})
	board.length = 20
	board.boss_hp = SOLID
	board.advance = _move(1, 1.0, 1.0)
	var stats := _sealed(board, {&"damage": 2.0, &"boss_damage": 0.5, &"deep_strike": 0.1, &"boss_slow": 0.1})
	stats.ball_speed = 0.0
	var deep := board.copy()
	deep.put(Brick.new(SOLID), Board.square(Vector2i(10, 0)))  # the pattern's front; its last is column 15, before the moat
	round = Round.new(deep, stats, 1)
	var took_boss := _strike(round, round.boss)  # 2, Deep Strike's 5 columns 1.5 times that, Boss Damage 1.5 times all
	var dealt := round.tally.damage
	t.check(is_equal_approx(took_boss, 4.5) and is_equal_approx(dealt.ball, 2.0) and is_equal_approx(dealt.deep_strike, 1.0)
			and is_equal_approx(dealt.boss, 1.5),
			"Boss Damage and Deep Strike, the boss as the pattern's last column, raise a hit on the boss, each tallied apart (%s)" % dealt)
	round = Round.new(board, stats, 1)
	round.explode(round.boss.rect().get_center(), 1.0, 2.0)
	t.check(round.boss.max_hp - round.boss.hp == 3.0 and round.tally.damage == {&"boss": 1.0, &"explosion": 2.0},
			"a proc's hit on the boss takes Boss Damage too, tallied as its (%s)" % round.tally.damage)
	round = Round.new(board, stats, 1)
	_run(round, 0.7)  # the cycle at 1 s is sorted
	_strike(round, round.boss)
	_strike(round, round.boss)
	_run(round, 0.35)
	var held := round.boss.at.x == 20
	_run(round, 0.1)
	t.check(held and round.boss.at.x == 19, "a hit on the boss before the cycle's step holds it boss_slow s, once a cycle")
	_run(round, 0.7)  # the next cycle, held too, is sorted at 2.1 - 0.4 s
	_strike(round, round.boss)
	_run(round, 0.3)
	held = round.boss.at.x == 19
	_run(round, 0.1)
	t.check(held and round.boss.at.x == 18, "the next cycle comes boss_slow s later, and a hit in it holds it again")


## A ball's hit on `brick` as Round._bounce gives it, by the round's first ball: the HP it took.
func _strike(round: Round, brick: Brick) -> float:
	var hit := Hit.new()
	hit.surface = Hit.Surface.BRICK
	hit.brick = brick
	hit.normal = Vector2.LEFT
	hit.point = brick.rect().get_center()
	var was := brick.hp
	round._bounce(round.balls[0], hit)
	return was - brick.hp


## Round, PROCS AND CHAINS: an explosive brick a ball's hit breaks blasts at once, for explosion_damage times the
## hit; one a blast breaks blasts CHAIN_DELAY later, and a chain still to land keeps the round going.
func _procs() -> void:
	# A wall of 2 HP bricks: the ball's hit of 2 breaks one, and if it is explosive it blasts the bricks by it for
	# 2 x explosion_damage in the same step. A plain brick's break sets off nothing.
	for each: Array in [[true, 0.5], [true, 0.75], [false, 0.5]]:
		var wall := {}
		for r in 8:
			wall[Vector2i(20, r)] = 2
		var board := _board(wall)
		for b in board.bricks:
			b.explosive = each[0]
		var round := Round.new(board, _stats({&"damage": 2.0, &"explosion_damage": each[1]}), 1)
		var seen := []
		round.brick_broken.connect(func(b: Brick, cause: Round.Cause, _d: Vector2, _p: int) -> void: seen.append([cause, _cell(b), 0.0]))
		round.brick_hit.connect(func(b: Brick, left: float, cause: Round.Cause) -> void: seen.append([cause, _cell(b), left]))
		for i in 1200:
			if seen:
				break
			round.step(TICK, round.paddle.y)
		var cell: Vector2i = seen[0][1]
		var want := [[Round.Cause.BALL, cell, 0.0]]
		for r in [cell.y - 1, cell.y + 1]:  # a blast reaching 64 takes a brick row each way
			if r >= 0 and r < 8:
				want.append([Round.Cause.BLAST, Vector2i(20, r), 2.0 - 2.0 * each[1]])
		t.check(seen == (want if each[0] else want.slice(0, 1)),
				"a ball's hit of 2 that breaks %s (%s)" % ["an explosive brick blasts the ones by it for %s at once" % (2.0 * each[1]) if each[0] else "a plain brick sets off nothing", seen])

	var row := {Vector2i(59, 7): SOLID}
	for c in range(30, 45):
		row[Vector2i(c, 0)] = 1
	var round := Round.new(_board(row), _stats({&"explosion_chance": 1.0}), 1)  # every brick explosive
	var at := []
	var ticks := [0]  # steps taken; the round's clock is that many TICKs (not read from the round: no cycle through it)
	round.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Brick]) -> void: at.append(ticks[0] * TICK))
	round.blast(Vector2i(30, 0), 64.0)  # breaks 30 to 34, and each of them sets off a blast
	round.balls.clear()
	while not round.over and ticks[0] < 600:
		ticks[0] += 1
		round.step(TICK, round.paddle.y)
	var alive: int = ticks[0]
	var steps := at.map(func(c: float) -> float: return c / Round.CHAIN_DELAY)
	t.check(steps.all(func(s: float) -> bool: return absf(s - roundf(s)) < 1e-4) and steps.max() > 1.5 and round.board.brick(Vector2i(44, 0)) == null,
			"a chain sets off each step CHAIN_DELAY after the one before and runs down the row (blasts at %s s)" % [at])
	t.check(round.over and round.reason == Round.End.BALL_LOST and alive * TICK > steps.max() * Round.CHAIN_DELAY - 1e-4,
			"with no ball left the round waits for its chain to land, then ends (after %d steps)" % alive)

	# Chain Lightning: bricks 8 columns (128 units) apart, so each jump has one brick in reach that it has not
	# struck. Three jumps a CHAIN_DELAY apart, the first a CHAIN_DELAY after the hit; Arcs' 2 more run out of bricks.
	for jumps: float in [3.0, 5.0]:
		var line := {Vector2i(59, 7): SOLID}
		for c in [20, 28, 36, 44, 52]:
			line[Vector2i(c, 0)] = SOLID
		round = Round.new(_board(line), _stats({&"lightning_chance": 1.0, &"arc_jumps": jumps}), 1)
		var arcs := []
		ticks[0] = 0
		round.arced.connect(func(from: Vector2, to: Vector2, first: bool) -> void: arcs.append([from.distance_to(to), first]))
		round.brick_hit.connect(func(b: Brick, left: float, cause: Round.Cause) -> void: arcs.append([cause, _cell(b), SOLID - left, ticks[0] * TICK]))
		_roll(round, round.balls[0], Vector2i(20, 0), 3.0)  # as a ball's hit of 3 on (20, 0) does
		round.balls.clear()
		while not round.over and ticks[0] < 600:
			ticks[0] += 1
			round.step(TICK, round.paddle.y)
		var want := []
		var reach := 4 if jumps > 3.0 else 3
		for j in reach:
			want.append([128.0, j == 0])
			want.append([Round.Cause.ARC, Vector2i(28 + 8 * j, 0), 1.5, Round.CHAIN_DELAY * (j + 1)])
		var same := arcs.size() == want.size()
		for i in mini(arcs.size(), want.size()):
			same = same and arcs[i].size() == want[i].size() and arcs[i].slice(0, 3) == want[i].slice(0, 3) \
					and (arcs[i].size() < 4 or absf(arcs[i][3] - want[i][3]) < TICK * 0.5)
		t.check(same and round.over and round.reason == Round.End.BALL_LOST and ticks[0] * TICK > (reach - 0.5) * Round.CHAIN_DELAY,
				"with %d jumps an arc hits %d bricks down the row for its damage, a CHAIN_DELAY apart, the round waiting for it (%s)" % [jumps, reach, arcs])

	# The boss grounds an arc (200): from the boss itself, or from a brick 128 units from it, the arc's one jump goes
	# to the boss for all 3 jumps at once (3 x 0.5 x 2) and ends there, the brick near it untouched.
	for from_boss: bool in [true, false]:
		var near_boss := _board({Vector2i(12, 0): SOLID})
		near_boss.length = 20
		near_boss.boss_hp = SOLID
		var grounded := _sealed(near_boss, {&"lightning_chance": 1.0, &"arc_jumps": 3.0})
		grounded.ball_speed = 0.0
		round = Round.new(near_boss, grounded, 1)
		var arcs := [0]
		round.arced.connect(func(_from: Vector2, _to: Vector2, _first: bool) -> void: arcs[0] += 1)
		var hit: Brick = round.boss if from_boss else round.board.brick(Vector2i(12, 0))
		round._roll(round.balls[0], hit, 2.0, hit.rect().get_center())
		_run(round, 0.5)
		t.check(arcs[0] == 1 and round.boss.max_hp - round.boss.hp == 3.0 and round.board.brick(Vector2i(12, 0)).hp == SOLID
				and round.tally.boss_damage == {&"lightning": 3.0},
				"an arc from %s grounds in the boss, its hit worth every jump left (%d arcs, %s)" % ["the boss" if from_boss else "a brick near it", arcs[0], round.tally.boss_damage])

	# Static: a ball in play gains static_growth a second up to static_cap, and the paddle puts it back to 0. With
	# no Chain Lightning owned it draws no number; owned, it adds to the chance.
	round = Round.new(_board({FAR: SOLID}), _sealed(_board(), {&"static_growth": 0.02, &"static_cap": 0.05}), 1)
	var ball := round.balls[0]
	ball.put(Vector2(900, 256), Vector2.UP)  # the walls turn it 20° off upright: 3 s takes it under 600 units across
	_run(round, 2.0)
	var grown := ball.static_charge
	_run(round, 1.0)
	var capped := ball.static_charge
	var on_paddle := []
	round.ball_bounced.connect(func(b: Ball, hit: Hit) -> void:
		if hit.surface == Hit.Surface.PADDLE:
			on_paddle.append(b.static_charge))
	ball.put(ball.pos, Vector2.LEFT)
	_run(round, 2.0)
	t.check(absf(grown - 0.04) < 1e-4 and absf(capped - 0.05) < 1e-4 and on_paddle and on_paddle[0] == 0.0,
			"static grows 2%% a second to its cap of 5%% (%.4f after 2 s, %.4f after 3), and the paddle puts it back to 0 (%s)" % [grown, capped, on_paddle])
	ball.static_charge = 0.1
	var state := round.rng.state
	_roll(round, ball, Vector2i(59, 0), 1.0)
	t.check(round.rng.state == state and round._chain.is_empty(), "with no Chain Lightning, static draws no number and sets off no arc")
	round.stats.lightning_chance = 0.01
	round.stats.static_cap = 1.0
	ball.static_charge = 0.99
	_roll(round, ball, Vector2i(59, 0), 1.0)
	t.check(round._chain.size() == 1, "owned, Chain Lightning's chance is its own plus the ball's static: 1% + 99% arcs")

	# Frag: a ball's hit with a charge left spends it, and SHARD_WAIT s later the ball, wherever it is by then (here
	# moved into the brick it hit, broken or not), throws 3 shards 120° apart, flying through that brick: those that
	# land are each their first brick's proc hit, on a wall 10 columns on. With no charge left a hit throws none and
	# draws no number. The round waits for the shards.
	for hp: int in [1, SOLID]:
		var wall := {Vector2i(20, 3): hp}
		for r in 8:
			wall[Vector2i(30, r)] = SOLID
		round = Round.new(_board(wall), _stats(), 1)
		var shot := []
		ticks[0] = 0
		round.brick_hit.connect(func(c: Brick, left: float, cause: Round.Cause) -> void:
			if cause == Round.Cause.SHARD:
				shot.append([c.at.x, SOLID - left]))
		ball = round.balls[0]
		var spends := []
		round.frag_spent.connect(func(b: Ball) -> void: spends.append(b))
		ball.frag_charges = 1
		var struck := round.board.brick(Vector2i(20, 3))
		round.hit_brick(struck, Round.Cause.BALL, Vector2.RIGHT)
		round._roll(ball, struck, 3.0, struck.rect().get_center())  # as a ball's hit of 3 does
		var draws := round.rng.state
		round._roll(ball, struck, 3.0, struck.rect().get_center())  # no charge left
		var spent := ball.frag_charges == 0 and spends == [ball] and round._chain.size() == 1 and round.rng.state == draws and round.shards.is_empty()
		round.balls.clear()
		ball.pos = struck.rect().get_center()
		var from := []
		round.frag_thrown.connect(func(b: Ball) -> void: from.append([b, b.pos]))
		var fan := []
		var thrown := 0.0
		while not round.over and ticks[0] < 600:
			ticks[0] += 1
			round.step(TICK, round.paddle.y)
			if fan.is_empty() and round.shards:
				fan = round.shards.map(func(s: Round.Shard) -> float: return rad_to_deg(round.shards[0].dir.angle_to(s.dir)))
				thrown = ticks[0] * TICK
		var fanned := fan.size() == 3 and range(3).all(func(i: int) -> bool: return absf(wrapf(fan[i] - 120.0 * i, -180.0, 180.0)) < 0.01) \
				and from == [[ball, ball.pos]]
		t.check(spent and fanned and absf(thrown - Round.SHARD_WAIT) < TICK * 0.5 and shot and shot.all(func(s: Array) -> bool: return s == [30, 1.5]) and round.over,
				"a %s brick's charge throws 3 shards from the ball %.3f s later, 120° apart, those that land hitting the first brick past it for their damage, the round waiting for them; a hit with no charge throws none (%s, %s)"
				% ["broken" if hp == 1 else "held", thrown, fan, shot])

	# Frag's charges: the launch and the paddle's face load int(frag_charges), filling the ball up.
	round = Round.new(_board({FAR: SOLID}), _sealed(_board(), {&"frag_charges": 3.0}), 1)
	round.hold()
	round.launch()
	var loads := [round.balls[0].frag_charges]
	round.balls[0].frag_charges = 1
	round.ball_bounced.connect(func(b: Ball, hit: Hit) -> void:
		if hit.surface == Hit.Surface.PADDLE:
			loads.append(b.frag_charges))
	round.balls[0].put(Vector2(200, round.paddle.y), Vector2.LEFT)
	_run(round, 1.0)
	t.check(loads.size() >= 2 and loads[0] == 3 and loads[1] == 3, "the launch and the paddle load a ball with 3 Frag charges (%s)" % [loads])

	# A shard goes off the top wall into the brick it meets, swept, so at a quarter second a step too; one with no
	# brick in reach is gone after SHARD_REACH.
	for dt: float in [TICK, 0.25]:
		round = Round.new(_board({Vector2i(59, 7): SOLID, Vector2i(14, 0): SOLID}), _stats(), 1)
		round.balls.clear()
		var landed := []
		round.shard_hit.connect(func(c: Brick, p: Vector2, d: Vector2) -> void: landed.append([_cell(c), p, d]))
		for from: Vector2 in [Vector2(160, 40), Vector2(400, 100)]:  # the first heads up at 45° and bounces at x 200
			var shard := Round.Shard.new()
			shard.pos = from
			shard.dir = Vector2(1, -1).normalized() if from.x < 200 else Vector2.RIGHT
			shard.left = Round.SHARD_REACH
			round.shards.append(shard)
		var flown := 0.0
		while round.shards and flown < 2.0:
			round.step(dt, round.paddle.y)
			flown += dt
		var hit: Array = landed[0] if landed.size() == 1 else [Vector2i.ZERO, Vector2.ZERO, Vector2.ZERO]
		t.check(hit[0] == Vector2i(14, 0) and hit[1].is_equal_approx(Vector2(224, 24)) and hit[2].is_equal_approx(Vector2(1, 1).normalized()),
				"at %.3f s a step a shard bounces off the top wall into the brick it meets (%s)" % [dt, landed])
		var reach := Round.SHARD_REACH / Round.SHARD_SPEED
		t.check(flown >= reach - 1e-6 and flown < reach + dt, "a shard that meets nothing is gone after SHARD_REACH (%.3f s)" % flown)

	# Burn: at the threshold a ball's hit of 4 sets the brick burning (below it, nothing), and a burning brick does
	# not catch again. Its 3 ticks, BURN_GAP apart, deal 4 x 0.5 x BURN_SHARE = 1 each and break its 3 HP; it spreads
	# to the bricks sharing its edges, which catch CHAIN_DELAY later whatever the combo, burn their 3 ticks and stop.
	# The round waits for them.
	var cross := {Vector2i(20, 3): 3, Vector2i(19, 3): SOLID, Vector2i(21, 3): SOLID, Vector2i(20, 2): SOLID, Vector2i(22, 3): SOLID}
	round = Round.new(_board(cross), _stats({&"burn": 1.0, &"burn_threshold": 3.0, &"burn_damage": 0.5}), 1)
	ball = round.balls[0]
	round.combo.multiplier = 2
	_roll(round, ball, Vector2i(20, 3), 4.0)
	var cold := round._chain.is_empty()
	round.combo.multiplier = 3
	_roll(round, ball, Vector2i(20, 3), 4.0)
	_roll(round, ball, Vector2i(20, 3), 4.0)
	var once := round._chain.size() == 1 and round.board.brick(Vector2i(20, 3)).burn == 4.0
	round.combo.multiplier = 1
	round.balls.clear()
	var burnt := []
	ticks[0] = 0
	round.brick_hit.connect(func(c: Brick, left: float, cause: Round.Cause) -> void:
		if cause == Round.Cause.BURN:
			burnt.append([_cell(c), left, ticks[0] * TICK]))
	round.brick_broken.connect(func(c: Brick, cause: Round.Cause, _d: Vector2, _p: int) -> void:
		if cause == Round.Cause.BURN:
			burnt.append([_cell(c), 0.0, ticks[0] * TICK]))
	while not round.over and ticks[0] < 1200:
		ticks[0] += 1
		round.step(TICK, round.paddle.y)
	var want := [[Vector2i(20, 3), 2.0, 0.5], [Vector2i(20, 3), 1.0, 1.0], [Vector2i(20, 3), 0.0, 1.5]]
	for i in 3:
		for c in [Vector2i(19, 3), Vector2i(21, 3), Vector2i(20, 2)]:
			want.append([c, SOLID - 1.0 - i, 1.5 + Round.CHAIN_DELAY + Round.BURN_GAP * (i + 1)])
	var same := burnt.size() == want.size()
	for i in mini(burnt.size(), want.size()):
		same = same and burnt[i][0] == want[i][0] and burnt[i][1] == want[i][1] and absf(burnt[i][2] - want[i][2]) < TICK * 0.5
	var out := round.board.bricks.all(func(b: Brick) -> bool: return b.burn == 0.0)
	t.check(cold and once and same and out and round.over and round.reason == Round.End.BALL_LOST,
			"under the threshold nothing catches; at it the brick burns once, 3 ticks that break it, and spreads to the bricks by it, which burn 3 ticks and go out, the round waiting (%s)" % [burnt])

# --- how a round ends ------------------------------------------------------------------------------------------

## The Black hole (Round, THE BLACK HOLE) on a wall of SOLID bricks at column 30, every hit a crit: the trigger, the
## entry taking balls, growing and dealing damage, and the exit firing them back out the way each came in.
func _black_hole() -> void:
	var wall := {}
	for r in 8:
		wall[Vector2i(30, r)] = SOLID
	var hole_stats := {&"black_hole": 1.0, &"black_hole_streak": 3.0, &"black_hole_growth": 0.25, &"crit_chance": 1.0}
	# The trigger: 3 crits in a row of one ball's hits open it where the ball is, on the face of the last; Hair Trigger
	# makes it 2. A hit that does not crit puts the streak back to 0, and a proc's hit leaves it.
	for need: float in [3.0, 2.0]:
		var round := Round.new(_board(wall), _sealed(_board(), hole_stats.merged({&"black_hole_streak": need}, true)), 1)
		var ball := round.balls[0]
		ball.put(Vector2(200, 100), Vector2.RIGHT.rotated(0.3))
		var crits := [0]
		var at := []
		round.crit.connect(func(_b: Ball, _c: Brick) -> void: crits[0] += 1)
		round.hole_opened.connect(func(h: Round.Hole) -> void: at.append([crits[0], h.pos, ball.pos]))
		_run(round, 5.0)
		t.check(at.size() == 1 and at[0][0] == int(need) and at[0][1] == at[0][2] and absf(at[0][1].x - (480.0 - 6.0)) < NEAR
				and round.hole.held.has(ball) and round.balls.is_empty() and not round.over,
				"%d crits in a row open a Black hole on the face of the last, which takes the ball; the round waits (%s)" % [need, at])
	var plain := Round.new(_board(wall), _sealed(_board(), hole_stats.merged({&"crit_chance": 0.0}, true)), 1)
	plain.balls[0].put(Vector2(200, 100), Vector2.RIGHT.rotated(0.3))
	_run(plain, 5.0)
	plain.balls[0].streak = 2
	plain.explode(Vector2(480, 100), 64.0)
	t.check(plain.hole == null and plain.balls[0].streak == 2, "hits that do not crit open nothing, and a proc's hit leaves a streak")

	# The entry: each ball taken grows it (Mass: twice as much) and sets its end HOLE_LIFE s on; its pulses deal a
	# quarter of the opening hit's damage. Then the exit: in the back quarter, firing the balls one at a time, longest
	# held first, each the way it was taken, then collapsing; or in front of the boss, with the boss in view.
	for mass: float in [0.25, 0.5]:
		for with_boss: bool in [false, true]:
			var board := _board(wall)
			if with_boss:
				board.length = 40
				board.boss_hp = SOLID
			var round := Round.new(board, _sealed(board, hole_stats.merged({&"black_hole_growth": mass}, true)), 1)
			round.balls[0].put(Vector2(200, 100), Vector2.RIGHT.rotated(0.3))
			var took := []
			var fired := []
			var closed := []
			round.hole_took.connect(func(b: Ball) -> void: took.append([b, b.dir, round.clock]))
			round.hole_fired.connect(func(b: Ball) -> void: fired.append([b, b.dir, b.pos, round.clock]))
			round.hole_closed.connect(func(h: Round.Hole) -> void: closed.append([h.exit, round.clock]))
			while round.hole == null and round.clock < 5.0:
				round.step(TICK, round.paddle.y)
			var entry := round.hole
			round.stats.crit_chance = 0.0  # so the balls fired open no second hole
			var first := entry.size
			round.add_ball(entry.pos + Vector2(-120, 0), Vector2.RIGHT)
			_run(round, 0.5)
			var grew: bool = took.size() == 2 and is_equal_approx(first, 1.0 + mass) and is_equal_approx(entry.size, 1.0 + 2.0 * mass) \
					and absf(entry.ends - took[1][2] - Round.HOLE_LIFE) < NEAR
			var bitten: float = round.tally.damage.get(&"black_hole", 0.0)
			while round.hole and not round.hole.exit:
				round.step(TICK, round.paddle.y)
			var exit := round.hole
			_run(round, 2.0)
			var wide := (board.size().x + board.lane()) * Round.EXIT_ZONE
			var end := round.boss_rect().position.x if with_boss else board.size().x
			var placed: bool = exit.pos.x >= end - wide and exit.pos.x <= end and closed.size() == 2 and closed[0][0] == false and closed[1][0] == true
			var ways: bool = fired.size() == 2 and fired[0][0] == took[0][0] and fired[1][0] == took[1][0] and fired[0][1] == took[0][1] \
					and fired[1][1] == took[1][1] and range(2).all(func(i: int) -> bool: return absf(maxf(absf(fired[i][2].x - exit.pos.x), absf(fired[i][2].y - exit.pos.y)) - Round.EXIT_HALF) < NEAR)
			var times: bool = fired.size() == 2 and absf(fired[0][3] - closed[0][1] - Round.EXIT_WAIT - Round.EXIT_FIRST) < TICK * 1.5 \
					and absf(fired[1][3] - fired[0][3] - Round.EXIT_GAP) < TICK * 1.5 and absf(closed[1][1] - fired[1][3] - Round.EXIT_END) < TICK * 1.5
			t.check(grew and bitten > 0.0 and placed and ways and times and round.hole == null and round.balls.size() == 2,
					"Mass %s%s: each ball grows the entry and sets its end on, its pulses bite; the exit opens in its quarter %s, fires the balls from its edge the way each came in, %s s apart, then collapses (%s, %s, %s)"
					% [mass, " with the boss" if with_boss else "", "in front of the boss" if with_boss else "at the back", Round.EXIT_GAP, exit.pos, took.map(func(e: Array) -> Vector2: return e[1]), fired.map(func(e: Array) -> Vector2: return e[1])])

	# Accretion and Rebirth: a body a pulse breaks grows the entry by black_hole_accretion, and every HOLE_REBIRTH-th is
	# a ball, held, that will leave along the line from its body to the hole, and neither grows it nor sets its end on.
	var bricks := {}
	for c in range(31, 37):
		for r in 8:
			bricks[Vector2i(c, r)] = 1
	var round := Round.new(_board(bricks), _sealed(_board(), hole_stats.merged({&"black_hole_accretion": 0.03, &"black_hole_rebirth": 1.0}, true)), 1)
	round.balls.clear()
	var opener := round.add_ball(Vector2(500, 224), Vector2.RIGHT)
	round._open_hole(opener, 4.0)
	var ends := round.hole.ends
	var made := []
	round.hole_took.connect(func(b: Ball) -> void: made.append([b, b.pos, b.dir]))
	_run(round, Round.HOLE_PULSE)
	var eaten := round.hole.eaten
	t.check(eaten >= Round.HOLE_REBIRTH and is_equal_approx(round.hole.size, 1.25 + 0.03 * eaten) and made.size() == eaten / Round.HOLE_REBIRTH
			and round.hole.held.size() == 1 + made.size() and is_equal_approx(round.hole.ends, ends)
			and made.all(func(m: Array) -> bool: return m[2].dot(m[1].direction_to(round.hole.pos)) > 0.9),
			"a pulse's breaks grow the hole by Accretion, and every %drd is a ball it holds, leaving toward the hole's side (%d broken, size %.2f, %d made)" % [Round.HOLE_REBIRTH, eaten, round.hole.size, made.size()])


## The Cannon (THE CANNON): cannons float in their strip behind the Shield, follow the paddle within the walls, and a
## paddle hit fires those behind the paddle's length and no other, a Rail through Pierce's bodies in its line for a
## share of the ball's damage; Cannon Frag loads each shot with Frag's charges.
func _cannon() -> void:
	var stats := {&"cannon": 5.0, &"cannon_pierce": 2.0, &"cannon_damage": 0.5, &"paddle_inset": 98.0, &"shield": 3.0}
	var round := Round.new(_board({FAR: SOLID}), _stats(stats), 1)
	var plain := Round.new(_board({FAR: SOLID}), _stats(), 1)
	t.check(round.cannons.size() == 5 and round.rng.randi() == plain.rng.randi(), "Cannon's ranks make its cannons, and they draw nothing from the round's rng")
	var home := round.cannon_home()
	var height := round.board.size().y
	var ok := true
	var spread := 0.0
	for i in 2400:  # 20 s, the paddle sweeping top to bottom every 4 s
		round.step(TICK, 0.0 if (i / 240) % 2 else height)
		var ys := round.cannons.map(func(c: Round.Cannon) -> float: return c.pos.y)
		spread += (ys.max() - ys.min()) / 2400.0
		for c in round.cannons:
			ok = ok and c.pos.y >= c.half() - NEAR and c.pos.y <= height - c.half() + NEAR and absf(c.angle) <= Round.CANNON_TILT \
					and absf(c.pos.x - home) <= Round.CANNON_DRIFT + NEAR \
					and c.pos.x + Round.CANNON_SIZE.x * 0.5 < round.shield_face(0) - Round.SHIELD_STRIP
	t.check(ok and spread > 60.0, "the cannons stay behind the Shield, inside the walls and within their tilt, spread out (%.0f units top to bottom)" % spread)

	var wall := {Vector2i(20, 4): 10, Vector2i(25, 4): 10, Vector2i(30, 4): 10}
	for frag in [0.0, 1.0]:
		stats.merge({&"cannon": 3.0, &"cannon_frag": frag, &"frag_charges": 1.0, &"frag_shards": 3.0}, true)
		round = Round.new(_board(wall), _stats(stats), 1)
		var fired: Array[Round.Cannon] = []
		round.cannon_fired.connect(func(c: Round.Cannon, _way: PackedVector2Array) -> void: fired.append(c))
		var y := round.paddle.y
		for i in 3:  # one behind the paddle, level and still; two far from it
			round.cannons[i].pos.y = [y + 10.0, y + 200.0, y - 200.0][i]
			round.cannons[i].vel = Vector2.ZERO
			round.cannons[i].angle = 0.0
		round.balls[0].put(Vector2(round.paddle.x + 30.0, y), Vector2.LEFT)
		_run(round, 0.2)  # the hit at 0.04 s, its throw 0.1 s on
		var bricks := wall.keys().map(func(cell: Vector2i) -> float: return round.board.brick(cell).hp)
		t.check(fired == [round.cannons[0]] and bricks == [9.5, 9.5, 10.0] and is_equal_approx(round.tally.damage.get(&"cannon", 0.0), 1.0),
				"a paddle hit fires the cannon behind the paddle alone, its shot through Pierce's 2 bricks for half the ball's damage (%s, %s)" % [fired.size(), bricks])
		t.check(round.shards.size() == (3 if frag else 0), "with Cannon Frag the shot's first brick throws Frag's shards, without none (%d)" % round.shards.size())


func _ends() -> void:
	# The loss line is on the first column boundary 64 units right of the paddle's face (-22): x 48. A brick in column 3
	# (x 48) touches it, one in column 2 (x 32) is past it. The far brick moves too, never near. The paddle
	# is the board's height, 512 units: each brick that crosses takes CROSS_TAKE (12) of it.
	var board := _board({FAR: SOLID, Vector2i(4, 7): 1, Vector2i(4, 6): 1, Vector2i(5, 5): 1, Vector2i(6, 7): 1})
	board.advance = _move(1, 0.5, 0.5)
	var stats := _sealed(board, {&"paddle_regen": 0.1, &"paddle_regen_delay": 1.0})
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var full := stats.paddle_size
	t.check(Round.loss_line(board, stats) == 48.0 and round.line_gap() == 16.0, "the loss line is on the column boundary 64 to 80 units right of the paddle's face, and line_gap measures to the nearest level brick")
	var log := _events(round)
	var crossed: Array[Array] = []
	round.crossed.connect(func(cells: Array[Brick]) -> void: crossed.append(cells))
	_run(round, 0.51)
	t.check(not round.over and round.line_gap() == 0.0 and crossed.is_empty() and round.paddle.length == full,
			"a brick that steps onto the line, its face touching it, breaks nothing and leaves the paddle whole")
	_run(round, 0.5)
	t.check(not round.over and crossed.size() == 1 and crossed[0].size() == 2 and round.board.brick(Vector2i(2, 7)) == null
			and round.paddle.length == full - 2.0 * Round.CROSS_TAKE and round.coins == 0 and round.tally.broken == 0
			and not log.any(func(e: String) -> bool: return e.begins_with("broke")),
			"the step that carries two bricks past the line breaks them, paying nothing, and takes CROSS_TAKE off the paddle for each; the round goes on")
	_run(round, 0.5)
	t.check(not round.over and crossed.size() == 2 and round.paddle.length == full - 3.0 * Round.CROSS_TAKE,
			"the next crossing, one brick, takes CROSS_TAKE more, and the paddle has not grown back in between: it waits paddle_regen_delay")
	round.paddle.length = 6.0
	_run(round, 0.5)
	t.check(not round.over and crossed.size() == 3 and round.paddle.length == 0.0, "the paddle shrinks to 0 and no further")
	_run(round, 0.9)
	var waited := round.paddle.length
	_run(round, 0.6)
	var grew := round.paddle.length
	_run(round, 20.0)
	t.check(waited == 0.0 and grew > 0.1 * full * 0.4 and grew < 0.1 * full * 0.6
			and round.paddle.length == full and not round.over,
			"paddle_regen_delay s after the last crossing the paddle grows back paddle_regen of its full length a second, to its full length (%s, %s)" % [waited, grew])
	var still := Round.new(_board({FAR: SOLID, Vector2i(0, 3): 1}), stats, 1)
	_run(still, 1.0)
	t.check(not still.over and still.board.bricks.size() == 2 and still.paddle.length == full,
			"a brick that starts past the line on a level that stands still breaks nothing: only moving there does")

	# Cleared: the last level brick.
	board = _board({Vector2i(20, 3): 1})
	stats = _sealed(board)
	round = Round.new(board, stats, 1)
	log = _events(round)
	var ball := round.balls[0]
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	ball.put(Vector2(314, 220) - coming * 20.0, coming)
	round.step(0.01, round.paddle.y)
	t.check(not round.over, "a round with a brick left is not over")
	round.step(0.1, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and log[-1] == "ended %d" % Round.End.CLEARED and log[-2].begins_with("broke (20, 3)"),
			"breaking the last level brick clears the round on that step")
	t.check(round.coins == PAY, "a round pays for what it broke when it ends")
	var at := round.balls[0].pos
	log.clear()
	_run(round, 1.0)
	t.check(round.balls[0].pos == at and log.is_empty(), "after the end a step does nothing and `ended` is not sent again")

	# Cleared wins over the last ball lost, and a crossing does not save a lost ball.
	stats = _stats()
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.hit_brick(round.board.brick(Vector2i(20, 3)), Round.Cause.BALL, Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(round.reason == Round.End.CLEARED and round.balls.is_empty(), "a round that is cleared as its last ball goes is cleared")
	board = _board({FAR: SOLID, Vector2i(3, 7): 1})
	board.advance = _move(1, 0.05, 1.0)
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.step(0.1, round.paddle.y)
	t.check(round.reason == Round.End.BALL_LOST and round.balls.is_empty() and round.board.bricks.size() == 1,
			"a round whose last ball goes as a brick crosses the line ends with the ball lost, the brick broken")


# --- how long a round takes ------------------------------------------------------------------------------------

## Level 3 as docs/design/levels.md drew it on 18 rows (67 columns now, ticket 052), a solid wall with a tunnel, 256 bricks.
func _tunnel_board() -> Board:
	var board := Board.new(18)
	for column in range(32, 64):
		for row in 9:
			if row != 4:
				board.put(Brick.new(4 if column == 32 or row == 3 or row == 5 else 1), Board.square(Vector2i(column, row)))
	return board


func _timing() -> void:
	var board := _tunnel_board()
	t.check(board.bricks.size() == 256 and board.cols == 67, "the timing board is level 3's: 256 bricks on 67 x 18")
	# Mid-game stats, the paddle following the ball, 120 steps a second for the full 20 seconds.
	var stats := _stats({&"paddle_speed": 720.0, &"ball_speed": 980.0, &"paddle_size": 139.0, &"combo_rank": 3})
	var report := []
	for mode: String in ["paddle following", "paddle sealed"]:
		var s := stats.copy()
		if mode != "paddle following":
			s.paddle_size = board.size().y  # no ball is lost, so the round runs its whole time with every ball it makes
		var began := Time.get_ticks_usec()
		var round := Round.new(board, s, 4)
		var counts := [0]  # level bricks broken
		round.brick_broken.connect(func(brick: Brick, _cause: Round.Cause, _dir: Vector2, _coins: int) -> void: counts[0] += 0 if brick.boss else 1)
		var steps := 0
		while not round.over:
			var target := round.paddle.y
			for ball in round.balls:
				if ball.dir.x < 0.0:
					target = ball.pos.y
			round.step(TICK, target)
			steps += 1
		report.append("%s: %d ms for %.1f s of play (%d steps), %d bricks broken, %d balls at the end" % [mode,
				(Time.get_ticks_usec() - began) / 1000, steps * TICK, steps, counts[0], round.balls.size()])
	print("   rules: a round on 67 x 18 with 256 bricks. ", ". ".join(report))


## A moving level (Board.advance) of one wave: its bricks step one column toward the paddle and those off the grid come
## into view.
func _moving() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 1): 1, Vector2i(60, 1): 1, Vector2i(20, 5): 1, Vector2i(30, 3): 1})
	board.advance = _move(1, 1.0, 1.0)
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Brick], columns: int) -> void: heard.append([cells, columns]))
	_run(round, 0.99)
	t.check(heard.is_empty() and round.board.brick(Vector2i(10, 1)) != null, "a moving level stands still until its time")
	_run(round, 0.02)
	var b := round.board
	t.check(heard.size() == 1 and b.brick(Vector2i(9, 1)) != null and b.brick(Vector2i(19, 5)) != null and b.brick(Vector2i(58, 0)) != null,
			"after `first` s every level brick is one column nearer the paddle")
	t.check(b.brick(Vector2i(59, 1)) != null and b.has_cell(Vector2i(59, 1)), "a brick waiting right of the grid comes into view")
	t.check(heard[0][0].map(_cell).has(Vector2i(59, 1)) and heard[0][0].map(_cell).has(Vector2i(9, 1)) and heard[0][1] == 1,
			"shifted says where every moved brick now is and by how many columns")
	_run(round, 2.0)
	t.check(heard.size() == 3 and b.brick(Vector2i(57, 1)) != null and b.brick(Vector2i(7, 1)) != null, "it moves again every `every` s")



## Slides (Round, SLIDES): a body takes its new squares at once and slides onto them steadily over the level's slide
## time, at whole TICKs; a ball meets it where it stands. At a glide of 1 the field creeps on, never stopping, and a
## ball in its way is pushed ahead of it.
func _slides() -> void:
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1})
	board.advance = _move(1, 1.0, 2.0)
	board.advance.glide = 0.5  # a column over 1 s
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	_run(round, 1.01)
	var b := round.board.brick(Vector2i(19, 1))
	var xs: Array[float] = []
	for i in 5:
		xs.append(b.place(round.clock).position.x)
		_run(round, 0.25)
	t.check(b.at.x == 19 and xs[0] > 319.0 and is_equal_approx(xs[4], 304.0), "a step takes its squares at once and slides onto them (%s)" % [xs])
	var steps := range(3).map(func(i: int) -> float: return xs[i] - xs[i + 1])
	t.check(steps.all(func(d: float) -> bool: return absf(d - 4.0) < 0.3), "steadily: as far every quarter second (%s)" % [steps])
	var tick := floorf(round.clock / Brick.TICK + 1.0) * Brick.TICK  # a fresh slide, read inside one TICK and the next
	b.slid = Vector2(16.0, 0.0)
	b.slid_at = tick
	b.slid_for = 1.0
	t.check(b.slide(tick + Brick.TICK * 0.2) == b.slide(tick + Brick.TICK * 0.8) and b.slide(tick + Brick.TICK * 1.2) != b.slide(tick),
			"a slide moves on at whole TICKs of the clock only, so at any step size it stands in the same places")
	round.clock = tick + 0.5
	var ball := round.balls[0]
	ball.put(Vector2(280.0, 96.0), Vector2.RIGHT)
	var hit := Collide.sweep(round, ball, 100.0)
	t.check(hit != null and hit.brick == b and is_equal_approx(hit.point.x, b.place(round.clock).position.x - ball.size * 0.5),
			"a ball meets a sliding body where it stands, not on its squares (%s)" % (hit.point if hit else null))

	var creep := _board({FAR: SOLID, Vector2i(20, 1): 1})
	creep.advance = _move(1, 1.0, 1.0)
	creep.advance.glide = 1.0
	round = Round.new(creep, stats, 1)
	round.balls[0].put(Vector2(300.0, 96.0), Vector2.RIGHT)  # still, in its way
	b = round.board.brick(Vector2i(20, 1))
	_run(round, 1.0)
	xs.clear()
	for i in 13:
		xs.append(b.place(round.clock).position.x)
		_run(round, 0.25)
	steps = range(12).map(func(i: int) -> float: return xs[i] - xs[i + 1])
	t.check(steps.all(func(d: float) -> bool: return absf(d - 4.0) < 0.3), "at a glide of 1 the field creeps on at one rate, never stopping, a ball in its way or not (%s)" % [steps])
	var ball_x := round.balls[0].pos.x
	t.check(is_equal_approx(ball_x, b.place(round.clock).position.x - round.balls[0].size * 0.5 - Round.EDGE_SLOP),
			"and pushes the ball ahead of it (%.2f)" % ball_x)

## A LevelMove: `by` columns at `first` s and every `every` s after, in `waves` of `size`, `apart` s apart.
func _move(by: int, first: float, every: float, waves := LevelMove.Waves.FIELD, size := 8, apart := 0.0) -> LevelMove:
	var move := LevelMove.new()
	move.by = by
	move.first = first
	move.every = every
	move.waves = waves
	move.size = size
	move.apart = apart
	move.glide = 0.0  # at once: these check the steps, _slides the slide
	return move


## A moving level's waves (Round, MOVING LEVELS), picked by where each body stands: level 1's lanes front to back,
## level 2's bands B after A, level 3's pairs back to front with the rear into the front's holes first. A body across
## two waves goes with the later; a blocked body waits alone and goes once it is clear; a ball holds none; a cycle's crossings take the paddle once; and odd bodies never stop level 3's field.
func _waves() -> void:
	# Lanes 8 columns wide from the front column (20): one a lane, and a body 2 wide across lanes 0 and 1.
	var board := _board({Vector2i(20, 1): 1, Vector2i(28, 1): 1, Vector2i(36, 1): SOLID})
	board.put(Brick.new(1, Vector2i(2, 1)), Vector2i(27, 20))
	board.advance = _move(2, 1.0, 2.0, LevelMove.Waves.LANES, 8, 0.05)
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var b := round.board
	var across: Brick = b.squares[Vector2i(27, 20)]
	_run(round, 1.01)
	t.check(b.brick(Vector2i(18, 1)) != null and b.brick(Vector2i(28, 1)) != null and b.brick(Vector2i(36, 1)) != null and across.at.x == 27,
			"at `first` s the front lane steps `by` columns and the lanes behind it wait their turn")
	t.check(is_equal_approx(round.step_in(b.brick(Vector2i(28, 1))) + round.clock, 1.05) and round.step_in(b.brick(Vector2i(18, 1))) == INF,
			"step_in says when a body's step is due, and INF once it has none")
	_run(round, 0.05)
	t.check(b.brick(Vector2i(26, 1)) != null and across.at.x == 25 and b.brick(Vector2i(36, 1)) != null,
			"`apart` s later the next lane steps, a body across two lanes with it, the later")
	_run(round, 0.05)
	t.check(b.brick(Vector2i(34, 1)) != null and round.moved == 2, "and then the next; moved counts the columns the field has been given")

	# Bands of 8 square rows, A and B by turns: B steps `apart` s after A. A body across both goes with B, and an A
	# body behind it, held up, waits alone while the rest of A goes on, then goes as soon as it is clear.
	board = _board({Vector2i(20, 0): 1, Vector2i(24, 2): 1, Vector2i(50, 3): SOLID})
	board.put(Brick.new(1), Vector2i(30, 6))  # squares 6 to 9: bands A and B
	board.put(Brick.new(1), Vector2i(31, 4))  # squares 4 to 7: band A, two of them behind the one across both
	board.advance = _move(2, 1.0, 2.4, LevelMove.Waves.BANDS, 8, 0.15)
	round = Round.new(board, stats, 1)
	b = round.board
	var both: Brick = b.squares[Vector2i(30, 6)]
	var behind: Brick = b.squares[Vector2i(31, 4)]
	_run(round, 1.01)
	t.check(b.brick(Vector2i(18, 0)) != null and b.brick(Vector2i(24, 2)) != null and both.at.x == 30 and behind.at.x == 31 and behind.owed == 2,
			"band A steps; a body of A held up by one in front waits alone, owing its step")
	_run(round, 0.15)
	t.check(b.brick(Vector2i(22, 2)) != null and both.at.x == 28 and behind.at.x == 29 and behind.owed == 0,
			"band B steps `apart` s later, the body across both bands with it, and the body behind it follows at once")

	# Columns of squares 4 wide from the front column (20), in pairs: in each the rear steps into the front's holes,
	# and the front follows half a cycle later; the pairs ripple back to front, `apart` s apart.
	board = _board({Vector2i(20, 0): 1, Vector2i(24, 1): 1, Vector2i(28, 0): 1, Vector2i(32, 1): 1, Vector2i(40, 3): SOLID})
	board.advance = _move(4, 1.0, 2.0, LevelMove.Waves.PAIRS, 4, 0.1)
	round = Round.new(board, stats, 1)
	b = round.board
	_run(round, 0.6)
	var due := [Vector2i(20, 0), Vector2i(24, 1), Vector2i(28, 0), Vector2i(32, 1), Vector2i(40, 3)].map(func(c: Vector2i) -> int: return roundi((round.step_in(b.brick(c)) + round.clock) * 1000.0))
	t.check(due == [2200, 1200, 2100, 1100, 1000], "the pairs ripple back to front, 0.1 s apart, the rear of each first and its front a half cycle later (ms: %s)" % [due])
	_run(round, 0.65)
	t.check(b.brick(Vector2i(20, 1)) != null and b.brick(Vector2i(28, 1)) != null and b.brick(Vector2i(20, 0)) != null,
			"each rear column steps into the holes of the front one")
	_run(round, 1.0)
	t.check(b.brick(Vector2i(16, 0)) != null and b.brick(Vector2i(24, 0)) != null, "then the front column steps a square's width")

	# A ball that never leaves the way (still) holds no body: it steps on, pushing the ball ahead (SLIDES).
	var stuck := _board({FAR: SOLID, Vector2i(20, 1): 1})
	stuck.advance = _move(1, 1.0, 10.0)
	var waited := Round.new(stuck, stats, 1)
	waited.balls[0].put(Vector2(310, 64), Vector2.RIGHT)  # in front of (20, 1), in its way
	_run(waited, 1.01)
	t.check(waited.board.brick(Vector2i(19, 1)) != null and is_equal_approx(waited.balls[0].pos.x, 304.0 - waited.balls[0].size * 0.5 - Round.EDGE_SLOP),
			"a step never waits for a ball in its way: it pushes the ball out ahead of it (%s)" % waited.balls[0].pos)

	# Two waves of one cycle carry bricks across the loss line (column 3): each brick takes CROSS_TAKE.
	board = _board({Vector2i(4, 0): 1, Vector2i(5, 2): 1, Vector2i(10, 6): SOLID})
	board.advance = _move(3, 1.0, 2.0, LevelMove.Waves.LANES, 1, 0.05)
	var crossed := []
	round = Round.new(board, stats, 1)
	round.crossed.connect(crossed.append)
	_run(round, 1.1)
	t.check(crossed.size() == 2 and round.paddle.length == stats.paddle_size - 2.0 * Round.CROSS_TAKE, "a cycle that carries bricks across in two waves takes CROSS_TAKE for each brick")

	# Checkerboard with odd bodies in the holes: a Vault in a rear column's empty square, a 1 x 1 in a front column's and a
	# body that is not a rectangle across two columns of squares. Its field still comes on until the boss crosses.
	board = Levels.read_named("checkerboard").board
	for x in 3:
		for y in 3:
			board.put(Brick.new(1, Vector2i.ONE), Vector2i(58 + x, 2 + y))
	board.put(Brick.new(1, Vector2i.ONE), Vector2i(52, 10))
	var bent := Brick.new(1)
	bent.shape = [Rect2i(0, 1, 1, 2), Rect2i(1, 0, 1, 1)]
	board.put(bent, Vector2i(55, 7))  # squares (55, 8), (55, 9) and (56, 7)
	stats = _sealed(board)
	stats.ball_speed = 0.0
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-20.0, 16.0), Vector2.LEFT)  # in the lane, out of every body's way
	var owed := 0
	while not round.over and round.clock < 200.0:
		_run(round, 0.05, 0.05)
		for body in round.board.bricks:
			owed = maxi(owed, round._owes(body))
	t.check(round.over and round.reason == Round.End.LINE and round.clock < 110.0 and owed <= 16,
			"odd bodies in level 3's holes never stop its field: the boss crosses at %.1f s, no body owing more than two steps (%d)" % [round.clock, owed])


## Shove (KNOCKBACK): at stats.shove a level brick that is neither explosive nor a splitter is made a shove brick, and
## at 0 none is and no number is drawn. A shove brick's break pushes the whole field back a column at the step's
## end, pushing a ball in the way ahead of it; breaks in a step add up, never past where the field began, the beat keeps its
## time, and other breaks push nothing.
func _knockback() -> void:
	var cell := Vector2i(20, 3)
	for odds: Dictionary in [{&"explosion_chance": 1.0}, {&"splitter_chance": 1.0}]:
		odds[&"shove"] = 1.0
		var special := Round.new(_board({cell: 6}), _sealed(_board(), odds), 1).board.brick(cell)
		t.check(not special.shove, "an explosive brick or a splitter is never a shove brick too")
	var none := Round.new(_board({cell: 6}), _sealed(_board()), 1)
	var fresh := RandomNumberGenerator.new()
	fresh.seed = 1
	t.check(not none.board.brick(cell).shove and none.rng.state == fresh.state, "with no Shove no brick is a shove brick and no number is drawn")
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(30, 3): 1})
	board.advance = _move(1, 1.0, 1.0)
	board.advance.glide = 0.5  # the push slides, so a ball in its way is pushed ahead of it
	var breaks: Array[Vector2i] = [Vector2i(40, 1), Vector2i(40, 3), Vector2i(40, 5), Vector2i(40, 7)]
	for c in breaks:
		board.put(Brick.new(1), Board.square(c))
	var stats := _sealed(board, {&"shove": 1.0})
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	round.moved = 3  # as if the field had stepped 3 columns
	t.check(round.board.bricks.all(func(x: Brick) -> bool: return x.shove), "at a 100% chance every level brick is a shove brick")
	round.balls[0].put(Vector2(344, 96), Vector2.RIGHT)  # in the gap right of (20, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Brick], columns: int) -> void: heard.append([cells, columns]))
	for c in breaks.slice(0, 3):
		round.hit_brick(round.board.brick(c), Round.Cause.BLAST, Vector2.RIGHT)
	t.check(round.board.brick(Vector2i(20, 1)) != null and heard.is_empty(), "the push waits for the step's end")
	_run(round, TICK)
	var b := round.board
	t.check(b.brick(Vector2i(23, 1)) != null and b.brick(Vector2i(33, 3)) != null and b.brick(Vector2i(20, 1)) == null and b.brick(FAR + Vector2i(3, 0)) != null,
			"three shove bricks broken in a step push the whole field back three columns, off-screen bricks too")
	t.check(heard.size() == 1 and heard[0][1] == -3 and heard[0][0].map(_cell).has(Vector2i(23, 1)) and round.moved == 0,
			"shifted says where they are, with -3 columns; moved goes back with them")
	_run(round, 0.52)  # its slide, to its last TICK
	t.check(is_equal_approx(round.balls[0].pos.x, 384.0 + round.balls[0].size * 0.5 + Round.EDGE_SLOP), "a ball in the way is pushed back ahead of the field (%s)" % round.balls[0].pos)
	t.check(is_equal_approx(round._cycle_at, 1.0), "the beat keeps its time")
	b.brick(breaks[3] + Vector2i(3, 0)).shove = false
	round.hit_brick(b.brick(breaks[3] + Vector2i(3, 0)), Round.Cause.BLAST, Vector2.RIGHT)
	_run(round, 1.0)
	t.check(b.brick(Vector2i(22, 1)) != null and heard.size() == 2 and heard[1][1] == 1, "a plain brick's break pushes nothing, and the field steps on")
	var pin := Round.new(_board({FAR: SOLID, Vector2i(55, 3): 1}), _sealed(_board()), 1)
	pin.balls[0].put(Vector2(920, 224), Vector2.LEFT)  # between (55, 3) and the back wall: 3 columns would pin it there
	pin._push(-3)
	pin._nudge()
	t.check(pin.moved == -2 and pin.board.brick(Vector2i(57, 3)) != null and is_equal_approx(pin.balls[0].pos.x, 928.0 + pin.balls[0].size * 0.5 + Round.EDGE_SLOP),
			"a push that would pin a ball against the back wall under a brick goes a column less (%d)" % pin.moved)


## Boosters (Round, BOOSTERS): a level brick that is no other kind is made a booster at
## stats.booster_chance, with stats.booster_charges HP. A ball goes through it both ways without a
## bounce, faster by booster_boost, with no cap; each pass or proc hit takes 1 HP, and a pass sets off nothing.
## With One-Way a ball moving toward the paddle bounces off it as off a wall, and it then cools, open both ways.
func _boosters() -> void:
	var cell := Vector2i(20, 3)  # (320, 192) to (336, 256)
	for odds: Dictionary in [{&"explosion_chance": 1.0}, {&"splitter_chance": 1.0}, {&"shove": 1.0}]:
		odds[&"booster_chance"] = 1.0
		var special := Round.new(_board({cell: 6}), _sealed(_board(), odds), 1).board
		t.check(not special.bricks.any(func(x: Brick) -> bool: return x.booster), "an explosive, splitter or shove brick is never a booster too")
	var none := Round.new(_board({cell: 6}), _sealed(_board()), 1)
	var fresh := RandomNumberGenerator.new()
	fresh.seed = 1
	t.check(not none.board.brick(cell).booster and none.rng.state == fresh.state, "with no Booster no brick is a booster and no number is drawn")

	t.check(Round.new(_board({cell: 6}), _sealed(_board(), {&"booster_chance": 1.0}), 1).board.brick(cell).hp == 1.0,
			"a booster with no charges still takes 1 pass")
	var stats := _sealed(_board(), {&"booster_chance": 1.0, &"booster_boost": 25.0, &"booster_charges": 3.0, &"damage": 50.0, &"crit_chance": 1.0})
	var round := Round.new(_board({FAR: SOLID, cell: 6}), stats, 1)
	var booster := round.board.brick(cell)
	t.check(booster.booster and booster.hp == 3.0 and booster.max_hp == 3.0,
			"a booster has booster_charges HP")
	var ball := round.balls[0]
	ball.put(Vector2(300, 224), Vector2.RIGHT)
	ball.frag_charges = 2
	var log := _events(round)
	var crits := [0]
	round.crit.connect(func(_b: Ball, _c: Brick) -> void: crits[0] += 1)
	_run(round, 0.05)  # into it
	t.check(ball.dir == Vector2.RIGHT and ball.boost == 25.0 and round.speed_of(ball) == stats.ball_speed + 25.0 and booster.hp == 2.0,
			"a ball meets a booster and goes on into it, its line unturned, 25 units a second faster; it takes 1 HP of a hit of 50")
	t.check(log == ["hit (20, 3) 2 %d" % Round.Cause.BALL] and round.tally.scored == 0.0 and ball.frag_charges == 2 and crits[0] == 0,
			"the pass is a ball's hit, which scores nothing while it stands, with no bounce, no crit and no Frag charge spent (%s)" % [log])
	_run(round, 0.05)
	t.check(ball.pos.x > 342.0 and ball.pos.y == 224.0 and ball.dir == Vector2.RIGHT and booster.hp == 2.0,
			"it leaves by the far side without meeting the booster again")
	round.blast(cell, 1.0, 1000.0)
	t.check(booster.hp == 1.0, "a proc's hit takes 1 HP off it whatever its damage")
	ball.put(Vector2(400, 224), Vector2.LEFT)
	_run(round, 0.2)
	t.check(not round.board.holds(booster) and ball.boost == 50.0 and ball.dir.x < 0.0,
			"the next pass breaks it, and boosts add up with no cap")

	# One-Way, 2 copies: a ball coming back bounces off the face, then the booster cools, open both ways.
	var one := _sealed(_board(), {&"booster_chance": 1.0, &"booster_boost": 25.0, &"booster_charges": 3.0, &"booster_one_way": 2.0})
	round = Round.new(_board({FAR: SOLID, cell: 6}), one, 1)
	booster = round.board.brick(cell)
	ball = round.balls[0]
	ball.put(Vector2(400, 224), Vector2.LEFT)
	var bounced: Array = []  # [hit, its time: the clock plus the step it took to reach it]
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: bounced.append([hit, round.clock + round._gone]))
	_run(round, 0.2)
	t.check(bounced.size() == 1 and bounced[0][0].surface == Hit.Surface.BOOSTER and bounced[0][0].brick == booster
			and bounced[0][0].normal == Vector2.RIGHT and ball.dir.x > 0.0 and booster.hp == 3.0 and ball.boost == 0.0
			and round.tally.scored == 0.0,
			"with One-Way a ball coming back bounces off a booster's face as off a wall: no HP, no boost, no pay")
	t.check(bounced.size() == 1 and booster.open_until == bounced[0][1] + Round.booster_cooldown(2.0)
			and Round.booster_cooldown(2.0) == 1.5 and Round.booster_cooldown(0.0) == INF,
			"then it cools booster_cooldown s: 2 s at One-Way's first copy, 0.5 s less a copy after it")
	ball.put(Vector2(400, 224), Vector2.LEFT)
	_run(round, 0.2)
	t.check(bounced.size() == 1 and booster.hp == 2.0 and ball.boost == 25.0 and ball.dir == Vector2.LEFT,
			"while it cools a ball coming back passes through it")
	round.clock = booster.open_until
	t.check(not round.lets(booster, Vector2.LEFT) and round.lets(booster, Vector2.RIGHT) and round.lets(booster, Vector2(1, 1).normalized()),
			"once it has cooled it bounces a ball coming back again, and lets one going away through")



## Splitters (Round, SPLITTERS): a brick rolled a splitter takes 1 HP a hit whatever the hit's damage, pays as
## any brick as it breaks, splits a ball that hits it out of its far side, and lets a ball out of its centre when
## a proc breaks it; with Splitter Split it breaks into two small ones, its halves, of half its hits.
func _splitters() -> void:
	var cell := Vector2i(20, 3)  # (320, 192) to (336, 256)
	var both := Round.new(_board({cell: 6}), _sealed(_board(), {&"explosion_chance": 1.0, &"splitter_chance": 1.0}), 1)
	t.check(both.board.bricks.any(func(b: Brick) -> bool: return b.explosive) and not both.board.bricks.any(func(b: Brick) -> bool: return b.splitter),
			"an explosive brick is never a splitter too")
	var stats := _sealed(_board(), {&"splitter_chance": 1.0, &"splitter_hits": 3.0, &"damage": 50.0})
	var round := Round.new(_board({cell: 6}), stats, 1)
	var s := round.board.brick(cell)
	t.check(s.splitter and s.hp == 3.0 and s.max_hp == 3.0, "a splitter has splitter_hits HP")
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	round.balls[0].put(Vector2(264, 215), coming)
	round.balls[0].frag_charges = 2
	var charged := []
	round.ball_added.connect(func(b: Ball) -> void: charged.append(b.static_charge + b.frag_charges))
	_run(round, 0.1)
	t.check(s.hp == 2.0 and round.tally.scored == 0.0 and round.balls.size() == 2, "a ball's hit of 50 takes 1 HP, pays nothing yet and splits the ball")
	var copy := round.balls[1]
	t.check(copy.dir.x > 0.0 and copy.pos.x > 336.0 and charged == [0.0],
			"the new ball goes on the way the ball came, out of the far side, with no static and no Frag charges")
	round.blast(cell, 1.0)
	t.check(s.hp == 1.0 and round.balls.size() == 2, "a proc's hit that only dents it splits nothing")
	round.blast(cell, 1.0)
	t.check(round.board.brick(cell) == null and round.balls.size() == 3, "a proc's hit that breaks it lets a ball out of its centre")
	# Ticket 109: with a brick behind it the copy leaves the near side, never on the ball, so a bounce that sends
	# the two the same way leaves them on tracks apart. Before, a broken splitter's copy went into the gap it left
	# and came straight back on the ball's track, and a dented one's by a wall bounced off it onto the ball's.
	for at: Vector2i in [cell, Vector2i(20, 7)]:
		stats.splitter_hits = 1.0 if at == cell else 2.0
		round = Round.new(_board({at: 6}), stats, 1)
		round.board.put(Brick.new(SOLID), Board.square(at + Vector2i.RIGHT))
		round.balls[0].put(Vector2(264, 215.0 if at == cell else 497.0), coming)
		_run(round, 0.3)
		var a := round.balls[0]
		t.check(round.balls.size() == 2 and absf((round.balls[1].pos - a.pos).cross(a.dir)) >= 1.5 * stats.ball_size,
				"a split %s with a brick behind it leaves the copy off the ball's track" % ("in the open" if at == cell else "by the bottom wall"))

	stats.splitter_hits = 1.0
	stats.splitter_split = 1.0
	round = Round.new(_board({cell: 6, FAR: 1}), stats, 1)
	var small := round.board.brick(cell)
	t.check(small.splitter and small.halves and small.hp == 1.0,
			"with Splitter Split a splitter has halves to leave")
	round.balls[0].put(Vector2(264, 215), coming)
	_run(round, 0.1)
	var halves := round.board.bricks.filter(func(b: Brick) -> bool: return b.splitter and b.at.x == 20)
	t.check(not round.board.holds(small) and halves.map(func(b: Brick) -> Vector2i: return b.at) == [Vector2i(20, 12), Vector2i(20, 14)]
			and halves.all(func(b: Brick) -> bool: return b.shape == ([Rect2i(0, 0, 1, 2)] as Array[Rect2i]) and b.hp == 0.5 and not b.halves)
			and round.tally.scored == PAY and round.balls.size() == 2,
			"its hit breaks it into two small splitters, its halves, of half its hits, pays its size and still splits the ball")
	round.balls[1].put(Vector2(300, 250), Vector2.from_angle(deg_to_rad(-10.0)))
	round.balls[0].put(Vector2(100, 100), Vector2.UP)
	_run(round, 0.05)
	t.check(round.board.holds(halves[0]) and not round.board.holds(halves[1]) and round.tally.scored == PAY + 2 and round.balls.size() == 3,
			"a ball's hit on the bottom one breaks it, pays its 2 squares, and splits the ball")
	for i in Round.MAX_BALLS - round.balls.size():
		round.add_ball(Vector2(100, 100), Vector2.UP)
	round.balls[0].put(Vector2(300, 200), Vector2.from_angle(deg_to_rad(10.0)))
	_run(round, 0.05)
	t.check(round.board.brick(cell) == null and round.balls.size() == Round.MAX_BALLS,
			"the top one breaks on its hit, leaves nothing, and splits no ball past MAX_BALLS")


## The bricks at `cells` of `round` filled again (Round, FILLING), as if just made: the one at each cell of `bombs`,
## {cell: side}, in order, rolls an explosive brick of that side (Round._odd), and the squares left are filled.
static func _cut(round: Round, cells: Array, bombs: Dictionary) -> void:
	var free := Round._free(cells.map(round.board.brick))
	var out: Array[Brick] = []
	for cell: Vector2i in bombs:
		round.stats.explosion_chance = bombs[cell] * bombs[cell]  # sure to roll
		round.stats.explosive_grow = {1: 0.0, 2: 1.0, 4: 2.0}[bombs[cell]]
		round._odd(free[Board.square(cell)], free, out)
	round.stats.explosion_chance = 0.0
	round._rest(free, out)


## Round, PROCS AND CHAINS (Explosion): an explosive brick of 1, 2 or 4 squares a side, rolled as bricks are filled, takes the squares of the bricks
## it sits in, whose squares above and below it are filled as shorter plain bricks, and its HP is theirs by area; where it
## does not fit it is the biggest that does. Going off it blasts at its size's reach and, past 1 x 1, throws FRAGMENTS
## fragments of half its size that fly FRAGMENT_FLY s, land just past its blast and go off as an explosive brick of
## their size does. A fragment's blast sets off an explosive brick it reaches and hurts the boss once.
func _explosives() -> void:
	var row := {FAR: SOLID}
	for x in range(20, 24):
		row[Vector2i(x, 3)] = 8  # (320, 192) to (384, 256): 2 HP a square
	var bomb_of := func(r: Round) -> Brick: return r.board.bricks.filter(func(b: Brick) -> bool: return b.explosive)[0]
	for size: int in [1, 2, 4]:
		var round := Round.new(_board(row), _sealed(_board()), 1)
		_cut(round, row.keys(), {Vector2i(23, 3): size})
		var bomb: Brick = bomb_of.call(round)
		var rest := round.board.bricks.filter(func(b: Brick) -> bool: return b != bomb and b.at.x >= 24 - size and b.at.x < 24)
		var covered := {}
		for b: Brick in rest + [bomb]:
			for s in b.squares():
				covered[s] = true
		var level := round.board.bricks.filter(func(b: Brick) -> bool: return b.at != Board.square(FAR))
		t.check(bomb.shape == ([Rect2i(0, 0, size, size)] as Array[Rect2i]) and bomb.at.x == 24 - size and bomb.hp == 2.0 * size * size and bomb.max_hp == bomb.hp
				and covered.size() == 4 * size and rest.all(func(b: Brick) -> bool: return b.hp == 2.0 * b.shape[0].size.y and b.max_hp == b.hp and not b.explosive)
				and level.reduce(func(sum: float, b: Brick) -> float: return sum + b.hp, 0.0) == 32.0
				and (size == 4 or round.board.brick(Vector2i(23 - size, 3)).shape[0].size == Vector2i(1, 4)),
				"a %d x %d explosive brick is one brick cut out of the %d brick(s) it sits in, whose rest stays as plain bricks, with their HP by area (%s HP)" % [size, size, size, bomb.hp])
		var went := []
		var ticks := [0]
		round.exploded.connect(func(pos: Vector2, reach: float, _c: Array[Brick]) -> void: went.append([pos, reach, ticks[0] * TICK]))
		var centre := bomb.rect().get_center()
		round.balls.clear()
		round.explode(centre, 1.0, 1000.0)  # a proc's hit that breaks it, so it goes off CHAIN_DELAY s later
		var flying := []
		while not round.over and ticks[0] < 600:
			ticks[0] += 1
			round.step(TICK, round.paddle.y)
			if round.fragments and flying.is_empty():
				flying = round.fragments.duplicate()
		var reaches := went.map(func(e: Array) -> float: return e[1])
		var want := [1.0, 64.0 * size]
		var n := 1
		var side := size
		while side > 1:  # each generation of fragments: 4 times as many, half the size
			n *= Round.FRAGMENTS
			side >>= 1
			for i in n:
				want.append(64.0 * side)
		var thrown := flying.all(func(f: Round.Fragment) -> bool:
				var off := (f.to - f.from).abs()
				var way := maxf(off.x, off.y)  # on the larger axis, as the blasts are squares
				var edge := f.to.x <= 0.0 or f.to.y <= 0.0 or f.to.x >= round.back_wall() or f.to.y >= round.board.size().y
				return f.size == size >> 1 and f.from.is_equal_approx(centre) and (edge or way >= Round.fragment_out(64.0, size, Round.FRAGMENT_GO.x) - NEAR
						and way <= Round.fragment_out(64.0, size, Round.FRAGMENT_GO.y) + NEAR))
		var late := went.slice(2).all(func(e: Array) -> bool: return absf(e[2] - went[1][2] - Round.FRAGMENT_FLY * roundf(log(went[1][1] / e[1]) / log(2.0))) < TICK * 1.5)
		t.check(reaches == want and went[1][0].is_equal_approx(centre) and flying.size() == (Round.FRAGMENTS if size > 1 else 0) and thrown and late
				and round.fragments.is_empty() and round.over,
				"a %d x %d goes off at its centre reaching %d and %s (%s)" % [size, size, 64 * size,
				"throws nothing" if size == 1 else "throws 4 fragments of half its size that land just past its blast and go off FRAGMENT_FLY s later, as one of their size; the round waits for them", reaches])

	var gap := row.duplicate()
	gap.erase(Vector2i(21, 3))
	var round := Round.new(_board(gap), _sealed(_board()), 1)
	_cut(round, gap.keys(), {Vector2i(23, 3): 4, Vector2i(20, 3): 2})
	var sizes := round.board.bricks.filter(func(b: Brick) -> bool: return b.explosive).map(func(b: Brick) -> Vector2i: return b.shape[0].size)
	t.check(sizes == [Vector2i(2, 2), Vector2i(1, 1)], "where it does not fit on plain bricks it is the biggest that does: a 2 x 2 before a gap, a 1 x 1 by one (%s)" % [sizes])

	round = Round.new(_board({Vector2i(10, 3): 8, FAR: SOLID}), _sealed(_board()), 1)
	_cut(round, [Vector2i(10, 3)], {Vector2i(10, 3): 1})
	var bomb: Brick = bomb_of.call(round)
	var count := [0]
	round.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Brick]) -> void: count[0] += 1)
	var f := Round.Fragment.new()
	f.to = Vector2(230, 224)  # 62 units left of the explosive brick's column
	f.size = 1
	round._land_fragment(f, 1000.0)
	_run(round, 0.2)
	t.check(bomb.hp <= 0.0 and count[0] == 2, "a fragment's blast sets off an explosive brick it reaches")

	var board := _board({FAR: SOLID})
	board.length = 20
	board.boss_hp = 1000
	round = Round.new(board, _sealed(board), 1)
	var reached := [0]
	var face := round.boss_rect().position.x
	round.exploded.connect(func(pos: Vector2, reach: float, _c: Array[Brick]) -> void: reached[0] += int(pos.x + reach > face))
	f = Round.Fragment.new()
	f.to = Vector2(face - 40.0, 224.0)
	f.size = 2
	round.balls.clear()  # only the blasts hurt it
	round._land_fragment(f, 1.0)
	_run(round, 1.0)
	t.check(round.boss.hp == 1000 - reached[0] and reached[0] >= 2, "each of a fragment's blasts that reaches the boss hurts it once (%d)" % reached[0])


## Round, VAULTS: rolled by a painted brick as it is filled (FILLING), a 1 HP core in its 8 squares and up to 4 more,
## each a 1 x 1 brick, on the pattern's own squares where its 3 x 3 fits; the core pays 1 gold and leaves the combo
## alone, the ring squares are level bricks.
func _vaults() -> void:
	var pattern := {Vector2i(20, 3): 1, Vector2i(21, 3): 1, Vector2i(22, 3): 1, FAR: SOLID}
	var none := Round.new(_board(pattern), _sealed(_board()), 1)
	var fresh := RandomNumberGenerator.new()
	fresh.seed = 1
	t.check(none.board.bricks.size() == 4 and none.rng.state == fresh.state, "with no Vault none is made and no number is drawn")
	var round := Round.new(_board(pattern), _sealed(_board(), {&"vault": 1.0, &"combo_rank": 1.0}), 1)
	var squares := round.board.bricks.filter(func(b: Brick) -> bool: return b.shape[0].size == Vector2i.ONE and b.hp == 1.0)
	var cores := squares.filter(func(b: Brick) -> bool: return b.core)
	var v: Brick = cores[0] if cores else null
	var whole := v != null and range(9).all(func(i: int) -> bool:  # the core in its 8 squares
		var b: Brick = round.board.squares.get(v.at + Vector2i(i % 3 - 1, i / 3 - 1))
		return b != null and b.hp == 1.0 and b.shape[0].size == Vector2i.ONE)
	var inside := squares.all(func(b: Brick) -> bool: return b.at.x >= 20 and b.at.x <= 22 and b.at.y >= 12 and b.at.y < 16)
	t.check(cores.size() == 1 and v.at.x == 21 and whole and squares.size() >= 9 and squares.size() <= 13 and inside
			and round.board.brick(FAR).shape[0].size == Vector2i(1, 4) and round.board.brick(FAR).hp == SOLID,
			"at a 100%% chance the one brick with room for a 3 x 3 toward the paddle holds a Vault in its group's squares, a core in its 8 squares and up to 4 more (%d squares)" % squares.size())
	var combos := [0]
	round.combo_changed.connect(func(_c: int, _m: int) -> void: combos[0] += 1)
	round.hit_brick(round.board.squares[v.at + Vector2i.UP], Round.Cause.BALL, Vector2.RIGHT, 1.0)
	var window := round.combo.time_left
	t.check(round.combo.count == 1 and round.tally.scored == 1.0 and round.coins == 1 and round.tally.gold == 0,
			"a ring square is a level brick: its hit grows the combo and its break pays its 1 square")
	round.hit_brick(v, Round.Cause.BLAST, Vector2.RIGHT, 1.0)
	t.check(round.tally.gold == 1 and not round.board.holds(v), "the core's break pays 1 gold")
	t.check(round.combo.count == 1 and round.combo.time_left == window and combos[0] == 1 and round.tally.scored == 1.0 and round.coins == 1,
			"the core leaves the combo alone, neither growing nor restarting it, and pays no coins")
	# Vault Size and Vault Core: a ring 2 thick round a core that pays 3 gold.
	var wide := {FAR: SOLID}
	for x in range(14, 28):
		for y in range(1, 6):
			wide[Vector2i(x, y)] = 1
	var big := Round.new(_board(wide), _sealed(_board(), {&"vault": 1.0, &"vault_size": 1.0, &"vault_gold": 2.0}), 1)
	var rich: Array = big.board.bricks.filter(func(b: Brick) -> bool: return b.core and range(25).all(func(i: int) -> bool:
		var s: Brick = big.board.squares.get(b.at + Vector2i(i % 5 - 2, i / 5 - 2))
		return s != null and s.hp == 1.0 and s.shape[0].size == Vector2i.ONE))
	t.check(not rich.is_empty(), "with a Vault Size copy a Vault's core sits in a 5 x 5 of 1 x 1 squares")
	big.hit_brick(rich[0], Round.Cause.BLAST, Vector2.RIGHT, 1.0)
	t.check(big.tally.gold == 3, "with two Vault Core copies its core pays 3 gold (%d)" % big.tally.gold)
	# Gilded Bricks: at a 100% chance a brick that pays coins pays 1 gold too.
	var gilded := Round.new(_board({FAR: SOLID, Vector2i(20, 3): 1}), _sealed(_board(), {&"gilded": 1.0}), 1)
	gilded.hit_brick(gilded.board.brick(Vector2i(20, 3)), Round.Cause.BLAST, Vector2.RIGHT, 1.0)
	t.check(gilded.tally.gold == 1 and gilded.coins == PAY, "with Gilded Bricks at 100% a break pays its coins and 1 gold")


## 293's: Overkill, Second Wind, Shove Force and Long Field (Round, A BALL'S HIT, ONE STEP 6, KNOCKBACK, BUILDING).
func _new_293() -> void:
	var round := Round.new(_board({FAR: SOLID, Vector2i(20, 3): 1, Vector2i(30, 3): 10}), _sealed(_board(), {&"damage": 5.0, &"overkill": 0.5}), 1)
	_strike(round, round.board.brick(Vector2i(20, 3)))
	var took := _strike(round, round.board.brick(Vector2i(30, 3)))
	t.check(is_equal_approx(took, 7.0) and is_equal_approx(round.tally.damage.get(&"overkill", 0.0), 2.0) and round.balls[0].overkill == 0.0,
			"Overkill at 50%%: a 5 hit breaking a 1 HP brick carries 2 to the ball's next hit, tallied as overkill and spent (took %s)" % took)
	var lost := Round.new(_board({FAR: SOLID}), _stats({&"second_wind": 1.0}), 1)
	lost.balls.clear()
	_run(lost, TICK)
	t.check(not lost.over and lost.balls.size() == 1 and lost.waiting == lost.balls[0], "with Second Wind the last ball lost comes back, waiting on the paddle")
	lost.balls.clear()
	lost.waiting = null
	_run(lost, TICK)
	t.check(lost.over, "and only once a copy: the next loss ends the round")
	for began: int in [5, 1]:
		var shove := Round.new(_board({FAR: SOLID, Vector2i(30, 3): 1}), _sealed(_board(), {&"shove": 1.0, &"shove_force": 2.0}), 1)
		shove.moved = began  # as if the field had stepped that far
		shove.hit_brick(shove.board.brick(Vector2i(30, 3)), Round.Cause.BLAST, Vector2.RIGHT)
		_run(shove, TICK)
		t.check(shove.moved == maxi(began - 3, 0), "with two Shove Force copies a shove brick pushes the field back 3 columns, never past where it began (%d from %d)" % [shove.moved, began])
	var board := _board({FAR: SOLID})
	board.length = 40
	t.check(Round.new(board, _sealed(board, {&"long_field": 0.1}), 1).board.length == 44, "Long Field's 10% makes a 40-column field 44")


## A body need not be a rectangle (Board, SQUARES AND BODIES): a staircase of three steps, each 1 x 2 squares a row
## lower than the one before, as a diagonal brick would be. A ball meets the step in its way, not the box round
## them, and two hits break the whole body.
func _shapes() -> void:
	var board := _board({FAR: SOLID})
	var stairs := Brick.new(2)
	stairs.shape = [Rect2i(0, 0, 1, 2), Rect2i(1, 1, 1, 2), Rect2i(2, 2, 1, 2)]  # squares (20, 12) to (22, 15)
	board.put(stairs, Vector2i(20, 12))
	var round := Round.new(board, _sealed(board), 1)
	var body := round.board.squares[Vector2i(22, 15)]
	t.check(body.squares().size() == 6 and body.rect() == Rect2(320, 192, 48, 64) and round.board.squares[Vector2i(20, 12)] == body
			and not round.board.squares.has(Vector2i(20, 15)) and round.board.bricks_in(Rect2(322, 242, 4, 4)).is_empty(),
			"it covers its own six squares and none of the rest of its box")
	var ball := round.balls[0]
	var ball_x := func() -> float: return ball.pos.x
	var met := []
	round.brick_hit.connect(func(b: Brick, _h: float, _c: Round.Cause) -> void: met.append([b, ball_x.call()]))
	var broken := []
	round.brick_broken.connect(func(b: Brick, _c: Round.Cause, _d: Vector2, _n: int) -> void: broken.append([b, ball_x.call()]))
	ball.put(Vector2(290, 250), Vector2.RIGHT)  # under the first two steps, at the third
	round.step(0.2, round.paddle.y)
	t.check(met == [[body, 352.0 - 6.0]] and ball.dir.x < 0.0, "a ball under the first two steps passes them and bounces off the third's face")
	ball.put(Vector2(290, 200), Vector2.RIGHT)  # at the first
	round.step(0.1, round.paddle.y)
	t.check(broken == [[body, 320.0 - 6.0]] and not round.board.holds(body) and round.board.squares.size() == 4,
			"its second hit, on the first step's face, breaks it, every square of it")


## A pattern that repeats (Board.repeat) goes on, for ever or to Board.length: copies of its last `repeat` columns are made
## off screen as it moves.
func _repeating() -> void:
	var board := _board({Vector2i(52, 1): 1, Vector2i(56, 1): 1, Vector2i(60, 1): 1})
	board.advance = _move(4, 1.0, 1.0)
	board.repeat = 4
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var b := round.board
	t.check(b.bricks.size() == 3, "an endless pattern starts with the bricks it was painted with")
	_run(round, 5.01)
	var row: Array[int] = []
	for x in b.bricks:
		row.append(x.at.x)
	row.sort()
	t.check(row == [32, 36, 40, 44, 48, 52, 56] and b.bricks.size() == 7,
			"after five steps of 4 the pattern reaches back to the wall, each copy made off screen before its step and counted %s" % [row])
	t.check(b.brick(Vector2i(56, 1)).hp == 1, "a copy is a brick like the one it copies")
	board.length = 68
	round = Round.new(board, stats, 1)
	_run(round, 5.01)
	row.clear()
	for x in round.board.bricks:
		row.append(x.at.x)
	row.sort()
	t.check(row == [32, 36, 40, 44] and round.board.bricks.size() == 4, "with Board.length the pattern ends: no copy is made at or past that column as painted %s" % [row])
	# With a boss at 76, copies go on at 64 and 68 and stop Board.MOAT columns short of it (none at 72).
	board.length = 76
	board.boss_hp = 10
	round = Round.new(board, stats, 1)
	_run(round, 5.01)
	var made := round.board.bricks.filter(func(x: Brick) -> bool: return x != round.boss)
	t.check(made.size() == 5, "copies stop at the moat before the boss and never write over it (%d)" % made.size())
	# Explosion (PROCS AND CHAINS): each level brick rolls to be explosive as it is made, the copies too, the boss
	# never; at a chance of 0 none is and no number is drawn.
	for chance: float in [1.0, 0.0]:
		stats.explosion_chance = chance
		round = Round.new(board, stats, 1)
		_run(round, 5.01)
		made = round.board.bricks.filter(func(x: Brick) -> bool: return x != round.boss)
		var fresh := RandomNumberGenerator.new()
		fresh.seed = 1
		var columns := {}
		for x: Brick in made:
			columns[x.at.x] = true
		t.check(columns.size() == 5 and made.filter(func(x: Brick) -> bool: return x.explosive).size() == (5 if chance > 0.0 else 0) and not round.boss.explosive
				and (chance > 0.0 or round.rng.state == fresh.state),
				"at a %d%% Explosion chance %s" % [chance * 100, "every level brick becomes an explosive brick, copies too, and the boss does not" if chance else "no brick is explosive and no number is drawn"])


# --- the boss ---------------------------------------------------------------------------------------------------

## Round, THE BOSS: one body of Board.boss_size() squares from Board.length, across every row; a blast
## hurts it once however many of its squares they cover; its death pays nothing and clears the level; it
## crosses the line like any level brick.
func _boss() -> void:
	var board := _board({FAR: SOLID, Vector2i(19, 3): SOLID})
	board.length = 20
	board.boss_hp = 10
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var boss := round.boss
	var squares := round.board.squares.keys().filter(func(s: Vector2i) -> bool: return round.board.squares[s] == boss)
	t.check(boss and boss.boss and boss.hp == 10 and squares.size() == 1024 and squares.min() == Vector2i(20, 0) and squares.max() == Vector2i(51, 31) and boss.rect() == Rect2(320, 0, 512, 512),
			"the boss is one body of boss_hp, 32 x 32 squares from column `length`, every row (%s .. %s)" % [squares.min(), squares.max()])
	round.blast(Vector2i(22, 3), 64.0, 2.0)
	t.check(boss.hp == 8, "a blast over many of its squares hurts it by its damage, once (%d)" % boss.hp)
	var coins := round.coins
	while boss.hp > 0:
		round.hit_brick(round.board.brick(Vector2i(20, 3)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.coins == coins and not round.board.bricks.has(boss) and round.board.squares.size() == 8,
			"its death takes all its squares and pays nothing, for its HP or its kill (%d)" % (round.coins - coins))
	round.step(0.01, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.tally.cleared and round.board.bricks.size() == 2,
			"killing it clears the level, with other bricks still standing")

	# Boss Rush: each ball hit on the boss adds boss_boost to that ball's boost, with no cap; a level brick's does not.
	board = _board({FAR: SOLID, Vector2i(10, 4): SOLID})
	board.length = 20
	board.boss_hp = SOLID
	round = Round.new(board, _sealed(board, {&"boss_boost": 10.0}), 1)
	var rushed := round.balls[0]
	rushed.put(Vector2(140, 288), Vector2.RIGHT)
	_run(round, 0.05)
	t.check(rushed.boost == 0.0 and rushed.dir.x < 0.0, "a ball's hit on a level brick leaves its speed alone")
	var boosts: Array[float] = []
	for i in 5:
		rushed.put(Vector2(300, 256), Vector2.RIGHT)
		_run(round, 0.05)
		boosts.append(rushed.boost)
	t.check(boosts == [10.0, 20.0, 30.0, 40.0, 50.0], "each hit on the boss adds boss_boost to the ball's speed, with no cap (%s)" % [boosts])

	board = _board({FAR: SOLID})
	board.advance = _move(1, 0.5, 0.5)
	board.length = 4
	board.boss_hp = 10
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-20.0, 16.0), Vector2.LEFT)  # in the lane, out of the boss's way, so its steps never wait
	_run(round, 1.01)
	t.check(round.over and round.reason == Round.End.LINE and not round.tally.cleared, "the boss crossing the loss line loses the round")

	# Its throws: every THROW_EVERY s, THROW_FAST s below THROW_RAGE of its HP, the pattern's next columns landed just
	# in front of the moat. Broken, they pay nothing, combos on. levels.gd checks them on the levels.
	board = _board({Vector2i(9, 0): 1})  # copied every 4 columns to 33, short of where the throws land
	board.advance = _move(1, 1000.0, 1000.0)  # a field that stands still while the check runs
	board.repeat = 4
	board.length = 40
	board.boss_hp = 30
	round = Round.new(board, _sealed(board, {&"ball_speed": 0.0, &"combo_rank": 1.0}), 1)
	var throws := []
	var catch := func(at: Array[Brick]) -> void:
		throws.append([snappedf(round.clock, 0.01), at.map(_cell)])
		for c in at:
			round.hit_brick(c, Round.Cause.BALL, Vector2.RIGHT, 100.0)
	round.thrown.connect(catch)
	_run(round, 20.01)
	round.boss.hp = 9
	_run(round, 30.02)
	var landed := [Vector2i(34, 0), Vector2i(35, 0)]
	t.check(throws == [[20.0, landed], [40.0, landed], [50.0, landed]] and round.coins == 0 and round.tally.broken == 6,
			"the boss throws every %d s, every %d s below a third of its HP, in front of the moat, and its throws pay nothing (%s)" % [Round.THROW_EVERY, Round.THROW_FAST, throws])
	# A ball's hit on it throws too, unless a hit threw less than THROW_COOLDOWN s before; a proc's hit throws nothing.
	throws.clear()
	round._throw_at = INF  # the timer out of the way
	round.stats.ball_speed = 100.0  # slow enough that a ball sent back from the boss stays clear of it between hits
	var hitter := round.balls[0]
	var hurt := true
	for wait: float in [0.0, 4.0, 1.5, 1.5]:
		_run(round, wait)
		var hp := round.boss.hp
		hitter.put(Vector2(630, 256), Vector2.RIGHT)
		_run(round, 0.2)
		hurt = hurt and round.boss.hp < hp
	_run(round, 6.0)
	round.blast(Vector2i(41, 3), 64.0)
	_run(round, 0.2)
	round.thrown.disconnect(catch)  # it holds the round: left connected, neither is ever freed
	var gap: float = throws[1][0] - throws[0][0] if throws.size() == 2 else 0.0
	t.check(hurt and throws.size() == 2 and gap >= Round.THROW_COOLDOWN and gap < Round.THROW_COOLDOWN + 1.0 and throws[0][1] == landed,
			"a ball's hit on the boss throws, one within %d s of that throw does not, nor does a blast (%s)" % [Round.THROW_COOLDOWN, throws])

	# The back wall rides on the boss's back once that is nearer than the grid's edge (back_wall). The boss spans every
	# row, so a ball meets its face at any height and nothing gets past it; its step waits for no ball (SLIDES).
	board = _board()
	board.advance = _move(1, 0.5, 0.5)
	board.length = 28
	board.boss_hp = 10
	round = Round.new(board, stats, 1)
	t.check(round.back_wall() == 960.0, "the back wall stays at the grid's edge while the boss's back is not nearer")
	_run(round, 1.01)
	var ball := round.balls[0]
	for y: float in [16.0, 256.0, 496.0]:
		ball.put(Vector2(300, y), Vector2.RIGHT)
		var hit := Collide.sweep(round, ball, 200.0)
		t.check(round.back_wall() == 928.0 and hit and hit.normal == Vector2.LEFT and is_equal_approx(hit.point.x, 416.0 - ball.size * 0.5),
				"two steps on, it stands on the boss's back, and a ball at y %d meets the boss's face (%s)" % [y, round.back_wall()])
	ball.put(Vector2(410, 256), Vector2.LEFT)
	_run(round, 0.6)
	t.check(round.back_wall() == 912.0 and not Collide.overlap(round.boss.place(round.clock), ball.rect()),
			"a step moves the boss on with a ball in its way, never over it (%s)" % round.back_wall())


## The Return Lane (docs/design/physics.md): with k copies a ball heading for the paddle past its edge goes at most
## RETURN_CAPS[k - 1] of base speed, stepping down at the edge; a ball heading away goes at full speed.
func _return_lane() -> void:
	for k in 4:
		var round := Round.new(_board({FAR: SOLID}), _stats({&"ball_speed": 1000.0, &"base_speed": 500.0, &"return_lane": k}), 1)
		var ball := round.balls[0]
		var edge := round.return_edge()
		var cap := 1000.0 if k == 0 else 500.0 * Round.RETURN_CAPS[k - 1]
		ball.put(Vector2(edge + 5.0, 256.0), Vector2.LEFT)
		round.step(TICK, round.paddle.y)
		t.check(is_equal_approx(edge, 102.0) and absf(ball.pos.x - (edge - (TICK - 5.0 / 1000.0) * cap)) < NEAR,
				"with %d Return Lane copies an inbound ball crossing the edge goes on at %d units a second from it" % [k, cap])
		ball.put(Vector2(edge - 30.0, 256.0), Vector2.RIGHT)
		round.step(TICK, round.paddle.y)
		t.check(absf(ball.pos.x - (edge - 30.0 + 1000.0 * TICK)) < NEAR, "with %d copies a ball heading away from the paddle in the lane is not slowed" % k)
	var slow := Round.new(_board({FAR: SOLID}), _stats({&"ball_speed": 400.0, &"base_speed": 500.0, &"return_lane": 1.0}), 1)
	slow.balls[0].put(Vector2(0.0, 256.0), Vector2.LEFT)
	t.check(slow.speed_of(slow.balls[0]) == 400.0, "the cap never speeds a ball up")


## The Shield (docs/design/physics.md): its layers stand behind the paddle; the face one sends back a ball the
## paddle missed and breaks, the layer behind it is the face then, and the next grows back after shield_recharge.
## A ball it sent back passes through the paddle from behind.
func _shield() -> void:
	t.check(Round.new(_board({FAR: SOLID}), _stats({&"shield": 5.0}), 1).shield == Round.SHIELD_LAYERS, "the Shield has at most 3 layers, all up as a round starts")
	var round := Round.new(_board({FAR: SOLID}), _stats({&"shield": 2.0, &"shield_recharge": 0.5}), 1)
	var ball := round.balls[0]
	var hits: Array[Hit] = []
	var grew := [0]
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
	round.shield_grew.connect(func() -> void: grew[0] += 1)
	var back := round.paddle.x - round.paddle.thickness
	t.check(round.shield == 2 and round.shield_face(1) == back - 3.0 and round.shield_face(0) == back - 7.5, "two layers: the face 3 units behind the paddle, the next 4.5 behind it")
	ball.put(Vector2(0.0, 30.0), Vector2.LEFT)
	_run(round, 0.2)
	t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.SHIELD and hits[0].normal == Vector2.RIGHT and is_equal_approx(hits[0].point.x, back - 3.0 + 6.0)
			and ball.dir.x > 0.0 and round.shield == 1, "a ball the paddle misses bounces off the Shield's face and breaks that layer")
	ball.put(Vector2(0.0, 30.0), Vector2.LEFT)
	_run(round, 0.2)
	t.check(hits.size() == 2 and is_equal_approx(hits[1].point.x, back - 7.5 + 6.0) and round.shield == 0 and grew[0] == 0, "the layer behind is the face then")
	_run(round, 0.2)
	t.check(round.shield == 1 and grew[0] == 1 and round.shield_charge < 0.1, "a broken layer grows back after shield_recharge, one at a time")
	ball.put(Vector2(back - 8.0, round.paddle.y), Vector2.RIGHT)
	_run(round, 0.1)
	t.check(hits.size() == 2 and ball.pos.x > round.paddle.x, "a ball moving right passes through the paddle from behind")
	ball.put(Vector2(back - 20.0, 30.0), Vector2.LEFT)
	_run(round, 0.1)
	t.check(round.balls.is_empty() and round.shield == 1, "a ball already past the Shield's face goes on out")


# --- Arena Size -------------------------------------------------------------------------------------------------

## Round, BUILDING, and Board.grow: stats.arena_rows more rows, so more columns, the painted bricks tiled down into
## them, the boss across every row; the loss line stays inside the grid however wide the lane gets.
func _arena() -> void:
	var board := _board({Vector2i(31, 0): 1}, 12)
	for y in 6:
		board.put(Brick.new(1), Board.square(Vector2i(30, y)))
	board.length = 50
	board.boss_hp = 10
	var stats := _stats({&"arena_rows": 8.0})
	var round := Round.new(board, stats, 1)
	var b := round.board
	t.check(board.rows == 12 and b.rows == 20 and b.cols == 75, "8 rows of Arena Size make a 12-row level 75 x 20, and leave the level's own board alone")
	var count := func(x: int) -> int: return b.bricks.filter(func(c: Brick) -> bool: return c.at.x == x).size()
	t.check(count.call(30) == 10 and count.call(31) == 2 and b.brick(Vector2i(31, 6)) != null,
			"the pattern tiles down: a full column holds 10 bricks, not 6, and a lone brick repeats 6 brick rows down")
	t.check(b.length == 80 and b.boss_size() == Vector2i(40, 40) and b.brick(Vector2i(80, 9)) == round.boss and b.brick(Vector2i(119, 0)) == round.boss,
			"the boss starts the 30 columns added further on, as far past the back wall, and spans every row")
	t.check(Round.loss_line(Board.new(20), stats) == 32.0 and Round.loss_line(Board.new(32), stats) == Board.BRICK.x,
			"the loss line is one column into the grid at least, on 32 rows where the lane would put it off the grid")
