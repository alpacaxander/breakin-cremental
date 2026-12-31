extends RefCounted
## An attack on the ball and the sweep (src/sim/round.gd, src/sim/collide.gd): whole rounds on random boards with
## random upgrade ranks, random seeds and random paddle input, every step checked against
## the rules with geometry of its own. Run with: tests/run.sh test fuzz_physics
## FUZZ_ROUNDS=<n> FUZZ_FROM=<seed> hunts with n rounds from that seed instead of the fixed few the suite runs.

const SLACK := 0.02  ## Units a ball may be inside something: rounding, not a hit
const LOW_SLACK := 0.01  ## Degrees of rounding allowed on a minimum angle
const PLAY := 20.0  ## Seconds of play a random round gets at most: the round has no timer to end it

var t: Node
var _stats_base: Balance
var _hunting := false  ## FUZZ_ROUNDS set: hunt everything, the known exceptions too


func run(p_t: Node) -> void:
	t = p_t
	_stats_base = Progress.snapshot()
	var n := int(OS.get_environment("FUZZ_ROUNDS")) if OS.has_environment("FUZZ_ROUNDS") else 0
	var from := int(OS.get_environment("FUZZ_FROM")) if OS.has_environment("FUZZ_FROM") else 1
	if n > 0:
		_hunting = true
		_hunt(from, n)
		return
	_hunt(1, 18)


# --- the hunt --------------------------------------------------------------------------------------------------

func _hunt(from: int, n: int) -> void:
	var wrong := {}  # category -> [examples]
	var seen := {&"steps": 0, &"contacts": 0, &"balls": 0, &"rounds": 0}
	var only := OS.get_environment("FUZZ_ONLY")
	for s in range(from, from + n):
		if only == "rates":
			_rates(s, wrong)
			continue
		if only == "fence":
			_fence(s, wrong, seen)
			continue
		_attack(s, wrong, seen)
		if s % 3 == 0:
			_rates(s, wrong)
	for what: String in wrong:
		var list: Array = wrong[what]
		t.check(false, "%s: %d times, first %s" % [what, list.size(), list.slice(0, 3)])
	print("   fuzz_physics: ", seen)
	if n >= 18 and only == "":
		t.check(seen.get(&"volley", 0) > 0 and seen.get(&"respawn", 0) > 0, "the hunt reaches the opening volley and a ball come back: %s" % [seen])


func _say(wrong: Dictionary, what: String, detail: String) -> void:
	if not wrong.has(what):
		wrong[what] = []
	if wrong[what].size() < 20:
		wrong[what].append(detail)


## Random upgrade ranks, any of them up to the top rank, through Progress.snapshot. None of the Black hole's: its pull
## bends a ball off the angles checked here and its holes hide balls and fire them back with no ball_added, which
## the checks do not model (its rules are rules.gd's _black_hole). Skipped, not drawn, so the hunt's seeds are as before.
func _random_stats(rng: RandomNumberGenerator) -> Balance:
	for u: Upgrade in Progress.upgrades():
		if not String(u.stat).begins_with("black_hole"):
			Progress.ranks[u.id] = u.max_rank if rng.randf() < 0.4 else rng.randi_range(0, u.max_rank)
	var s := Progress.snapshot()
	Progress.ranks.clear()
	return s


func _random_board(rng: RandomNumberGenerator) -> Board:
	if rng.randf() < 0.3:
		return Levels.read(rng.randi_range(1, Levels.count())).board
	var board := Board.new([14, 16, 18, 20, 24][rng.randi() % 5])
	var density := rng.randf_range(0.02, 0.6)
	# A brick on the first ball's way to the paddle is a broken level, not a rule (Round.launch_path; Arena Size only moves
	# it left)
	var start := maxi(rng.randi_range(8, 12), ceili(Round.launch_path(board, _stats_base).end.x / Board.BRICK.x))
	for column in range(start, board.cols):
		for row in board.rows / 2:
			if rng.randf() < density:
				board.put(Brick.new([1, 1, 2, 3, 4, 1000][rng.randi() % 6]), Board.square(Vector2i(column, row)))
	return board


