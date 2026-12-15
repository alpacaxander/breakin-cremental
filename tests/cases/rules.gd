extends RefCounted
## The rules lane's case: src/sim/ and src/kinds/, on boards built by hand. It reads no level file, no save and
## no autoload's state, so it passes while the lanes beside it are still stubs.

const TICK := 1.0 / 120.0
## Units. Positions are 32-bit floats, so "the same place" is within this.
const NEAR := 0.01
## A brick the ball cannot break, so a round with one on the board never counts as cleared.
const SOLID := 1000000
const FAR := Vector2i(59, 0)
## The middle of a pen (_pen) and the cell of its Booster brick (_pen_board), (336, 192) to (352, 256).
const PEN := Vector2(351, 230)
const PEN_BOOSTER := Vector2i(21, 3)
## The numbers the checks are written against: data/balance.tres as it was when they were written. A copy, so
## that tuning that file moves no check here. _shipped() is the one check that reads the file itself.
const NUMBERS := {
	&"paddle_speed": 360.0, &"paddle_size": 96.0, &"ball_speed": 560.0, &"spare_ball": 0.0, &"combo_rank": 0.0, &"blast_size": 1.0, &"shockwave": 0.0,
	&"ball_size": 12.0, &"launch_gap": 48.0, &"min_angle_vertical": 20.0, &"min_angle_horizontal": 8.0, &"boost_cap": 3.0, &"shockwave_boost": 2.0,
	&"paddle_thickness": 12.0, &"paddle_inset": 24.0, &"paddle_max_angle": 60.0,
	&"combo_window": 1.6, &"combo_window_per_rank": 0.5, &"combo_breaks_per_step": 4, &"combo_window_shrink": 0.9, &"combo_window_min": 0.5,
	&"coins_per_brick": 1.0, &"launch_sway": 2.0,
	&"multiball_gap": 0.15, &"drop_speed": 250.0, &"drop_size": 16.0,
	&"shot_pierce": 4.0, &"shot_size": 6.0, &"shot_life": 10.0,
	&"valve_duration": 6.0, &"valve_kick": 0.0,
	&"black_hole_boost": 0.2, &"wormhole": 0.0, &"black_hole_reach": 160.0, &"black_hole_pull": 0.01, &"black_hole_hold": 0.5,
	&"explosion_damage": 1.0, &"zap_range": 64.0, &"zap_damage": 1.0, &"splitter_spread": 0.0,
}

var t: Node


func run(p_t: Node) -> void:
	t = p_t
	_shipped()
	_kinds()
	t.wall()  # after _kinds, which counts the kinds of the files
	t.block()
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
	_zap()
	_abilities()
	_shockwave()
	_kept_boosts()
	_placeables()
	_refresh()
	_moving()
	_moving_groups()
	_knockback()
	_repeating()
	_balls()
	_specials()
	_splitter()
	_booster()
	_layouts()
	_combo()
	_coins()
	_ends()
	_boss()
	_timing()
	_launch()
	_powers()
	_multiball()
	_pierce()
	_catch()
	_cannon()
	_valve()
	_black_hole()


## Round.hold and Round.launch: the ball rides on the paddle and nothing else moves, then leaves within
## LAUNCH_ANGLE of level (further with the Guide), the same way for the same seed; and the Guide's line.
func _launch() -> void:
	var stats := _stats()
	var round := Round.new(_board(), null, stats, 1)
	round.hold()
	for i in 10:
		round.step(0.05, INF)
	var ball := round.balls[0]
	t.check(round.held and ball.pos == Vector2(round.paddle.x + stats.ball_size * 0.5, round.paddle.y) and round.paddle.y > 256.0
			and round.clock == 0.0, "a held ball rides on the paddle's face as it moves, and the clock waits")
	var angles := []
	for seed in 200:
		var r := Round.new(_board(), null, stats, seed)
		r.hold()
		r.launch()
		angles.append(rad_to_deg(r.balls[0].dir.angle()))
	t.check(angles.all(func(a: float) -> bool: return absf(a) <= Round.LAUNCH_ANGLE + 0.001 and absf(a) >= stats.min_angle_horizontal - 0.001)
			and angles.min() < -30.0 and angles.max() > 30.0, "the launch goes toward the board within 45 degrees of level either way, minimum angle kept")
	var dirs := []
	for i in 2:
		var r := Round.new(_board(), null, stats, 7)
		r.hold()
		r.launch()
		dirs.append(r.balls[0].dir)
	t.check(dirs[0] == dirs[1], "the same seed launches the same way")
	var aim := func(guide: float, sway: float) -> float:
		var r := Round.new(_board(), null, _stats({&"guide": guide}), 1)
		r.hold()
		r.sway = sway
		return rad_to_deg(r.launch_dir().angle())
	t.check(is_equal_approx(aim.call(0.0, 0.5), 45.0) and is_equal_approx(aim.call(0.0, 1.5), -45.0)
			and is_equal_approx(aim.call(1.0, 0.5), 90.0 - stats.min_angle_vertical) and is_equal_approx(aim.call(0.0, 0.0), stats.min_angle_horizontal)
			and is_zero_approx(aim.call(1.0, 0.0)) and is_equal_approx(aim.call(1.0, 0.05), 70.0 * sin(TAU * 0.025)),
			"the aim sways to 45 degrees either way, to the steepest legal angle with the Guide, and skips the minimum angle at level only without it")
	round = Round.new(_board({FAR: 1}), null, stats, 1)  # a brick, so the round does not end on its first step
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
		var r := Round.new(_board(), null, _stats({&"guide": guide, &"guide_bounces": bounces}), 1)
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


## Powers: a power brick that breaks leaves a drop of its power that moves left; the paddle catches it into the
## queue, and launch() with nothing on the face fires the first queued power as a new ball; a drop that passes the
## open side is gone. Neither the queue nor a falling drop keeps the round going.
func _powers() -> void:
	var stats := _stats()
	var board := _board({FAR: SOLID, Vector2i(2, 3): 1, Vector2i(2, 0): 1})
	board.brick(Vector2i(2, 3)).kind = &"zap_brick"
	board.brick(Vector2i(2, 0)).kind = &"blast_brick"
	var round := Round.new(board, null, stats, 1)
	round.hold()
	round.launch()
	var log := _events(round)
	var seen := []
	# These two read the round, so they hold it: they are cut at the end, or it is never freed (architecture.md, Tests).
	var on_drop := func(d: Drop) -> void: seen.append(["dropped", d.id, round.drops.has(d)])
	var on_catch := func(d: Drop) -> void: seen.append(["caught", d.id, round.drops.has(d), round.queue.duplicate()])
	round.dropped.connect(on_drop)
	round.caught.connect(on_catch)
	t.check(round.queue.is_empty() and round.drops.is_empty() and not round.can_launch(), "a round starts with an empty queue and no drop")
	round.hit_brick(Vector2i(2, 3), Round.Cause.BALL, Vector2.RIGHT)
	var d := round.drops[0] if round.drops.size() == 1 else null
	t.check(d != null and d.id == 0 and d.power == &"zap" and d.pos == board.cell_rect(Vector2i(2, 3)).get_center() and d.size == stats.drop_size
			and d.rect() == Rect2(d.pos - Vector2.ONE * stats.drop_size * 0.5, Vector2.ONE * stats.drop_size) and seen == [["dropped", 0, true]],
			"a Zap Brick a ball breaks leaves a Zap drop at its centre, already in drops when dropped is emitted")
	if d == null:
		round.dropped.disconnect(on_drop)
		round.caught.disconnect(on_catch)
		return
	var from := d.pos
	round.step(0.1, round.paddle.y)
	t.check(is_equal_approx(d.pos.x, from.x - stats.drop_speed * 0.1) and d.pos.y == from.y, "a drop moves straight left at drop_speed")
	round.balls[0].put(Vector2(500, 100), Vector2(0.6, 0.8))  # far from the paddle until the catch
	for i in 60:
		round.step(TICK, round.paddle.y)
	t.check(round.drops.is_empty() and seen.size() == 2 and seen[1] == ["caught", 0, false, [&"zap"]] and round.waiting == null
			and round.balls.size() == 1 and round.can_launch() and not log.any(func(e: String) -> bool: return e.begins_with("added")),
			"the paddle catches a drop it overlaps: caught comes with the drop gone and its power last in the queue, and no ball comes onto the paddle")
	round.queue.append(&"blast")
	var released := []
	var on_release := func(b: Ball) -> void: released.append(b)
	round.released.connect(on_release)
	round.launch()
	var fired := round.balls[-1]
	t.check(round.queue == [&"blast"] and round.balls.size() == 2 and released == [fired] and fired.charge == &"zap" and fired.dir.x > 0.0
			and fired.pos == Vector2(round.paddle.x + stats.ball_size * 0.5, round.paddle.y),
			"launch() fires the first queued power: a new ball off the face carrying it, announced by released")
	round.launch()
	t.check(round.queue.is_empty() and round.balls[-1].charge == &"blast" and not round.can_launch(), "the next launch fires the next one, in the order caught")
	var balls: int = Kinds.of(&"volley").get("balls")
	var spread: float = Kinds.of(&"volley").get("spread")
	round.queue.append(&"volley")
	round.sway = 0.0
	var aim := round.launch_dir()
	released.clear()
	round.launch()
	var fan := round.balls.slice(-balls)
	t.check(round.balls.size() == 3 + balls and released == fan and fan.all(func(b: Ball) -> bool: return b.charge == &"" and b.pos == fired.pos)
			and fan.map(func(b: Ball) -> float: return snappedf(rad_to_deg(aim.angle_to(b.dir)), 0.01)) == [-spread, 0.0, spread],
			"the Volley fires its plain balls off the face at once, fanned spread degrees apart around the launch line")
	var multiply := Kinds.of(&"multiply")
	var before := round.balls.duplicate()
	var at := []
	for b: Ball in before:
		for i in multiply.get("balls") - 1:
			at.append(b.pos)
	round.queue.append(&"multiply")
	round.launch()
	var copies := round.balls.slice(before.size())
	t.check(round.balls.slice(0, before.size()) == before and copies.map(func(b: Ball) -> Vector2: return b.pos) == at
			and copies.all(func(b: Ball) -> bool: return b.charge == &"") and before[1].charge == &"zap",
			"Multiply turns every ball in play into its balls: plain copies leave from where each is, its charge stays with it")
	for i in 8:
		round.queue.append(&"multiply")
		round.launch()
	t.check(round.balls.size() == multiply.get("cap"), "Multiply adds no ball once the round holds its cap")
	round.released.disconnect(on_release)
	round.queue.append(&"zap")
	round.hit_brick(Vector2i(2, 0), Round.Cause.BALL, Vector2.RIGHT)
	var miss := round.drops[0]
	t.check(miss.power == &"blast", "a Blast Brick drops Blast")
	for ball in round.balls:
		ball.put(Vector2(-50, 300), Vector2(-0.8, 0.6))
	round.step(0.1, round.paddle.y)
	t.check(round.over and round.reason == Round.End.BALL_LOST and round.queue == [&"zap"] and round.drops.size() == 1,
			"with no ball left the round ends on BALL_LOST, with a power queued and a drop still falling")
	round.dropped.disconnect(on_drop)
	round.caught.disconnect(on_catch)


## Multiball: the first launch is followed by int(stats.multiball) more balls, multiball_gap s apart, each from
## where the first left and the same way, announced by ball_added.
func _multiball() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"multiball": 2.0, &"guide": 100.0})  # the Guide: a launch may be flat
	var round := Round.new(board, null, stats, 3)
	round.hold()
	round.sway = 0.0  # mid-swing: dead level
	var from := round.waiting.pos
	var dir := round.launch_dir()
	t.check(dir == Vector2.RIGHT, "with the Guide the launch can be dead level")
	round.launch()
	var added := []
	var steps := [0]
	round.ball_added.connect(func(b: Ball) -> void: added.append([steps[0], b.pos, b.dir, b.boost, b.charge]))
	for i in 60:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	t.check(added == [[18, from, dir, 1.0, &""], [36, from, dir, 1.0, &""]] and round.balls.size() == 3,
			"two more balls follow the first, 0.15 s apart, from where it left and the same way, flat too (%s)" % [added])
	var first := round.balls[0]
	var third := round.balls[2]
	t.check(third.pos.is_equal_approx(from + dir * stats.ball_speed * 24 * TICK) and first.dir == dir, "each starts moving on the next step, on the first ball's line")
	round.queue.append(&"zap")
	round.launch()
	_run(round, 1.0)
	t.check(added.size() == 2, "a power's launch starts no volley")

	# The round stays alive while a volley ball is still to come.
	stats = _stats({&"multiball": 1.0, &"multiball_gap": 0.5})
	round = Round.new(board, null, stats, 1)
	round.hold()
	round.launch()
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.step(0.1, round.paddle.y)
	t.check(round.balls.is_empty() and not round.over, "with every ball lost and one still to come, the round goes on")
	_run(round, 0.4)
	t.check(round.balls.size() == 1 and not round.over, "and the last one comes")
	round = Round.new(board, null, _stats(), 1)
	round.hold()
	round.launch()
	round.step(TICK, round.paddle.y)
	t.check(round.balls.size() == 1, "with no Multiball the first ball goes alone")


# --- helpers ---------------------------------------------------------------------------------------------------

## NUMBERS as a stats snapshot a check may change, with `stats` set on top: {&"bumper_count": 2}.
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


## An item of a kind at a point (FREE) or a brick cell (BRICK).
func _item(kind: StringName, at: Variant, rot := 0.0) -> Layout.Item:
	var item := Layout.Item.new()
	item.kind = Kinds.of(kind)
	if at is Vector2i:
		item.cell = at
	else:
		item.pos = at
	item.rot = rot
	return item


func _layout(items: Array) -> Layout:
	var layout := Layout.new()
	for item: Layout.Item in items:
		layout.add(item)
	return layout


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
	round.brick_broken.connect(func(cell: Vector2i, brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void: log.append("broke %s '%s' %d %s %d" % [cell, brick.kind, cause, var_to_str(dir), coins]))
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


## A closed pen of four walls around `centre`, turned by `turn` degrees. The inside is 102 x 102 units.
func _pen(centre: Vector2, turn: float) -> Layout:
	var items := []
	for wall: Array in [[Vector2(5, -56), 90.0], [Vector2(56, 5), 0.0], [Vector2(-5, 56), 90.0], [Vector2(-56, -5), 0.0]]:
		items.append(_item(&"wall", centre + (wall[0] as Vector2).rotated(deg_to_rad(turn)), wall[1] + turn))
	return _layout(items)


## The board for a pen at PEN: a solid brick at FAR and, in the pen's middle, a Booster brick that never breaks.
func _pen_board() -> Board:
	var b := _board({FAR: SOLID, PEN_BOOSTER: SOLID})
	b.bricks[PEN_BOOSTER].kind = &"booster"
	return b


# --- the shipped numbers ---------------------------------------------------------------------------------------

## What the rules need of data/balance.tres, whatever it is tuned to.
func _shipped() -> void:
	var s: Balance = load("res://data/balance.tres")
	for stat: StringName in NUMBERS:
		t.check(s.get(stat) != null, "Balance has the number %s" % stat)
	t.check(s.min_angle_horizontal <= s.paddle_max_angle and s.paddle_max_angle <= 90.0 - s.min_angle_vertical, "the paddle's steepest angle is a legal angle")
	t.check(s.boost_cap >= 1.0 and s.shockwave_boost >= 1.0, "a boost never slows a ball")
	t.check(s.black_hole_pull * s.black_hole_reach / 4.0 < 1.0, "a Black Hole's pull is gentle enough that no ball orbits it (Round, BLACK HOLES: r k(r) < 1)")
	t.check(Board.new().lane() - s.paddle_inset - s.paddle_thickness >= s.ball_size, "on a 16-row board a ball fits between the paddle's face and the grid, so nothing placed can wedge it there")
	t.check(s.launch_gap >= 0.0 and s.paddle_inset >= 0.0 and s.paddle_size > 0.0 and s.ball_speed > 0.0 and s.combo_breaks_per_step >= 1 and s.launch_sway > 0.0, "the ball starts in front of the paddle and moves, and its aim sways")


# --- the kinds -------------------------------------------------------------------------------------------------

func _kinds() -> void:
	var ids := func(kinds: Array) -> Array: return kinds.map(func(k: Kind) -> StringName: return k.id)
	t.check(ids.call(Kinds.placeables()) == [&"bumper", &"turret", &"valve_wall", &"hole", &"refresh"], "the placeables are the five of the kinds table, in tray order")
	t.check(ids.call(Kinds.bricks()) == [&"blast_brick", &"multiply_brick", &"valve_brick", &"volley_brick", &"zap_brick", &"gold", &"knockback", &"splitter", &"tough", &"booster", &"black_hole", &"cannon"], "the special bricks are the twelve of the kinds table, in roll order")
	# id: [placement, size, turn, rotatable, cue, hp, colour]
	var placeables := {
		&"bumper": [PlaceableKind.Placement.FREE, Vector2(30, 30), 45.0, false, Sfx.BUMPER, 1, &"placeable"],
		&"turret": [PlaceableKind.Placement.FREE, Vector2(64, 12), 0.0, true, &"", 5, &"placeable"],  # no cue: Sfx plays CANNON_FIRE from fired; hp: its hits once set up
		&"refresh": [PlaceableKind.Placement.BRICK, Vector2.ZERO, 0.0, false, Sfx.PLACE_ITEM, 1, &"placeable"],  # the cue of the bricks it brings back
		&"valve_wall": [PlaceableKind.Placement.FREE, Vector2(12, 64), 0.0, true, &"", 1, &"ability"],  # no cue: Sfx plays VALVE_BOUNCE from valve_bounced
		&"hole": [PlaceableKind.Placement.FREE, Vector2(24, 24), 0.0, false, &"", 1, &"placeable"],  # no cue: Sfx plays from hole_captured and hole_launched
	}
	for id: StringName in placeables:
		var k := Kinds.of(id) as PlaceableKind
		var want: Array = placeables[id]
		t.check(k != null and [k.placement, k.size, k.turn, k.rotatable, k.cue, k.hp, k.colour] == want and k.title != "",
				"the %s is as the kinds table has it" % id)
	# id: [colour, cue, worth, hp]. The tough brick has no colour: it is drawn in the HP steps.
	var bricks := {&"zap_brick": [&"ability", Sfx.SPLITTER, 1, 1], &"blast_brick": [&"ability", Sfx.SPLITTER, 1, 1], &"valve_brick": [&"ability", Sfx.SPLITTER, 1, 1], &"volley_brick": [&"ability", Sfx.SPLITTER, 1, 1], &"multiply_brick": [&"ability", Sfx.SPLITTER, 1, 1], &"gold": [&"coins", Sfx.GOLD_BRICK, 20, 1], &"knockback": [&"knockback", Sfx.KNOCKBACK_BRICK, 1, 1],
			&"tough": [&"", &"", 1, 3], &"splitter": [&"placeable", &"", 1, 1], &"booster": [&"placeable", Sfx.BOOSTER, 1, 3],
			&"black_hole": [&"placeable", Sfx.BLACK_HOLE_CAPTURE, 1, 1], &"cannon": [&"placeable", Sfx.CANNON_FIRE, 1, 1]}  # no Splitter cue: Sfx plays SPLITTER from ball_added
	for id: StringName in bricks:
		var k := Kinds.of(id) as BrickKind
		t.check(k != null and [k.colour, k.cue, k.worth, k.hp] == bricks[id] and k.title != "", "the %s brick is as the kinds table has it" % id)
	for k in Kinds.all():
		t.check(Palette.MEANINGS.has(k.colour) or (k is BrickKind and k.colour == &""), "%s's colour is a Palette meaning" % k.id)
	# The amount is pinned here and nowhere else: the other checks read it from the kind.
	t.check(Kinds.of(&"booster").get("boost") == 0.1, "the Booster adds 0.1, from its file")
	t.check(Kinds.of(&"splitter").get("spread") == 0.1, "each Splitter Spread copy gives 10%, from its file")


# --- building and the first step -------------------------------------------------------------------------------

func _build() -> void:
	var board := _board({FAR: SOLID})
	var stats := _stats()
	var round := Round.new(board, null, stats, 1)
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
	var stats := _sealed(board, {&"bumper_count": 1, &"wall_count": 2})
	var layout := _layout([_item(&"bumper", Vector2(300, 150)), _item(&"wall", Vector2(500, 380), 30.0), _item(&"wall", Vector2(200, 420), 90.0)])
	for dt: float in [TICK, 1.0 / 60.0, 1.0 / 37.0]:
		var round := Round.new(board, layout, stats, 1)
		var bounces := {Hit.Surface.WALL: 0, Hit.Surface.PADDLE: 0, Hit.Surface.ITEM: 0}
		round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: bounces[hit.surface] += 1)
		var worst := _speed_error(round, 30.0, dt)
		t.check(round.layout.items.size() == 3 and bounces.values().min() > 0 and round.board.bricks.size() < 6, "the speed check's round bounces off walls, the paddle, items and bricks (%s)" % [bounces])
		t.check(worst < NEAR, "a ball covers exactly speed x time in every step, through every bounce (off by %f at %d steps a second)" % [worst, roundi(1.0 / dt)])
		t.check(round.balls[0].boost == 1.0, "nothing but a boost changes a ball's speed")

	# Boosted: a ball penned in with a Booster reaches the cap and holds that speed.
	stats = _sealed(board, {&"booster_speed": 0.4, &"wall_count": 4})
	var round := Round.new(_pen_board(), _pen(PEN, 0.0), stats, 1)
	round.balls[0].put(PEN + Vector2(-31, 0), Vector2(0.8, 0.6))
	_run(round, 8.0)
	t.check(round.balls[0].boost == stats.boost_cap, "boosts stack up to the cap and stop there")
	var worst := _speed_error(round, 5.0, TICK)
	t.check(worst < NEAR and is_equal_approx(round.speed_of(round.balls[0]), stats.ball_speed * stats.boost_cap), "a boosted ball holds its boosted speed until the paddle (off by %f)" % worst)


