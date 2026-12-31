extends RefCounted
## Level 5's boss lays Stairs (src/sim/laying/stairs.gd, 419; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: each section it lays is the next step of every staircase, whole steps whose backs fall within the
## slope of each other, each a ghost sliding out of its face whole, its front at the face; once a section is laid,
## Board.MOAT columns stand between its rearmost step and the boss; it comes on at half the field's speed; by the time
## its front reaches the middle it has laid the whole level, the stairs carried on to the moat, and it lays nothing
## more; and every step it laid lands, solid.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(5).board.fills.size():
		_steps(t, rank)


static func _steps(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(5).board, rank)
	var board := round.board
	var boss := round.boss
	var start := boss.at.x
	var end := board.pattern_end()
	var seen := {}
	var all := {}  # every square laid, up front or by the boss, as painted
	for b: Brick in board.bricks:
		seen[b] = true
		if b != boss:
			for s in b.squares():
				all[s] = true
	var sections: Array[Dictionary] = []  # each one laid: brick row -> its columns as painted
	var laid: Array[Brick] = []
	var ok := true
	var mid := board.size().x * 0.5
	var done := -1  # the field's columns at the last lay
	var travel := 0
	var late := 0  # bodies made once the boss's front is at the middle
	var past := -1.0
	while not round.over and (past < 0.0 or round.clock < past):
		round.step(Brick.TICK, round.paddle.y)
		if past < 0.0 and boss.place(round.clock).position.x <= mid:
			past = round.clock + 10.0  # and on past it
		var made: Array[Brick] = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				made.append(b)
		if made.is_empty():
			continue
		if past >= 0.0:
			late += made.size()
		laid.append_array(made)
		var rows := {}
		var fronts := {}  # brick row -> [its front column on the board, its slides]
		for b in made:
			ok = ok and b.ghost
			@warning_ignore("integer_division")
			var r := b.at.y / 4
			var f: Array = fronts.get_or_add(r, [b.at.x, {}])
			f[0] = mini(f[0], b.at.x)
			f[1][roundi(b.slid.x / Board.SQUARE)] = true
			for s in b.squares():
				var at := s + Vector2i(round.moved, 0)
				all[at] = true
				rows.get_or_add(r, {})[at.x] = true
		for r in fronts:  # each step whole, its front at the face
			ok = ok and fronts[r][1].size() == 1 and fronts[r][0] + fronts[r][1].keys()[0] == boss.at.x
		var back: int = rows.values().map(func(xs: Dictionary) -> int: return xs.keys().max() + 1).max()
		ok = ok and boss.at.x + round.moved - back == Board.MOAT
		sections.append(rows)
		done = round.moved
		travel = start - boss.at.x
	ok = ok and laid.all(func(b: Brick) -> bool: return not board.bricks.has(b) or board.holds(b))
	# The level whole: the stairs' first repeat carried on to the pattern's end, and nothing past it.
	var first: int = all.keys().map(func(s: Vector2i) -> int: return s.x).min()
	var whole := true
	var by := Vector2i(board.repeat, 0)
	for s: Vector2i in all:
		whole = whole and s.x < end and (s.x + by.x >= end or all.has(s + by)) and (s.x - by.x < first or all.has(s - by))
	# Each section the next step of every staircase: whole steps, their backs within the slope of each other, past the last's.
	var last := -1
	for rows: Dictionary in sections:
		var backs: Array[int] = []
		for r: int in rows:
			var xs: Array = rows[r].keys()
			var front: int = xs.min()
			var back: int = xs.max() + 1
			whole = whole and back - front == xs.size() and not all.has(Vector2i(front - 1, r * 4)) \
					and (back == end or not all.has(Vector2i(back, r * 4)))
			backs.append(back)
		whole = whole and backs.min() > last and backs.max() - backs.min() < board.slope
		last = backs.max()
	t.check(ok and whole and last == end and late == 0 and absf(float(travel) / done - 0.5) < 0.05,
			"at rank %d of Brick Density, level 5's boss starts at column %d and lays %d sections, each the next whole step of every staircase sliding out of its face, the moat in front of it once laid, at %.2f of the field's speed, up to the pattern's end and none past the middle, every step landing solid"
			% [rank, start, sections.size(), float(travel) / done])