## What a ball centred on `point` is inside of, by more than SLACK, or "" for nothing. A brick in `grown` is not
## counted: a moving level moved it there after the ball had passed, at the end of the step being checked. A body
## sliding (Round, SLIDES) counts only where it stood both now and `ago` s and a TICK before, so wherever it stood
## as the ball moved in a step of `ago` s.
func _inside(point: Vector2, half: float, round: Round, paddle: bool, grown := {}, ago := 0.0) -> String:
	var board := round.board
	var size := board.size()
	if point.y < half - SLACK or point.y > size.y - half + SLACK or point.x > size.x - half + SLACK:
		return "wall"
	var square := Rect2(point, Vector2.ZERO).grow(half - SLACK)
	if paddle and round.paddle.length > 0.0 and square.intersects(round.paddle.rect(size.y)):  # at 0 it catches nothing (Collide)
		return "paddle"
	var reach := board.reach(round.clock)
	for brick in board.bricks_in(square.grow_individual(reach.x, reach.y, reach.x, reach.y)):
		if grown.has(brick) or brick.booster or brick.loose():  # a ball goes through a booster (Round, BOOSTERS); a loose crate is met in its own frame, not by this box (Round, JOSTLE)
			continue
		var now := brick.slide(round.clock)
		var was := brick.slide(round.clock - ago - Brick.TICK)
		for s in brick.shape:
			var r := Rect2(Vector2(brick.at + s.position) * Board.SQUARE, Vector2(s.size) * Board.SQUARE)
			if Rect2(r.position + now, r.size).intersection(Rect2(r.position + was, r.size)).intersects(square):
				return "brick %s" % brick.at
	return ""


func _angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(absf(dir.y), absf(dir.x)))


func _legal_dir(dir: Vector2, stats: Balance) -> bool:
	return _angle(dir) >= stats.min_angle_horizontal and _angle(dir) <= 90.0 - stats.min_angle_vertical


func _bad_number(v: Variant) -> bool:
	if v is Vector2:
		return not (is_finite(v.x) and is_finite(v.y))
	return not is_finite(v)


