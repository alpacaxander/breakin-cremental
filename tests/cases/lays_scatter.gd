extends RefCounted
## Level 4's boss prints Scatter (src/sim/laying/scatter.gd, 418; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: as the round opens only the halftone short of the moat in front of it stands; it creeps on
## steadily at half the field's pace; each body it prints is a ghost in its place, the next the print reaches, column
## by column and down each, with about the moat between it and the boss as its cycle begins; it lands, solid, as the
## cycle ends, the moat at least between it and the boss; and by the time the boss's front reaches the middle it has
## printed today's level brick for brick, and it prints nothing more.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	var board := Levels.read(4).board
	for rank in board.fills.size():
		_prints(t, board, rank)


static func _prints(t: Node, level: Board, rank: int) -> void:
	var plain := level.copy()  # today's level: all of it laid as the round opens
	plain.advance = level.advance.duplicate()
	plain.advance.lays = null
	var today := Middle.untouched(plain, rank)
	var want := today.board.bricks.filter(func(b: Brick) -> bool: return b != today.boss).map(_key.bind(0))
	var round := Middle.untouched(level, rank)
	var board := round.board
	var boss := round.boss
	var start := boss.at.x
	var ok := board.bricks.all(func(b: Brick) -> bool: return b == boss or b.box().end.x <= (start - Board.MOAT) * Board.SQUARE)
	var got := board.bricks.filter(func(b: Brick) -> bool: return b != boss).map(_key.bind(0))
	var seen := {}
	var landed := {}
	for b in board.bricks:
		seen[b] = true
	var mid := board.size().x * 0.5
	var near := (floori(board.cols * 0.5) + 1) * Board.SQUARE  # its half pace's end, as the step to the middle begins
	var lo := INF  # the boss's least and most creep a cycle at half pace, in columns
	var hi := 0.0
	var last := -INF  # where the print last reached
	var fresh: Array[Brick] = []  # printed as the cycle last sorted was
	var before: Array[Brick] = []  # and the one before
	var was := round.moved
	var from := boss.place(round.clock).position.x  # the boss's front as the cycle last sorted was
	var late := 0
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		var now := boss.place(round.clock).position.x
		if end < 0.0 and now <= mid:
			end = round.clock + 10.0  # and on past it
		for b in before + fresh:
			if not b.ghost and not landed.has(b):  # just landed: the moat between it and the boss
				ok = ok and board.holds(b) and b.place(round.clock).end.x <= now - Board.MOAT * Board.SQUARE + 0.25  # a tick's creep
				landed[b] = true
		if round.moved == was:
			continue
		was = round.moved
		if round.moved > 3 * board.advance.by and now > near:  # a whole cycle of its creep since the last sort, its first stand (odd cycles) past
			lo = minf(lo, (from - now) / Board.SQUARE)
			hi = maxf(hi, (from - now) / Board.SQUARE)
		from = now
		before = fresh
		fresh = []
		var begins := round.clock + Round.notice(round.board.advance)  # the cycle just sorted, as its step begins
		for b: Brick in board.bricks:
			if seen.has(b):
				continue
			seen[b] = true
			fresh.append(b)
			if end >= 0.0:
				late += 1
			var r := b.box()
			var point := r.end.x / Board.SQUARE - 1.0 + round.moved + r.position.y / board.size().y
			var gap := (boss.place(begins).position.x - b.place(begins).end.x) / Board.SQUARE
			ok = ok and b.ghost and point >= last and gap > Board.MOAT - 1.05 and gap < Board.MOAT + 1.0
			last = point
			got.append(_key(b, round.moved))
		ok = ok and board.bricks.all(func(b: Brick) -> bool: return not b.ghost or b in fresh or b in before)  # none outlives its cycle
	ok = ok and not board.bricks.any(func(b: Brick) -> bool: return b.ghost)
	want.sort()
	got.sort()
	var steady := lo > 0.48 * board.advance.by and hi < 0.52 * board.advance.by
	t.check(ok and steady and got == want and late == 0,
			"at rank %d of Brick Density, level 4's boss starts at column %d with the halftone short of its moat, creeps on at half the field's pace (%.3f to %.3f columns a cycle), and prints the rest of today's level as ghosts, in order, the moat before each, none past the middle: %d bodies, today %d (in order and clear of the moat: %s; today's level: %s; past the middle: %d)"
			% [rank, start, lo, hi, got.size(), want.size(), ok, got == want, late])


# A body as painted, the field `moved` columns on: where it stands, its shape, HP and kinds.
static func _key(b: Brick, moved: int) -> String:
	return "%s %s %s %s" % [b.at + Vector2i(moved, 0), b.shape, b.max_hp, [b.explosive, b.splitter, b.shove, b.booster, b.core, b.halves]]
