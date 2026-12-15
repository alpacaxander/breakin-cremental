extends RefCounted
## The rules lane's case: src/sim/, on boards built by hand. It reads no level file, no save and
## no autoload's state, so it passes while the lanes beside it are still stubs.

const TICK := 1.0 / 120.0
## Units. Positions are 32-bit floats, so "the same place" is within this.
const NEAR := 0.01
## A brick the ball cannot break, so a round with one on the board never counts as cleared.
const SOLID := 1000000
const FAR := Vector2i(59, 0)
## The numbers the checks are written against: data/balance.tres as it was when they were written. A copy, so
## that tuning that file moves no check here. _shipped() is the one check that reads the file itself.
const NUMBERS := {
	&"paddle_speed": 360.0, &"paddle_size": 96.0, &"ball_speed": 560.0, &"spare_ball": 0.0, &"combo_rank": 0.0,
	&"ball_size": 12.0, &"launch_gap": 48.0, &"min_angle_vertical": 20.0, &"min_angle_horizontal": 8.0, &"boost_cap": 3.0,
	&"paddle_thickness": 12.0, &"paddle_inset": 24.0, &"paddle_max_angle": 60.0,
	&"combo_window": 1.6, &"combo_window_per_rank": 0.5, &"combo_breaks_per_step": 4, &"combo_window_shrink": 0.9, &"combo_window_min": 0.5,
	&"coins_per_brick": 1.0, &"launch_sway": 2.0,
	&"multiball_gap": 0.15, &"explosion_damage": 1.0,
}

var t: Node


func run(p_t: Node) -> void:
	t = p_t
	_shipped()
	_build()
	_speed()
	_paddle()
	_angles()
	_tunnelling()
	_fuzz()
	_wedge()
	_tick_rates()
	_determinism()
	_brick_hits()
	_blasts()
	_rear_paddle()
	_moving()
	_moving_groups()
	_knockback()
	_repeating()
	_balls()
	_combo()
	_coins()
	_ends()
	_boss()
	_timing()
	_launch()
	_multiball()
	_pierce()
	_catch()


## Round.hold and Round.launch: the ball rides on the paddle and nothing else moves, then leaves within
## LAUNCH_ANGLE of level (further with the Guide), the same way for the same seed; and the Guide's line.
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
	var aim := func(guide: float, sway: float) -> float:
		var r := Round.new(_board(), _stats({&"guide": guide}), 1)
		r.hold()
		r.sway = sway
		return rad_to_deg(r.launch_dir().angle())
	t.check(is_equal_approx(aim.call(0.0, 0.5), 45.0) and is_equal_approx(aim.call(0.0, 1.5), -45.0)
			and is_equal_approx(aim.call(1.0, 0.5), 90.0 - stats.min_angle_vertical) and is_equal_approx(aim.call(0.0, 0.0), stats.min_angle_horizontal)
			and is_zero_approx(aim.call(1.0, 0.0)) and is_equal_approx(aim.call(1.0, 0.05), 70.0 * sin(TAU * 0.025)),
			"the aim sways to 45 degrees either way, to the steepest legal angle with the Guide, and skips the minimum angle at level only without it")
	round = Round.new(_board({FAR: 1}), stats, 1)  # a brick, so the round does not end on its first step
	round.hold()
	round.sway = 0.5
	var down := round.launch_dir()
	round.step(1.0, round.paddle.y)
	t.check(down.y > 0.0 and round.launch_dir().y < 0.0 and round.held, "holding the ball sways its aim")
	var length := func(points: PackedVector2Array) -> float:
		var sum := 0.0
		for i in points.size() - 1:
			sum += points[i].distance_to(points[i + 1])
		return sum
	var guided := func(guide: float, bounces: float) -> PackedVector2Array:
		var r := Round.new(_board(), _stats({&"guide": guide, &"guide_bounces": bounces}), 1)
		r.hold()
		r.sway = 0.4
		return r.guide()
	t.check(guided.call(0.0, 1.0).is_empty(), "no Guide, no line")
	var short: PackedVector2Array = guided.call(100.0, 0.0)
	t.check(short.size() == 2 and is_equal_approx(length.call(short), 100.0), "a short Guide is a straight line its length long")
	var one: PackedVector2Array = guided.call(5000.0, 0.0)
	var many: PackedVector2Array = guided.call(5000.0, 1.0)
	t.check(one.size() == 2 and length.call(one) < 5000.0 and many.size() > 3 and many[1].is_equal_approx(one[1]) and length.call(many) <= 5000.001,
			"without Guide Bounces the line ends at the first contact; with it, it bounces on, no longer than the Guide")


## Multiball: the first launch is followed by int(stats.multiball) more balls, multiball_gap s apart, each from
## where the first left and the same way, announced by ball_added.
func _multiball() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"multiball": 2.0, &"guide": 100.0})  # the Guide: a launch may be flat
	var round := Round.new(board, stats, 3)
	round.hold()
	round.sway = 0.0  # mid-swing: dead level
	var from := round.waiting.pos
	var dir := round.launch_dir()
	t.check(dir == Vector2.RIGHT, "with the Guide the launch can be dead level")
	round.launch()
	var added := []
	var steps := [0]
	round.ball_added.connect(func(b: Ball) -> void: added.append([steps[0], b.pos, b.dir, b.boost]))
	for i in 60:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	t.check(added == [[18, from, dir, 1.0], [36, from, dir, 1.0]] and round.balls.size() == 3,
			"two more balls follow the first, 0.15 s apart, from where it left and the same way, flat too (%s)" % [added])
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