# --- the paddle ------------------------------------------------------------------------------------------------

func _paddle() -> void:
	var board := _board({FAR: SOLID})
	var stats := _stats()
	for where: float in [-1.0, -0.5, 0.0, 0.25, 1.0, 1.1]:
		var out: Array[Vector2] = []
		for coming: float in [20.0, -45.0]:
			var round := Round.new(board, null, stats, 1)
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
	var round := Round.new(board, null, stats, 1)
	var ball := round.balls[0]
	ball.put(Vector2(20, round.paddle.y + 48.0 + 6.5), Vector2.LEFT.rotated(deg_to_rad(-10.0)))
	_run(round, 0.3)
	t.check(round.balls.is_empty() and round.over and round.reason == Round.End.BALL_LOST, "a ball that passes the paddle's end is lost")

	# The paddle's end is solid too.
	round = Round.new(board, null, stats, 1)
	ball = round.balls[0]
	var hits: Array[Hit] = []
	round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
	ball.put(Vector2(round.paddle.x - 3.0, round.paddle.y - 48.0 - 6.0 - 20.0), Vector2(-cos(deg_to_rad(70.0)), sin(deg_to_rad(70.0))))
	_run(round, 0.1)
	t.check(hits.size() == 1 and hits[0].surface == Hit.Surface.PADDLE and hits[0].normal == Vector2.UP and ball.dir.is_equal_approx(Vector2.RIGHT.rotated(deg_to_rad(-stats.paddle_max_angle))),
			"a ball that comes down on the paddle's top end is sent back up and toward the board")

	# The paddle moving onto a ball beside it bounces the ball once and lets it out.
	round = Round.new(board, null, stats, 1)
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
	round = Round.new(board, null, stats, 1)
	round.step(0.1, INF)
	t.check(is_equal_approx(round.paddle.y, 256.0 + stats.paddle_speed * 0.1), "the paddle moves toward its target at paddle_speed")
	round.step(0.01, round.paddle.y - 1.0)
	t.check(is_equal_approx(round.paddle.y, 256.0 + stats.paddle_speed * 0.1 - 1.0), "the paddle stops on a target it can reach")
	round = Round.new(board, null, stats, 1)
	round.step(10.0, -INF)
	t.check(round.paddle.y == 0.0, "the paddle stops with its centre at the top wall")


# --- minimum angles --------------------------------------------------------------------------------------------

func _angles() -> void:
	var bricks := {FAR: SOLID}
	for column in range(36, 44):
		for row in 8:
			bricks[Vector2i(column, row)] = 1 + (column + row) % 3
	var board := _board(bricks)
	var stats := _sealed(board, {&"bumper_count": 3, &"booster_count": 1, &"wall_count": 2, &"block_count": 1, &"splitter_count": 1, &"shockwave": 1})
	var layout := _layout([_item(&"bumper", Vector2(200, 120)), _item(&"bumper", Vector2(260, 400)), _item(&"bumper", Vector2(450, 250)),
			_item(&"wall", Vector2(120, 300), 15.0), _item(&"wall", Vector2(500, 100), 75.0), _item(&"block", Vector2i(30, 5))])
	var round := Round.new(board, layout, stats, 3)
	round.balls[0].charge = &"blast"  # its first brick throws it (shockwave)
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
	t.check(round.layout.items.size() == 6 and seen[0] > 300 and round.balls.size() == 2, "the angle check's round has its items, its second ball and its bounces (%d items, %d balls, %d)" % [round.layout.items.size(), round.balls.size(), seen[0]])
	t.check(bad.is_empty(), "after every bounce and throw a ball is at least %.0f degrees from level and %.0f from upright (saw %s)" % [stats.min_angle_horizontal, stats.min_angle_vertical, bad.slice(0, 5)])

	# A bounce that needs no nudge is an exact mirror.
	round = Round.new(_board({FAR: SOLID}), null, _sealed(board), 1)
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
			var round := Round.new(board, null, stats, 1)
			var ball := round.balls[0]
			ball.put(Vector2(100, 200), Vector2(0.8, 0.6))
			var out := 0
			for i in 600:
				round.step(dt, round.paddle.y)
				if ball.pos.x < round.paddle.x + 6.0 - NEAR or ball.pos.x > 40 * 16 - 6.0 + NEAR or ball.pos.y < 6.0 - NEAR or ball.pos.y > 512.0 - 6.0 + NEAR:
					out += 1
			t.check(out == 0 and round.balls.size() == 1, "a ball at %d units a second and %d steps a second stays between the paddle, the walls and a brick" % [speed, roundi(1.0 / dt)])

	# The back wall, with no brick in the way.
	var round := Round.new(_board({FAR: SOLID}), null, _sealed(board), 1)
	round.stats.ball_speed = 6000.0
	round.balls[0].put(Vector2(100, 200), Vector2(0.8, 0.6))
	var past := 0
	for i in 600:
		round.step(1.0 / 30.0, round.paddle.y)
		if round.balls[0].pos.x > 1024.0 - 6.0 + NEAR:
			past += 1
	t.check(past == 0, "a fast ball stays in front of the back wall")

	# Placed items: a ball penned in by four walls, boosted to the cap by going through a Booster brick, never
	# gets out. Square on, and turned.
	for turn: float in [0.0, 30.0, 45.0]:
		for dt: float in [1.0 / 240.0, 1.0 / 60.0, 1.0 / 20.0]:
			var stats := _sealed(board, {&"booster_speed": 0.4, &"wall_count": 4})
			round = Round.new(_pen_board(), _pen(PEN, turn), stats, 1)
			var ball := round.balls[0]
			ball.put(PEN + Vector2(-35, 0).rotated(deg_to_rad(turn)), Vector2(0.8, 0.6))
			var out := 0
			var top := 1.0
			for i in 1200:
				round.step(dt, round.paddle.y)
				top = maxf(top, ball.boost)
				var inside := (ball.pos - PEN).rotated(deg_to_rad(-turn))
				if absf(inside.x) > 51.0 - 6.0 + NEAR or absf(inside.y) > 51.0 - 6.0 + NEAR:
					out += 1
			t.check(round.layout.items.size() == 4, "the pen turned %d degrees fits: walls that touch do not overlap" % turn)
			t.check(out == 0 and top == stats.boost_cap, "a ball at the boost cap and %d steps a second stays inside a pen turned %d degrees, through its Booster" % [roundi(1.0 / dt), turn])


# --- the same, on boards made at random ------------------------------------------------------------------------

## Rounds on random boards with random items, speeds and step sizes. Every ball's whole path, through each point
## it bounced at, is cut into points 1.5 units apart, and each point is tested for overlap the slow way, with none
## of the sweep's own geometry. Thinner than anything on the board, so nothing is passed through unseen.
func _fuzz() -> void:
	var wrong: Array[String] = []
	var seen := {&"points": 0, &"contacts": 0, &"balls": 0, &"open": 0}
	for trial in 16:
		_fuzz_round(trial, wrong, seen)
	t.check(seen.points > 100000 and seen.contacts > 3000 and seen.balls >= 3 and seen.open >= 3, "the random rounds cover ground (%s)" % seen)
	t.check(wrong.is_empty(), "on random boards a ball's path never overlaps a brick, a wall, the paddle or an item, its speed holds and its angles are legal (%d wrong, first: %s)" % [wrong.size(), wrong.slice(0, 3)])


func _fuzz_round(p_seed: int, wrong: Array[String], seen: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	var board := Board.new([16, 18][rng.randi() % 2])
	var density := rng.randf_range(0.03, 0.5)
	for column in range(4, board.cols):
		for row in board.rows / 2:
			if rng.randf() < density:
				board.bricks[Vector2i(column, row)] = Brick.new([1, 1, 2, 3, SOLID][rng.randi() % 5])
	var stats := _stats({&"bumper_count": 4, &"booster_count": 4, &"wall_count": 4, &"block_count": 4, &"splitter_count": 4, &"zap_brick_count": rng.randi() % 4,
			&"knockback_count": rng.randi() % 2, &"shockwave": rng.randi() % 2, &"combo_rank": rng.randi() % 4, &"ball_speed": rng.randf_range(300.0, 1700.0)})
	var sealed := rng.randf() < 0.6
	if sealed:
		stats.paddle_size = board.size().y
	else:
		seen.open += 1
	var layout := Layout.new()
	for i in 60:
		var kind := Kinds.placeables()[rng.randi() % 4]
		var item := _item(kind.id, Vector2(rng.randf(), rng.randf()) * board.size(), rng.randi() % 24 * 15.0 if kind.rotatable else 0.0)
		item.cell = board.cell_at(item.pos)
		if layout.fits(item, board, stats):
			layout.add(item)
	var round := Round.new(board, layout, stats, p_seed)
	var dt: float = [1.0 / 240.0, 1.0 / 120.0, 1.0 / 60.0, 1.0 / 30.0, 0.1][rng.randi() % 5]
	# Not `round` itself in the lambdas: a round that holds a lambda that holds the round is never freed.
	var live := round.board
	var balls := round.balls
	var solids := round.layout.items.filter(func(item: Layout.Item) -> bool: return item.kind.placement == PlaceableKind.Placement.FREE)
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
				var what := _overlap(from.lerp(ball.pos, float(i) / maxi(cuts, 1)), ball.size * 0.5, live, solids, left)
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
	round.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Vector2i]) -> void:  # a Shockwave may be about to throw them
		for ball: Ball in balls:
			skip[ball.id] = true)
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
		if round.can_launch():  # a power caught goes at once, a new ball off the paddle (follow skips its first step)
			round.launch()
		follow.call()
		seen.balls = maxi(seen.balls, balls.size())
		for ball in balls:
			if not skip.has(ball.id) and absf(length[ball.id] - round.speed_of(ball) * dt) > 0.02:
				say.call("a ball went %f in a step, not %f" % [length[ball.id], round.speed_of(ball) * dt])


## What a ball centred on `point` is inside of by more than a rounding error, or "" for nothing.
func _overlap(point: Vector2, half: float, board: Board, solids: Array, left: float) -> String:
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
			if brick and not Kinds.gate(brick.kind):  # a ball goes through a Booster (Round, GATE BRICKS)
				return "into the brick %s at %s" % [Vector2i(column, row), point]
	for item: Layout.Item in solids:
		if point.distance_to(item.pos) > 80.0:
			continue
		if not Geometry2D.intersect_polygons(Collide.box(square), item.outline()).is_empty():
			return "into a %s at %s" % [item.kind.id, point]
	return ""


# --- a ball in a gap that closes -------------------------------------------------------------------------------

func _wedge() -> void:
	# On a board of 12 rows the paddle's face is less than a ball away from the grid, so an item can close a gap
	# against it. The paddle does not mirror a ball, and here it sends it up into the gap again every time.
	var board := _board({Vector2i(47, 0): SOLID}, 12)
	var round := Round.new(board, _layout([_item(&"wall", Vector2(24, 60), -20.0)]), _sealed(board, {&"wall_count": 1}), 1)
	var ball := round.balls[0]
	var bounces := [0]
	round.ball_bounced.connect(func(_b: Ball, _h: Hit) -> void: bounces[0] += 1)
	ball.put(Vector2(20, 100), Vector2(-0.8, -0.6))
	_run(round, 1.0)
	t.check(round.layout.items.size() == 1 and bounces[0] > 20, "the wedge check's ball goes up into the gap between the paddle and a wall (%d bounces)" % bounces[0])
	t.check(bounces[0] < 200 and ball.pos.x > 100.0, "a ball wedged where two surfaces close on it is let out, not left bouncing on the spot (%d bounces, now at %s)" % [bounces[0], ball.pos])

	# A slot: the paddle's end stops 0.03 more than a ball's width from the bottom wall, with a ball between them
	# heading for the board. Zigzagging out at 45 degrees would take some 400 bounces.
	board = _board({FAR: SOLID})
	var stats := _stats()
	round = Round.new(board, null, stats, 1)
	round.ball_bounced.connect(func(_b: Ball, _h: Hit) -> void: bounces[0] += 1)
	ball = round.balls[0]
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
	for cell: Vector2i in [Vector2i(31, 2), Vector2i(36, 6)]:
		board.bricks[cell].kind = &"zap_brick"
		board.bricks[cell].hp = 1
	var stats := _sealed(board, {&"bumper_count": 1, &"booster_count": 1, &"wall_count": 1, &"combo_rank": 1, &"shockwave": 1})
	var layout := _layout([_item(&"bumper", Vector2(200, 130)), _item(&"wall", Vector2(250, 400), 30.0)])
	var logs := []
	for rate: int in [60, 120, 240]:
		var round := Round.new(board, layout, stats, 9)
		round.balls[0].charge = &"blast"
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
	var stats := _stats({&"bumper_count": 2, &"booster_count": 1, &"wall_count": 2, &"block_count": 2, &"splitter_count": 6, &"zap_brick_count": 3,
			&"gold_count": 1, &"knockback_count": 4, &"combo_rank": 2, &"shockwave": 1, &"paddle_speed": 900.0})
	var layout := _layout([_item(&"bumper", Vector2(70, 90)), _item(&"bumper", Vector2(800, 420)),
			_item(&"wall", Vector2(90, 440), 60.0), _item(&"wall", Vector2(900, 150), 15.0),
			_item(&"block", Vector2i(11, 2)), _item(&"block", Vector2i(11, 5))])
	var play := func(p_seed: int) -> Array[String]:
		var round := Round.new(board, layout, stats, p_seed)
		round.balls[0].charge = &"blast"
		var log := _events(round)
		log.append("items %d" % round.layout.items.size())
		for i in 6000:
			# The paddle follows the last ball that is coming back, with a wobble so it also misses.
			var target := round.paddle.y + sin(i * 0.05) * 44.0
			for ball in round.balls:
				if ball.dir.x < 0.0:
					target = ball.pos.y + sin(i * 0.05) * 44.0
			round.step(TICK, target)
		log.append("coins %d left %d balls %d" % [round.coins, round.board.bricks.size(), round.balls.size()])
		return log
	var log: Array[String] = play.call(78)
	var seen := {}
	for line in log:
		seen[line.get_slice(" ", 0)] = true
	t.check(log[0] == "items 6" and log.size() > 100 and seen.has_all(["hit", "broke", "bounce", "added", "lost", "exploded", "combo", "ended"]),
			"the determinism round does a bit of everything (%d events: %s)" % [log.size(), seen.keys()])
	t.check(play.call(78) == log, "the same board, layout, stats, seed and paddle input give the same events, to the last digit")
	t.check(play.call(79) != log, "another seed gives another round")


