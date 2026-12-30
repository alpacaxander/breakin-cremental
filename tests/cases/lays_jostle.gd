extends RefCounted
## Level 6's boss lays Jostle (src/sim/laying/jostle.gd, 420; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: it starts out of view, the moat behind the field up front; for each strip it stands still while
## the field creeps the strip's width on, pushes the strip's crates out of its face, each a ghost starting whole at
## its face, and moves the strip's width with the field, so it comes on at half the field's speed; once a strip is in,
## solid, Board.MOAT columns stand between it and the boss; and by the time its front reaches the middle it has laid
## the rest of today's field, the same crates, and it lays nothing more.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(6).board.fills.size():
		_strips(t, rank)


static func _strips(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(6).board, rank)
	var board := round.board
	var boss := round.boss
	var start := boss.at.x
	var seen := {}
	var back := 0  # the field's back column up front
	for b: Brick in board.bricks:
		seen[b] = true
		if b != boss:
			back = maxi(back, b.at.x + 1)
	var ok := start >= board.cols and start - back == Board.MOAT
	var end := back  # the back column, as painted, of the last strip laid, or of the field up front
	var cycles := 0  # the field's columns, and the boss's, as it ends a strip's move
	var went := 0
	var laid: Array[Brick] = []  # the last strip laid
	var sorts := 2  # the cycles sorted since it was laid
	var strips := 0
	var was := round.moved
	var mid := board.size().x * 0.5
	var late := 0  # bodies made once the boss's front is at the middle
	var stop := -1.0
	while not round.over and (stop < 0.0 or round.clock < stop):
		round.step(Brick.TICK, round.paddle.y)
		if stop < 0.0 and boss.place(round.clock).position.x <= mid:
			stop = round.clock + 10.0  # and on past it
		if round.moved == was:
			continue
		was = round.moved
		sorts += 1
		if sorts == 1:  # its cycle is over: the moat stands between it and the strip
			ok = ok and boss.at.x - laid.map(func(b: Brick) -> int: return b.at.x + 1).max() == Board.MOAT
		if sorts == 2:  # and it has landed
			ok = ok and laid.all(func(b: Brick) -> bool: return not b.ghost and board.holds(b))
		var made: Array[Brick] = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				made.append(b)
		if made.is_empty():
			continue
		if stop >= 0.0:
			late += made.size()
		# Made where the field stands until this cycle's step: the strip's back column as painted, and its width.
		var e: int = made.map(func(b: Brick) -> int: return b.at.x + 1).max() + round.moved - board.advance.by
		var w := e - end
		var left: float = made.map(func(b: Brick) -> float: return b.place(round.clock).position.x).min()
		ok = ok and made.all(func(b: Brick) -> bool: return b.ghost and b.slid == made[0].slid) \
				and is_equal_approx(left, boss.place(round.clock).position.x) \
				and round.moved == cycles + w and start - boss.at.x == went  # it stands w, its last cycle this one
		cycles += 2 * w
		went += w
		end = e
		laid = made
		sorts = 0
		strips += 1
	var today := Levels.read(6).board.copy()
	today.densify(today.fills[rank])
	var crates := func(bricks: Array) -> int:
		var all := {}
		for b: Brick in bricks:
			if b.crate:
				all[b.crate] = true
		return all.size()
	t.check(ok and strips > 0 and late == 0 and end == board.pattern_end() and crates.call(seen.keys()) == crates.call(today.bricks),
			"at rank %d of Brick Density, level 6's boss starts out of view at column %d, the moat behind the field; it stands a strip's width, pushes its crates out of its face, whole, and moves the strip's width, the moat in front of it once in, %d strips to the rest of today's field, and lays none past the middle"
			% [rank, start, strips])