# --- helpers ---------------------------------------------------------------------------------------------------

## NUMBERS as a stats snapshot a check may change, with `stats` set on top: {&"pierce": 2.0}.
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
		b.bricks[cell] = Brick.new(bricks[cell])
	return b


func _run(round: Round, seconds: float, dt := TICK) -> void:
	for i in roundi(seconds / dt):
		round.step(dt, round.paddle.y)


## A direction's angle from level, in degrees: 0 to 90.
func _angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(absf(dir.y), absf(dir.x)))


## Everything a round emits from now on, as text, in order.
func _events(round: Round) -> Array[String]:
	var log: Array[String] = []
	round.brick_hit.connect(func(cell: Vector2i, hp: int, cause: Round.Cause) -> void: log.append("hit %s %d %d" % [cell, hp, cause]))
	round.brick_broken.connect(func(cell: Vector2i, brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void: log.append("broke %s %d %s %d" % [cell, cause, var_to_str(dir), coins]))
	round.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void: log.append("bounce %d %d %s %s" % [ball.id, hit.surface, var_to_str(hit.point), var_to_str(ball.dir)]))
	round.ball_added.connect(func(ball: Ball) -> void: log.append("added %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.ball_lost.connect(func(ball: Ball) -> void: log.append("lost %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.exploded.connect(func(pos: Vector2, reach: float, cells: Array[Vector2i]) -> void: log.append("exploded %s %s %d" % [pos, reach, cells.size()]))
	round.combo_changed.connect(func(count: int, multiplier: int) -> void: log.append("combo %d %d" % [count, multiplier]))
	round.ended.connect(func(reason: Round.End) -> void: log.append("ended %d" % reason))
	return log


## Steps a one-ball round for `seconds` and returns the most any step's path differed from speed x time, in
## units. The path runs through every point the ball bounced at. A step in which the boost changed is skipped.
func _speed_error(round: Round, seconds: float, dt: float) -> float:
	var ball := round.balls[0]
	var path: Array[Vector2] = []
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: path.append(hit.point))
	round.brick_hit.connect(func(_c: Vector2i, _hp: int, _cause: Round.Cause) -> void: path.append(ball.pos))
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: path.append(ball.pos))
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
	t.check(s.boost_cap >= 1.0, "a boost never slows a ball")
	t.check(Board.new().lane() - s.paddle_inset - s.paddle_thickness >= s.ball_size, "on a 16-row board a ball fits between the paddle's face and the grid")
	t.check(s.launch_gap >= 0.0 and s.paddle_inset >= 0.0 and s.paddle_size > 0.0 and s.ball_speed > 0.0 and s.combo_breaks_per_step >= 1 and s.launch_sway > 0.0, "the ball starts in front of the paddle and moves, and its aim sways")


# --- building and the first step -------------------------------------------------------------------------------

func _build() -> void:
	var board := _board({FAR: SOLID})
	var stats := _stats()
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	t.check(round.paddle.x == -22.0 and round.paddle.y == 256.0 and round.paddle.length == 96.0 and round.paddle.thickness == 12.0,
			"the paddle starts centred, its face 36 units in from the open side")
	t.check(round.balls.size() == 1 and ball.id == 0 and ball.pos == Vector2(32, 256) and ball.dir == Vector2.LEFT and ball.boost == 1.0 and ball.size == 12.0,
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
		t.check(round.balls[0].boost == 1.0, "nothing but a boost changes a ball's speed")

	# Boosted: set_boost stops at the cap, and a boosted ball covers its boosted speed x time.
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	round.set_boost(ball, 9.0)
	ball.put(Vector2(300, 200), Vector2(0.8, 0.6))
	t.check(ball.boost == stats.boost_cap, "a boost stops at the cap")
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
			round.set_boost(ball, 2.0)
			var hits: Array[Hit] = []
			round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
			_run(round, 0.05)
			t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].normal == Vector2.RIGHT and hits[0].point.distance_to(land) < NEAR,
					"a ball aimed %.2f of the way along the paddle lands there" % where)
			t.check(ball.boost == 1.0, "touching the paddle ends a boost")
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
	round.brick_hit.connect(func(_c: Vector2i, _hp: int, _cause: Round.Cause) -> void: balls.map(look))
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: balls.map(look))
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
				board.bricks[Vector2i(column, row)] = Brick.new([1, 1, 2, 3, SOLID][rng.randi() % 5])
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
	round.brick_hit.connect(func(_c: Vector2i, _hp: int, _cause: Round.Cause) -> void: follow.call())
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: follow.call())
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
	var first := board.cell_at(square.position)
	var last := board.cell_at(square.end)
	for column in range(first.x, last.x + 1):
		for row in range(first.y, last.y + 1):
			var brick: Brick = board.bricks.get(Vector2i(column, row))
			if brick:
				return "into the brick %s at %s" % [Vector2i(column, row), point]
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
	round.brick_broken.connect(func(c: Vector2i, brick: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void:
		gone_when_told[0] = live.brick(c) == null and brick.hp == 0)
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	for hp_left: int in [2, 1, 0]:
		log.clear()
		ball.put(Vector2(264, 215), coming)
		_run(round, 0.2)
		t.check(ball.dir == Vector2(-coming.x, coming.y), "a hit on a brick's side face turns the ball back and leaves its up and down alone")
		if hp_left > 0:
			t.check(log == ["hit (20, 3) %d 0" % hp_left] and round.board.brick(cell).hp == hp_left, "a hit takes 1 HP and says what is left (%d)" % hp_left)
		else:
			t.check(log.size() == 1 and log[0].begins_with("broke (20, 3) 0 %s 1" % var_to_str(coming)), "the last hit breaks the brick and passes on the ball's direction of travel")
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
		return round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).hp == 4)
	# reach in units: [columns hit to each side, brick rows hit above and below]
	var reaches := {64.0: [4, 1], 96.0: [6, 2], 128.0: [8, 2], 63.0: [4, 1], 65.0: [5, 2]}
	for reach: float in reaches:
		var round := Round.new(full, _stats(), 1)
		var told := []
		var live := round.board
		round.exploded.connect(func(pos: Vector2, r: float, cells: Array[Vector2i]) -> void:
			told.append([pos, r, cells.duplicate(), cells.all(func(c: Vector2i) -> bool: return live.brick(c).hp == 5)]))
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