# --- one brick hit ---------------------------------------------------------------------------------------------

func _brick_hits() -> void:
	var cell := Vector2i(20, 3)  # its rectangle is (320, 192) to (336, 256)
	var board := _board({FAR: SOLID, cell: 3})
	var stats := _sealed(board)
	var round := Round.new(board, null, stats, 1)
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
			t.check(log.size() == 1 and log[0].begins_with("broke (20, 3) '' 0 %s 1" % var_to_str(coming)), "the last hit breaks the brick and passes on the ball's direction of travel")
			t.check(gone_when_told[0] and round.board.brick(cell) == null, "a broken brick is off the board by the time brick_broken is heard")
	t.check(board.brick(cell).hp == 3, "the round plays on its own copy of the board")

	# The top face.
	round = Round.new(board, null, stats, 1)
	ball = round.balls[0]
	coming = Vector2.from_angle(deg_to_rad(60.0))
	ball.put(Vector2(328, 186) - coming * 30.0, coming)
	_run(round, 0.1)
	t.check(ball.dir == Vector2(coming.x, -coming.y) and round.board.brick(cell).hp == 2, "a hit on a brick's top face turns the ball up and leaves its left and right alone")

	# Dead on a corner, and a hair to either side of it: one edge, one hit.
	for off: float in [0.0, 0.004, -0.004]:
		round = Round.new(board, null, stats, 1)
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
		round = Round.new(pair, null, stats, 1)
		ball = round.balls[0]
		log = _events(round)
		coming = Vector2.from_angle(deg_to_rad(10.0))
		ball.put(Vector2(314, case[0]) - coming * 30.0, coming)
		_run(round, 0.1)
		t.check(log == ["hit %s 2 0" % case[1]], "a ball that lands across two bricks hits only the one more of it is on")

	# A seam in a floor of bricks is not an edge: a ball that reaches it exactly still bounces off the top.
	var floor_board := _board({FAR: SOLID, Vector2i(20, 3): 3, Vector2i(21, 3): 3})
	round = Round.new(floor_board, null, stats, 1)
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
		var round := Round.new(full, null, _stats(), 1)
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

	# The Blast ability turns the blast_size stat, in squares, into units.
	for size: float in [1.0, 1.5]:
		var board := full.copy()
		var round := Round.new(board, null, _stats({&"blast_size": size}), 1)
		var log := _events(round)
		Kinds.of(&"blast").fire(round, Vector2i(30, 4), Vector2.RIGHT, null)
		t.check(log.has("exploded (488.0, 288.0) %s %d" % [size * 64.0, 27 if size == 1.0 else 65]), "a Blast at Blast Size %.1f reaches %d units" % [size, size * 64.0])

	# A brick a blast breaks is thrown away from the blast's centre, and sets nothing off.
	var board := _board({FAR: SOLID, Vector2i(30, 4): 1, Vector2i(33, 4): 1})
	board.bricks[Vector2i(33, 4)].kind = &"zap_brick"
	var round := Round.new(board, null, _stats(), 1)
	var log := _events(round)
	round.blast(Vector2i(30, 4), 64.0)
	var dirs := log.filter(func(line: String) -> bool: return line.begins_with("broke (33, 4)"))
	t.check(dirs.size() == 1 and var_to_str(Vector2.RIGHT) in dirs[0], "a brick broken by a blast is thrown away from the blast's centre")
	t.check(log.filter(func(line: String) -> bool: return line.begins_with("exploded")).size() == 1, "a blast sets off no other blast")


# --- abilities -------------------------------------------------------------------------------------------------

## Round.zap: every other brick in the brick row within zap_range columns takes zap_damage hits, from the paddle
## side to the back wall, after `zapped` names them.
func _zap() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 4): 3, Vector2i(20, 4): 1, Vector2i(40, 4): 1, Vector2i(50, 4): 2, Vector2i(20, 3): 1, Vector2i(20, 5): 1})
	var round := Round.new(board, null, _stats(), 1)
	var log := _events(round)
	var told := []
	var live := round.board
	round.zapped.connect(func(cell: Vector2i, cells: Array[Vector2i]) -> void:
		told.append([cell, cells.duplicate(), cells.all(func(c: Vector2i) -> bool: return live.brick(c).hp == board.brick(c).hp)]))
	round.zap(Vector2i(20, 4))
	t.check(told == [[Vector2i(20, 4), [Vector2i(10, 4), Vector2i(40, 4), Vector2i(50, 4)], true]], "zapped names the bricks about to be hit, paddle side first, while they are untouched")
	t.check(log == ["hit (10, 4) 2 2", "broke (40, 4) '' 2 %s 1" % var_to_str(Vector2.RIGHT), "hit (50, 4) 1 2"] and round.board.brick(Vector2i(20, 4)) != null,
			"a Zap hits every other brick in its brick row once, from the paddle side to the back wall, and no other row, nor its own brick")
	round = Round.new(board, null, _stats({&"zap_range": 10.0, &"zap_damage": 3.0}), 1)
	log = _events(round)
	round.zap(Vector2i(20, 4))
	t.check(log == ["hit (10, 4) 2 2", "hit (10, 4) 1 2", "broke (10, 4) '' 2 %s 1" % var_to_str(Vector2.LEFT)], "zap_range limits the columns and zap_damage gives each brick that many hits; one on the paddle side is thrown left")


## The powers, and the charged hit: a powered ball's first hit on a level brick fires the power there.
func _abilities() -> void:
	for id: StringName in [&"zap", &"blast"]:
		var k := Kinds.of(id)
		t.check(k is AbilityKind and k.colour == &"ability" and k.cue == &"" and k.title != "", "the %s is a power as the kinds table has it" % id)
		var brick := Kinds.of(StringName(id + "_brick"))
		t.check(brick is BrickKind and brick.get(&"power") == k, "the %s brick drops the %s" % [id, id])
	var round := Round.new(_board({FAR: SOLID}), null, _stats(), 1)
	round.hold()
	round.launch()
	t.check(round.balls[0].charge == &"", "the first ball leaves plain")

	# The charged hit. A ball along brick row 3 hits (30, 3) first.
	var shoot := func(id: StringName, b: Board, layout: Layout) -> Array:
		var r := Round.new(b, layout, _sealed(b, {&"block_count": 1}), 1)
		var events := _events(r)
		r.zapped.connect(func(cell: Vector2i, cells: Array[Vector2i]) -> void: events.append("zapped %s %d" % [cell, cells.size()]))
		var ball := r.balls[0]
		ball.put(Vector2(340, 224), Vector2.RIGHT)
		ball.charge = id
		_run(r, 0.3)
		return [r, ball, events]
	var row := {FAR: SOLID, Vector2i(30, 3): 2, Vector2i(35, 3): 1, Vector2i(40, 3): 2}
	var shot: Array = shoot.call(&"zap", _board(row), null)
	var events: Array = shot[2]
	t.check(events.slice(0, 4) == ["hit (30, 3) 1 0", "zapped (30, 3) 2", "broke (35, 3) '' 2 %s 1" % var_to_str(Vector2.RIGHT), "hit (40, 3) 1 2"] and shot[1].charge == &"",
			"a charged ball's hit on a level brick lands first, then the charge is spent and its ability fires there (%s)" % [events])
	t.check(events.count("zapped (30, 3) 2") == 1, "a spent charge fires once")
	shot = shoot.call(&"blast", _board({FAR: SOLID, Vector2i(30, 3): 3, Vector2i(31, 3): 1}), null)
	t.check(shot[2].has("exploded (488.0, 224.0) 64.0 2") and shot[0].board.brick(Vector2i(30, 3)).hp == 1 and shot[0].board.brick(Vector2i(31, 3)) == null,
			"a Blast goes off at the brick the charge hit, which is in the blast too while it stands (%s)" % [shot[2]])
	shot = shoot.call(&"blast", _board({FAR: SOLID, Vector2i(30, 3): 1, Vector2i(31, 3): 1}), null)
	t.check(shot[2].has("exploded (488.0, 224.0) 64.0 1") and shot[0].board.brick(Vector2i(31, 3)) == null, "a Blast still goes off where the brick the charge broke was")
	shot = shoot.call(&"zap", _board(row), _layout([_item(&"block", Vector2i(25, 3))]))
	t.check(shot[2][0].begins_with("broke (25, 3) 'block'") and shot[1].charge == &"zap" and not shot[2].any(func(e: String) -> bool: return e.begins_with("zapped")),
			"a placed brick does not spend a charge: the ball bounces back still charged (%s)" % [shot[2]])
	# A Splitter is a level brick (redesign.md, "Special bricks"): the charge is spent on it, and it still splits.
	var split := _board(row.merged({Vector2i(25, 3): 1}))
	split.bricks[Vector2i(25, 3)].kind = &"splitter"
	shot = shoot.call(&"zap", split, null)
	var r: Round = shot[0]
	var events_split: Array = shot[2]
	t.check(events_split[0].begins_with("broke (25, 3) 'splitter'") and events_split.has("zapped (25, 3) 3") and r.balls.all(func(b: Ball) -> bool: return b.charge == &"")
			and events_split.any(func(e: String) -> bool: return e.begins_with("added")), "a charged ball spends its charge on a Splitter, which still splits it (%s)" % [events_split])


# --- Shockwave -------------------------------------------------------------------------------------------------

func _shockwave() -> void:
	var board := _board({FAR: SOLID})
	var centre := Vector2(488, 224)  # of brick cell (30, 3); a reach of 64 makes the blast (416, 128) to (560, 320)
	var stats := _sealed(board, {&"shockwave": 1})
	var round := Round.new(board, null, stats, 1)
	var ball := round.balls[0]
	var outside := round.add_ball(Vector2(570, 200), Vector2(-0.6, 0.8))
	ball.put(Vector2(500, 200), Vector2(-0.6, 0.8))
	round.blast(Vector2i(30, 3), 64.0)
	t.check(ball.dir.is_equal_approx((ball.pos - centre).normalized()) and ball.boost == stats.shockwave_boost, "a Shockwave throws a ball in the blast straight away from its centre, with the boost")
	t.check(outside.dir == Vector2(-0.6, 0.8) and outside.boost == 1.0, "a ball outside the blast is left alone")
	var from := ball.pos
	round.step(TICK, round.paddle.y)
	t.check((ball.pos - from).is_equal_approx(ball.dir * stats.ball_speed * stats.shockwave_boost * TICK), "a thrown ball moves along the throw at the boosted speed")
	round.blast(Vector2i(30, 3), 64.0)
	t.check(ball.boost == stats.boost_cap, "a second Shockwave stops at the boost cap")
	ball.put(centre + Vector2(0, -40), Vector2(0.6, 0.8))
	round.blast(Vector2i(30, 3), 64.0)
	t.check(is_equal_approx(_angle(ball.dir), 90.0 - stats.min_angle_vertical) and ball.dir.y < 0.0, "a throw straight up is nudged to the minimum angle")

	round = Round.new(board, null, _sealed(board), 1)
	ball = round.balls[0]
	ball.put(Vector2(500, 200), Vector2(-0.6, 0.8))
	round.blast(Vector2i(30, 3), 64.0)
	t.check(ball.dir == Vector2(-0.6, 0.8) and ball.boost == 1.0, "without the Shockwave upgrade a blast leaves balls alone")

	# Through a Blast charge, carried by the ball into a brick.
	board = _board({FAR: SOLID, Vector2i(30, 3): 1})
	round = Round.new(board, null, stats, 1)
	ball = round.balls[0]
	ball.charge = &"blast"
	var coming := Vector2.from_angle(deg_to_rad(30.0))
	ball.put(Vector2(474, 214) - coming * 20.0, coming)
	_run(round, 0.05)
	t.check(ball.boost == stats.shockwave_boost and ball.dir.is_equal_approx((Vector2(474, 214) - centre).normalized()), "a ball whose Blast goes off is thrown back from it")


## Only the Rear Paddle's boost is lost when the ball touches the paddle or is caught (CATCH). Every other boost
## lasts the round (Round.add_kept_boost); a Shockwave keeps its whole rise, the part on the Rear Paddle's too.
func _kept_boosts() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"shockwave": 1, &"shockwave_boost": 1.25, &"rear_paddle": 0.4, &"catch": 1.0})
	for catching: bool in [false, true]:
		var round := Round.new(board, null, stats, 1)
		var ball := round.balls[0]
		ball.put(Vector2(500, 200), Vector2(-0.6, 0.8))
		round.blast(Vector2i(30, 3), 64.0)
		ball.put(Vector2(1000, 256), Vector2(0.8, 0.6))
		_run(round, 0.05)
		t.check(ball.dir.x < 0.0 and is_equal_approx(ball.boost, 1.65) and is_equal_approx(ball.kept, 1.25),
				"the Rear Paddle adds to a Shockwave's boost, and only the Shockwave's is kept (%f, %f)" % [ball.boost, ball.kept])
		ball.put(Vector2(500, 200), Vector2(-0.6, 0.8))
		round.blast(Vector2i(30, 3), 64.0)
		t.check(is_equal_approx(ball.boost, 2.0625) and is_equal_approx(ball.kept, 1.6625), "a Shockwave on top keeps its whole rise (%f, %f)" % [ball.boost, ball.kept])
		round.catching = catching
		ball.put(Vector2(round.paddle.x + 40.0, round.paddle.y), Vector2.LEFT)
		_run(round, 0.2)
		t.check(round.caught_balls.has(ball) == catching and is_equal_approx(ball.boost, 1.6625),
				"%s, the ball loses the Rear Paddle's 0.4 and keeps the rest (%f)" % ["caught" if catching else "off the paddle", ball.boost])


# --- what each placeable does ----------------------------------------------------------------------------------

func _placeables() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"bumper_count": 1, &"wall_count": 1})
	var at := Vector2(400, 256)
	var shoot := func(item: Layout.Item, from: Vector2, dir: Vector2) -> Array:
		var round := Round.new(board, _layout([item]), stats, 1)
		var hits: Array[Hit] = []
		round.ball_bounced.connect(func(_b: Ball, hit: Hit) -> void: hits.append(hit))
		round.balls[0].put(from, dir)
		_run(round, 0.15)
		return [round.balls[0], hits]

	# Bumper: a diamond. A face bounces the ball; the point of the diamond meets the ball's flat side.
	var bumper := _item(&"bumper", at)
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	var shot: Array = shoot.call(bumper, Vector2(340, 240), coming)
	var hit: Hit = shot[1][0]
	var face := Vector2(-1, -1).normalized()
	t.check(shot[1].size() == 1 and hit.surface == Hit.Surface.ITEM and hit.item == bumper and hit.normal.is_equal_approx(face), "a ball bounces off the Bumper's slanted face")
	t.check(shot[0].dir.is_equal_approx(Vector2(-cos(deg_to_rad(70.0)), -sin(deg_to_rad(70.0)))) and shot[0].boost == 1.0,
			"off that face it leaves mirrored, nudged from near upright to the minimum angle on the side the face looks to, at the same speed")
	t.check(absf((hit.point - at).dot(face) - (15.0 + 6.0 * sqrt(2.0))) < NEAR, "the ball's corner is on the Bumper's face when it bounces")
	shot = shoot.call(bumper, Vector2(340, 256) - coming * 5.0, coming)
	hit = shot[1][0]
	t.check(hit.normal == Vector2.LEFT and shot[0].dir == Vector2(-coming.x, coming.y) and absf(hit.point.x - (400.0 - 15.0 * sqrt(2.0) - 6.0)) < NEAR, "the point of the Bumper turns back a ball that meets it flat on")

	# Wall: straight on, turned a quarter, and at an angle.
	var wall := _item(&"wall", at)
	shot = shoot.call(wall, Vector2(340, 240), coming)
	hit = shot[1][0]
	t.check(hit.item == wall and hit.normal == Vector2.LEFT and hit.point.x == 400.0 - 5.0 - 6.0 and shot[0].dir == Vector2(-coming.x, coming.y) and shot[0].boost == 1.0, "a ball bounces off an upright wall's face like off the arena's")
	wall = _item(&"wall", at, 90.0)
	coming = Vector2.from_angle(deg_to_rad(50.0))
	shot = shoot.call(wall, Vector2(380, 200), coming)
	hit = shot[1][0]
	t.check(hit.normal == Vector2.UP and absf(hit.point.y - (256.0 - 5.0 - 6.0)) < NEAR and shot[0].dir == Vector2(coming.x, -coming.y), "a wall turned a quarter is a level wall")
	wall = _item(&"wall", at, 30.0)
	coming = Vector2.from_angle(deg_to_rad(10.0))
	shot = shoot.call(wall, Vector2(340, 250), coming)
	hit = shot[1][0]
	face = Vector2.LEFT.rotated(deg_to_rad(30.0))
	t.check(hit.normal.is_equal_approx(face) and shot[0].dir.is_equal_approx(coming.bounce(face)), "a wall turned 30 degrees bounces the ball off its turned face")


