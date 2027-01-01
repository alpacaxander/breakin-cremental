extends RefCounted
## Level 2's boss lays March (src/sim/laying/march.gd, 416; Round, THE BOSS). At every Brick Density rank, on an
## untouched field: the bands ladder, each body stepping a whole repeat, the even bands and the odd by turns half a
## cycle apart, and the boss half a repeat with each; it starts out of view; it lays each band's next group, whole, a
## repeat behind the band's last, a ghost sliding out of its face with its band's step, up to the pattern's end by the
## middle; no solid brick ever stands in the moat, and at rest the nearest stands just past it till the pattern's end
## stub is laid; it comes on at half the field's speed; and it lays nothing past the middle.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(2).board.fills.size():
		_lays(t, rank)


static func _lays(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(2).board, rank)
	var board := round.board
	var boss := round.boss
	var p := board.repeat
	var half := floori(p * 0.5)
	var band := func(b: Brick) -> int: return floori(float(b.at.y) / board.advance.size)
	var start := boss.at.x
	var ok := start >= board.cols
	var steps := {}  # each step's time -> the parity of the bands that took it
	var boss_steps: Array[int] = []
	var note := func(bodies: Array[Brick], n: int) -> void:
		for b in bodies:
			if b == boss:
				boss_steps.append(n)
			else:
				var par: int = band.call(b) % 2
				ok = ok and n == p and steps.get_or_add(Brick.tick(round.clock), par) == par
	round.shifted.connect(note)
	var firsts := {}  # each band's first column
	var seen := {}
	for b: Brick in board.bricks:
		seen[b] = true
		if b != boss:
			var k: int = band.call(b)
			firsts[k] = mini(firsts.get(k, b.at.x), b.at.x)
	var fronts := {}  # each band's last group's front column as painted
	for b: Brick in board.bricks:
		if b != boss:
			var k: int = band.call(b)
			fronts[k] = maxi(fronts.get(k, 0), b.at.x - posmod(b.at.x - firsts[k], p))
	var ghosts: Array[Brick] = []
	var mid := board.size().x * 0.5
	var was := round.moved
	var end := -1.0
	var late := 0  # bodies made once the boss's front is at the middle
	var gap := INF  # the least room between the boss and a solid brick
	var rested := true  # at rest after each cycle's sort while it lays whole groups, the nearest solid brick stands just past the moat
	var sorted := false  # a cycle sorted, its rest still to check
	var travel := 0.0  # the boss's columns at the middle past half the field's
	while not round.over and (end < 0.0 or round.clock < end):
		round.step(Brick.TICK, round.paddle.y)
		var face := boss.place(round.clock).position.x
		var near := -INF
		var made := {}  # band -> each column as painted its new bodies cover -> their squares in it
		for b: Brick in board.bricks:
			if b != boss and not b.ghost:
				near = maxf(near, b.place(round.clock).end.x)
			if seen.has(b):
				continue
			seen[b] = true
			late += int(end >= 0.0)
			ok = ok and b.ghost
			ghosts.append(b)
			for s in b.squares():
				var columns: Dictionary = made.get_or_add(band.call(b), {})
				columns[s.x + round.moved] = columns.get(s.x + round.moved, 0) + 1
		for k: int in made:
			var columns: Array = made[k].keys()
			columns.sort()
			fronts[k] += p
			ok = ok and columns == range(fronts[k], mini(fronts[k] + 3, board.pattern_end())) and made[k].values().all(func(n: int) -> bool: return n == 4)
		gap = minf(gap, face - near)
		if end < 0.0 and face <= mid:
			end = round.clock + 10.0  # and on past it
			travel = start - boss.at.x - (round.moved - board.advance.by) * 0.5
			for k: int in fronts:  # what is left of each band, if any, the stub the pattern ends on
				ok = ok and fronts[k] + p + 3 > board.pattern_end()
		sorted = sorted or round.moved != was
		was = round.moved
		if sorted and end < 0.0 and board.reach(round.clock) == Vector2.ZERO:  # at rest: at 32 rows a sort comes before the last step's slide ends
			sorted = false
			var whole := fronts.values().all(func(f: int) -> bool: return f + 3 <= board.pattern_end())  # the pattern's stub, once laid, stands further
			rested = rested and (not whole or is_equal_approx(face - near, Board.MOAT * Board.SQUARE))
	round.shifted.disconnect(note)  # it holds the round: left connected, neither is ever freed
	var times := steps.keys()
	times.sort()
	for i in range(1, times.size()):
		var prev: float = times[i - 1] if i > 1 or board.advance.first >= 0.0 else board.advance.first  # due before the round (12 rows, rank 0; march.gd), taken at its first tick
		ok = ok and steps[times[i]] != steps[times[i - 1]] and absf(times[i] - prev - board.advance.every * 0.5) < Brick.TICK  # each end snapped to a tick: half a cycle need not be whole ticks
	var halves := boss_steps.all(func(n: int) -> bool: return n == half or n == p - half)
	var with_band := ghosts.all(func(g: Brick) -> bool: return steps.get(Brick.tick(g.slid_at), -1) == band.call(g) % 2 and not g.ghost)
	t.check(ok and halves and with_band and rested and gap >= Board.MOAT * Board.SQUARE - 0.01 and late == 0 and absf(travel) <= p,
			"at rank %d of Brick Density, level 2's bands ladder a repeat (%d) at a time by turns, the boss half with each (%s); it starts out of view at column %d and lays each band's next group whole as a ghost with its band's step, up to the pattern's end by the middle (%s, %s), never a brick in the moat (%.1f units at the least; %s at rest), at half the field's speed (%+.1f columns at the middle), and none past it (%d)"
			% [rank, p, halves, start, ok, with_band, gap, rested, travel, late])