## The Rear Paddle's boost (Round, ONE BOUNCE): the back wall facing the paddle adds stats.rear_paddle, and the ball
## loses it when it touches the paddle or is caught (CATCH).
func _rear_paddle() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"rear_paddle": 0.4, &"catch": 1.0})
	for catching: bool in [false, true]:
		var round := Round.new(board, stats, 1)
		var ball := round.balls[0]
		ball.put(Vector2(1000, 256), Vector2(0.8, 0.6))
		_run(round, 0.05)
		t.check(ball.dir.x < 0.0 and is_equal_approx(ball.boost, 1.4), "the Rear Paddle adds its 0.4 (%f)" % ball.boost)
		round.catching = catching
		ball.put(Vector2(round.paddle.x + 40.0, round.paddle.y), Vector2.LEFT)
		_run(round, 0.2)
		t.check(round.caught_balls.has(ball) == catching and ball.boost == 1.0,
				"%s, the ball loses the Rear Paddle's boost (%f)" % ["caught" if catching else "off the paddle", ball.boost])


# --- several balls ---------------------------------------------------------------------------------------------

func _balls() -> void:
	var board := _board({FAR: SOLID})
	var round := Round.new(board, _stats(), 1)
	var log := _events(round)
	var second := round.add_ball(Vector2(0, 100), Vector2(-0.8, 0.6), 9.0)
	t.check(second.id == 1 and round.balls == [round.balls[0], second] and second.boost == round.stats.boost_cap and second.size == 12.0 and log == ["added 1 %s" % var_to_str(Vector2(0, 100))],
			"add_ball makes the next ball, keeps its boost under the cap and says so once")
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
			round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)

	var round := Round.new(board, _stats(), 1)
	var log := _events(round)
	break_next.call(round, 9)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and not log.any(func(line: String) -> bool: return line.begins_with("combo")),
			"at combo rank 0 there is no combo")
	t.check(round.coins == 9 and round.tally.combos.is_empty() and round.tally.best_combo == 0, "with combos off every brick pays once")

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
	t.check(round.combo.multiplier == 2 and is_equal_approx(round.combo.window, stats.combo_window * stats.combo_window_shrink) and log[0] == "combo 4 2" and log[1].ends_with(" 5"),
			"the break that raises the multiplier pays the rise on the whole combo (4 + 4 - 3), and the window shrinks")
	break_next.call(round, 4)
	t.check(round.combo.multiplier == 3 and is_equal_approx(round.combo.window, stats.combo_window * stats.combo_window_shrink ** 2) and round.coins == 8 * 3, "multiplier and window follow balance.tres, and the combo pays its 8 bricks x3")
	break_next.call(round, 1)
	_run(round, 1.0)
	t.check(is_equal_approx(round.combo.time_left, round.combo.window - 1.0) and round.combo.count == 9, "the window counts down while nothing breaks")
	log.clear()
	_run(round, 1.5)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and round.combo.time_left == 0.0 and log == ["combo 0 1"], "when the window runs out the combo resets, once")
	t.check(round.tally.best_combo == 9, "the tally keeps the best combo")
	break_next.call(round, 1)
	t.check(round.combo.count == 1 and round.combo.multiplier == 1 and round.coins == 28, "after a reset the next combo starts from 1")
	var first: Tally.Run = round.tally.combos[0] if round.tally.combos else null
	t.check(round.tally.combos.size() == 2 and first.count == 9 and first.multiplier == 3 and first.worth == 9, "the tally lists each combo: its count, multiplier and the worth of its level bricks")
	var combo := Combo.new()
	for i in 200:
		combo.add(stats)
	t.check(combo.multiplier == 51 and combo.window == stats.combo_window_min and combo.time_left == stats.combo_window_min, "the window never shrinks below combo_window_min")

	round = Round.new(board, _stats({&"combo_rank": 3}), 1)
	break_next.call(round, 1)
	t.check(is_equal_approx(round.combo.window, round.stats.combo_window + 2.0 * round.stats.combo_window_per_rank), "each combo rank above 1 widens the window")

	# Combo Reach: 1% of the paddle (Paddle Size included) per point of combo per copy, not compounding, no cap of
	# its own, at most twice the board's height, and back to its length when the combo ends.
	stats = _stats({&"combo_rank": 1, &"combo_reach": 0.03, &"paddle_size": 96.0 * 1.4, &"ball_speed": 1.0})
	round = Round.new(board, stats, 1)
	break_next.call(round, 20)
	round.move_paddle(0.0, round.paddle.y)  # the paddle takes its length in step 1
	t.check(is_equal_approx(round.paddle.length, stats.paddle_size * 1.6), "3 copies of Combo Reach at combo 20 make the paddle 160%% of its size (is %s)" % round.paddle.length)
	_run(round, 2.0)
	round.move_paddle(0.0, round.paddle.y)
	t.check(round.combo.count == 0 and round.paddle.length == stats.paddle_size, "when the combo ends the paddle is back to its size")
	stats.combo_reach = 1.0
	break_next.call(round, 10)
	round.move_paddle(0.0, round.paddle.y)
	t.check(round.paddle.length == board.size().y * 2.0, "past twice the board's height the paddle stops growing: it covers the lane")