func _refresh() -> void:
	# Around the block at (25, 3): (24, 3) a gold brick and (26, 3) a 2 HP brick, both 256 away (squared,
	# centre to centre), then (25, 2) and the placed block (25, 4) at 4096, then (20, 3) and (30, 3) at 6400. (25, 1)
	# stands.
	var block := Vector2i(25, 3)
	var board := _board({FAR: SOLID, Vector2i(24, 3): 1, Vector2i(26, 3): 2, Vector2i(25, 2): 1, Vector2i(25, 1): 1, Vector2i(20, 3): 1, Vector2i(30, 3): 1})
	board.bricks[Vector2i(24, 3)].kind = &"gold"
	var stats := _sealed(board, {&"refresh_count": 1, &"block_count": 1, &"refresh_size": 3.0})
	stats.ball_speed = 0.0
	var layout := _layout([_item(&"refresh", block), _item(&"block", Vector2i(25, 4))])
	var round := Round.new(board, layout, stats, 1)
	t.check(round.broken_near(block, 3).is_empty(), "nothing is broken yet, so there is nothing to bring back")
	for cell: Vector2i in [Vector2i(26, 3), Vector2i(26, 3), Vector2i(25, 2), Vector2i(25, 4), Vector2i(24, 3), Vector2i(20, 3), Vector2i(30, 3)]:
		round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	var nearest: Array[Vector2i] = [Vector2i(24, 3), Vector2i(26, 3), Vector2i(25, 2), Vector2i(20, 3), Vector2i(30, 3)]
	t.check(round.broken_near(block, 3) == nearest.slice(0, 3) and round.broken_near(block, 9) == nearest,
			"the broken level cells nearest the block, a tie to the lower column and then the lower row; never a placed brick's (%s)" % [round.broken_near(block, 9)])
	var ball := round.balls[0]
	ball.put(round.board.cell_rect(Vector2i(24, 3)).get_center() + Vector2(-13, 0), Vector2.LEFT)
	t.check(round.broken_near(block, 3) == [Vector2i(26, 3), Vector2i(25, 2), Vector2i(20, 3)], "a cell a ball overlaps is skipped")
	t.check(round.restore(block, [Vector2i(24, 3), Vector2i(25, 1), Vector2i(25, 4), Vector2i(26, 3)]) == [Vector2i(26, 3)],
			"restore brings back only a broken level cell: not one a ball is over, one still standing or a placed brick's")
	var back := round.board.brick(Vector2i(26, 3))
	t.check(back.hp == 1 and back.kind == &"" and not back.placed, "it comes back a plain 1 HP level brick")
	ball.put(round.board.cell_rect(Vector2i(24, 3)).get_center() + Vector2(-14, 0), Vector2.LEFT)
	t.check(round.restorable(Vector2i(24, 3)), "a ball that only touches the cell does not keep it")

	# Only a ball's hit, and only when ready: then the cooldown, 4 s.
	var log := _events(round)
	var heard := []
	round.restored.connect(func(cell: Vector2i, cells: Array[Vector2i]) -> void: heard.append([cell, cells.duplicate()]))
	round.hit_brick(block, Round.Cause.BLAST, Vector2.RIGHT)
	round.hit_brick(block, Round.Cause.ZAP, Vector2.RIGHT)
	t.check(heard.is_empty() and round.board.brick(block).hp == 1 and log.size() == 2, "a blast or a Zap hits the block and brings nothing back")
	round.hit_brick(block, Round.Cause.BALL, Vector2.RIGHT)
	t.check(heard == [[block, [Vector2i(24, 3), Vector2i(25, 2), Vector2i(20, 3)]]] and round.board.brick(Vector2i(24, 3)).kind == &"",
			"a ball's hit brings back the nearest three, and the gold brick comes back plain (%s)" % [heard])
	t.check(round.board.brick(block).ready_at == 4.0, "then it waits 4 s")
	# Returns the steps at which a ball's hit, one every step, brought bricks back; each time they break again.
	var refreshes := func(seconds: float) -> Array:
		var r := Round.new(board, layout, stats, 1)
		for cell: Vector2i in [Vector2i(26, 3), Vector2i(26, 3), Vector2i(24, 3), Vector2i(20, 3), Vector2i(30, 3)]:
			r.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
		var at := []
		for i in roundi(seconds / TICK):
			r.step(TICK, r.paddle.y)
			r.hit_brick(block, Round.Cause.BALL, Vector2.RIGHT)
			for cell in r.level_cells:
				if r.board.brick(cell) and cell.y == 3:
					at.append(i + 1)
					r.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
		return at.reduce(func(seen: Array, step: int) -> Array: return seen if seen.has(step) else seen + [step], [])
	t.check(refreshes.call(10.0) == [1, 481, 961], "every 4 s while it is hit all the time")

	# A brick brought back scores and counts toward a clear.
	round = Round.new(_board({Vector2i(20, 3): 1}), _layout([_item(&"refresh", block)]), stats, 1)
	round.hit_brick(Vector2i(20, 3), Round.Cause.BLAST, Vector2.RIGHT)
	var coins := round.coins
	round.hit_brick(block, Round.Cause.BALL, Vector2.RIGHT)
	round.step(TICK, round.paddle.y)
	t.check(not round.over and round.board.brick(Vector2i(20, 3)) != null, "the level is not cleared while a brick brought back stands")
	round.hit_brick(Vector2i(20, 3), Round.Cause.BLAST, Vector2.RIGHT)
	round.step(TICK, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.coins > coins and round.tally.score == 2, "breaking it scores, and then the board is cleared")

	# A real ball bounces off it and sets it off. (25, 2) stands in this round.
	var played := func() -> Array:
		var s := stats.duplicate() as Balance
		s.ball_speed = 560.0
		var r := Round.new(board, layout, s, 1)
		for cell: Vector2i in [Vector2i(26, 3), Vector2i(26, 3), Vector2i(24, 3), Vector2i(20, 3), Vector2i(30, 3)]:
			r.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
		var seen := []
		r.restored.connect(func(cell: Vector2i, cells: Array[Vector2i]) -> void: seen.append([cell, cells.duplicate()]))
		var coming := Vector2.from_angle(deg_to_rad(10.0))
		r.balls[0].put(Vector2(394, 220) - coming * 20.0, coming)
		_run(r, 0.05)
		return seen
	var first: Array = played.call()
	t.check(first == [[block, [Vector2i(26, 3), Vector2i(20, 3), Vector2i(30, 3)]]] and played.call() == first,
			"a ball's bounce off the block brings bricks back, the same every time, but not (24, 3), which the ball is in (%s)" % [first])


# --- several balls ---------------------------------------------------------------------------------------------

func _balls() -> void:
	var board := _board({FAR: SOLID})
	var round := Round.new(board, null, _stats(), 1)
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


# --- special bricks --------------------------------------------------------------------------------------------

func _specials() -> void:
	var bricks := {}
	for column in range(20, 30):
		for row in 4:
			bricks[Vector2i(column, row)] = 4
	var board := _board(bricks)
	var stats := _stats({&"zap_brick_count": 2, &"gold_count": 2, &"knockback_count": 3, &"tough_count": 2, &"bumper_count": 1, &"block_count": 1})
	var picks := func(round: Round) -> Dictionary:
		var out := {}
		for cell: Vector2i in round.board.bricks:
			if round.board.brick(cell).kind != &"":
				out[cell] = round.board.brick(cell).kind
		return out
	var round := Round.new(board, null, stats, 5)
	var got: Dictionary = picks.call(round)
	t.check(got.values().count(&"zap_brick") == 2 and got.values().count(&"gold") == 2 and got.values().count(&"knockback") == 3 and got.values().count(&"tough") == 2 and got.size() == 9,
			"a count of N replaces N standard bricks")
	t.check(got.keys().all(func(c: Vector2i) -> bool: return round.board.brick(c).hp == (3 if got[c] == &"tough" else 1)) and round.board.bricks.values().filter(func(b: Brick) -> bool: return b.hp == 4).size() == 31,
			"a special brick has its kind's HP (1, a tough brick 3) whatever it replaced, and the others keep theirs")
	t.check(board.bricks.values().all(func(b: Brick) -> bool: return b.kind == &"" and b.hp == 4), "the level's own board is not changed by the roll")
	t.check(picks.call(Round.new(board, null, stats, 5)) == got, "the same seed picks the same bricks")
	var layout := _layout([_item(&"bumper", Vector2(200, 400)), _item(&"block", Vector2i(40, 2))])
	var with_layout := Round.new(board, layout, stats, 5)
	var same: Dictionary = picks.call(with_layout)
	same.erase(Vector2i(40, 2))
	t.check(with_layout.layout.items.size() == 2 and same == got, "the same seed picks the same bricks whatever the layout")
	t.check(picks.call(Round.new(board, null, stats, 6)) != got, "another seed picks other bricks")
	# The pick does not depend on the order the level listed its bricks in.
	var shuffled := Board.new()
	var cells := board.bricks.keys()
	cells.reverse()
	for cell: Vector2i in cells:
		shuffled.bricks[cell] = Brick.new(4)
	t.check(picks.call(Round.new(shuffled, null, stats, 5)) == got, "the pick depends on where the bricks are, not on the order they were listed in")

	var small := _board({Vector2i(20, 0): 3, Vector2i(21, 0): 3})
	round = Round.new(small, null, _stats({&"zap_brick_count": 1, &"gold_count": 5, &"knockback_count": 5}), 1)
	got = picks.call(round)
	t.check(got.values().count(&"zap_brick") == 1 and got.values().count(&"gold") == 1 and got.size() == 2, "the counts go in kind order and stop when no standard brick is left")
	got = picks.call(Round.new(board, null, _stats({&"knockback_count": 3, &"gold_chance": 1.0, &"tough_chance": 1.0}), 1))
	t.check(got.values().count(&"knockback") == 3 and got.values().count(&"gold") == 37,
			"the counts are placed first, then every brick left rolls each chance in kind order, and the first that lands wins")
	got = picks.call(Round.new(board, null, _stats({&"tough_chance": 0.5}), 1))
	t.check(got.values().count(&"tough") > 5 and got.values().count(&"tough") < 35 and got.size() == got.values().count(&"tough"),
			"a chance of 0.5 turns about half of the 40 bricks tough (%d)" % got.size())


# --- the Splitter ----------------------------------------------------------------------------------------------

## The Splitter, a special brick (redesign.md, "Special bricks"): it splits the ball that hits it, pays like a level
## brick, lets out a ball when something else breaks it, and spreads with Splitter Spread.
func _splitter() -> void:
	var cell := Vector2i(25, 3)
	var centre := var_to_str(Vector2(408, 224))  # of cell (25, 3)
	var board := _split_board({})
	var stats := _sealed(board)
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	var hit := func(r: Round) -> Ball:  # sends the ball into cell (25, 3) at 10 degrees and runs until it has hit
		r.balls[0].put(Vector2(394, 220) - coming * 20.0, coming)
		_run(r, 0.05)
		return r.balls[0]
	var round := Round.new(board, null, stats, 1)
	var log := _events(round)
	var ball: Ball = hit.call(round)
	t.check(round.balls.size() == 2 and round.balls[1].id == 1 and log.count("added 1 %s" % var_to_str(Vector2(394, 220))) == 1, "a ball that breaks a Splitter splits in two, there")
	t.check(ball.dir == Vector2(-coming.x, coming.y) and round.balls[1].dir == coming, "off the Splitter's face one bounces back and the other carries on through")
	t.check(round.coins == 1 and round.tally.broken == {&"splitter": 1} and round.tally.placed_broken == 0, "a Splitter pays like a level brick and is counted as one")
	t.check(Round.new(_board({cell: 1}), null, _stats({&"splitter_count": 1, &"splitter_health": 1.0}), 1).board.brick(cell).hp == 2,
			"the Splitter upgrade puts one in the level, and Splitter Health gives it 1 more HP")

	# With no ball: a blast or a Zap (after the chain delay) or a cannon shot (at once) lets one out of its cell.
	for cause: Round.Cause in [Round.Cause.BLAST, Round.Cause.ZAP, Round.Cause.BALL]:
		round = Round.new(board, null, stats, 1)
		round.balls[0].put(Vector2(100, 100), Vector2.DOWN)
		log = _events(round)
		round.hit_brick(cell, cause, Vector2.RIGHT, Shot.new() if cause == Round.Cause.BALL else null)
		var at_once := round.balls.size()
		_run(round, Round.CHAIN_DELAY + TICK)
		t.check(at_once == (2 if cause == Round.Cause.BALL else 1) and round.balls.size() == 2 and log.has("added 1 %s" % centre) and round.balls[1].dir.x > 0.9,
				"a Splitter broken with no ball (cause %d) lets out a ball from its cell along the hit (%s)" % [cause, log])

	# One that still stands sends the new ball out of its far side, or mirrored on the near side if a brick is there.
	for behind: bool in [false, true]:
		var b := _split_board({Vector2i(26, 3): 1} if behind else {})
		b.bricks[cell].hp = 2
		round = Round.new(b, null, stats, 1)
		ball = hit.call(round)
		var split := round.balls[1] if round.balls.size() == 2 else null
		var bounced := Vector2(-coming.x, coming.y)
		t.check(round.board.brick(cell).hp == 1 and split != null and ball.dir == bounced, "a ball that hits a 2 HP Splitter bounces and splits it")
		if behind:
			t.check(split.dir.is_equal_approx(Vector2(bounced.x, -bounced.y)) and split.pos.x < 400.0, "with a brick behind it, the new ball leaves the near side mirrored (%s)" % [split.dir])
		else:
			t.check(split.dir.is_equal_approx(coming) and split.pos.x > 416.0, "the new ball goes on the way the ball came, out of the far side (%s %s)" % [split.pos, split.dir])
	# A ball that pierces it does not turn, so the new ball goes back the bounced way.
	round = Round.new(board, null, _sealed(board, {&"pierce": 1}), 1)
	ball = hit.call(round)
	t.check(round.balls.size() == 2 and ball.dir == coming and round.balls[1].dir == Vector2(-coming.x, coming.y), "a ball that pierces a Splitter goes on, and the new ball goes back")

	# Splitter Spread: each copy gives `spread` that a plain brick of the 8 cells about a broken one becomes a Splitter.
	var ring := {}
	for x in range(24, 27):
		for y in range(2, 5):
			ring[Vector2i(x, y)] = 1
	var spread := func(copies: float, gold: bool, p_seed: int) -> Array:  # the Splitters left after one breaks
		var b := _split_board(ring)
		for c: Vector2i in ring:
			if gold and c != cell:
				b.bricks[c].kind = &"gold"
		var r := Round.new(b, null, _sealed(b, {&"splitter_spread": copies, &"splitter_health": 1.0}), p_seed)
		r.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT, Shot.new())
		return r.board.bricks.values().filter(func(brick: Brick) -> bool: return brick.kind == &"splitter")
	var turned: Array = spread.call(10.0, false, 1)
	t.check(spread.call(0.0, false, 1).is_empty() and turned.size() == 1 and turned[0].hp == 2, "with 10 copies a broken Splitter always turns one neighbour into a Splitter, with its HP; with none, never")
	t.check(spread.call(10.0, true, 1).is_empty(), "Spread never turns a special brick")
	var spreads := 0
	for p_seed in 300:
		spreads += spread.call(1.0, false, p_seed).size()
	t.check(spreads > 15 and spreads < 50, "one copy spreads about 10%% of the time (%d in 300)" % spreads)


## A board with a solid brick at FAR, a Splitter at (25, 3) and a standard brick at each other cell given, {cell: hp}.
func _split_board(more: Dictionary) -> Board:
	var b := _board(more.merged({FAR: SOLID, Vector2i(25, 3): 1}, true))
	b.bricks[Vector2i(25, 3)].kind = &"splitter"
	return b


## The Booster brick: a gate (Round, GATE BRICKS).
func _booster() -> void:
	var cell := Vector2i(25, 3)
	var boost: float = Kinds.of(&"booster").get("boost")
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	var send := func(hp: int, more := {}, charge := &"") -> Array:  # sends a ball through a Booster of `hp` at (25, 3): [round, log]
		var b := _board({FAR: SOLID, cell: hp})
		b.bricks[cell].kind = &"booster"
		var r := Round.new(b, null, _sealed(b, more), 1)
		var log := _events(r)
		r.balls[0].put(Vector2(394, 220) - coming * 20.0, coming)
		r.balls[0].charge = charge
		_run(r, 0.1)
		return [r, log]
	var got: Array = send.call(3)
	var round: Round = got[0]
	var ball := round.balls[0]
	t.check(ball.dir == coming and ball.pos.x > 416.0 and round.board.brick(cell).hp == 2 and not got[1].any(func(e: String) -> bool: return e.begins_with("bounce")),
			"a ball goes through a Booster without turning, and the Booster loses 1 HP")
	t.check(ball.boost == 1.0 + boost and round.coins == 1, "it comes out faster by the Booster's boost, and the hit scores as a dent")
	t.check(is_equal_approx(send.call(3, {&"booster_speed": 0.2})[0].balls[0].boost, 1.0 + boost + 0.2), "Booster Speed adds to the boost")
	round = send.call(1)[0]
	t.check(round.board.brick(cell) == null and round.tally.broken == {&"booster": 1} and round.balls[0].dir == coming and round.balls[0].boost == 1.0 + boost,
			"at 0 HP it breaks, pays like a level brick, and the ball still goes through with the boost")
	got = send.call(3, {}, &"blast")
	t.check(got[0].balls[0].charge == &"" and got[1].any(func(e: String) -> bool: return e.begins_with("exploded")), "a charged ball spends its charge on a Booster")
	var built := Round.new(_board({cell: 1}), null, _stats({&"booster_count": 1}), 1).board.brick(cell)
	t.check(built.kind == &"booster" and built.hp == 3, "the Booster upgrade puts one in the level, with 3 HP")
	var b := _board({FAR: SOLID, cell: 1})
	b.bricks[cell].kind = &"booster"
	round = Round.new(b, null, _sealed(b), 1)
	round.balls[0].put(Vector2(100, 100), Vector2.DOWN)
	round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	t.check(round.board.brick(cell) == null and round.fuses.is_empty() and round.balls[0].boost == 1.0, "a Booster broken with no ball does nothing, and does not wait to go off")


# --- the layout ------------------------------------------------------------------------------------------------

