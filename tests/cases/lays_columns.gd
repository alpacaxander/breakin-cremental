extends RefCounted
## Level 1's boss lays Columns (src/sim/laying/columns.gd, 415; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: it starts out of view, with only the walls laid before it in front; it lays each wall, one repeat,
## at its place in the pattern (a repeat behind the last), and once the wall is in, Board.MOAT columns stand between
## it and the boss; it comes on at half the field's speed; and by the time its front reaches the middle it has laid
## every wall to the moat, today's level, and it lays nothing more. A wall it lays is a ghost on its way: a ball goes
## through it, no hit or blast harms it, and it lands, solid, in its place.

const TICK := 1.0 / 60.0


func run(t: Node) -> void:
	for rank in Levels.read(1).board.fills.size():
		_walls(t, rank)
	_ghosts(t)


static func _round(rank: int) -> Round:
	var stats: Balance = Progress.balance.duplicate()
	stats.ball_speed = 0.0  # no ball in the way
	stats.brick_density = rank
	return Round.new(Levels.read(1).board, stats, 1)


static func _walls(t: Node, rank: int) -> void:
	var round := _round(rank)
	var board := round.board
	var boss := round.boss
	var start := boss.at.x
	var seen := {}
	var fronts := {}  # each wall's front column as painted
	for b: Brick in board.bricks:
		seen[b] = true
		if b != boss:
			fronts[b.at.x - (b.at.x - 29) % board.repeat] = true
	var ok := start >= board.cols
	var front: int = fronts.keys().max()
	var laid: Array[Brick] = []  # the last wall laid
	var sorts := 2  # the cycles sorted since it was laid
	var solid := func(b: Brick) -> bool: return not b.ghost and board.holds(b)
	var was := round.moved
	var mid := board.size().x * 0.5
	var done := -1  # the field's columns at the last lay
	var travel := 0
	var late := 0  # bodies made once the boss's front is at the middle
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
		if round.moved == was:
			continue
		was = round.moved
		sorts += 1
		if sorts == 1:  # its cycle is over: the moat stands between it and the boss
			ok = ok and boss.at.x - laid.map(func(b: Brick) -> int: return b.at.x + 1).max() == Board.MOAT
		if sorts == 2:  # and it has landed
			ok = ok and laid.all(solid)
		var made: Array[Brick] = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				made.append(b)
		if made.is_empty():
			continue
		if end >= 0.0:
			late += made.size()
		var at: int = made.map(func(b: Brick) -> int: return b.at.x).min() + round.moved
		ok = ok and at == front + board.repeat and made.all(func(b: Brick) -> bool: return b.ghost)
		laid = made
		sorts = 0
		front = at
		fronts[at] = true
		done = round.moved
		travel = start - boss.at.x
	var want := range(29, board.pattern_end(), board.repeat)
	var got := fronts.keys()
	got.sort()
	t.check(ok and got == want and late == 0 and absf(float(travel) / done - 0.5) < 0.05,
			"at rank %d of Brick Density, level 1's boss starts out of view at column %d and lays each wall a repeat behind the last, the moat in front of it once in, at %.2f of the field's speed, up to today's last wall and none past the middle: %s"
			% [rank, start, float(travel) / done, got])


static func _ghosts(t: Node) -> void:
	var round := _round(0)
	var board := round.board
	var bodies: Array[Brick] = []
	var count := board.bricks.size()
	while round.clock < 60.0 and bodies.is_empty():
		round.step(TICK, round.paddle.y)
		if board.bricks.size() > count and board.bricks.back().ghost and board.bricks.back().place(round.clock).end.x < board.size().x:
			bodies.assign(board.bricks.filter(func(b: Brick) -> bool: return b.ghost))
		count = board.bricks.size()
	var g: Brick = bodies[0] if bodies else null
	if g == null:
		t.check(false, "level 1's boss lays a wall in view within 60 s")
		return
	while round.clock < g.slid_at + g.slid_for * 0.5 and not round.over:
		round.step(TICK, round.paddle.y)
	var hp := g.hp
	var bounced := []
	var note := func(_b: Ball, hit: Hit) -> void: bounced.append(hit.brick)
	round.ball_bounced.connect(note)
	var ball: Ball = round.balls[0]
	var r := g.place(round.clock)
	round.stats.ball_speed = 300.0
	ball.put(Vector2(r.position.x - 20.0, r.get_center().y), Vector2.RIGHT)
	for i in 12:
		round.step(TICK, round.paddle.y)
	round.ball_bounced.disconnect(note)  # it holds the round: left connected, neither is ever freed
	var through := ball.pos.x > r.get_center().x and not bodies.any(func(b: Brick) -> bool: return b in bounced)
	round.stats.ball_speed = 0.0
	round.hit_brick(g, Round.Cause.BALL, Vector2.RIGHT, 1e9)
	round.explode(g.place(round.clock).get_center(), 64.0)  # the boss in reach too, at a blast's 1
	var whole := g.hp == hp and board.bricks.has(g) and not board.holds(g)
	var lands: float = bodies.map(func(b: Brick) -> float: return b.slid_at + b.slid_for).max()
	while round.clock < lands + TICK and not round.over:
		round.step(TICK, round.paddle.y)
	var landed := bodies.all(func(b: Brick) -> bool: return not b.ghost and board.holds(b))
	t.check(through and whole and landed,
			"a wall level 1's boss lays is a ghost on its way: a ball goes through it (%s), no hit or blast harms it (%s), and it lands, solid, in its place (%s)"
			% [through, whole, landed])