# --- the tally and coins ---------------------------------------------------------------------------------------

func _coins() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 0): 1, Vector2i(11, 0): 2, Vector2i(12, 0): 1, Vector2i(20, 0): 1})
	var stats := _stats()
	var round := Round.new(board, stats, 1)
	var paid: Array[int] = []
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	var after: Array[int] = []
	for cell: Vector2i in [Vector2i(10, 0), Vector2i(11, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(20, 0)]:
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		after.append(round.coins)
	t.check(round.tally.broken == 4 and round.tally.combos.is_empty() and round.tally.dents == 1,
			"the tally counts the bricks broken and the hit that left the 2 HP brick standing")
	t.check(paid == [1, 1, 1, 1] and after == [1, 2, 3, 4, 5] and round.coins == 5 and Coins.total(round.tally, stats) == 5,
			"a hit that breaks nothing scores 1 at once and a break 1, so a 2 HP brick scores 2 (%s)" % [after])

	var tally := Tally.new()
	tally.broken = 6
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
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	for column in range(20, 26):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.tally.broken == 6 and paid == [1, 1, 1, 5, 2, 2] and round.coins == 12,
			"the break that raises the combo to x2 pays itself x2 and the rise on the three before it, and all six are paid x2")

	# A hit that breaks nothing scores 1 and grows the combo as a break does.
	board = _board({FAR: SOLID, Vector2i(20, 6): 1, Vector2i(21, 6): 1, Vector2i(22, 6): 1, Vector2i(23, 6): 1, Vector2i(30, 6): 3})
	round = Round.new(board, _stats({&"combo_rank": 1}), 1)
	round.hit_brick(Vector2i(30, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.coins == 1 and round.combo.count == 1 and round.combo.time_left == round.stats.combo_window and round.tally.combos.size() == 1,
			"a hit with no combo running scores 1 and starts one with the full window")
	for column in range(20, 22):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(Vector2i(30, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 4 and round.combo.multiplier == 2 and round.coins == 4 * 2,
			"a hit during a combo grows it as a break does: the one that takes it to x2 pays itself and the three points before it x2 (%d)" % round.coins)
	for column in range(22, 24):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 6 and round.tally.dents == 2 and round.tally.combos.size() == 1 and round.tally.combos[0].count == 6 and round.tally.combos[0].worth == 6 and round.coins == 6 * 2,
			"the tally's combo has the two hits and four breaks, and pays all six points x2 (%d)" % round.coins)

	# A clear pays the bricks and nothing more: no end-of-round bonuses.
	round = Round.new(_board({Vector2i(20, 6): 1}), _stats(), 1)
	round.hit_brick(Vector2i(20, 6), Round.Cause.BALL, Vector2.RIGHT)
	round.step(0.01, round.paddle.y)  # short of the paddle
	t.check(round.reason == Round.End.CLEARED and round.tally.cleared and round.tally.score == 1 and round.coins == 1,
			"a clear with every brick broken and time left pays its one brick only (%d)" % round.coins)

# --- how a round ends ------------------------------------------------------------------------------------------

func _ends() -> void:
	# The loss line is on the first column boundary 64 units right of the paddle's face (-22): x 48. A brick in column 3
	# (x 48) touches it, one in column 2 (x 32) is past it. The far brick is in no group and stands still.
	var board := _board({FAR: SOLID, Vector2i(4, 7): 1})
	board.moves = [_move(1, 0.5, 0.5)]
	board.brick(Vector2i(4, 7)).group = 0
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	t.check(Round.loss_line(board, stats) == 48.0 and round.line_gap() == 16.0, "the loss line is on the column boundary 64 to 80 units right of the paddle's face, and line_gap measures to the nearest level brick")
	var log := _events(round)
	_run(round, 0.51)
	t.check(not round.over and round.line_gap() == 0.0, "a brick that steps onto the line, its face touching it, ends nothing")
	_run(round, 0.5)
	t.check(round.over and round.reason == Round.End.LINE and round.line_gap() < 0.0 and log.count("ended %d" % Round.End.LINE) == 1,
			"the round ends on the next step, which carries the brick past the loss line")
	var still := Round.new(_board({FAR: SOLID, Vector2i(0, 3): 1}), stats, 1)
	_run(still, 1.0)
	t.check(not still.over, "a brick that starts past the line on a level that stands still ends nothing: only moving there does")
	var at := round.balls[0].pos
	log.clear()
	_run(round, 1.0)
	t.check(round.balls[0].pos == at and log.is_empty(), "after the end a step does nothing and `ended` is not sent again")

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
	t.check(round.coins == 1, "a round pays for what it broke when it ends")

	# Cleared wins over the last ball lost, and the line over a lost ball.
	stats = _stats()
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.hit_brick(Vector2i(20, 3), Round.Cause.BALL, Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(round.reason == Round.End.CLEARED and round.balls.is_empty(), "a round that is cleared as its last ball goes is cleared")
	board = _board({FAR: SOLID, Vector2i(3, 7): 1})
	board.moves = [_move(1, 0.05, 1.0)]
	board.brick(Vector2i(3, 7)).group = 0
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.step(0.1, round.paddle.y)
	t.check(round.reason == Round.End.LINE and round.balls.is_empty(), "a round whose last ball goes as a brick crosses the line ends on the line")


# --- how long a round takes ------------------------------------------------------------------------------------

## Level 3 as docs/design/levels.md drew it on 18 rows (67 columns now, ticket 052), a solid wall with a tunnel, 256 bricks.
func _tunnel_board() -> Board:
	var board := Board.new(18)
	for column in range(32, 64):
		for row in 9:
			if row != 4:
				board.bricks[Vector2i(column, row)] = Brick.new(4 if column == 32 or row == 3 or row == 5 else 1)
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
		round.brick_broken.connect(func(_cell: Vector2i, brick: Brick, _cause: Round.Cause, _dir: Vector2, _coins: int) -> void: counts[0] += 0 if brick.boss else 1)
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


## A moving level (Board.moves) of one group: its bricks step one column toward the paddle and those off the grid come
## into view.
func _moving() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 1): 1, Vector2i(60, 1): 1, Vector2i(20, 5): 1, Vector2i(30, 3): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in board.bricks:
		board.bricks[cell].group = 0
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], columns: int) -> void: heard.append([cells, columns]))
	_run(round, 0.99)
	t.check(heard.is_empty() and round.board.brick(Vector2i(10, 1)) != null, "a moving level stands still until its time")
	_run(round, 0.02)
	var b := round.board
	t.check(heard.size() == 1 and b.brick(Vector2i(9, 1)) != null and b.brick(Vector2i(19, 5)) != null and b.brick(Vector2i(58, 0)) != null,
			"after `first` s every level brick is one column nearer the paddle")
	t.check(b.brick(Vector2i(59, 1)) != null and b.has_cell(Vector2i(59, 1)), "a brick waiting right of the grid comes into view")
	t.check(Vector2i(59, 1) in heard[0][0] and Vector2i(9, 1) in heard[0][0] and heard[0][1] == 1 and round.next_shift() > round.clock,
			"shifted says where every moved brick now is and by how many columns, and next_shift is the next move")
	_run(round, 2.0)
	t.check(heard.size() == 3 and b.brick(Vector2i(57, 1)) != null and b.brick(Vector2i(7, 1)) != null, "it moves again every `every` s")


