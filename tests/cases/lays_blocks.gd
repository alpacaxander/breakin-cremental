extends RefCounted
## Level 10's boss lays Blocks (src/sim/laying/blocks.gd, 424; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: it starts out of view, with only the sections laid before it in front; after every shove the
## field's back is the last block column Board.MOAT columns or more in front of it, so the moat stands there but while
## a block's space opens; it moves only once a block's back column is laid (or the pattern's last); each body it lays
## is a ghost on its way and solid by the next cycle; it comes on at half the field's speed; and by the time its front
## reaches the middle it has laid today's field, brick for brick, and it lays nothing more.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(10).board.fills.size():
		_sections(t, rank)


static func _sections(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(10, 32).board, rank)  # ponytail: at 32 rows, the nearest 438 comes to the 48 rows 424's rule was made for; 444 rebuilds Blocks
	var board := round.board
	var boss := round.boss
	var by := board.advance.by
	var size := board.advance.size
	var first: int = board.bricks.filter(func(b: Brick) -> bool: return b != boss).map(func(b: Brick) -> int: return b.at.x).min()
	var block := func(c: int) -> bool: return posmod(c - first, size) < Board.BLOCK
	var start := boss.at.x
	var seen := {}
	for b: Brick in board.bricks:
		seen[b] = true
	var ok := start >= board.cols
	var gaps := true
	var moves := true
	var landed := true
	var was := round.moved
	var at := -1  # its place in the pattern as the cycle before began; none before the first
	var laid: Array[Brick] = []  # those laid two cycles back, solid now
	var last: Array[Brick] = []
	var mid := board.size().x * 0.5
	var done := -1  # the field's columns at the last lay
	var travel := 0
	var late := 0  # bodies made once the boss's front is at the middle
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
		if round.moved == was:
			continue
		was = round.moved
		# As the cycle before ended: the boss's place in the pattern and the field's back, as painted.
		var now := boss.at.x - boss.owed + round.moved - by
		var back := -1
		for b: Brick in board.bricks:
			if b != boss and seen.has(b):
				back = maxi(back, Board.square_at(b.rect().end).x - 1 + round.moved - by - b.owed)
		var want := mini(now - Board.MOAT - 1, board.pattern_end() - 1)
		while not block.call(want):
			want -= 1
		gaps = gaps and back == want
		if now == at:  # it moved: a block's back is out, or the whole pattern
			moves = moves and (back == board.pattern_end() - 1 or not block.call(back + 1))
		at = now
		landed = landed and laid.all(func(b: Brick) -> bool: return not b.ghost and board.holds(b))
		laid = last
		last = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				last.append(b)
		if last.is_empty():
			continue
		ok = ok and last.all(func(b: Brick) -> bool: return b.ghost)
		if end >= 0.0:
			late += last.size()
		done = round.moved
		travel = start - boss.at.x
	var today := Levels.read(10, 32).board
	today.advance = today.advance.duplicate()
	today.advance.lays = null
	var whole := seen.size() == Middle.untouched(today, rank).board.bricks.size()
	t.check(ok and gaps and moves and landed and whole and late == 0 and absf(float(travel) / done - 0.5) < 0.1,  # 0.42 at rank 0 at 32 rows
			"at rank %d of Brick Density, level 10's boss starts out of view at column %d, keeps the moat after every shove (%s), moves only once a block is out (%s), lays ghosts that land (%s), at %.2f of the field's speed, up to today's field (%s) and none past the middle (%d)"
			% [rank, start, gaps, moves, landed, float(travel) / done, whole, late])