## Everything a round emits, as text, in order.
func _events(round: Round) -> Array[String]:
	var log: Array[String] = []
	round.brick_hit.connect(func(brick: Brick, hp: float, cause: Round.Cause) -> void: log.append("hit %s %d %d" % [brick.at, hp, cause]))
	round.brick_broken.connect(func(brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void: log.append("broke %s %s %d %s %d" % [brick.at, brick.boss, cause, var_to_str(dir), coins]))
	round.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void: log.append("bounce %d %d %s %s" % [ball.id, hit.surface, var_to_str(hit.point), var_to_str(ball.dir)]))
	round.ball_added.connect(func(ball: Ball) -> void: log.append("added %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.ball_lost.connect(func(ball: Ball) -> void: log.append("lost %d %s" % [ball.id, var_to_str(ball.pos)]))
	round.exploded.connect(func(pos: Vector2, reach: float, bricks: Array[Brick]) -> void: log.append("exploded %s %s %d" % [pos, reach, bricks.size()]))
	round.ended.connect(func(reason: Round.End) -> void: log.append("ended %d" % reason))
	return log


## Paddle input: one of several styles, changing now and then.
func _target(rng: RandomNumberGenerator, round: Round, step: int, style: int) -> float:
	match style:
		0:  # follow the ball coming back, with a wobble so it also misses and hits the ends
			var target := round.paddle.y + sin(step * 0.07) * 60.0
			for ball in round.balls:
				if ball.dir.x < 0.0:
					target = ball.pos.y + sin(step * 0.11) * round.paddle.length * 0.6
			return target
		1:  # keys, flipping
			return [-INF, INF, round.paddle.y][(step / 7 + rng.randi() % 2) % 3]
		2:  # the mouse jumping about
			return rng.randf() * round.board.size().y
		_:  # chase the nearest ball's y exactly: the paddle's end meets balls as it moves
			var target := round.paddle.y
			var best := INF
			for ball in round.balls:
				if absf(ball.pos.x - round.paddle.x) < best:
					best = absf(ball.pos.x - round.paddle.x)
					target = ball.pos.y + round.paddle.length * 0.5 * (1.0 if step % 2 else -1.0)
			return target


## One whole random round, checked after every step and at every contact.
## `cfg` may set any of: board, stats, dt, pos and dir (the first ball's start), style (paddle input), name.
func _attack(p_seed: int, wrong: Dictionary, seen: Dictionary, cfg := {}) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	var board: Board = cfg.board if cfg.has("board") else _random_board(rng)
	var stats: Balance = cfg.stats if cfg.has("stats") else _random_stats(rng)
	if not cfg.has("stats") and rng.randf() < 0.5:
		stats.paddle_size = board.size().y  # sealed
	var targets: Array[Vector2] = []
	for corner_i in 30:  # brick corners
		targets.append(Vector2(rng.randi_range(0, board.cols), rng.randi_range(0, board.rows / 2)) * Board.BRICK)
	var dt: float = cfg.dt if cfg.has("dt") else [1.0 / 240.0, 1.0 / 120.0, 1.0 / 60.0, 1.0 / 30.0, 1.0 / 144.0, 0.1][rng.randi() % 6]
	var round := Round.new(board, stats, p_seed)
	board = round.board  # its geometry, grown by Arena Size (Board.grow)
	var rest := round.balls[0].pos
	var rng_c := RandomNumberGenerator.new()  # its own, so the draws above stay as they were for older seeds
	rng_c.seed = p_seed + 77
	seen.rounds += 1
	var tag := "%s seed %d, %d rows, %d/s" % [cfg.get("name", ""), p_seed, board.rows, roundi(1.0 / dt)]
	var balls := round.balls
	var h := stats.ball_size * 0.5
	# Per ball id: the last tested point, the time its path took this step (each piece at the boost it was run at),
	# the boost and dir last seen, and whether this step's time is not comparable (an explosion, a ball made).
	# A boost only changes at a contact (the boss, a booster) and before that contact's signal, so the piece
	# that ends at a contact was run at the boost seen at the contact before. Throws are the exception: skipped.
	var at := {}
	var used := {}
	var boost := {}
	var dirs := {}
	var pushes := {}  # ball id -> its Ball.pushes at the last check: one pushed by a slide since has no path (Round, SLIDES)
	var launched := {}  # ball id -> a line it may take at any angle until it turns: its launch, the volley's, a wedge exit's
	var skip := {}
	var still := {}  # contacts in a row that barely moved the ball (Round.WEDGE_TRAVEL), per ball: a wedge exit may leave at any angle
	var contacts := [0]  # bounces this step, every ball's: a proc's hits are not a ball's contacts (Round.MAX_CONTACTS)
	var inside_paddle := {}  # balls the paddle moved onto at the start of this step: they are let out, not hit
	var grown := {}  # cells a moving level moved onto at the end of this step (Round, ONE STEP), after every contact
	# The balls seen so far, and the opening volley: [balls still to come, from, way, clock at the launch, balls come].
	var known := {round.balls[0].id: true}
	var volley := [0, Vector2.ZERO, Vector2.ZERO, 0.0, 0]
	var splits := [0]  # splitters a ball struck or a proc broke this step: each may add a ball (Round, SPLITTERS)
	var winds := [0]  # Second Wind's comebacks seen
	var me := self
	var follow := func(why: String) -> void:
		for ball: Ball in balls:
			if ball == round.waiting:  # the held first ball riding the paddle: checked from its launch, as a new ball
				at.erase(ball.id)
				continue
			if not at.has(ball.id):
				at[ball.id] = ball.pos
				used[ball.id] = 0.0
				boost[ball.id] = ball.boost
				dirs[ball.id] = ball.dir
				skip[ball.id] = true
				still[ball.id] = 0
			if ball.pushes != pushes.get(ball.id, ball.pushes):  # pushed: no path
				at[ball.id] = ball.pos
				skip[ball.id] = true
			pushes[ball.id] = ball.pushes
			var a: Vector2 = at[ball.id]
			# Collide: the paddle meets only a ball not moving right, so one moving right (the Shield sent it back) goes
			# through it from behind. dirs still holds the dir this piece was run along.
			var solid: bool = not inside_paddle.has(ball.id) and dirs[ball.id].x <= 0.0
			var cuts := ceili(a.distance_to(ball.pos) / 1.0)
			for i in cuts + 1:
				var p := a.lerp(ball.pos, float(i) / maxi(cuts, 1))
				var what: String = me._inside(p, h, round, solid, grown, dt)
				if what:
					me._say(wrong, "a ball's path goes into a " + what.get_slice(" ", 0), "%s: ball %d at %s (%s)" % [tag, ball.id, p, what])
					break
			if still[ball.id] >= Round.WEDGED - 1 and ball.dir != dirs[ball.id]:
				launched[ball.id] = ball.dir  # turned out of a wedge, maybe flat (Round, ONE BOUNCE)
			still[ball.id] = still[ball.id] + 1 if a.distance_to(ball.pos) < Round.WEDGE_TRAVEL else 0
			if still[ball.id] == 3:
				seen.tight = seen.get(&"tight", 0) + 1
			used[ball.id] += me._piece_time(round, a, ball.pos, dirs[ball.id], stats.ball_speed + boost[ball.id])
			at[ball.id] = ball.pos
			boost[ball.id] = ball.boost
			dirs[ball.id] = ball.dir
			if me._bad_number(ball.pos) or me._bad_number(ball.dir) or me._bad_number(ball.boost):
				me._say(wrong, "a ball has a NaN or infinite value", "%s: ball %d %s %s %s" % [tag, ball.id, ball.pos, ball.dir, ball.boost])
			if absf(ball.dir.length() - 1.0) > 1e-5:
				me._say(wrong, "a ball's dir is not a unit vector", "%s: %f" % [tag, ball.dir.length()])
			if ball.boost < 0.0:
				me._say(wrong, "a ball's boost is below 0", "%s: %f" % [tag, ball.boost])
			var ang: float = me._angle(ball.dir)
			if (ang < stats.min_angle_horizontal - LOW_SLACK or ang > 90.0 - stats.min_angle_vertical + LOW_SLACK) and ball.dir != Vector2.LEFT and ball.dir != launched.get(ball.id) and still[ball.id] < Round.WEDGED - 1:
				me._say(wrong, "a ball leaves a contact at an illegal angle", "%s: ball %d at %.3f degrees, at %s, after %s" % [tag, ball.id, ang, ball.pos, why])
	round.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void:
		contacts[0] += 1
		if ball == round.waiting:
			me._say(wrong, "a ball waiting on the paddle bounces", "%s: ball %d off surface %d" % [tag, ball.id, hit.surface])
		var thrown := skip.has(ball.id)
		var was: Vector2 = dirs.get(ball.id, ball.dir)
		var legal: bool = me._legal_dir(was, stats) and still.get(ball.id, 0) < Round.WEDGED - 2 and not thrown
		# Round, ONE BOUNCE: off a wall, mirrored in the surface; off the paddle, RIGHT turned by paddle_max_angle
		# times where it landed (-1 at the top end, 1 at the bottom), then the minimum angles.
		if hit.surface == Hit.Surface.WALL and legal and ball.dir != was.bounce(hit.normal):
			me._say(wrong, "a wall bounce is not a mirror", "%s: ball %d %s off %s gave %s" % [tag, ball.id, was, hit.normal, ball.dir])
		if hit.surface != Hit.Surface.PADDLE and not thrown and still.get(ball.id, 0) < Round.WEDGED - 2 and ball.dir.dot(hit.normal) <= 0.0:
			me._say(wrong, "a ball leaves a bounce heading into the surface", "%s: ball %d surface %d normal %s, was %s, now %s" % [tag, ball.id, hit.surface, hit.normal, was, ball.dir])
		if hit.surface == Hit.Surface.PADDLE:
			var where := clampf((ball.pos.y - round.paddle.y) / (round.paddle.length * 0.5), -1.0, 1.0)
			var deg := clampf(absf(where * stats.paddle_max_angle), stats.min_angle_horizontal, 90.0 - stats.min_angle_vertical)
			var want := Vector2.from_angle(deg_to_rad(deg * (-1.0 if where < 0.0 else 1.0)))
			if not ball.dir.is_equal_approx(want):
				me._say(wrong, "a paddle bounce leaves at the wrong angle", "%s: ball %d at %s (where %f) left along %s, not %s" % [tag, ball.id, ball.pos, where, ball.dir, want])
		follow.call("bounce %d" % hit.surface)
		pass)
	# Collide: "a seam inside a wall of bricks is never an edge". The face a ball bounces off is never one that a
	# brick next to it covers wherever the ball touches it. The face is read from the axis the bounce flipped.
	var seam := func(brick: Brick, cause: Round.Cause) -> void:
		if cause != Round.Cause.BALL or (brick.crate and brick.crate.loose) or brick.slide(round.clock) != Vector2.ZERO:  # a loose crate turns: its faces are its own (Round, JOSTLE); a sliding body stands off its squares (Round, SLIDES)
			return
		for ball: Ball in balls:
			if not dirs.has(ball.id) or dirs[ball.id] == ball.dir or still.get(ball.id, 0) >= Round.WEDGED - 2 or skip.has(ball.id):
				continue
			var was: Vector2 = dirs[ball.id]
			var flip_x := signf(was.x) != signf(ball.dir.x)
			var flip_y := signf(was.y) != signf(ball.dir.y)
			if flip_x == flip_y:
				continue
			var mirror := Vector2(-was.x, was.y) if flip_x else Vector2(was.x, -was.y)
			if me._legal_dir(was, stats) and ball.dir != mirror:
				me._say(wrong, "a brick bounce is not a mirror", "%s: ball %d %s off %s gave %s" % [tag, ball.id, was, brick.at, ball.dir])
			var n := Vector2(signf(ball.dir.x), 0) if flip_x else Vector2(0, signf(ball.dir.y))
			var face := ball.pos - n * h
			var line := absf(face.dot(n))
			if absf(line - roundf(line / Board.SQUARE) * Board.SQUARE) > SLACK:
				continue  # not on a square's face
			var touched := false
			var covered := true
			for s: float in [-h + SLACK, 0.0, h - SLACK]:  # a ball is narrower than a square, so these see every square it touches
				var p := face + Vector2(n.y, n.x).abs() * s
				if brick.squares().has(Board.square_at(p - n * 0.5)):
					touched = true
					var other: Brick = round.board.squares.get(Board.square_at(p + n * 0.5))
					# a ball inside a booster meets the brick beside it; a body sliding onto that square stands off it (Round, SLIDES)
					covered = covered and other != null and not other.booster and other.slide(round.clock) == Vector2.ZERO
			if touched and covered:
				me._say(wrong, "a ball bounces off a brick face another brick covers", "%s: ball %d at %s off %s, face %s" % [tag, ball.id, ball.pos, brick.at, n])
	round.brick_hit.connect(func(c: Brick, _hp: float, cause: Round.Cause) -> void:
		if cause == Round.Cause.BALL and c.splitter and round.balls.size() < Round.MAX_BALLS:  # at the most, no split
			splits[0] += 1
		seam.call(c, cause)
		follow.call("brick hit"))
	round.brick_broken.connect(func(b: Brick, cause: Round.Cause, _d: Vector2, _n: int) -> void:
		# a proc's break of one with halves lets no ball out, and none splits at the most balls
		if b.splitter and (cause == Round.Cause.BALL or not b.halves) and round.balls.size() < Round.MAX_BALLS:
			splits[0] += 1
		seam.call(b, cause)
		follow.call("brick broken"))
	round.ball_added.connect(func(b: Ball) -> void:
		known[b.id] = true
		if splits[0] > 0:  # a split: legal, from where the ball struck or the cell it left
			splits[0] -= 1
			follow.call("split")
			return
		if b == round.waiting:  # Round, RESPAWN: a ball come back, on the paddle (checked after the step)
			if round.balls.size() == 1 and winds[0] < int(stats.second_wind):  # Second Wind: the last ball lost, back
				winds[0] += 1
			elif stats.multiball < 1.0 or round.held:
				me._say(wrong, "a ball comes back with no Multiball or Second Wind, or before the launch", "%s: ball %d" % [tag, b.id])
			seen.respawn = seen.get(&"respawn", 0) + 1
			follow.call("respawn")
			return
		# Round, launch(): the opening volley, int(multiball) balls multiball_gap s apart, from where the first left
		# and the same way. Its k-th ball comes in the step that passes k * multiball_gap s after the launch.
		volley[4] += 1
		var gone: float = round.clock + dt - volley[3]
		var due: float = volley[4] * stats.multiball_gap
		if volley[0] <= 0 or b.pos != volley[1] or b.dir != volley[2] or b.boost != 0.0 or gone < due - 1e-5 or gone - dt >= due + 1e-5:
			me._say(wrong, "a ball is added that is not the opening volley's", "%s: ball %d at %s along %s; volley %s, %.4f s after the launch" % [tag, b.id, b.pos, b.dir, volley, gone])
		volley[0] -= 1
		launched[b.id] = b.dir  # the first ball's line
		seen.volley = seen.get(&"volley", 0) + 1
		follow.call("added"))
	round.ended.connect(func(why: Round.End) -> void:
		if why == Round.End.BALL_LOST and (round.waiting or volley[0] > 0):
			me._say(wrong, "the round ends BALL_LOST with a ball waiting or a volley ball left", "%s: waiting %s, %d to come" % [tag, round.waiting, volley[0]]))
	round.shifted.connect(func(cells: Array[Brick], columns: int) -> void:
		for c in cells:  # a moving level steps after the balls have moved (Round, ONE STEP)
			grown[c] = true
		# A Shove carries a ball in its way back with the field (Round, KNOCKBACK), and Locks, Teeth, Invaders and Jostle
		# put one in their way out of it or carry it on (Round, LOCKS to JOSTLE): no path, and the step goes on from
		# there once a field's time splits it (Round.step). ponytail: on those levels every ball is let off at a shift, not
		# only those it moved; track each ball's place across the signal if that hides a bug.
		if columns < 0 or (board.advance and board.advance.waves in [LevelMove.Waves.LOCKS, LevelMove.Waves.TEETH, LevelMove.Waves.INVADERS, LevelMove.Waves.JOSTLE]):
			for ball: Ball in balls:
				skip[ball.id] = true
				if at.has(ball.id):
					at[ball.id] = ball.pos)
	round.ball_lost.connect(func(ball: Ball) -> void:
		if absf(ball.pos.x - (-board.lane() - h)) > 0.05:
			me._say(wrong, "a ball is lost somewhere other than wholly past the open side", "%s: %s" % [tag, ball.pos])
		at.erase(ball.id)
		used.erase(ball.id))
	round.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Brick]) -> void:
		for ball: Ball in balls:
			skip[ball.id] = true)
	# Sometimes the ball starts somewhere else, aimed exactly at a corner of a brick or of the grid.
	if cfg.has("pos"):
		round.balls[0].put(cfg.pos, cfg.dir)
		boost[round.balls[0].id] = round.balls[0].boost
	elif rng.randf() < 0.5:
		for attempt in 50:
			var p := Vector2(rng.randf_range(h, board.size().x - h), rng.randf_range(h, board.size().y - h)).snapped(Vector2.ONE)
			if _inside(p, h + 0.5, round, true):
				continue
			var corner: Vector2 = targets[rng.randi() % targets.size()]
			var aim := corner - p
			if rng.randf() < 0.5:
				aim -= Vector2(signf(aim.x), signf(aim.y)) * h  # the ball's own corner meets it
			if aim.length() < 1.0:
				continue
			var d := aim.normalized()
			if _angle(d) < stats.min_angle_horizontal or _angle(d) > 90.0 - stats.min_angle_vertical:
				continue
			round.balls[0].put(p, d)
			break
	if round.balls[0].pos == rest and rng_c.randf() < 0.5:
		round.hold()  # as the level screen does: the first ball waits on the paddle, and its launch brings the volley
	follow.call("start")
	var style: int = cfg.get("style", rng.randi() % 4)
	var start_pos := round.balls[0].pos
	var start_dir := round.balls[0].dir
	var lasted := 0.0
	var limit: float = cfg.get("seconds", PLAY)
	var history := {}  # ball id -> positions over the last second
	var step := 0
	while not round.over and lasted < limit:
		if rng.randf() < 0.01 and not cfg.has("style"):
			style = rng.randi() % 4
		for id: int in used:
			used[id] = 0.0
		skip.clear()
		contacts[0] = 0
		if round.waiting and rng.randf() < 0.05:  # a waiting ball goes after a while, as a player sends it
			var sent := round.waiting
			if round.held:  # the first: its launch brings the volley
				volley[0] = int(stats.multiball)
				volley[1] = sent.pos
				volley[2] = round.launch_dir()
				volley[3] = round.clock
			round.launch()
			launched[sent.id] = sent.dir
			dirs[sent.id] = sent.dir  # off a paddle at a wall, its first bounce can come before follow has seen it
			boost[sent.id] = sent.boost  # likewise its boost
		var target := _target(rng, round, step, style)
		# Which balls will the paddle be on after it moves: replay step 1 here.
		var py := clampf(move_toward(round.paddle.y, target, stats.paddle_speed * dt), 0.0, board.size().y)
		var was_y := round.paddle.y
		round.paddle.y = py
		var pr := round.paddle.rect(board.size().y)
		round.paddle.y = was_y
		inside_paddle.clear()
		for ball in balls:
			if Rect2(ball.pos, Vector2.ZERO).grow(h - Collide.SKIN).intersects(pr):  # as deep as the sweep lets a ball out
				inside_paddle[ball.id] = true
		splits[0] = 0
		round.step(dt, target)
		step += 1
		lasted += dt
		follow.call("step")
		grown.clear()
		seen.steps += 1
		seen.contacts += contacts[0]
		seen.balls = maxi(seen.balls, balls.size())
		var w := round.waiting
		for ball in balls:
			if not known.has(ball.id):
				_say(wrong, "a ball comes into play with no ball_added", "%s: ball %d" % [tag, ball.id])
				known[ball.id] = true
		if w and (w.pos != Vector2(round.paddle.x + w.size * 0.5, clampf(round.paddle.y, w.size * 0.5, board.size().y - w.size * 0.5)) or w.dir != Vector2.RIGHT or w.boost != 0.0):
			_say(wrong, "a ball waiting on the paddle is not at rest on it", "%s: ball %d at %s along %s +%f, paddle at %f" % [tag, w.id, w.pos, w.dir, w.boost, round.paddle.y])
		if _bad_number(round.paddle.y):
			_say(wrong, "the paddle is NaN", tag)
		for ball in balls:
			if ball == round.waiting:
				continue
			if not skip.has(ball.id) and absf(used[ball.id] - dt) * round.speed_of(ball) > 0.02 and still.get(ball.id, 0) < Round.WEDGED - 1:
				_say(wrong, "a ball does not cover speed x time in a step", "%s: ball %d ran %f s, not %f (%d contacts, boost %f)" % [tag, ball.id, used[ball.id], dt, contacts[0], ball.boost])
			var speed := round.speed_of(ball)
			var lane := ball.dir.x < 0.0 and ball.pos.x <= round.return_edge() + Round.EDGE_SLOP
			if not is_equal_approx(speed, stats.ball_speed + ball.boost) and not (lane and is_equal_approx(speed, round.return_cap())):
				_say(wrong, "speed_of is not ball_speed + boost, or the Return Lane's cap on an inbound ball in it", tag)
			if ball.pos.x < -board.lane() - h - SLACK:
				_say(wrong, "a ball is past the open side and not lost", "%s: %s" % [tag, ball.pos])
			# Stuck: still in a box 2 units across after a second.
			var hist: Array = history.get(ball.id, [])
			hist.append(ball.pos)
			if hist.size() > ceili(1.0 / dt):
				hist.pop_front()
				var box := Rect2(hist[0], Vector2.ZERO)
				for p: Vector2 in hist:
					box = box.expand(p)
				if box.size.x < 2.0 and box.size.y < 2.0:
					_say(wrong, "a ball is stuck in one place", "%s: ball %d at %s" % [tag, ball.id, ball.pos])
					hist.clear()
			history[ball.id] = hist
		if contacts[0] > 200:
			_say(wrong, "a step needs over 200 contacts", "%s: %d at step %d" % [tag, contacts[0], step])
	_drop(round)
	# The same round again gives the same events.
	if p_seed % 4 == 0:
		var logs := []
		for again in 2:
			var r2 := Round.new(board, stats, p_seed)
			r2.balls[0].put(start_pos, start_dir)
			var rng2 := RandomNumberGenerator.new()
			rng2.seed = p_seed * 7
			var log := _events(r2)
			var i := 0
			while not r2.over and i < roundi(limit / dt):
				r2.step(dt, _target(rng2, r2, i, p_seed % 4))
				i += 1
			logs.append(log)
			_drop(r2)
		if logs[0] != logs[1]:
			_say(wrong, "the same round twice gives other events", tag)