## A LevelMove: `by` columns at `first` s and every `every` s after.
func _move(by: int, first: float, every: float) -> LevelMove:
	var move := LevelMove.new()
	move.by = by
	move.first = first
	move.every = every
	return move


## A moving level of two groups and a brick that stands still: each group steps its own columns on its own clock.
func _moving_groups() -> void:
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(30, 3): 1})
	board.moves = [_move(4, 1.0, 2.0), _move(1, 2.0, 2.0)]
	board.brick(Vector2i(20, 1)).group = 0
	board.brick(Vector2i(30, 3)).group = 1
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], columns: int) -> void: heard.append([cells, columns]))
	t.check(round.next_shift() == 1.0 and round.next_shift(0) == 1.0 and round.next_shift(1) == 2.0 and round.next_shift(2) == INF,
			"next_shift gives the soonest group's step, or one group's, and INF for a group there is not")
	_run(round, 1.01)
	var b := round.board
	t.check(b.brick(Vector2i(16, 1)) != null and b.brick(Vector2i(30, 3)) != null and b.brick(FAR) != null and heard.size() == 1 and heard[0][1] == 4,
			"at its `first` s a group steps `by` columns and says so, while another group and a brick in none stay")
	_run(round, 1.0)
	t.check(b.brick(Vector2i(29, 3)) != null and b.brick(Vector2i(16, 1)) != null and heard.size() == 2 and heard[1][1] == 1, "the other group steps on its own clock")
	t.check(round.moved == ([4, 1] as Array[int]), "moved counts the columns each group has stepped")
	_run(round, 1.0)
	t.check(b.brick(Vector2i(12, 1)) != null and b.brick(Vector2i(29, 3)) != null, "and the first steps again `every` s after its first")
	var jam := _board({FAR: SOLID, Vector2i(10, 1): 1, Vector2i(14, 1): 1})
	jam.moves = [_move(4, 9.0, 9.0), _move(4, 1.0, 2.0)]
	jam.brick(Vector2i(10, 1)).group = 0
	jam.brick(Vector2i(14, 1)).group = 1
	var queued := Round.new(jam, stats, 1)
	_run(queued, 1.51)
	t.check(queued.board.brick(Vector2i(10, 1)).group == 0 and queued.board.brick(Vector2i(14, 1)).group == 1 and queued.next_shift(1) < queued.clock,
			"a group waits while one of its bricks would land on another group's brick")
	# A ball that never leaves the way (still) holds a step only
	# ADVANCE_WAIT s; then the group goes and carries it.
	var stuck := _board({FAR: SOLID, Vector2i(20, 1): 1})
	stuck.moves = [_move(1, 1.0, 1.0)]
	stuck.brick(Vector2i(20, 1)).group = 0
	var still := _sealed(stuck)
	still.ball_speed = 0.0
	var waited := Round.new(stuck, still, 1)
	waited.balls[0].put(Vector2(310, 64), Vector2.RIGHT)  # in front of (20, 1), in its way
	_run(waited, 1.0 + Round.ADVANCE_WAIT - 0.1)
	t.check(waited.board.brick(Vector2i(20, 1)) != null, "a step waits for a ball in its way")
	_run(waited, 0.2)
	t.check(waited.board.brick(Vector2i(19, 1)) != null and waited.balls[0].pos == Vector2(294, 64),
			"but only ADVANCE_WAIT s: then it goes, carrying the ball its step")