func _layouts() -> void:
	var board := _board({Vector2i(30, 3): 1, Vector2i(31, 3): 2})
	var stats := _stats({&"bumper_count": 2, &"wall_count": 1, &"block_count": 2})
	var empty := Layout.new()

	# Counts.
	t.check(empty.fits(_item(&"bumper", Vector2(200, 200)), board, stats), "a Bumper fits on open board")
	t.check(not empty.fits(_item(&"bumper", Vector2(200, 200)), board, _stats()), "nothing fits while its count is 0")
	var one := _layout([_item(&"wall", Vector2(600, 100))])
	t.check(one.count(&"wall") == 1 and one.count(&"bumper") == 0 and not one.fits(_item(&"wall", Vector2(200, 200)), board, stats), "an item does not fit once its count is used up")

	# Free-form.
	t.check(not empty.fits(_item(&"bumper", Vector2(-20, 200)), board, stats), "a free-form item does not fit in the paddle lane")
	t.check(not empty.fits(_item(&"bumper", Vector2(15, 200)), board, stats) and empty.fits(_item(&"bumper", Vector2(22, 200)), board, stats), "a free-form item must be wholly inside the grid")
	t.check(not empty.fits(_item(&"wall", Vector2(956, 456)), board, stats) and not empty.fits(_item(&"wall", Vector2(955, 457)), board, stats) and empty.fits(_item(&"wall", Vector2(955, 456)), board, stats), "an item may touch the walls but not cross them")
	t.check(not empty.fits(_item(&"bumper", Vector2(488, 224)), board, stats), "a free-form item does not fit over a brick")
	t.check(empty.fits(_item(&"wall", Vector2(475, 224)), board, stats) and not empty.fits(_item(&"wall", Vector2(476, 224)), board, stats), "touching a brick is not overlapping it")
	t.check(empty.fits(_item(&"wall", Vector2(462, 152)), board, stats) and empty.fits(_item(&"wall", Vector2(462, 152), 45.0), board, stats)
			and not empty.fits(_item(&"wall", Vector2(462, 152), -45.0), board, stats), "a turned item is tested as it is turned")
	t.check(not empty.fits(_item(&"bumper", Vector2(40, 256)), board, stats) and not empty.fits(_item(&"wall", Vector2(42, 256)), board, stats) and empty.fits(_item(&"wall", Vector2(43, 256)), board, stats),
			"a free-form item does not fit over the ball at rest")
	t.check(not empty.fits(_item(&"bumper", Vector2(22, 256)), board, stats) and not empty.fits(_item(&"wall", Vector2(10, 256)), board, stats) and not empty.fits(_item(&"block", Vector2i(0, 4)), board, stats),
			"nothing fits between the ball at rest and the paddle")
	t.check(Round.launch_path(board, stats) == Rect2(-22, 250, 60, 12), "Round.launch_path runs from the paddle's face to the far side of the ball at rest")
	t.check(not one.fits(_item(&"bumper", Vector2(600, 177)), board, stats) and one.fits(_item(&"bumper", Vector2(600, 178)), board, stats), "a free-form item does not fit over another")
	var with_brick := _layout([_item(&"block", Vector2i(10, 2))])
	t.check(not with_brick.fits(_item(&"bumper", Vector2(168, 160)), board, stats), "a free-form item does not fit over a placed brick")

	# Placeable bricks.
	t.check(empty.fits(_item(&"block", Vector2i(5, 3)), board, stats), "a placeable brick fits on an empty brick cell")
	t.check(not empty.fits(_item(&"block", Vector2i(64, 3)), board, stats) and not empty.fits(_item(&"block", Vector2i(5, 8)), board, stats) and not empty.fits(_item(&"block", Vector2i(-1, 0)), board, stats),
			"a placeable brick does not fit outside the board")
	t.check(not empty.fits(_item(&"block", Vector2i(30, 3)), board, stats), "a placeable brick does not fit on a brick")
	t.check(not with_brick.fits(_item(&"block", Vector2i(10, 2)), board, stats), "a placeable brick does not fit on another")
	t.check(not one.fits(_item(&"block", Vector2i(37, 1)), board, stats) and one.fits(_item(&"block", Vector2i(39, 1)), board, stats), "a placeable brick does not fit under a free-form item")
	t.check(not empty.fits(_item(&"block", Vector2i(1, 3)), board, stats) and not empty.fits(_item(&"block", Vector2i(2, 4)), board, stats) and empty.fits(_item(&"block", Vector2i(3, 3)), board, stats),
			"a placeable brick does not fit over the ball at rest")

	# Building: what does not fit is dropped.
	var layout := _layout([_item(&"bumper", Vector2(200, 100)), _item(&"bumper", Vector2(300, 100)), _item(&"bumper", Vector2(400, 100)), _item(&"block", Vector2i(12, 2)), _item(&"wall", Vector2(488, 224))])
	var fitted := layout.fitted(board, stats)
	t.check(fitted.items == [layout.items[0], layout.items[1], layout.items[3]], "fitted keeps what fits and drops the rest")
	t.check(layout.items.size() == 5, "fitted leaves the layout it was asked about alone")
	var round := Round.new(board, layout, stats, 1)
	t.check(round.layout.items == fitted.items and round.board.brick(Vector2i(12, 2)).placed, "a round is built from the fitted layout")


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

	var round := Round.new(board, null, _stats(), 1)
	var log := _events(round)
	break_next.call(round, 9)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and not log.any(func(line: String) -> bool: return line.begins_with("combo")),
			"at combo rank 0 there is no combo")
	t.check(round.coins == 9 and round.tally.combos.is_empty() and round.tally.best_combo == 0, "with combos off every brick pays once")

	var stats := _sealed(board, {&"combo_rank": 1, &"block_count": 1})
	stats.ball_speed = 1.0  # the ball stays out of this
	round = Round.new(board, _layout([_item(&"block", Vector2i(10, 1))]), stats, 1)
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
	round.hit_brick(Vector2i(10, 1), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 10 and round.combo.time_left == round.combo.window and round.coins == 27, "a placed brick extends the combo and restarts its window, and pays nothing")
	log.clear()
	_run(round, 1.5)
	t.check(round.combo.count == 0 and round.combo.multiplier == 1 and round.combo.window == 0.0 and round.combo.time_left == 0.0 and log == ["combo 0 1"], "when the window runs out the combo resets, once")
	t.check(round.tally.best_combo == 10, "the tally keeps the best combo")
	break_next.call(round, 1)
	t.check(round.combo.count == 1 and round.combo.multiplier == 1 and round.coins == 28, "after a reset the next combo starts from 1")
	var first: Tally.Run = round.tally.combos[0] if round.tally.combos else null
	t.check(round.tally.combos.size() == 2 and first.count == 10 and first.multiplier == 3 and first.worth == 9, "the tally lists each combo: its count, multiplier and the worth of its level bricks")
	var combo := Combo.new()
	for i in 200:
		combo.add(stats)
	t.check(combo.multiplier == 51 and combo.window == stats.combo_window_min and combo.time_left == stats.combo_window_min, "the window never shrinks below combo_window_min")

	round = Round.new(board, null, _stats({&"combo_rank": 3}), 1)
	break_next.call(round, 1)
	t.check(is_equal_approx(round.combo.window, round.stats.combo_window + 2.0 * round.stats.combo_window_per_rank), "each combo rank above 1 widens the window")

	# Combo Reach: 1% of the paddle (Paddle Size included) per point of combo per copy, not compounding, no cap of
	# its own, at most twice the board's height, and back to its length when the combo ends.
	stats = _stats({&"combo_rank": 1, &"combo_reach": 0.03, &"paddle_size": 96.0 * 1.4, &"ball_speed": 1.0})
	round = Round.new(board, null, stats, 1)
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
	var board := _board({FAR: SOLID, Vector2i(10, 0): 1, Vector2i(11, 0): 2, Vector2i(12, 0): 1, Vector2i(20, 0): 1, Vector2i(30, 0): 1, Vector2i(50, 6): 1})
	board.bricks[Vector2i(20, 0)].kind = &"gold"
	board.bricks[Vector2i(30, 0)].kind = &"knockback"
	board.bricks[Vector2i(50, 6)].kind = &"zap_brick"
	var stats := _stats({&"block_count": 1})
	var worth: int = (Kinds.of(&"gold") as BrickKind).worth  # 20
	var round := Round.new(board, _layout([_item(&"block", Vector2i(40, 3))]), stats, 1)
	var paid: Array[int] = []
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	var after: Array[int] = []
	for cell: Vector2i in [Vector2i(10, 0), Vector2i(11, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(20, 0), Vector2i(40, 3), Vector2i(30, 0), Vector2i(50, 6)]:
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		after.append(round.coins)
	t.check(round.tally.broken == {&"": 3, &"gold": 1, &"knockback": 1, &"zap_brick": 1} and round.tally.combos.is_empty() and round.tally.placed_broken == 1 and round.tally.dents == 1,
			"the tally counts bricks broken by kind, placed bricks apart, and the hit that left the 2 HP brick standing")
	t.check(paid == [1, 1, 1, worth, 0, 1, 1] and after.slice(0, 3) == [1, 2, 3] and round.coins == 6 + worth and Coins.total(round.tally, stats) == 6 + worth,
			"a hit that breaks nothing scores 1 at once, a break 1 (a gold brick its worth), and a placed brick nothing: a 2 HP brick scores 2 (%s)" % [after])

	var tally := Tally.new()
	tally.broken = {&"": 3, &"gold": 2, &"gone_kind": 1}
	var run := Tally.Run.new()
	run.multiplier = 3
	run.worth = 4
	tally.combos.append(run)
	stats.coins_per_brick = 0.5
	t.check(Coins.total(tally, stats) == floori(0.5 * (3 + 2 * worth + 1 + 4 * 2)),
			"Coins.total is coins_per_brick times the bricks' worth, a gold brick's counted by its worth, plus each combo's worth times its multiplier - 1, rounded down")
	t.check(Coins.total(Tally.new(), stats) == 0, "an empty tally pays nothing")

	# A combo pays all its bricks at the multiplier it has reached.
	var bricks := {FAR: SOLID}
	for column in range(20, 30):
		bricks[Vector2i(column, 6)] = 1
	board = _board(bricks)
	board.bricks[Vector2i(23, 6)].kind = &"gold"
	round = Round.new(board, null, _stats({&"combo_rank": 1}), 1)
	paid.clear()
	round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
	for column in range(20, 26):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.tally.broken == {&"": 5, &"gold": 1} and paid == [1, 1, 1, 3 + 2 * worth, 2, 2] and round.coins == 2 * (5 + worth),
			"the gold brick that raises the combo to x2 pays twice its worth and the rise on the three before it, and all six are paid x2")

	# A hit that breaks nothing scores 1 and grows the combo as a break does, unless it is on a placed brick or a block.
	var placed := Vector2i(32, 6)
	var block := Vector2i(34, 6)
	board = _board({FAR: SOLID, Vector2i(20, 6): 1, Vector2i(21, 6): 1, Vector2i(22, 6): 1, Vector2i(23, 6): 1, Vector2i(30, 6): 3, placed: 3})
	board.bricks[placed].placed = true
	round = Round.new(board, _layout([_item(&"refresh", block)]), _stats({&"combo_rank": 1, &"refresh_count": 1}), 1)
	round.hit_brick(placed, Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(block, Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.coins == 0 and round.combo.count == 0 and round.tally.combos.is_empty(), "a hit that leaves a placed brick or a Refresh block (with nothing to bring back) standing scores nothing and starts no combo")
	round.hit_brick(Vector2i(30, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.coins == 1 and round.combo.count == 1 and round.combo.time_left == round.stats.combo_window and round.tally.combos.size() == 1,
			"a hit with no combo running scores 1 and starts one with the full window")
	for column in range(20, 22):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(Vector2i(30, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 4 and round.combo.multiplier == 2 and round.coins == 4 * 2,
			"a hit during a combo grows it as a break does: the one that takes it to x2 pays itself and the three points before it x2 (%d)" % round.coins)
	round.hit_brick(placed, Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(block, Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 4 and round.coins == 8, "a hit on a placed brick or a block during a combo leaves its count alone")
	for column in range(22, 24):
		round.hit_brick(Vector2i(column, 6), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 6 and round.tally.dents == 2 and round.tally.combos.size() == 1 and round.tally.combos[0].count == 6 and round.tally.combos[0].worth == 6 and round.coins == 6 * 2,
			"the tally's combo has the two hits and four breaks, and pays all six points x2 (%d)" % round.coins)

	# A clear pays the bricks and nothing more: no end-of-round bonuses.
	round = Round.new(_board({Vector2i(20, 6): 1}), null, _stats(), 1)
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
	var round := Round.new(board, null, stats, 1)
	t.check(Round.loss_line(board, stats) == 48.0 and round.line_gap() == 16.0, "the loss line is on the column boundary 64 to 80 units right of the paddle's face, and line_gap measures to the nearest level brick")
	var log := _events(round)
	_run(round, 0.51)
	t.check(not round.over and round.line_gap() == 0.0, "a brick that steps onto the line, its face touching it, ends nothing")
	_run(round, 0.5)
	t.check(round.over and round.reason == Round.End.LINE and round.line_gap() < 0.0 and log.count("ended %d" % Round.End.LINE) == 1,
			"the round ends on the next step, which carries the brick past the loss line")
	var still := Round.new(_board({FAR: SOLID, Vector2i(0, 3): 1}), null, stats, 1)
	_run(still, 1.0)
	t.check(not still.over, "a brick that starts past the line on a level that stands still ends nothing: only moving there does")
	var at := round.balls[0].pos
	log.clear()
	_run(round, 1.0)
	t.check(round.balls[0].pos == at and log.is_empty(), "after the end a step does nothing and `ended` is not sent again")

	# Cleared: the last level brick, even with a placed brick still standing.
	board = _board({Vector2i(20, 3): 1})
	stats = _sealed(board, {&"block_count": 1})
	round = Round.new(board, _layout([_item(&"block", Vector2i(50, 6))]), stats, 1)
	log = _events(round)
	var ball := round.balls[0]
	var coming := Vector2.from_angle(deg_to_rad(10.0))
	ball.put(Vector2(314, 220) - coming * 20.0, coming)
	round.step(0.01, round.paddle.y)
	t.check(not round.over, "a round with a brick left is not over")
	round.step(0.1, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.board.brick(Vector2i(50, 6)) != null and log[-1] == "ended %d" % Round.End.CLEARED and log[-2].begins_with("broke (20, 3)"),
			"breaking the last level brick clears the round on that step; a placed brick does not count")
	t.check(round.coins == 1, "a round pays for what it broke when it ends")

	# Cleared wins over the last ball lost, and the line over a lost ball.
	stats = _stats()
	round = Round.new(board, null, stats, 1)
	round.balls[0].put(Vector2(-50, 100), Vector2(-0.8, 0.6))
	round.hit_brick(Vector2i(20, 3), Round.Cause.BALL, Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(round.reason == Round.End.CLEARED and round.balls.is_empty(), "a round that is cleared as its last ball goes is cleared")
	board = _board({FAR: SOLID, Vector2i(3, 7): 1})
	board.moves = [_move(1, 0.05, 1.0)]
	board.brick(Vector2i(3, 7)).group = 0
	round = Round.new(board, null, stats, 1)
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
	var stats := _stats({&"paddle_speed": 720.0, &"ball_speed": 980.0, &"paddle_size": 139.0, &"combo_rank": 3, &"zap_brick_count": 3, &"gold_count": 3, &"knockback_count": 2,
			&"blast_size": 2.0, &"shockwave": 1, &"bumper_count": 3, &"booster_count": 2, &"wall_count": 2, &"block_count": 2})
	var layout := _layout([_item(&"bumper", Vector2(30, 100)), _item(&"bumper", Vector2(32, 480)), _item(&"bumper", Vector2(1040, 288)),
			_item(&"wall", Vector2(6, 200)), _item(&"wall", Vector2(6, 376)), _item(&"block", Vector2i(2, 2)), _item(&"block", Vector2i(2, 6))])
	var report := []
	for mode: String in ["paddle following", "paddle sealed"]:
		var s := stats.copy()
		if mode != "paddle following":
			s.paddle_size = board.size().y  # no ball is lost, so the round runs its whole time with every ball it makes
		var began := Time.get_ticks_usec()
		var round := Round.new(board, layout, s, 4)
		var counts := [0]  # level bricks broken
		round.brick_broken.connect(func(_cell: Vector2i, brick: Brick, _cause: Round.Cause, _dir: Vector2, _coins: int) -> void: counts[0] += 0 if brick.placed else 1)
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
		t.check(round.layout.items.size() == 7, "the timing round has its seven items")
	print("   rules: a round on 67 x 18 with 256 bricks. ", ". ".join(report))


## A moving level (Board.moves) of one group: its bricks step one column toward the paddle, those off the grid come into
## view, and placed items in the way are pushed.
func _moving() -> void:
	var board := _board({FAR: SOLID, Vector2i(10, 1): 1, Vector2i(60, 1): 1, Vector2i(20, 5): 1, Vector2i(30, 3): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in board.bricks:
		board.bricks[cell].group = 0
	var stats := _sealed(board, {&"block_count": 1, &"wall_count": 1})
	stats.ball_speed = 0.0
	var block := _item(&"block", Vector2i(9, 1))
	var wall := _item(&"wall", Vector2(313, 352))  # 2 units in front of (20, 5)
	var layout := _layout([block, wall])
	var round := Round.new(board, layout, stats, 1)
	t.check(round.layout.items.size() == 2, "the moving level's test items all fit")
	var heard := [0]
	var landed: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], items: Array[Layout.Item], _columns: int) -> void:
		heard[0] += 1
		landed.append([cells, items]))
	_run(round, 0.99)
	t.check(heard[0] == 0 and round.board.brick(Vector2i(10, 1)) != null, "a moving level stands still until its time")
	_run(round, 0.02)
	var b := round.board
	t.check(heard[0] == 1 and b.brick(Vector2i(9, 1)) != null and not b.brick(Vector2i(9, 1)).placed and b.brick(Vector2i(19, 5)) != null and b.brick(Vector2i(58, 0)) != null,
			"after `first` s every level brick is one column nearer the paddle")
	t.check(b.brick(Vector2i(59, 1)) != null and b.has_cell(Vector2i(59, 1)), "a brick waiting right of the grid comes into view")
	t.check(b.brick(Vector2i(8, 1)) != null and b.brick(Vector2i(8, 1)).placed and round.layout.items[0].cell == Vector2i(8, 1),
			"a placed brick in the way is pushed one column")
	t.check(landed.size() == 1 and Vector2i(59, 1) in landed[0][0] and Vector2i(8, 1) in landed[0][0] and landed[0][1] == [round.layout.items[1]] and round.next_shift() > round.clock,
			"shifted says where every moved brick now is and which free items it pushed, and next_shift is the next move")
	t.check(round.layout.items[1].pos == Vector2(297, 352) and round._solids[0].item == round.layout.items[1], "a wall in the way is pushed one column, keeping its gap, and the ball meets it there")
	t.check(block.cell == Vector2i(9, 1) and wall.pos == Vector2(313, 352), "the player's own layout does not move")
	_run(round, 2.0)
	round.move_paddle(0.0, round.paddle.y)
	t.check(heard[0] == 3 and b.brick(Vector2i(57, 1)) != null and round.layout.items[0].cell == Vector2i(6, 1), "it moves again every `every` s")


## A LevelMove: `by` columns at `first` s and every `every` s after.
func _move(by: int, first: float, every: float) -> LevelMove:
	var move := LevelMove.new()
	move.by = by
	move.first = first
	move.every = every
	return move


## A moving level of two groups and a brick that stands still: each group steps its own columns on its own clock,
## and what it pushes goes its whole step, even from between its bricks' old and new cells.
func _moving_groups() -> void:
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(30, 3): 1})
	board.moves = [_move(4, 1.0, 2.0), _move(1, 2.0, 2.0)]
	board.brick(Vector2i(20, 1)).group = 0
	board.brick(Vector2i(30, 3)).group = 1
	var stats := _sealed(board, {&"block_count": 1})
	stats.ball_speed = 0.0
	var round := Round.new(board, _layout([_item(&"block", Vector2i(18, 1))]), stats, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], _items: Array[Layout.Item], columns: int) -> void: heard.append([cells, columns]))
	t.check(round.next_shift() == 1.0 and round.next_shift(0) == 1.0 and round.next_shift(1) == 2.0 and round.next_shift(2) == INF,
			"next_shift gives the soonest group's step, or one group's, and INF for a group there is not")
	_run(round, 1.01)
	var b := round.board
	t.check(b.brick(Vector2i(16, 1)) != null and b.brick(Vector2i(30, 3)) != null and b.brick(FAR) != null and heard.size() == 1 and heard[0][1] == 4,
			"at its `first` s a group steps `by` columns and says so, while another group and a brick in none stay")
	t.check(b.brick(Vector2i(14, 1)) != null and b.brick(Vector2i(14, 1)).placed and round.layout.items[0].cell == Vector2i(14, 1) and Vector2i(14, 1) in heard[0][0],
			"a placed brick a group passes over on its way is pushed the whole step, keeping its gap")
	t.check(round.level_cells.get(Vector2i(16, 1)) == 0 and round.level_cells.get(Vector2i(30, 3)) == 1 and not round.level_cells.has(Vector2i(20, 1)),
			"level_cells move with their group")
	_run(round, 1.0)
	t.check(b.brick(Vector2i(29, 3)) != null and b.brick(Vector2i(16, 1)) != null and heard.size() == 2 and heard[1][1] == 1, "the other group steps on its own clock")
	t.check(round.moved == ([4, 1] as Array[int]), "moved counts the columns each group has stepped")
	_run(round, 1.0)
	t.check(b.brick(Vector2i(12, 1)) != null and b.brick(Vector2i(10, 1)) != null and b.brick(Vector2i(29, 3)) != null, "and the first steps again `every` s after its first")
	round.hit_brick(Vector2i(12, 1), Round.Cause.BLAST, Vector2.RIGHT)
	round.restore(Vector2i(13, 1), [Vector2i(12, 1)] as Array[Vector2i])
	t.check(b.brick(Vector2i(12, 1)) != null and b.brick(Vector2i(12, 1)).group == 0, "a brick brought back comes back in its group")
	var blocked := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(14, 1): 1})
	blocked.moves = [_move(4, 1.0, 2.0)]
	blocked.brick(Vector2i(20, 1)).group = 0
	var held := Round.new(blocked, _layout([_item(&"block", Vector2i(18, 1))]), stats, 1)
	_run(held, 1.51)
	t.check(held.board.brick(Vector2i(20, 1)) != null and held.board.brick(Vector2i(14, 1)) != null and held.board.brick(Vector2i(18, 1)).placed and held.next_shift(0) < held.clock,
			"a group waits while a placed brick it pushes would land on a brick that stays")
	var jam := _board({FAR: SOLID, Vector2i(10, 1): 1, Vector2i(14, 1): 1})
	jam.moves = [_move(4, 9.0, 9.0), _move(4, 1.0, 2.0)]
	jam.brick(Vector2i(10, 1)).group = 0
	jam.brick(Vector2i(14, 1)).group = 1
	var queued := Round.new(jam, null, stats, 1)
	_run(queued, 1.51)
	t.check(queued.board.brick(Vector2i(10, 1)).group == 0 and queued.board.brick(Vector2i(14, 1)).group == 1 and queued.next_shift(1) < queued.clock,
			"a group waits while one of its bricks would land on another group's brick")
	# A ball that never leaves the way (still, as hundreds of Splitter balls would be in effect) holds a step only
	# ADVANCE_WAIT s; then the group goes and carries it.
	var stuck := _board({FAR: SOLID, Vector2i(20, 1): 1})
	stuck.moves = [_move(1, 1.0, 1.0)]
	stuck.brick(Vector2i(20, 1)).group = 0
	var still := _sealed(stuck)
	still.ball_speed = 0.0
	var waited := Round.new(stuck, null, still, 1)
	waited.balls[0].put(Vector2(310, 64), Vector2.RIGHT)  # in front of (20, 1), in its way
	_run(waited, 1.0 + Round.ADVANCE_WAIT - 0.1)
	t.check(waited.board.brick(Vector2i(20, 1)) != null, "a step waits for a ball in its way")
	_run(waited, 0.2)
	t.check(waited.board.brick(Vector2i(19, 1)) != null and waited.balls[0].pos == Vector2(294, 64),
			"but only ADVANCE_WAIT s: then it goes, carrying the ball its step")