## Tick rates: one ball, a paddle that stays put. The same bricks must be hit and broken in the same
## order at 60, 120 and 240 steps a second.
func _rates(p_seed: int, wrong: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 1000
	var board := _random_board(rng)
	# ponytail: a Locks or Teeth body a ball holds goes on at the end of a step (Round, TICK RATE), so the suite's
	# fixed seeds leave those boards out; a hunt keeps them. Drop this once that hold is exact.
	if not _hunting and board.advance and board.advance.waves in [LevelMove.Waves.LOCKS, LevelMove.Waves.TEETH]:
		return
	var stats := _random_stats(rng)
	stats.put(&"multiball", 0)  # one ball: no volley, and no splitter to add one
	stats.put(&"splitter_chance", 0)
	# An arc, a blast and a burn's tick land at the end of a step, and a shard moves before the balls do (Round,
	# PROCS AND CHAINS), and so does a Shove's push (KNOCKBACK): the rate moves them.
	stats.put(&"lightning_chance", 0)
	stats.put(&"frag_charges", 0)
	stats.put(&"explosion_chance", 0)
	stats.put(&"burn", 0)
	stats.put(&"shove", 0)
	stats.put(&"cannon", 0)  # the cannons float step by step (Round, TICK RATE), so which fire, and where, moves with the rate
	stats.put(&"paddle_regen", 0)  # a ball lands on the paddle as long as the step last grew it back to (Round, TICK RATE)
	if rng.randf() < 0.6:
		stats.paddle_size = board.size().y
	var start := Vector2.ZERO
	var dir := Vector2.ZERO
	if rng.randf() < 0.7:
		var probe := Round.new(board, stats, p_seed)
		for attempt in 50:
			var p := Vector2(rng.randf_range(10, board.size().x - 10), rng.randf_range(10, board.size().y - 10))
			if _inside(p, 6.5, probe, true):
				continue
			start = p
			dir = Vector2.from_angle(rng.randf_range(0, TAU))
			if _angle(dir) < stats.min_angle_horizontal or _angle(dir) > 90.0 - stats.min_angle_vertical:
				dir = Vector2(0.8, 0.6) * dir.sign()
				if dir.x == 0 or dir.y == 0:
					dir = Vector2(0.8, 0.6)
			break
	var logs := []
	for rate: int in [60, 120, 240]:
		var round := Round.new(board, stats, p_seed)
		if dir != Vector2.ZERO:
			round.balls[0].put(start, dir)
		var log := _events(round)
		var i := 0
		while not round.over and i < rate * PLAY:
			round.step(1.0 / rate, round.paddle.y)
			i += 1
		_drop(round)
		logs.append(log.filter(func(line: String) -> bool: return line.begins_with("hit") or line.begins_with("broke")).map(
				func(line: String) -> String: return line.get_slice(")", 0)))
	for k in [1, 2]:
		if logs[0] != logs[k]:
			var n := 0
			while n < mini(logs[0].size(), logs[k].size()) and logs[0][n] == logs[k][n]:
				n += 1
			_say(wrong, "a round hits other bricks at another tick rate", "seed %d (rates), %d rows: 60/s and %d/s part after %d of %d/%d events: %s vs %s" % [p_seed, board.rows, [60, 120, 240][k], n, logs[0].size(), logs[k].size(),
					logs[0][n] if n < logs[0].size() else "-", logs[k][n] if n < logs[k].size() else "-"])


## Fenced in: a ring of bricks no ball can break (or the walls where the ring meets them), with soft
## bricks inside and the ball loose among them. Every step is checked as in _attack. The paddle never comes
## into it, so by Round's TICK RATE ("its bounces fall in the same places whatever the step size") every bounce
## and every brick hit must be the same, in the same places, at 60, 120 and 240 steps a second.
func _fence(p_seed: int, wrong: Dictionary, seen: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 9000
	var board := Board.new([14, 16, 18, 20][rng.randi() % 4])
	var stats := _random_stats(rng)
	var play := 4.0 if rng.randf() < 0.3 else PLAY
	var c0 := rng.randi_range(8, board.cols - 12)  # clear of the ball at rest, 8 bricks out
	var c1 := mini(c0 + rng.randi_range(6, 24), board.cols - 1 if rng.randf() < 0.3 else board.cols - 2)
	var r0 := rng.randi_range(0, board.rows / 2 - 3)
	var r1 := mini(r0 + rng.randi_range(2, 6), board.rows / 2 - 1)
	var wall_top := r0 == 0 and rng.randf() < 0.5
	var wall_bottom := r1 == board.rows / 2 - 1 and rng.randf() < 0.5
	var wall_back := c1 == board.cols - 1 and rng.randf() < 0.5
	var inner := Rect2(Vector2(c0 + 1, r0 + 1) * Board.BRICK, Vector2(c1 - c0 - 1, r1 - r0 - 1) * Board.BRICK)
	if wall_top:
		inner = inner.grow_side(SIDE_TOP, Board.BRICK.y)
	if wall_bottom:
		inner = inner.grow_side(SIDE_BOTTOM, Board.BRICK.y)
	if wall_back:
		inner = inner.grow_side(SIDE_RIGHT, Board.BRICK.x)
	for c in range(c0, c1 + 1):
		for r in range(r0, r1 + 1):
			var cell := Vector2i(c, r)
			var edge := (c == c0) or (c == c1 and not wall_back) or (r == r0 and not wall_top) or (r == r1 and not wall_bottom)
			if edge:
				board.put(Brick.new(1000000), Board.square(cell))
			elif rng.randf() < 0.12:
				board.put(Brick.new([1, 2, 3][rng.randi() % 3]), Board.square(cell))
	var probe := Round.new(board, stats, p_seed)
	var start := Vector2.ZERO
	for attempt in 200:
		var p := inner.position + Vector2(rng.randf(), rng.randf()) * inner.size
		if not _inside(p, stats.ball_size * 0.5 + 0.5, probe, true):
			start = p
			break
	_drop(probe)
	if start == Vector2.ZERO:
		return
	var dir := Vector2.from_angle(rng.randf_range(0, TAU))
	if not _legal_dir(dir, stats):
		dir = Vector2(0.8, 0.6) * Vector2(signf(dir.x) if dir.x else 1.0, signf(dir.y) if dir.y else 1.0)
	_attack(p_seed, wrong, seen, {"board": board, "stats": stats, "pos": start, "dir": dir, "style": 0, "name": "fence",
			"dt": [1.0 / 240.0, 1.0 / 60.0, 1.0 / 30.0, 0.1][rng.randi() % 4], "seconds": play})
	var logs := []
	for rate: int in [60, 120, 240]:
		var round := Round.new(board, stats, p_seed)
		round.balls[0].put(start, dir)
		var log := _events(round)
		var i := 0
		while not round.over and i < rate * play:
			round.step(1.0 / rate, round.paddle.y)
			i += 1
		_drop(round)
		logs.append(log.filter(func(line: String) -> bool: return not line.begins_with("ended")))
	for k in [1, 2]:
		if logs[0] != logs[k]:
			var n := 0
			while n < mini(logs[0].size(), logs[k].size()) and logs[0][n] == logs[k][n]:
				n += 1
			_say(wrong, "a fenced ball bounces somewhere else at another tick rate", "fence seed %d, %d rows: 60/s and %d/s part after %d of %d/%d events: %s vs %s" % [p_seed, board.rows, [60, 120, 240][k], n, logs[0].size(), logs[k].size(),
					logs[0][n] if n < logs[0].size() else "-", logs[k][n] if n < logs[k].size() else "-"])


## Cuts every connection, so a round held by a lambda it holds is freed.
func _drop(round: Round) -> void:
	for sig in round.get_signal_list():
		for c in round.get_signal_connection_list(sig.name):
			round.disconnect(sig.name, c.callable)


## Seconds a ball takes from `a` to `b` along `dir` at `speed`: at the Return Lane's cap once past its edge on its way
## in (Round.speed_of), at `speed` before.
func _piece_time(round: Round, a: Vector2, b: Vector2, dir: Vector2, speed: float) -> float:
	var d := a.distance_to(b)
	var cap := minf(speed, round.return_cap())
	if dir.x >= 0.0:
		return d / speed
	var full := clampf((a.x - round.return_edge()) / -dir.x, 0.0, d)
	return full / speed + (d - full) / cap
