extends RefCounted
## Level 9's boss lays Locks (src/sim/laying/locks.gd, 423; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: it starts out of view, only the units in front of it laid; it lays the level's units one at a time,
## front to back, each a ghost as it comes out, solid soon after; whenever it steps with the field, Board.MOAT columns
## stand between its face and the last door; from one unit to the next it comes on half as far as the field; every
## door on the board is shut or open with the others; and by the time its front reaches the middle it has laid every
## unit, the last flush to the moat, and it lays nothing more. A unit it lays is a ghost on its way: a ball goes
## through it, no hit or blast harms it, and it lands, solid, in its place.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(9).board.fills.size():
		_units(t, rank)
	_ghosts(t)


static func _round(rank: int) -> Round:
	return Middle.untouched(Levels.read(9).board, rank)


static func _units(t: Node, rank: int) -> void:
	var round := _round(rank)
	var board := round.board
	var boss := round.boss
	var by := board.advance.by
	var bricks := func() -> Array: return board.bricks.filter(func(b: Brick) -> bool: return b != boss)
	var back := func() -> int:  # the column just behind the rearmost body
		var x := 0
		for b: Brick in bricks.call():
			for s in b.squares():
				x = maxi(x, s.x + 1)
		return x
	var first: int = bricks.call().map(func(b: Brick) -> int: return b.at.x).min()
	var unit := func(b: Brick) -> int: return floori(board.slab(b.at.x + round.moved - by, first) / 2.0)  # at a sort, every body's step to come
	var final := floori(board.slab(board.pattern_end() - 1, first) / 2.0)
	var start := boss.at.x
	var ok: bool = start >= board.cols and back.call() + Board.MOAT <= start
	var seen := {}
	var open := {}  # each body's square row as it came: every door open
	for b: Brick in board.bricks:
		seen[b] = true
		open[b] = b.at.y
	var last: int = bricks.call().map(func(b: Brick) -> int: return floori(board.slab(b.at.x, first) / 2.0)).max()
	var laid: Array = []  # the last unit laid
	var sorts := 2  # the cycles sorted since
	var lay := Vector2i(-1, 0)  # the field's columns and the boss's column at the last lay
	var halves := {}  # twice the boss's columns less the field's from one lay to the next, but to the last unit's
	var gaps := {}  # between its face and the last door, after each step it took with the field
	var mixed := false  # a sort found doors shut and doors open
	var was := round.moved
	var at := boss.at.x
	var mid := board.size().x * 0.5
	var line := Round.loss_line(board, round.stats) + board.advance.size * Board.SQUARE
	var late := 0  # bodies made once its front is at the middle
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
		if round.moved == was:
			continue
		was = round.moved
		sorts += 1
		if sorts == 2:
			ok = ok and laid.all(func(b: Brick) -> bool: return not board.bricks.has(b) or (not b.ghost and board.holds(b)))  # at 12 rows a unit's front may be over the line by then
		var made: Array = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				open[b] = round._homes.get(b, b.at.y)  # one laid in a shut spell comes out shut (Round.shut_laid)
				made.append(b)
		if made:
			if end >= 0.0:
				late += made.size()
			var k: int = unit.call(made[0])
			ok = ok and k == last + 1 and made.all(func(b: Brick) -> bool: return b.ghost and unit.call(b) == k)
			if lay.x >= 0 and k < final:
				halves[2 * (lay.y - boss.at.x) - (round.moved - lay.x)] = true
			lay = Vector2i(round.moved, boss.at.x)
			last = k
			laid = made
			sorts = 0
		if at - boss.at.x == by and not bricks.call().is_empty():
			gaps[boss.at.x - back.call()] = true
		at = boss.at.x
		var shut := {}
		for b: Brick in bricks.call():
			# A door just laid comes open, joining at the beat; one at the loss line waits for the ball on the paddle.
			if b not in made and b.rect().position.x > line and board.slab(b.at.x + round.moved - by, first) % 2 == 1:
				shut[b.at.y != open[b]] = true
		mixed = mixed or shut.size() > 1
	t.check(ok and last == final and late == 0 and gaps.keys() == [Board.MOAT] and halves.keys().all(func(d: int) -> bool: return absi(d) <= 1) and not mixed,
			"at rank %d of Brick Density, level 9's boss starts out of view at column %d and lays each unit after the last, a ghost, then solid (%s), to the last of %d (%d) and none past the middle (%d), its doors with the rest (%s), the moat behind the last door after each whole step (%s) and half the field's columns from one unit to the next (%s)"
			% [rank, start, ok, final + 1, last + 1, late, not mixed, gaps.keys(), halves.keys()])


static func _ghosts(t: Node) -> void:
	var round := _round(0)
	var board := round.board
	var bodies: Array[Brick] = []
	var count := board.bricks.size()
	while round.clock < Levels.MIDDLE and bodies.is_empty():
		round.step(Brick.TICK, round.paddle.y)
		if board.bricks.size() > count and round.boss.place(round.clock).position.x < board.size().x:
			bodies.assign(board.bricks.filter(func(b: Brick) -> bool: return b.ghost))
		count = board.bricks.size()
	if bodies.is_empty():
		t.check(false, "level 9's boss lays a unit in view before its front reaches the middle")
		return
	var g: Brick = bodies.reduce(func(a: Brick, b: Brick) -> Brick: return b if b.at.x < a.at.x else a)  # its front, first out of the face
	while round.clock < g.slid_at + g.slid_for * 0.25 and not round.over:
		round.step(Brick.TICK, round.paddle.y)
	var hp := g.hp
	var bounced := []
	var note := func(_b: Ball, hit: Hit) -> void: bounced.append(hit.brick)
	round.ball_bounced.connect(note)
	var ball: Ball = round.balls[0]
	var r := g.place(round.clock)
	round.stats.ball_speed = 600.0
	ball.put(Vector2(r.position.x - 20.0, r.get_center().y), Vector2.RIGHT)
	for i in 6:  # 0.1 s, before it lands
		round.step(Brick.TICK, round.paddle.y)
	round.ball_bounced.disconnect(note)  # it holds the round: left connected, neither is ever freed
	var through := ball.pos.x > r.get_center().x and not bodies.any(func(b: Brick) -> bool: return b in bounced)
	round.stats.ball_speed = 0.0
	round.hit_brick(g, Round.Cause.BALL, Vector2.RIGHT, 1e9)
	round.explode(g.place(round.clock).get_center(), 64.0)  # the boss in reach too, at a blast's 1
	var whole := g.hp == hp and board.bricks.has(g) and not board.holds(g)
	var limit := round.clock + board.advance.every
	while bodies.any(func(b: Brick) -> bool: return b.ghost) and round.clock < limit and not round.over:
		round.step(Brick.TICK, round.paddle.y)
	var landed := bodies.all(func(b: Brick) -> bool: return not board.bricks.has(b) or (not b.ghost and board.holds(b)))  # its front over the line by then, at 12 rows
	t.check(through and whole and landed,
			"a unit level 9's boss lays is a ghost on its way: a ball goes through it (%s), no hit or blast harms it (%s), and it lands, solid, in its place (%s)"
			% [through, whole, landed])