## A Knockback Brick going off (Round, KNOCKBACK): at the step's end every moving group goes back its kind's columns
## plus Knockback Distance, carrying a ball in the way, and the advance pauses Knockback Freeze s; two in a step add up.
func _knockback() -> void:
	var board := _board({FAR: SOLID, Vector2i(20, 1): 1, Vector2i(25, 2): 1, Vector2i(26, 2): 1, Vector2i(30, 3): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in [Vector2i(20, 1), Vector2i(25, 2), Vector2i(26, 2), Vector2i(30, 3)]:
		board.brick(cell).group = 0
	board.brick(Vector2i(25, 2)).kind = &"knockback"
	board.brick(Vector2i(26, 2)).kind = &"knockback"
	var stats := _sealed(board, {&"knockback_distance": 1.0, &"knockback_freeze": 2.0})
	stats.ball_speed = 0.0
	var round := Round.new(board, null, stats, 1)
	round.balls[0].put(Vector2(344, 96), Vector2.RIGHT)  # in the gap right of (20, 1)
	var heard: Array = []
	round.shifted.connect(func(cells: Array[Vector2i], _items: Array[Layout.Item], columns: int) -> void: heard.append([cells, columns]))
	var columns: int = Kinds.of(&"knockback").get("columns")
	t.check(columns == 2, "a Knockback Brick pushes 2 columns, from its file")
	round.hit_brick(Vector2i(25, 2), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.board.brick(Vector2i(20, 1)) != null and heard.is_empty(), "the push waits for the step's end")
	_run(round, TICK)
	var b := round.board
	t.check(b.brick(Vector2i(23, 1)) != null and b.brick(Vector2i(33, 3)) != null and b.brick(Vector2i(20, 1)) == null and b.brick(FAR) != null,
			"a knockback pushes every moving brick back 2 columns plus 1 for Knockback Distance, and a brick in no group stays")
	t.check(heard.size() == 1 and heard[0][1] == -3 and Vector2i(23, 1) in heard[0][0] and round.moved == ([-3] as Array[int]) and round.level_cells.get(Vector2i(23, 1)) == 0,
			"shifted says where they are, with -3 columns; moved and level_cells go back with them")
	t.check(round.balls[0].pos == Vector2(392, 96), "a ball in the way is carried back with the field")
	t.check(is_equal_approx(round.next_shift(0), 3.0), "the next step is put off 2 s by Knockback Freeze")
	_run(round, 2.8)
	t.check(b.brick(Vector2i(23, 1)) != null, "the field stands still through the pause")
	_run(round, 0.3)
	t.check(b.brick(Vector2i(22, 1)) != null, "and steps again after it")
	var due := round.next_shift(0)
	round.hit_brick(Vector2i(28, 2), Round.Cause.BALL, Vector2.RIGHT)
	round.knock_back(3, 1.0)
	_run(round, TICK)
	t.check(b.brick(Vector2i(28, 1)) != null and is_equal_approx(round.next_shift(0), due + 3.0), "two knockbacks in a step add their columns and their pauses")


## A pattern that repeats (Board.repeat) goes on, for ever or to Board.length: copies of its last `repeat` columns are made off screen
## as it moves, and special bricks are rolled only on the bricks on the grid at the start.
func _repeating() -> void:
	var board := _board({Vector2i(52, 1): 1, Vector2i(56, 1): 1, Vector2i(60, 1): 1})
	board.moves = [_move(4, 1.0, 1.0)]
	board.repeat = 4
	for cell in board.bricks:
		board.bricks[cell].group = 0
	var stats := _sealed(board, {&"gold_count": 3})
	stats.ball_speed = 0.0
	var round := Round.new(board, null, stats, 1)
	var b := round.board
	t.check(b.bricks.size() == 3 and [52, 56, 60].all(func(x: int) -> bool: return b.brick(Vector2i(x, 1)).kind == &"gold") and round.ahead.is_empty(),
			"special bricks are picked among the bricks the round is built with, the one waiting off screen too; an endless pattern picks no copy")
	_run(round, 5.01)
	var row: Array[int] = []
	for cell in b.bricks:
		row.append(cell.x)
	row.sort()
	t.check(row == [32, 36, 40, 44, 48, 52, 56, 60] and round._left == 8 and round.level_cells.has(Vector2i(60, 1)),
			"after five steps of 4 the pattern reaches back to the wall with a copy waiting off screen, each counted %s" % [row])
	t.check(b.brick(Vector2i(56, 1)).kind == &"" and b.brick(Vector2i(56, 1)).group == 0 and b.brick(Vector2i(44, 1)).kind == &"",
			"a copy is a standard brick in its group, never a rolled special")
	board.length = 68
	round = Round.new(board, null, stats, 1)
	_run(round, 5.01)
	row.clear()
	for cell in round.board.bricks:
		row.append(cell.x)
	row.sort()
	t.check(row == [32, 36, 40, 44] and round._left == 4, "with Board.length the pattern ends: no copy is made at or past that column as painted %s" % [row])
	# The whole level is picked from at the start: with a boss at 76, copies go on at 64 and 68, and stop Board.MOAT
	# columns short of it (none at 72).
	board.length = 76
	board.boss_hp = 10
	var all := stats.copy()
	all.put(&"gold_count", 10)
	round = Round.new(board, null, all, 1)
	t.check(round.ahead == {Vector2i(64, 1): &"gold", Vector2i(68, 1): &"gold"},
			"copies not made yet are picked at the start, by the cell they are painted at, up to the moat before the boss (%s)" % [round.ahead])
	_run(round, 5.01)
	var made := round.board.bricks.values().filter(func(x: Brick) -> bool: return x != round.boss)
	t.check(made.size() == 5 and made.all(func(x: Brick) -> bool: return x.kind == &"gold"), "each copy takes the kind it was picked for when it is made, and never the boss")


## Pierce (Round, PIERCE): a ball goes through level bricks whose hp its pierce left covers, spending it, and the
## paddle fills it again.
func _pierce() -> void:
	# Along brick row 3: a 2 HP brick, a 1 HP one, then a 2 HP one, in one step. Pierce 3 covers the first two.
	var board := _board({FAR: SOLID, Vector2i(20, 3): 2, Vector2i(22, 3): 1, Vector2i(24, 3): 2})
	var stats := _sealed(board, {&"pierce": 3.0, &"combo_rank": 1.0})
	var round := Round.new(board, null, stats, 1)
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

	# A brick more than the pierce left, and a placed brick, are bounced off and leave the pierce alone.
	board = _board({FAR: SOLID, Vector2i(20, 3): 4, Vector2i(30, 3): 1})
	board.brick(Vector2i(30, 3)).placed = true
	round = Round.new(board, null, stats, 1)
	ball = round.balls[0]
	ball.put(Vector2(264, 224), Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(ball.dir.x < 0.0 and ball.pierce == 3 and round.board.brick(Vector2i(20, 3)).hp == 3, "a brick with more hp than the pierce left is bounced off with one hit")
	ball.put(Vector2(424, 224), Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(ball.dir.x < 0.0 and ball.pierce == 3 and round.board.brick(Vector2i(30, 3)) == null, "a placed brick is never pierced")

	# Every ball made starts full: a Splitter's, the volley's, a power's.
	stats = _sealed(board, {&"pierce": 2.0, &"multiball": 1.0})
	round = Round.new(_board({FAR: SOLID}), null, stats, 1)
	t.check(round.add_ball(Vector2(100, 100), Vector2.RIGHT, 1.0).pierce == 2, "a Splitter's ball starts with full pierce")
	round.hold()
	round.launch()
	_run(round, 0.2)
	t.check(round.balls.size() == 3 and round.balls[2].pierce == 2, "a volley ball starts with full pierce")
	t.check(round.fire_charge(&"zap").pierce == 2, "a power's ball starts with full pierce")

	# A charged ball's ability goes off at the brick it pierces, and the ball goes on.
	board = _board({FAR: SOLID, Vector2i(20, 3): 1, Vector2i(20, 6): 1})
	round = Round.new(board, null, _sealed(board, {&"pierce": 1.0}), 1)
	ball = round.balls[0]
	ball.charge = &"zap"
	var zaps := []
	round.zapped.connect(func(c: Vector2i, _cells: Array[Vector2i]) -> void: zaps.append(c))
	ball.put(Vector2(264, 224), Vector2.RIGHT)
	round.step(0.1, round.paddle.y)
	t.check(zaps == [Vector2i(20, 3)] and ball.charge == &"" and ball.dir == Vector2.RIGHT and ball.pierce == 0, "a charged ball's ability goes off at a brick it pierces, and the ball carries on (%s)" % [zaps])


## Catch (Round, CATCH): while `catching`, the paddle catches balls; launch() fires them down one line, after a
## charge as many as Power Efficiency gives.
func _catch() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"catch": 1.0, &"pierce": 2.0, &"guide": 100.0})
	var round := Round.new(board, null, stats, 1)
	round.hold()
	round.launch()
	var ball := round.balls[0]
	var log := _events(round)
	var caught := []
	var released := []
	var steps := [0]
	round.ball_caught.connect(func(b: Ball) -> void: caught.append(b.id))
	round.released.connect(func(b: Ball) -> void: released.append([steps[0], b.id, b.pos, b.dir, b.charge]))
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
	b2.charge = &"zap"
	_run(round, 0.3)
	t.check(caught == [ball.id, b1.id, b2.id] and round.face() == ball, "there is no cap; they queue in the order caught (%s)" % [caught])
	round.catching = false
	var from := ball.pos
	var dir := round.launch_dir()
	round.launch()
	t.check(released == [[0, ball.id, from, dir, &""]] and round.face() == null, "launch() fires the first caught ball at once")
	round.launch()
	t.check(released.size() == 1 and round.caught_balls.size() == 2, "a launch while the release runs does nothing")
	for i in 40:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	t.check(released == [[0, ball.id, from, dir, &""], [18, b1.id, from, dir, &""], [36, b2.id, from, dir, &"zap"]] and round.balls.size() == 3,
			"the rest follow multiball_gap apart, in the order caught, from the same point the same way, keeping an ability they hold (%s)" % [released])

	# Caught balls go before the power queue: a launch sends them, and only one with the face empty fires a power.
	stats = _sealed(board, {&"catch": 1.0})
	round = Round.new(board, null, stats, 1)
	round.hold()
	round.launch()
	released.clear()
	steps[0] = 0
	round.released.connect(func(b: Ball) -> void: released.append([steps[0], b.id, b.charge]))
	round.add_ball(at_paddle + Vector2(0, 20), Vector2.LEFT, 1.0)
	round.balls[0].put(at_paddle, Vector2.LEFT)
	round.catching = true
	_run(round, 0.3)
	var held := round.caught_balls.duplicate()
	round.catching = false
	round.queue.append(&"zap")
	round.launch()
	t.check(held.size() == 2 and released == [[0, held[0].id, &""]] and round.queue == [&"zap"] and not round.can_launch(),
			"with caught balls on the paddle a launch releases them and leaves the queue; nothing launches while the release runs (%s)" % [released])
	for i in 20:
		steps[0] += 1
		round.step(TICK, round.paddle.y)
	round.launch()
	t.check(released.size() == 3 and released[2][2] == &"zap" and round.queue.is_empty() and round.caught_balls.is_empty(),
			"once the release is done the next launch fires the queued power (%s)" % [released])

	# No catch without Catch.
	round = Round.new(board, null, _sealed(board), 1)
	round.hold()
	round.launch()
	round.catching = true
	round.balls[0].put(at_paddle, Vector2.LEFT)
	_run(round, 0.2)
	t.check(round.caught_balls.is_empty() and round.balls[0].dir.x > 0.0, "holding the catch without Catch bounces the ball")


## Takes a round's ball out of play: a caught ball (Catch) stands still and keeps the round going, so only the
## shots move. A held ball would hold everything still.
func _park(round: Round) -> void:
	round.caught_balls.append(round.balls.pop_back())


## The Cannon and its shots (Round, SHOTS). Each round parks its ball unless the check needs one.
func _cannon() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"turret_count": 1.0, &"combo_rank": 1.0})
	var cannon := _item(&"turret", Vector2(500, 100))
	var round := Round.new(board, _layout([cannon]), stats, 1)
	_park(round)
	var log := _events(round)
	var fired := []
	var ended := []
	round.fired.connect(func(item: Layout.Item, shot: Shot) -> void: fired.append([item, shot.pos, shot.dir, shot.pierce]))
	var ball := round.add_ball(Vector2(500, 60), Vector2.DOWN)
	_run(round, 0.1)
	t.check(fired.size() == 1 and fired[0][0] == round.layout.items[0] and fired[0][1] == Vector2(529, 100) and fired[0][2] == Vector2.RIGHT and fired[0][3] == 4
			and ball.dir.y < 0.0 and log.any(func(e: String) -> bool: return e.begins_with("bounce %d %d" % [ball.id, Hit.Surface.ITEM])),
			"a ball off a Cannon bounces and fires a shot from just inside its firing end, along it, with shot_pierce (%s)" % [fired])
	t.check(Coins.points(round.tally, round.stats) == 0 and round.combo.count == 0, "a Cannon's hits score nothing")
	stats = _sealed(board, {&"turret_count": 1.0, &"shot_pierce": 6.0})
	round = Round.new(board, _layout([_item(&"turret", Vector2(500, 300), 90.0)]), stats, 1)
	round.fire_cannon(round.layout.items[0])
	t.check(round.shots[0].dir.is_equal_approx(Vector2.DOWN) and round.shots[0].pierce == 6 and round.shots[0].pos.is_equal_approx(Vector2(500, 329)),
			"a turned Cannon fires along its turn, and Cannon Pierce adds to the pierce")

	# Pierce: along brick row 3, a 2 HP brick, a 1 HP one, then a 2 HP one. Pierce 4 goes through the first two
	# and is spent on the third, which keeps 1 HP.
	board = _board({FAR: SOLID, Vector2i(20, 3): 2, Vector2i(22, 3): 1, Vector2i(24, 3): 2, Vector2i(26, 3): 1})
	stats = _sealed(board, {&"turret_count": 1.0, &"combo_rank": 1.0})
	round = Round.new(board, _layout([_item(&"turret", Vector2(200, 224))]), stats, 1)
	_park(round)
	log = _events(round)
	var pierced := []
	round.pierced.connect(func(b: Ball, c: Vector2i) -> void: pierced.append([c, b is Shot]))
	round.shot_ended.connect(func(shot: Shot, out: bool) -> void: ended.append([shot.id, out]))
	round.fire_cannon(round.layout.items[0])
	round.step(0.4, round.paddle.y)
	var hits := log.filter(func(e: String) -> bool: return e.begins_with("hit") or e.begins_with("broke"))
	t.check(pierced == [[Vector2i(20, 3), true], [Vector2i(22, 3), true]] and hits.size() == 4 and hits[0] == "hit (20, 3) 1 0" and hits[1].begins_with("broke (20, 3)")
			and hits[2].begins_with("broke (22, 3)") and hits[3] == "hit (24, 3) 1 0" and round.board.brick(Vector2i(26, 3)) != null,
			"a shot pierces as a ball does, and a brick with more hp than it has left takes the rest as hits (%s)" % [hits])
	t.check(round.shots.is_empty() and ended.size() == 1 and ended[0][1] == false, "a shot whose pierce is spent is gone, in the brick")
	t.check(round.combo.count == 4 and round.tally.dents == 2 and round.tally.broken.values() == [2], "a shot's hits on level bricks score and grow the combo (%d, %s)" % [round.combo.count, round.tally.broken])

	# The walls: the back wall ends a shot, the top wall turns it, and it goes through the paddle and out the open side.
	board = _board({FAR: SOLID})
	stats = _sealed(board, {&"turret_count": 3.0})
	round = Round.new(board, _layout([_item(&"turret", Vector2(886, 300)), _item(&"turret", Vector2(500, 256), -60.0), _item(&"turret", Vector2(200, 300), 180.0)]), stats, 1)
	_park(round)
	ended.clear()
	round.shot_ended.connect(func(shot: Shot, out: bool) -> void: ended.append([shot.id, out]))
	log = _events(round)
	for item in round.layout.items:
		round.fire_cannon(item)
	var ids := round.shots.map(func(s: Shot) -> int: return s.id)
	var climbing := round.shots[1]
	_run(round, 0.7)
	t.check(ended.size() == 2 and ended.has([ids[0], false]) and ended.has([ids[2], true]), "a shot is gone at the back wall, and past the open side (%s)" % [ended])
	t.check(round.shots == [climbing] and climbing.dir.y > 0.0, "a shot bounces off the top wall")
	t.check(not round.over and not log.any(func(e: String) -> bool: return e.begins_with("bounce") or e.begins_with("lost")), "the paddle never touches a shot, and a shot is no ball")
	stats.shot_life = 0.5
	round = Round.new(board, _layout([_item(&"turret", Vector2(500, 256), -60.0)]), stats, 1)
	_park(round)
	round.fire_cannon(round.layout.items[0])
	_run(round, 0.49)
	var lasted := round.shots.size()
	_run(round, 0.02)
	t.check(lasted == 1 and round.shots.is_empty(), "a shot is gone after shot_life s")

	# A shot does not keep the round alive.
	round = Round.new(board, _layout([_item(&"turret", Vector2(500, 256), -60.0)]), _stats({&"turret_count": 1.0}), 1)
	round.fire_cannon(round.layout.items[0])
	round.balls[0].put(Vector2(20, 20), Vector2.LEFT)
	_run(round, 0.2)
	t.check(round.over and round.reason == Round.End.BALL_LOST and round.shots.size() == 1, "losing the last ball ends the round with a shot in flight")

	# A placed brick turns a shot with no hit, and a shot touching a Cannon bounces off it and fires nothing.
	board = _board({FAR: SOLID, Vector2i(34, 3): 1})  # 12 units past the firing end
	board.brick(Vector2i(34, 3)).placed = true
	round = Round.new(board, _layout([_item(&"turret", Vector2(500, 224))]), _sealed(board, {&"turret_count": 1.0}), 1)
	_park(round)
	log = _events(round)
	fired.clear()
	round.fired.connect(func(item: Layout.Item, shot: Shot) -> void: fired.append([item, shot.pos, shot.dir, shot.pierce]))
	round.fire_cannon(round.layout.items[0])
	var first := round.shots[0]
	var back := false  # it has turned back toward the Cannon
	for i in 240:
		round.step(TICK, round.paddle.y)
		if first.dir.x < 0.0:
			back = true
		elif back:
			break
	t.check(round.board.brick(Vector2i(34, 3)).hp == 1 and not log.any(func(e: String) -> bool: return e.begins_with("hit") or e.begins_with("bounce")) and first.pierce == 4,
			"a placed brick turns a shot and takes nothing from it")
	t.check(fired.size() == 1 and back and first.dir.x > 0.0, "a shot that comes back to the Cannon bounces off it and fires nothing (%s %s)" % [fired, first.pos])

	# Booster Shot: through a Booster brick a shot keeps its speed and its pierce, the Booster loses 1 HP, and with
	# Booster Shot the shot is charged; then every brick it hits sets off a 32-unit square that hits each level brick
	# it covers once.
	for charge: float in [0.0, 1.0]:
		board = _board({FAR: SOLID, Vector2i(30, 3): 2, Vector2i(30, 4): 1, Vector2i(29, 4): 1, Vector2i(31, 3): 3})
		board.bricks[Vector2i(18, 3)] = Brick.new(3, &"booster")
		board.brick(Vector2i(29, 4)).placed = true
		stats = _sealed(board, {&"turret_count": 1.0, &"booster_shot": charge})
		round = Round.new(board, _layout([_item(&"turret", Vector2(200, 250))]), stats, 1)
		_park(round)
		var blasts := []
		round.shot_blasted.connect(func(_pos: Vector2, cells: Array[Vector2i]) -> void: blasts.append(cells.duplicate()))
		round.fire_cannon(round.layout.items[0])
		var shot := round.shots[0]
		_run(round, 0.2)
		t.check(shot.charged == (charge >= 1.0) and shot.boost == 1.0 and shot.pierce == 4 and round.board.brick(Vector2i(18, 3)).hp == 2,
				"a shot goes through a Booster brick, which loses 1 HP; it gives the shot no speed, and charges it only with Booster Shot")
		_run(round, 0.4)
		if charge < 1.0:
			t.check(blasts.is_empty() and round.board.brick(Vector2i(30, 4)) != null and round.board.brick(Vector2i(31, 3)).hp == 1, "an uncharged shot sets off nothing")
		else:
			t.check(blasts.size() == 2 and blasts[0] == [Vector2i(30, 4)] and round.board.brick(Vector2i(30, 4)) == null,
					"a charged shot's blast hits the level bricks round the brick it pierced, never a placed one (%s)" % [blasts])
			t.check(round.board.brick(Vector2i(29, 4)).hp == 1 and round.board.brick(Vector2i(31, 3)) == null,
					"and goes off at the brick that stopped it too, after its hits, and sets off no blast of its own")

	# A charged shot also blasts at each Booster brick it goes through after the one that charged it.
	board = _board({FAR: SOLID, Vector2i(30, 4): 1})
	board.bricks[Vector2i(18, 3)] = Brick.new(3, &"booster")
	board.bricks[Vector2i(30, 3)] = Brick.new(3, &"booster")
	round = Round.new(board, _layout([_item(&"turret", Vector2(200, 250))]), _sealed(board, {&"turret_count": 1.0, &"booster_shot": 1.0}), 1)
	_park(round)
	var gate_blasts := []
	round.shot_blasted.connect(func(_pos: Vector2, cells: Array[Vector2i]) -> void: gate_blasts.append(cells.duplicate()))
	round.fire_cannon(round.layout.items[0])
	_run(round, 0.6)
	t.check(gate_blasts.size() == 1 and round.board.brick(Vector2i(30, 4)) == null and round.board.brick(Vector2i(30, 3)).hp == 1
			and round.board.brick(Vector2i(18, 3)).hp == 2, "a charged shot blasts at the next Booster brick it goes through, not at the one that charged it (%s)" % [gate_blasts])

	# A Cannon stays put as a moving level passes under it.
	board = _board({FAR: SOLID, Vector2i(20, 5): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in board.bricks:
		board.bricks[cell].group = 0
	stats = _sealed(board, {&"turret_count": 1.0})
	stats.ball_speed = 0.0
	round = Round.new(board, _layout([_item(&"turret", Vector2(312, 352), 90.0)]), stats, 1)  # its right face 2 units in front of (20, 5)
	t.check(round.layout.items.size() == 1, "a Cannon turned upright fits in front of a brick")
	_run(round, 1.01)
	var now := round.layout.items[0]
	t.check(round.board.brick(Vector2i(19, 5)) != null and now.pos == Vector2(312, 352) and round._shot_solids[0].item == now,
			"a moving level passes under a Cannon, which stays put")

	# The Cannon Brick: broken, it lets out a Cannon that falls LEFT at drop speed and is set up CANNON_GAP right of
	# the loss line on its row, firing RIGHT, with the turret's hits; each ball hit fires it and takes one.
	board = _board({FAR: SOLID, Vector2i(40, 3): 1, Vector2i(50, 3): 1})
	stats = _sealed(board, {&"cannon_count": 1.0})
	round = Round.new(board, null, stats, 1)
	_park(round)
	var bricks := round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"cannon")
	t.check(bricks.size() == 1, "a level gets as many Cannon Bricks as the count asks")
	round.board.brick(Vector2i(40, 3)).kind = &"cannon"
	round.board.brick(Vector2i(50, 3)).kind = &"cannon"
	round.hit_brick(Vector2i(40, 3), Round.Cause.BALL, Vector2.RIGHT)
	var falling := round.falling[0]
	t.check(round.falling.size() == 1 and falling.pos == round.board.cell_rect(Vector2i(40, 3)).get_center() and round.layout.items.is_empty(),
			"breaking it lets out a Cannon at its centre, not set up yet")
	var at := Round.loss_line(round.board, round.stats) + Round.CANNON_GAP + 32.0
	var fall := (falling.pos.x - at) / round.stats.drop_speed
	_run(round, fall - 0.02)
	t.check(round.layout.items.is_empty() and falling.pos.x > at, "it falls at drop speed")
	_run(round, 0.03)
	t.check(round.falling.is_empty() and round.layout.items == [falling] and falling.pos == Vector2(at, 224) and falling.rot == 0.0
			and round.cannon_hp.size() == 1 and round.cannon_hp.get(falling) == 5 and round._solids.any(func(s: Collide.Solid) -> bool: return s.item == falling),
			"and is set up just right of the loss line on its row, solid, with 5 hits (%s)" % falling.pos)
	round.hit_brick(Vector2i(50, 3), Round.Cause.BLAST, Vector2.RIGHT)
	_run(round, Round.CHAIN_DELAY + (808.0 - at) / round.stats.drop_speed + 0.05)
	t.check(round.falling.is_empty() and round.layout.items == [falling] and round.cannon_hp.size() == 1 and round.cannon_hp.get(falling) == 10,
			"a second Cannon on the same line adds its hits to the one there; a blast sets it off too")
	fired.clear()
	round.fired.connect(func(item: Layout.Item, shot: Shot) -> void: fired.append([item, shot.pos, shot.dir, shot.pierce]))
	round.add_ball(Vector2(at, 180), Vector2.DOWN)
	_run(round, 0.1)
	t.check(fired.size() == 1 and fired[0][0] == falling and fired[0][2] == Vector2.RIGHT and round.cannon_hp[falling] == 9, "a ball hit fires it rightward and takes a hit")
	for i in 8:
		round.fire_cannon(falling)
	t.check(round.layout.items == [falling], "it stands while it has hits")
	round.fire_cannon(falling)
	t.check(round.layout.items.is_empty() and round.cannon_hp.is_empty() and round._solids.is_empty() and fired.size() == 10,
			"and is gone as it fires its last")
	board = _board({FAR: SOLID, Vector2i(40, 3): 1})
	stats = _sealed(board, {&"cannon_count": 1.0})
	stats.ball_speed = 0.0
	round = Round.new(board, null, stats, 1)
	round.balls[0].put(Vector2(at, 224), Vector2.UP)
	round.board.brick(Vector2i(40, 3)).kind = &"cannon"
	round.hit_brick(Vector2i(40, 3), Round.Cause.BALL, Vector2.RIGHT)
	_run(round, (round.falling[0].pos.x - at) / round.stats.drop_speed + 0.05)
	t.check(round.falling.size() == 1 and round.falling[0].pos.x == at and round.layout.items.is_empty(), "a Cannon where a ball is waits, still falling")
	round.balls[0].pos.y = 100.0
	_run(round, 0.02)
	t.check(round.falling.is_empty() and round.layout.items.size() == 1, "and is set up once the ball is clear")

	# Placing: it turns.
	board = _board({Vector2i(30, 3): 1})
	stats = _stats({&"turret_count": 1.0})
	t.check(Layout.new().fits(_item(&"turret", Vector2(200, 200), 45.0), board, stats) and not Layout.new().fits(_item(&"turret", Vector2(470, 224)), board, stats),
			"a Cannon fits on open board, turned, and not over a brick")


## The Valve (Round, VALVES): one way through, a bounce the other, its turn and shots, on a placed wall; then the
## power: the wall on the loss line, its kick, its duration and standing still. Its +x side is its face; its pass
## direction is +x turned by rot.
func _valve() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board, {&"valve_wall_count": 1.0})
	var shoot := func(rot: float, from: Vector2, dir: Vector2, s: Balance) -> Array:
		var r := Round.new(board, _layout([_item(&"valve_wall", Vector2(500, 256), rot)]), s, 1)
		var bounced := []
		var passed := []
		r.valve_bounced.connect(func(item: Layout.Item, b: Ball, _hit: Hit) -> void: bounced.append([item, b]))
		r.valve_passed.connect(func(item: Layout.Item, b: Ball) -> void: passed.append([item, b]))
		r.balls[0].put(from, dir)
		_run(r, 0.3)
		return [r, bounced, passed]

	var got: Array = shoot.call(0.0, Vector2(400, 256), Vector2.RIGHT, stats)
	var ball: Ball = got[0].balls[0]
	t.check(got[1].is_empty() and got[2].size() == 1 and ball.dir == Vector2.RIGHT and ball.pos.x > 520.0,
			"a ball moving along the chevrons goes straight through a Valve, and valve_passed is emitted once (%s)" % ball.pos)
	got = shoot.call(0.0, Vector2(600, 256), Vector2.LEFT, stats)
	ball = got[0].balls[0]
	t.check(got[1].size() == 1 and got[1][0][1] == ball and got[2].is_empty() and ball.dir.x > 0.0 and ball.pos.x > 506.0 and ball.boost == 1.0,
			"a ball moving against them bounces off its face, and valve_bounced is emitted; with no Valve Kick its speed is the same")
	# Turned 90: the chevrons point down, so a ball moving down passes and one moving up bounces off.
	got = shoot.call(90.0, Vector2(500, 150), Vector2.DOWN, stats)
	t.check(got[1].is_empty() and got[2].size() == 1 and got[0].balls[0].pos.y > 300.0, "a Valve turned 90 lets a ball moving down through")
	got = shoot.call(90.0, Vector2(500, 350), Vector2.UP, stats)
	t.check(got[1].size() == 1 and got[0].balls[0].dir.y > 0.0, "and bounces one moving up off its face")
	# A slant: what counts is the dot of the ball's way with the pass direction.
	var slant := Vector2.from_angle(deg_to_rad(60.0))
	got = shoot.call(0.0, Vector2(500, 256) - slant * 100.0, slant, stats)
	t.check(got[1].is_empty() and got[2].size() == 1, "a ball crossing it at a slant with the chevrons passes")
	# A ball that starts a step inside a Valve, moving against it, is let out, not held.
	got = shoot.call(0.0, Vector2(500, 256), Vector2.LEFT, stats)
	t.check(got[0].balls[0].pos.x < 450.0, "a ball inside a Valve moving against it is let out, not stuck (%s)" % got[0].balls[0].pos)
	# Valve Kick: a ball that bounces off gets the kick on its boost, until the paddle.
	got = shoot.call(0.0, Vector2(600, 256), Vector2.LEFT, _sealed(board, {&"valve_wall_count": 1.0, &"valve_kick": 0.4}))
	ball = got[0].balls[0]
	t.check(got[1].size() == 1 and is_equal_approx(ball.boost, 1.4) and ball.kept == 1.0, "with Valve Kick a ball that bounces off is valve_kick faster, until the paddle")

	# Shots: through one way, bounced the other.
	stats = _sealed(board, {&"valve_wall_count": 1.0, &"turret_count": 1.0})
	var round := Round.new(board, _layout([_item(&"valve_wall", Vector2(500, 100)), _item(&"turret", Vector2(300, 100))]), stats, 1)
	_park(round)
	var shot_passes := []
	round.valve_passed.connect(func(_i: Layout.Item, b: Ball) -> void: shot_passes.append(b is Shot))
	round.fire_cannon(round.layout.items[1])
	_run(round, 0.4)
	t.check(shot_passes == [true], "a shot moving with the chevrons goes through a Valve")
	round = Round.new(board, _layout([_item(&"valve_wall", Vector2(500, 100), 180.0), _item(&"turret", Vector2(300, 100))]), stats, 1)
	_park(round)
	var shot_bounces := []
	round.valve_bounced.connect(func(_i: Layout.Item, b: Ball, _h: Hit) -> void: shot_bounces.append(b is Shot))
	round.fire_cannon(round.layout.items[1])
	_run(round, 0.4)
	t.check(shot_bounces == [true] and round.shots.size() == 1 and round.shots[0].dir.x < 0.0 and round.shots[0].boost == 1.0,
			"a shot moving against them bounces off, with no kick (%s)" % [shot_bounces])

	# The power: fired off the queue, the wall goes up on the loss line, the full height, and fires no ball.
	t.check(Kinds.of(&"valve_brick") is BrickKind and (Kinds.of(&"valve_brick") as BrickKind).power.id == &"valve", "a Valve Brick drops the Valve")
	board = _board({FAR: SOLID, Vector2i(20, 5): 1})
	board.moves = [_move(1, 0.5, 0.5)]
	for cell in board.bricks:
		board.bricks[cell].group = 0
	stats = _stats({&"valve_duration": 1.0, &"valve_kick": 0.2})
	round = Round.new(board, null, stats, 1)
	round.balls.clear()  # so the launch fires the queue
	round.queue.append(&"valve")
	round.launch()
	var wall := round.valve
	var line := Round.loss_line(board, stats)
	t.check(wall != null and wall in round.layout.items and round._valves == [wall] and round.balls.is_empty() and round.queue.is_empty()
			and wall.size().y == board.size().y and is_equal_approx(wall.pos.x + wall.size().x * 0.5, line) and wall.pos.y == board.size().y * 0.5,
			"firing the Valve puts up a wall the board's height with its face on the loss line, and fires no ball")
	# A ball heading for the open side bounces off it, kicked, and one heading right passes.
	var left := round.add_ball(Vector2(line + 40.0, 300.0), Vector2(-1.0, 0.5).normalized())
	var right := round.add_ball(Vector2(line - 20.0, 100.0), Vector2(1.0, 0.5).normalized())
	_run(round, 0.3)
	t.check(left in round.balls and left.dir.x > 0.0 and left.pos.x > line and is_equal_approx(left.boost, 1.2) and right.pos.x > line,
			"a ball moving left bounces off it, kicked, and one moving right goes through")
	t.check(round.valve == wall and round.layout.items.has(wall) and wall.pos.x + wall.size().x * 0.5 == line,
			"the advance passes under it")
	# Fired again while it stands: its time is added on.
	round.queue.append(&"valve")
	round.launch()
	t.check(round.valve == wall and is_equal_approx(round.valve_until, 2.0) and round.layout.items.count(wall) == 1, "one fired while it stands adds valve_duration to it")
	_run(round, 1.6)
	t.check(round.valve == wall, "it stands for its time")
	_run(round, 0.15)
	t.check(round.valve == null and not round.layout.items.has(wall) and round._valves.is_empty() and round._solids.is_empty(), "then it goes")