## Round.knock_back (KNOCKBACK): at the step's end every moving group goes back its columns, carrying a ball in the
## way, and the advance pauses; two in a step add up.
func _knockback() -> void:
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(30, 3): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in [Vector2i(20, 1), Vector2i(30, 3)]:
		board.brick(cell).group = 0
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	round.balls[0].put(Vector2(344, 96), Vector2.RIGHT)  # in the gap right of (20, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], columns: int) -> void: heard.append([cells, columns]))
	round.knock_back(3, 2.0)
	t.check(round.board.brick(Vector2i(20, 1)) != null and heard.is_empty(), "the push waits for the step's end")
	_run(round, TICK)
	var b := round.board
	t.check(b.brick(Vector2i(23, 1)) != null and b.brick(Vector2i(33, 3)) != null and b.brick(Vector2i(20, 1)) == null and b.brick(FAR) != null,
			"a knockback pushes every moving brick back its columns, and a brick in no group stays")
	t.check(heard.size() == 1 and heard[0][1] == -3 and Vector2i(23, 1) in heard[0][0] and round.moved == ([-3] as Array[int]),
			"shifted says where they are, with -3 columns; moved goes back with them")
	t.check(round.balls[0].pos == Vector2(392, 96), "a ball in the way is carried back with the field")
	t.check(is_equal_approx(round.next_shift(0), 3.0), "the next step is put off by the pause")
	_run(round, 2.8)
	t.check(b.brick(Vector2i(23, 1)) != null, "the field stands still through the pause")
	_run(round, 0.3)
	t.check(b.brick(Vector2i(22, 1)) != null, "and steps again after it")
	var due := round.next_shift(0)
	round.knock_back(3, 2.0)
	round.knock_back(3, 1.0)
	_run(round, TICK)
	t.check(b.brick(Vector2i(28, 1)) != null and is_equal_approx(round.next_shift(0), due + 3.0), "two knockbacks in a step add their columns and their pauses")


