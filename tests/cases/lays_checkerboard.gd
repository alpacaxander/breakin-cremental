extends RefCounted
## Level 3's boss lays Checkerboard (src/sim/laying/checkerboard.gd, 417; Round, THE BOSS). At every Brick Density
## rank, on an untouched field: it starts with nothing nearer it than Board.MOAT columns; it lays each copy, a pair of
## columns of squares, at its place in the pattern (a repeat behind the last), as ghosts standing at its face, and
## each lands, solid, in its place: the front column of squares slides out first, the rear one at the field's next
## rear beat, about half a cycle on; after every cycle it steps in, the moat stands between it and the pair in front
## of it; it comes on at half the field's speed to the middle; and by the time its front reaches the middle it has
## laid every pair to the moat, and it lays nothing more.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(3).board.fills.size():
		_pairs(t, rank)


static func _pairs(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(3).board, rank)
	var board := round.board
	var boss := round.boss
	var start := boss.at.x
	var size := board.advance.size
	var seen := {}
	var ahead: Array[Brick] = []  # the copy in front of the boss: the pattern laid up front, then each pair it lays
	for b: Brick in board.bricks:
		seen[b] = true
		if b != boss:
			ahead.append(b)
	var first: int = ahead.map(func(b: Brick) -> int: return b.at.x).min()
	var back := func() -> int:  # the column behind the copy in front of the boss; the moat in front of it once it has crossed the line
		var left := ahead.filter(func(b: Brick) -> bool: return board.bricks.has(b))
		return left.map(func(b: Brick) -> int: return int(b.rect().end.x / Board.SQUARE)).max() if left else boss.at.x - Board.MOAT
	var ok: bool = start - back.call() >= Board.MOAT
	var fronts := {}  # each pair's front column as painted
	for b in ahead:
		fronts[b.at.x - (b.at.x - first) % board.repeat] = true
	var front: int = fronts.keys().max()
	var landing := {}  # each ghost of the pair laid last -> 0 in its front column of squares, 1 in its rear one
	var out := [[], []]  # the round's clock each half's slide out began at, as it landed
	var landed := true
	var was := round.moved
	var at := boss.at.x
	var stepped := false
	var cycle := Vector2i(start, 0)  # the boss's column as the cycle sorted last began, and the field's columns before it
	var travel := -1.0
	var mid := board.size().x * 0.5
	var late := 0  # bodies made once the boss's front is at the middle
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
			travel = float(start - cycle.x) / cycle.y
		for b: Brick in landing.keys():
			if not b.ghost:
				landed = landed and board.holds(b)
				out[landing[b]].append(b.slid_at)
				landing.erase(b)
		if boss.at.x != at:
			at = boss.at.x
			stepped = true
		if round.moved == was:
			continue
		was = round.moved
		if boss.at.x * Board.SQUARE > mid:  # not the cycle after the one whose step takes it to the middle, sorted before it gets there
			cycle = Vector2i(boss.at.x, round.moved - board.advance.by)
		if stepped:  # its cycle is over: the moat stands between it and the pair in front of it
			# or, past the pattern's last pair, the room the pattern ends with (Board.length less it, as the level's size makes it)
			ok = ok and (boss.at.x - back.call() == Board.MOAT or front + board.repeat >= board.pattern_end())
			stepped = false
		var made: Array[Brick] = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				made.append(b)
		if made.is_empty():
			continue
		if end >= 0.0:
			late += made.size()
		_out(t, rank, out, landed and landing.is_empty(), board.advance.every)
		out = [[], []]
		var x: int = made.map(func(b: Brick) -> int: return b.at.x).min()
		var face := boss.rect().position.x  # on its squares: it may be ending a step as the cycle is sorted
		ok = ok and x + round.moved == front + board.repeat
		for b in made:
			ok = ok and b.ghost and is_equal_approx(b.place(round.clock).position.x, face)
			landing[b] = int(b.at.x >= x + size)
		ahead.assign(made)  # in place: the lambda holds this array
		front = x + round.moved
		fronts[front] = true
	_out(t, rank, out, landed and landing.is_empty(), board.advance.every)
	var want := range(first, board.pattern_end(), board.repeat)
	var got := fronts.keys()
	got.sort()
	t.check(ok and got == want and late == 0 and absf(travel - 0.5) < 0.05,
			"at rank %d of Brick Density, level 3's boss starts at column %d with the moat in front of it, lays each pair a repeat behind the last out of its face, the moat in front of it after each of its steps, at %.2f of the field's speed to the middle, up to the pattern's last pair and none past the middle: %s"
			% [rank, start, travel, got])


# The pair laid last has landed, solid, in its place (`landed`), its halves' slides out beginning at the clocks `out`
# (its front column of squares, then its rear one): the front column first, the rear one at the field's next rear
# beat, about half a cycle on, a little off for the ripple between the boss's step and its pair's (LevelMove PAIRS: the boss steps with the frontmost pair).
static func _out(t: Node, rank: int, out: Array, landed: bool, every: float) -> void:
	if out[0].is_empty():
		return
	var front: float = out[0].max()
	var rear: float = out[1].min() if out[1] else front + every * 0.5
	var apart := rear - front - every * 0.5 if out[1] else 0.0  # a cut pair has no rear column; float-safe at any pace
	t.check(landed and out[0].min() == front and (out[1].is_empty() or out[1].max() == rear) and absf(apart) < every * 0.1,
			"at rank %d, a pair level 3's boss lays lands solid in its place, its front column of squares out first and its rear one %.2f s on" % [rank, rear - front])