## Round, BLACK HOLES: the pull, capture, hold and launch, Wormhole, standing still and spawning.
func _black_hole() -> void:
	var board := _board({FAR: SOLID})
	var hole := Vector2(600, 256)
	var make := func(stats := {}, at: Array = [hole]) -> Round:
		var s := _sealed(board, {&"hole_count": float(at.size())})
		for stat: StringName in stats:
			s.put(stat, stats[stat])
		return Round.new(board, _layout(at.map(func(p: Vector2) -> Layout.Item: return _item(&"hole", p))), s, 1)

	# The pull: a turn toward the hole, by black_hole_pull x (1 - r / reach) a unit, made every PULL_STEP units.
	var round: Round = make.call()
	t.check(round.holes.size() == 1 and round._solids.is_empty(), "a Black Hole is listed in holes and is not solid")
	var ball := round.balls[0]
	var turned := func(r: float) -> float:
		ball.put(hole + Vector2(0, -r), Vector2.RIGHT)
		round._pull(ball)
		return ball.dir.angle()
	t.check(is_equal_approx(turned.call(80.0), 0.01 * 0.5 * Round.PULL_STEP) and is_equal_approx(turned.call(150.0), 0.01 * (10.0 / 160.0) * Round.PULL_STEP)
			and turned.call(170.0) == 0.0, "the pull turns a ball toward the hole, strongly near and fading to nothing at reach")
	ball.put(Vector2(450, 200), Vector2.RIGHT)
	_run(round, 0.1)
	var was := ball.pos
	round.step(TICK, round.paddle.y)
	t.check(ball.dir.y > 0.0 and ball.boost == 1.0 and absf(ball.pos.distance_to(was) - 560.0 * TICK) < NEAR,
			"a ball passing in reach is turned toward it, at the same speed (%s)" % ball.dir)
	# Tick rate: the turn points hang on the line alone.
	var paths := []
	for dt: float in [TICK, TICK * 2.0, TICK * 0.5]:
		var r: Round = make.call()
		r.balls[0].put(Vector2(450, 150), Vector2(1, 0.2).normalized())
		_run(r, 0.6, dt)
		paths.append(r.balls[0].pos if not r.balls.is_empty() else Vector2.INF)
	t.check(paths[0].distance_to(paths[1]) < NEAR and paths[0].distance_to(paths[2]) < NEAR, "the pull bends the same path at any tick rate (%s)" % [paths])

	# Capture, hold and launch.
	round = make.call()
	ball = round.balls[0]
	var log := []
	round.hole_captured.connect(func(item: Layout.Item, b: Ball) -> void: log.append(["in", item, b]))
	round.hole_launched.connect(func(b: Ball, entry: Layout.Item, exit: Layout.Item, copy: bool) -> void: log.append(["out", b, entry, exit, copy]))
	ball.put(Vector2(500, 256), Vector2.RIGHT)
	_run(round, 0.25)
	var item := round.layout.items[0]
	t.check(log.size() == 1 and log[0] == ["in", item, ball] and round.balls.is_empty() and round.holds.size() == 1
			and ball.pos == hole and round.holds[0].entry == item and round.holds[0].exits == [item],
			"a ball whose centre reaches the square is caught: out of balls, held at the centre, hole_captured (%s)" % [log])
	t.check(not round.over, "a held ball keeps the round alive")
	_run(round, 0.45)
	t.check(log.size() == 2 and log[1] == ["out", ball, item, item, false] and round.balls == [ball] and round.holds.is_empty(),
			"after black_hole_hold s it is sent out of the same hole, hole_launched (%s)" % [log])
	# Caught 88 units in, let go 0.5 s later at 1.2 times the speed, the way it came in turned to the minimum angles.
	var gone := 560.0 * 1.2 * (0.7 - 88.0 / 560.0 - 0.5)
	t.check(ball.dir.x > 0.0 and absf(_angle(ball.dir) - 8.0) < NEAR and is_equal_approx(ball.boost, 1.2) and is_equal_approx(ball.kept, 1.2) and absf(ball.pos.distance_to(hole) - gone) < NEAR
			and ball.out_of == item, "it leaves the way it came in at the shallowest legal angle, 20%% of base speed faster, on the exact time (at %s, wants %.3f out)" % [ball.pos, gone])
	round = make.call({&"black_hole_boost": 0.4})
	ball = round.balls[0]
	ball.put(Vector2(500, 256), Vector2.RIGHT)
	ball.boost = 2.9
	_run(round, 0.7)
	t.check(ball.boost == 3.0 and is_equal_approx(ball.kept, 1.4), "Black Hole Speed adds to it, boost_cap caps it, and the paddle leaves it (%f)" % ball.kept)
	round = make.call()
	ball = round.balls[0]
	ball.put(Vector2(600, 400), Vector2.UP)
	_run(round, 0.8)
	t.check(absf(_angle(ball.dir) - 70.0) < NEAR and ball.dir.y < 0.0, "a ball that came in upright leaves at the steepest legal angle (%.1f)" % _angle(ball.dir))
	# Several at once.
	round = make.call()
	round.balls[0].put(Vector2(500, 256), Vector2.RIGHT)
	round._spawn(Vector2(700, 256), Vector2.LEFT, 1.0)
	_run(round, 0.25)
	t.check(round.holds.size() == 2 and round.balls.is_empty(), "two balls can be held at once")

	# Wormhole: the first copy sends the ball out of another hole, each further one sends a copy, full pierce.
	var other := Vector2(300, 256)
	round = make.call({&"wormhole": 1.0}, [hole, other])
	ball = round.balls[0]
	ball.put(Vector2(500, 256), Vector2.RIGHT)
	_run(round, 0.25)
	t.check(round.holds[0].exits == [round.holes[1]], "with Wormhole the ball goes out of the other hole")
	_run(round, 0.45)
	t.check(round.balls == [ball] and ball.out_of == round.holes[1] and ball.pos.x > other.x and ball.pos.x < other.x + 100.0, "and comes out there (%s)" % ball.pos)
	round = make.call({&"wormhole": 1.0})
	round.balls[0].put(Vector2(500, 256), Vector2.RIGHT)
	_run(round, 0.25)
	t.check(round.holds[0].exits == [round.holes[0]], "a lone Black Hole sends the ball out of itself")
	round = make.call({&"wormhole": 3.0, &"pierce": 2.0}, [hole, other])
	ball = round.balls[0]
	ball.pierce = 0
	ball.charge = &"zap"
	log.clear()
	round.hole_launched.connect(func(b: Ball, _entry: Layout.Item, exit: Layout.Item, copy: bool) -> void: log.append([b, exit, copy]))
	ball.put(Vector2(500, 256), Vector2.RIGHT)
	ball.boost = 1.5
	_run(round, 0.25)
	t.check(round.holds[0].exits.size() == 3 and round.holds[0].exits[0] == round.holes[1], "Wormhole 3: three exits, the first another hole")
	_run(round, 0.45)
	var copies := round.balls.filter(func(b: Ball) -> bool: return b != ball)
	t.check(log.size() == 3 and log[0][0] == ball and not log[0][2] and log[1][2] and log[2][2] and round.balls.size() == 3
			and copies.all(func(b: Ball) -> bool: return b.copy and b.pierce == 2 and b.charge == &"" and is_equal_approx(b.boost, 1.7)),
			"and two copies of the ball, each with full pierce, no charge and the ball's boost (%s)" % [log])
	t.check(ball.pierce == 0 and ball.charge == &"zap" and not ball.copy, "the ball keeps its pierce and charge")
	var copy: Ball = copies[0]
	round.balls.erase(copy)
	round._capture(copy, round.holes[0], 0.0)
	t.check(round.holds[-1].exits.size() == 1, "a Black Hole makes no copies of a copy")

	# No orbit: a ball sent round the hole at any distance is caught or leaves the reach.
	var stuck := []
	for r: float in [30.0, 60.0, 100.0, 140.0]:
		for deg in range(0, 360, 30):
			round = make.call()
			ball = round.balls[0]
			var off := Vector2.RIGHT.rotated(deg_to_rad(deg)) * r
			ball.put(hole + off, off.orthogonal().normalized())
			var done := false
			for i in 240:
				round.step(TICK, round.paddle.y)
				if not round.holds.is_empty() or ball.pos.distance_to(hole) >= 160.0:
					done = true
					break
			if not done:
				stuck.append([r, deg])
	t.check(stuck.is_empty(), "a ball sent round a Black Hole is caught or leaves its reach within 2 s (stuck: %s)" % [stuck])

	# A Black Hole stays put as a moving level passes under it, and so does a ball it holds.
	board = _board({FAR: SOLID, Vector2i(20, 5): 1})
	board.moves = [_move(1, 1.0, 1.0)]
	for cell in board.bricks:
		board.bricks[cell].group = 0
	var s := _sealed(board, {&"hole_count": 1.0})
	s.ball_speed = 0.0
	round = Round.new(board, _layout([_item(&"hole", Vector2(306, 352))]), s, 1)  # its right face 2 units in front of (20, 5)
	_run(round, 0.9)
	ball = round.balls[0]
	round.balls.erase(ball)
	round._capture(ball, round.holes[0], 0.0)
	_run(round, 0.11)
	var now := round.layout.items[0]
	t.check(round.board.brick(Vector2i(19, 5)) != null and now.pos == Vector2(306, 352) and round.holes == [now] and round.holds[0].entry == now and ball.pos == now.pos,
			"a moving level passes under a Black Hole, which stays put with the ball it holds (%s)" % now.pos)
	# No brick comes back under one.
	board = _board({FAR: SOLID, Vector2i(30, 3): 1})
	round = Round.new(board, _layout([_item(&"hole", Vector2(200, 200))]), _sealed(board, {&"hole_count": 1.0}), 1)
	round.hit_brick(Vector2i(30, 3), Round.Cause.BLAST, Vector2.RIGHT)
	round.holes[0].pos = round.board.cell_rect(Vector2i(30, 3)).get_center()
	t.check(not round.restorable(Vector2i(30, 3)), "no brick is brought back under a Black Hole")
	round.holes[0].pos = Vector2(200, 200)
	t.check(round.restorable(Vector2i(30, 3)), "and one is once it has gone")

	# The Black Hole Brick: one a level, whatever the count; each copy spawns `holes` more as it breaks.
	board = _board({FAR: SOLID, Vector2i(30, 3): 1, Vector2i(40, 3): 1, Vector2i(50, 3): 1})
	s = _sealed(board, {&"black_hole_count": 3.0, &"wormhole": 1.0})
	s.ball_speed = 0.0
	round = Round.new(board, null, s, 1)
	var kind := Kinds.of(&"black_hole")
	var cells := round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"black_hole")
	t.check(cells.size() == 1 and kind.get("most") == 1, "a level gets one Black Hole Brick however many copies are owned")
	t.check(kind.get("holes") == 2 and kind.get("seconds") == 6.0 and kind.get("apart") == 128.0, "it spawns 2 holes a copy, for 6 s, 128 apart, from its file")
	round.hit_brick(cells[0], Round.Cause.BALL, Vector2.RIGHT)
	var left := Round.loss_line(round.board, round.stats)
	var spread := round.holes.all(func(h: Layout.Item) -> bool:
		return h.pos.x - 12.0 >= left and h.pos.x + 12.0 <= round.board.size().x and h.pos.y >= 12.0 and h.pos.y + 12.0 <= round.board.size().y \
				and h in round.layout.items and round.holes.all(func(o: Layout.Item) -> bool: return o == h or o.pos.distance_to(h.pos) >= 128.0))
	t.check(round.holes.size() == 6 and spread, "breaking it spawns 2 x 3 Black Holes right of the loss line, 128 apart (%s)" % [round.holes.map(func(h: Layout.Item) -> Vector2: return h.pos)])
	_run(round, 5.9)
	t.check(round.holes.size() == 6, "they last")
	ball = round.balls[0]
	round.balls.erase(ball)
	var first := round.holes[0]
	round._capture(ball, first, 0.0)
	t.check(round.holds[0].exits[0] in round.holes and round.holds[0].exits[0] != first, "Wormhole sends the ball out of another spawned hole")
	var exit: Layout.Item = round.holds[0].exits[0]
	_run(round, 0.2)
	t.check(round.holes == [first, exit] and round.layout.items == [first, exit], "after 6 s they go, but not while a ball they hold or will send is held")
	_run(round, 0.4)
	t.check(round.holes.is_empty() and round.layout.items.is_empty() and round.balls == [ball] and is_equal_approx(ball.boost, 1.2),
			"and those go once it is out, with Black Hole Speed's boost")