## A pattern that repeats (Board.repeat) goes on, for ever or to Board.length: copies of its last `repeat` columns are made
## off screen as it moves.
func _repeating() -> void:
	var board := _board({Vector2i(52, 1): 1, Vector2i(56, 1): 1, Vector2i(60, 1): 1})
	board.moves = [_move(4, 1.0, 1.0)]
	board.repeat = 4
	for cell in board.bricks:
		board.bricks[cell].group = 0
	var stats := _sealed(board)
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var b := round.board
	t.check(b.bricks.size() == 3, "an endless pattern starts with the bricks it was painted with")
	_run(round, 5.01)
	var row: Array[int] = []
	for cell in b.bricks:
		row.append(cell.x)
	row.sort()
	t.check(row == [32, 36, 40, 44, 48, 52, 56, 60] and b.bricks.size() == 8,
			"after five steps of 4 the pattern reaches back to the wall with a copy waiting off screen, each counted %s" % [row])
	t.check(b.brick(Vector2i(56, 1)).group == 0 and b.brick(Vector2i(56, 1)).hp == 1, "a copy is a brick like the one it copies, in its group")
	board.length = 68
	round = Round.new(board, stats, 1)
	_run(round, 5.01)
	row.clear()
	for cell in round.board.bricks:
		row.append(cell.x)
	row.sort()
	t.check(row == [32, 36, 40, 44] and round.board.bricks.size() == 4, "with Board.length the pattern ends: no copy is made at or past that column as painted %s" % [row])
	# With a boss at 76, copies go on at 64 and 68 and stop Board.MOAT columns short of it (none at 72).
	board.length = 76
	board.boss_hp = 10
	round = Round.new(board, stats, 1)
	_run(round, 5.01)
	var made := round.board.bricks.values().filter(func(x: Brick) -> bool: return x != round.boss)
	t.check(made.size() == 5, "copies stop at the moat before the boss and never write over it (%d)" % made.size())


## Pierce (Round, PIERCE): a ball goes through level bricks whose hp its pierce left covers, spending it, and the
## paddle fills it again.
func _pierce() -> void:
	# Along brick row 3: a 2 HP brick, a 1 HP one, then a 2 HP one, in one step. Pierce 3 covers the first two.
	var board := _board({FAR: SOLID, Vector2i(20, 3): 2, Vector2i(22, 3): 1, Vector2i(24, 3): 2})
	var stats := _sealed(board, {&"pierce": 3.0, &"combo_rank": 1.0})
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	t.check(ball.pierce == 3, "a ball starts with int(stats.pierce) pierce")
	var log := _events(round)
	var seen := []
	var live := round.board
	round.pierced.connect(func(b: Ball, c: Vector2i) -> void: seen.append([c, b.pierce, live.brick(c).hp if live.brick(c) else 0]))
	ball.put(Vector2(264, 224), Vector2.RIGHT)
	round.step(0.25, round.paddle.y)
	var hits := log.filter(func(e: String) -> bool: return e.begins_with("hit") or e.begins_with("broke"))
	t.check(seen == [[Vector2i(20, 3), 1, 2], [Vector2i(22, 3), 0, 1]], "pierced comes before the hits land, with the pierce already spent (%s)" % [seen])
	t.check(hits.size() == 4 and hits[0] == "hit (20, 3) 1 0" and hits[1].begins_with("broke (20, 3)") and hits[2].begins_with("broke (22, 3)") and hits[3] == "hit (24, 3) 1 0",
			"the ball goes through the bricks its pierce covers, dealing all their hp, and bounces off the next with one hit (%s)" % [hits])
	t.check(ball.dir.x < 0.0 and ball.pierce == 0 and round.board.brick(Vector2i(24, 3)).hp == 1, "it turns only at the brick it could not pierce, all in one step")
	t.check(round.combo.count == 4, "every hit of a pierce grows the combo (%d)" % round.combo.count)
	ball.put(Vector2(round.paddle.x + 40.0, round.paddle.y), Vector2.LEFT)
	_run(round, 0.2)
	t.check(ball.dir.x > 0.0 and ball.pierce == 3, "touching the paddle fills the pierce again")

	# A brick more than the pierce left is bounced off and leaves the pierce alone.
	board = _board({FAR: SOLID, Vector2i(20, 3): 4})
	round = Round.new(board, stats, 1)
	ball = round.balls[0]
	ball.put(Vector2(264, 224), Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(ball.dir.x < 0.0 and ball.pierce == 3 and round.board.brick(Vector2i(20, 3)).hp == 3, "a brick with more hp than the pierce left is bounced off with one hit")

	# Every ball made starts full: an added one, the volley's.
	stats = _sealed(board, {&"pierce": 2.0, &"multiball": 1.0})
	round = Round.new(_board({FAR: SOLID}), stats, 1)
	t.check(round.add_ball(Vector2(100, 100), Vector2.RIGHT, 1.0).pierce == 2, "an added ball starts with full pierce")
	round.hold()
	round.launch()
	_run(round, 0.2)
	t.check(round.balls.size() == 3 and round.balls[2].pierce == 2, "a volley ball starts with full pierce")


## Catch (Round, CATCH): while `catching`, the paddle catches balls; launch() fires them down one line.
func _catch() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"catch": 1.0, &"pierce": 2.0, &"guide": 100.0})
	var round := Round.new(board, stats, 1)
	round.hold()
	round.launch()
	var ball := round.balls[0]
	var log := _events(round)
	var caught := []
	var released := []
	var steps := [0]
	round.ball_caught.connect(func(b: Ball) -> void: caught.append(b.id))
	round.released.connect(func(b: Ball) -> void: released.append([steps[0], b.id, b.pos, b.dir]))
	var at_paddle := Vector2(round.paddle.x + 40.0, round.paddle.y)
	ball.put(at_paddle, Vector2.LEFT)
	_run(round, 0.2)
	t.check(ball.dir.x > 0.0 and caught.is_empty(), "without the hold a ball bounces off the paddle")
	round.catching = true
	ball.pierce = 0
	ball.put(at_paddle, Vector2.LEFT)
	log.clear()
	var left := round.clock
	_run(round, 0.2)
	t.check(caught == [ball.id] and round.caught_balls.size() == 1 and round.caught_balls[0] == ball and round.balls.is_empty()
			and not log.any(func(e: String) -> bool: return e.begins_with("bounce")),
			"holding the catch, a ball that touches the paddle is caught: out of balls into caught_balls, ball_caught and no bounce (%s)" % [log])
	t.check(not round.over and round.clock > left and ball.pierce == 2, "with only a caught ball the round goes on and the clock runs; its pierce fills")
	t.check(round.face() == ball and ball.pos == Vector2(round.paddle.x + ball.size * 0.5, round.paddle.y) and round.guide().size() >= 2,
			"the first caught ball rides on the face, and the Guide shows its way")
	var b1 := round.add_ball(at_paddle + Vector2(0, -20), Vector2.LEFT, 1.0)
	var b2 := round.add_ball(at_paddle + Vector2(0, 20), Vector2.LEFT, 1.0)
	_run(round, 0.3)
	t.check(caught == [ball.id, b1.id, b2.id] and round.face() == ball, "there is no cap; they queue in the order caught (%s)" % [caught])
	round.catching = false
	var from := ball.pos
	var dir := round.launch_dir()
	round.launch()
	t.check(released == [[0, ball.id, from, dir]] and round.face() == null, "launch() fires the first caught ball at once")
	round.launch()
	t.check(released.size() == 1 and round.caught_balls.size() == 2, "a launch while the release runs does nothing")
	for i in 40:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	t.check(released == [[0, ball.id, from, dir], [18, b1.id, from, dir], [36, b2.id, from, dir]] and round.balls.size() == 3,
			"the rest follow multiball_gap apart, in the order caught, from the same point the same way (%s)" % [released])


	# No catch without Catch.
	round = Round.new(board, _sealed(board), 1)
	round.hold()
	round.launch()
	round.catching = true
	round.balls[0].put(at_paddle, Vector2.LEFT)
	_run(round, 0.2)
	t.check(round.caught_balls.is_empty() and round.balls[0].dir.x > 0.0, "holding the catch without Catch bounces the ball")


