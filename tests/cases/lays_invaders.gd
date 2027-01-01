extends RefCounted
## Level 8's boss lays Invaders (src/sim/laying/invaders.gd, 422, 431; Round, THE BOSS and INVADERS). At every Brick
## Density rank, on an untouched field: it starts out of view; it launches each squadron whole out of its face, a
## ghost at its place in today's formation, a pitch behind the rearmost, sweeping in step with the squadron two ahead,
## and each lands, solid, as its slide ends; between launches it moves a pitch or more, the moat in front of it after
## each step till it has launched the last; and it launches none once its front is at the middle, by when the field is
## today's squadron for squadron.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(8).board.fills.size():
		_launches(t, rank)


static func _launches(t: Node, rank: int) -> void:
	var level := Levels.read(8).board
	var plain := level.copy()  # today's level: all of it up front
	plain.advance = level.advance.duplicate()
	plain.advance.lays = null
	var today := Middle.untouched(plain, rank).squads().size()
	var round := Middle.untouched(level, rank)
	var board := round.board
	var boss := round.boss
	var pitch := board.advance.size
	var squads := round.squads()
	var bodies := func(i: int) -> Array: return board.bricks.filter(func(b: Brick) -> bool: return b.squad == i)
	var end_of := func(i: int) -> int: return bodies.call(i).map(func(b: Brick) -> int: return int(b.rect().end.x / Board.SQUARE)).max()
	var shape := func(i: int) -> Array:  # its squares from the square it is measured from
		var out: Array = bodies.call(i).reduce(func(a: Array, b: Brick) -> Array: return a + b.squares().map(func(q: Vector2i) -> Vector2i: return q - squads[i].at), [])
		out.sort()
		return out
	var whole: Array = shape.call(0)
	var sweep := board.advance.every / (board.lock + 1) + Brick.TICK * 2.0  # a squadron's tick, whole
	var start := boss.at.x
	var ok := start >= board.cols
	var mid := board.size().x * 0.5
	var moves: Array[int] = []  # the columns it moved after each launch
	var landing: Array = []  # its bodies, ghosts on their way, and the clock their slide ends
	var lands := 0.0
	var late := 0  # squadrons launched once its front is at the middle
	var end := -1.0
	var was := boss.at.x
	while not round.over and (end < 0.0 or round.clock < end):
		var count := squads.size()
		round.step(Brick.TICK, round.paddle.y)
		if end < 0.0 and boss.place(round.clock).position.x <= mid:
			end = round.clock + 10.0  # and on past it
		if squads.size() > count:
			var i := squads.size() - 1
			var s := squads[i]
			var made: Array = bodies.call(i)
			ok = ok and made.all(func(b: Brick) -> bool: return b.ghost) and shape.call(i) == whole
			ok = ok and s.at.x == squads[i - 1].at.x + pitch
			ok = ok and s.at.y == squads[i - 2].at.y and s.dir == squads[i - 2].dir and s.next == squads[i - 2].next
			ok = ok and (moves.is_empty() or moves.back() >= pitch) and landing.is_empty()
			if end >= 0.0:
				late += 1
			moves.append(0)
			landing = made
			lands = made[0].slid_at + made[0].slid_for  # a slide time from its cycle's start, the boss's step
			ok = ok and lands - round.clock > board.slide_time() - Brick.TICK and lands - round.clock < board.slide_time() + Round.WAVE_NOTICE + Brick.TICK
		if landing and (landing.any(func(b: Brick) -> bool: return not b.ghost) or round.clock > lands + sweep):
			ok = ok and landing.all(func(b: Brick) -> bool: return board.holds(b)) and round.clock >= lands - Brick.TICK  # or a sweep's tick later
			landing = []
		if boss.at.x != was and was > board.cols * 0.5:  # its steps from the middle on are the field's (Round, THE BOSS)
			if moves:
				moves[-1] += was - boss.at.x
			ok = ok and (squads.size() == today or boss.at.x - end_of.call(squads.size() - 1) >= Board.MOAT)
		was = boss.at.x
	t.check(ok and late == 0 and moves.size() >= 2 and squads.size() == today,  # at 12 rows it launches 2 of 3
			"at rank %d of Brick Density, level 8's boss starts out of view at column %d and launches each squadron whole, a ghost landing solid in its time, a pitch behind the rearmost and in step with the one two ahead; between launches it moves a pitch or more, the moat in front of it till the last; and none past the middle, by when the field is today's: moves %s, %d late, %d of today's %d squadrons"
			% [rank, start, moves, late, squads.size(), today])