# --- the boss ---------------------------------------------------------------------------------------------------

## Round, THE BOSS: one brick in Board.boss_size() cells from Board.length, across every row; a blast or a Zap
## hurts it once however many of its cells they cover; its death pays its hp again and clears the level; it
## crosses the line like any level brick.
func _boss() -> void:
	var board := _board({FAR: SOLID, Vector2i(19, 3): SOLID})
	board.length = 20
	board.boss_hp = 10
	board.boss_pay = 7
	var stats := _sealed(board, {&"explosion_damage": 2.0, &"zap_damage": 3.0})
	stats.ball_speed = 0.0
	var round := Round.new(board, null, stats, 1)
	var boss := round.boss
	var cells := round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.bricks[c] == boss)
	t.check(boss and boss.kind == &"boss" and boss.hp == 10 and cells.size() == 256 and cells.min() == Vector2i(20, 0) and cells.max() == Vector2i(51, 7),
			"the boss is one brick of boss_hp in 32 x 8 brick cells from column `length`, every brick row (%s .. %s)" % [cells.min(), cells.max()])
	round.blast(Vector2i(22, 3), 64.0)
	t.check(boss.hp == 8, "a blast over many of its cells hurts it explosion_damage times, once (%d)" % boss.hp)
	round.zap(Vector2i(19, 3))
	t.check(boss.hp == 5, "a Zap along its row hurts it zap_damage times, once (%d)" % boss.hp)
	round.zap(Vector2i(24, 4))
	t.check(boss.hp == 5, "a Zap from one of its own cells does not hurt it again (%d)" % boss.hp)
	var coins := round.coins
	while boss.hp > 0:
		round.hit_brick(Vector2i(20, 3), Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.tally.boss == 7 and round.coins == coins + 5 + 7 and not round.board.bricks.values().has(boss),
			"its death takes all its cells and pays its hits and boss_pay as a lump sum (%d)" % (round.coins - coins))
	round.step(0.01, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.tally.cleared and round.board.bricks.size() == 2,
			"killing it clears the level, with other bricks still standing")

	board = _board({FAR: SOLID})
	board.moves = [_move(1, 0.5, 0.5)]
	board.length = 4
	board.boss_hp = 10
	round = Round.new(board, null, stats, 1)
	round.balls[0].put(Vector2(-20.0, 16.0), Vector2.LEFT)  # in the lane, out of the boss's way, so its steps never wait
	_run(round, 1.01)
	t.check(round.over and round.reason == Round.End.LINE and not round.tally.cleared, "the boss crossing the loss line loses the round")

	# The back wall rides on the boss's back once that is nearer than the grid's edge (back_wall). The boss spans every
	# row, so a ball meets its face at any height and nothing gets past it; a step that would move it over a ball waits.
	board = _board()
	board.moves = [_move(1, 0.5, 0.5)]
	board.length = 28
	board.boss_hp = 10
	round = Round.new(board, null, stats, 1)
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