# --- the boss ---------------------------------------------------------------------------------------------------

## Round, THE BOSS: one brick in Board.boss_size() cells from Board.length, across every row; a blast
## hurts it once however many of its cells they cover; its death pays its hp again and clears the level; it
## crosses the line like any level brick.
func _boss() -> void:
	var board := _board({FAR: SOLID, Vector2i(19, 3): SOLID})
	board.length = 20
	board.boss_hp = 10
	board.boss_pay = 7
	var stats := _sealed(board, {&"explosion_damage": 2.0})
	stats.ball_speed = 0.0
	var round := Round.new(board, stats, 1)
	var boss := round.boss
	var cells := round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.bricks[c] == boss)
	t.check(boss and boss.boss and boss.hp == 10 and cells.size() == 256 and cells.min() == Vector2i(20, 0) and cells.max() == Vector2i(51, 7),
			"the boss is one brick of boss_hp in 32 x 8 brick cells from column `length`, every brick row (%s .. %s)" % [cells.min(), cells.max()])
	round.blast(Vector2i(22, 3), 64.0)
	t.check(boss.hp == 8, "a blast over many of its cells hurts it explosion_damage times, once (%d)" % boss.hp)
	var coins := round.coins
	while boss.hp > 0:
		round.hit_brick(Vector2i(20, 3), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.tally.boss == 7 and round.coins == coins + 8 + 7 and not round.board.bricks.values().has(boss),
			"its death takes all its cells and pays its hits and boss_pay as a lump sum (%d)" % (round.coins - coins))
	round.step(0.01, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.tally.cleared and round.board.bricks.size() == 2,
			"killing it clears the level, with other bricks still standing")

	board = _board({FAR: SOLID})
	board.moves = [_move(1, 0.5, 0.5)]
	board.length = 4
	board.boss_hp = 10
	round = Round.new(board, stats, 1)
	round.balls[0].put(Vector2(-20.0, 16.0), Vector2.LEFT)  # in the lane, out of the boss's way, so its steps never wait
	_run(round, 1.01)
	t.check(round.over and round.reason == Round.End.LINE and not round.tally.cleared, "the boss crossing the loss line loses the round")

	# The back wall rides on the boss's back once that is nearer than the grid's edge (back_wall). The boss spans every
	# row, so a ball meets its face at any height and nothing gets past it; a step that would move it over a ball waits.
	board = _board()
	board.moves = [_move(1, 0.5, 0.5)]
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
	t.check(round.back_wall() == 928.0, "a step that would move the boss over a ball waits")
	ball.put(Vector2(200, 256), Vector2.LEFT)
	_run(round, TICK * 2.0)
	t.check(round.back_wall() == 912.0, "and goes once the ball is out of its way (%s)" % round.back_wall())
