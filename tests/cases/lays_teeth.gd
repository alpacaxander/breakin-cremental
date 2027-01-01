extends RefCounted
## Level 7's boss lays Teeth (src/sim/laying/teeth.gd, 421; Round, THE BOSS, TEETH). At every Brick Density rank, on an
## untouched field: the teeth stand on a grid of lanes (a tooth and the gap behind it, Board.BITES) ending the moat
## before the boss's column before 414, the front tooth cut at the pattern's front; the boss lays two lanes at a time, a
## repeat behind the last, each tooth a ghost out of sight until its comb's switch, then growing out of a wall with the
## comb's own slide, and solid in its place; once a repeat is in, the 4-column moat stands between it and the boss, and
## each comb stands whole on one wall, the two on opposite walls; it comes on at half the field's speed; and by the time
## its front reaches the middle it has laid every lane to its column before 414, and nothing more.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(7).board.fills.size():
		_lanes(t, rank)


static func _lanes(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(7).board, rank)
	var board := round.board
	var boss := round.boss
	var move := board.advance
	var size := move.size
	var start := boss.at.x
	var front := 24  # the pattern's front column, as painted
	var width := int(Board.BITES[rank].y)
	var last := board.length - Board.MOAT - width  # the last lane's column, as painted
	var tooth := func(x: int) -> bool: return posmod(x - last, size) < width  # as painted
	var comb := func(x: int) -> int: return posmod(floori(float(x - last) / size), 2)  # as painted
	var columns := func(bodies: Array, by: int) -> Dictionary:  # each tooth column as painted they cover
		var out := {}
		for b: Brick in bodies:
			for s in b.squares():
				out[s.x + by] = true
		return out
	var seen := {}
	for b: Brick in board.bricks:
		seen[b] = true
	var all: Dictionary = columns.call(board.bricks.filter(func(b: Brick) -> bool: return b != boss), 0)
	var why := []  # what failed first
	var fail := func(what: String) -> void:
		if why.is_empty():
			why.append(what)
	var batches := []  # each repeat laid: its front column as painted
	var pending: Array[Brick] = []  # laid, not grown yet
	var laid: Array[Brick] = []  # the last repeat laid
	var check_at := move.first + move.every * 0.45  # a quiet moment: both combs stepped, before the switches
	var mid := board.size().x * 0.5
	var done: Array[Vector2i] = []  # at each lay: the field's columns, and the boss's column
	var late := 0  # bodies made once the boss's front is at the middle
	var end := -1.0
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
		for g in pending.duplicate():
			if round.clock + Brick.TICK * 0.5 >= g.slid_at + Brick.TICK:  # its comb's switch is within a TICK past it
				pending.erase(g)
				var mates := board.bricks.filter(func(b: Brick) -> bool:  # the solid teeth of its comb; none once the rest are over the line
					return not b.ghost and b != boss and comb.call(b.at.x + round.moved) == comb.call(g.at.x + round.moved))
				var with := mates.is_empty() or mates.any(func(b: Brick) -> bool:
					return absf(b.slid_at - g.slid_at) < Brick.TICK * 0.5 and b.slid.x == 0.0 and b.slid.y != 0.0)
				if not with or g.slid.x != 0.0:
					fail.call("a tooth grows apart from its comb's switch at %.3f s" % round.clock)
		if round.clock + Brick.TICK * 0.5 >= check_at:
			check_at += move.every
			var tops := [{}, {}]  # each comb's walls: the top row of each of its whole tooth columns
			var tall := {}  # each column's squares
			for b: Brick in board.bricks:
				if b == boss or b.ghost:
					continue
				for s in b.squares():
					var x := s.x + round.moved
					tall[x] = tall.get(x, 0) + 1
					tops[comb.call(x)][x] = mini(tops[comb.call(x)].get(x, s.y), s.y)
			var walls := [[], []]
			for k in 2:
				for x in tops[k]:
					if tall[x] == board.rows * 2 - board.lock:  # not one the loss line has cut
						walls[k].append(tops[k][x])
			for k in 2:
				var w: Array = walls[k]
				if w.any(func(y: int) -> bool: return y != w[0] or (y != 0 and y != board.lock)):
					fail.call("comb %d stands on two walls at %.2f s: %s" % [k, round.clock, w])
			if walls[0] and walls[1] and walls[0][0] == walls[1][0]:
				fail.call("both combs stand on one wall at %.2f s" % round.clock)
			if laid and laid.all(func(b: Brick) -> bool: return not b.ghost and board.holds(b)):
				var gap := boss.at.x - int(laid.map(func(b: Brick) -> float: return b.rect().end.x).max() / Board.SQUARE)
				if gap != Board.MOAT:
					fail.call("%d columns before the boss once the repeat at column %d is in" % [gap, batches.back()])
				laid = []
		var made: Array[Brick] = []
		for b: Brick in board.bricks:
			if not seen.has(b):
				seen[b] = true
				made.append(b)
		if made.is_empty():
			continue
		if end >= 0.0:
			late += made.size()
		var cols: Dictionary = columns.call(made, round.moved)
		var at: int = cols.keys().min()
		var want := range(at, at + size * 2).filter(tooth)
		var keys := cols.keys()
		keys.sort()
		if keys != want or posmod(at - last + size, size * 2) != 0 or (batches and at != batches.back() + size * 2):
			fail.call("a lay at %.2f s is not the next two lanes: columns %s" % [round.clock, keys])
		if not made.all(func(b: Brick) -> bool: return b.ghost and not b.place(round.clock).intersects(board.grid())):
			fail.call("a tooth laid at %.2f s is not a ghost out of sight" % round.clock)
		for x in cols:
			if all.has(x):
				fail.call("column %d is laid twice" % x)
			all[x] = true
		batches.append(at)
		pending.append_array(made)
		laid = made
		done.append(Vector2i(round.moved, boss.at.x))
	var grid := range(front, board.length - Board.MOAT).filter(tooth)
	var got: Array = all.keys()
	got.sort()
	if got != grid:
		fail.call("the teeth laid are not the grid's from column %d to %d: missing %s, extra %s" % [front, board.length, grid.filter(func(x: int) -> bool: return not got.has(x)), got.filter(func(x: int) -> bool: return not grid.has(x))])
	if late > 0:
		fail.call("%d bodies laid past the middle" % late)
	if done.size() > 1:  # from its first lay to its last, whole cycles
		var speed := float(done[0].y - done[-1].y) / (done[-1].x - done[0].x)
		if absf(speed - 0.5) > 0.01:
			fail.call("it comes on at %.2f of the field's speed" % speed)
	if start < board.cols:
		fail.call("it starts in view")
	t.check(why.is_empty(), "at rank %d of Brick Density, level 7's boss starts at column %d and lays Teeth's lanes two at a time, a repeat behind the last, each tooth growing out of a wall at its comb's switch, the moat before it once in, at half the field's speed, every lane to column %d and none past the middle (repeats from %s): %s"
			% [rank, start, board.length, batches, why])
