extends RefCounted
## Level 8's boss lays Invaders (src/sim/laying/invaders.gd, 422; Round, THE BOSS and INVADERS). At every Brick Density
## rank, on an untouched field: it starts out of view; it launches each squadron whole out of its face, a ghost, the
## first just in front of its moat and each next a pitch behind the one it launched before, sweeping in step with the
## squadron two ahead, and each lands, solid, as its slide ends; after each launch it moves a pitch, the moat in front
## of it after each step but a move's last, and holds until the next, while the one it launched comes on two pitches,
## so it comes on at half the field's speed; and it launches none once its front is at the middle.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for rank in Levels.read(8).board.fills.size():
		_launches(t, rank)


static func _launches(t: Node, rank: int) -> void:
	var round := Middle.untouched(Levels.read(8).board, rank)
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
	var width: int = end_of.call(0) - squads[0].at.x
	var sweep := board.advance.every / (board.lock + 1) + Brick.TICK * 2.0  # a squadron's tick, whole
	var start := boss.at.x
	var ok := start >= board.cols
	var mid := board.size().x * 0.5
	var moves: Array[int] = []  # the columns it moved after each launch
	var last := -1  # the squadron it launched last, and its column as launched
	var was_at := 0
	var landing: Array = []  # its bodies, ghosts on their way, and the clock their slide ends
	var lands := 0.0
	var loose := -1.0  # the clock of its first step outside a move
	var launched_at := 0.0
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
			ok = ok and (s.at.x == squads[last].at.x + pitch if last >= 0 else s.at.x + width + Board.MOAT == boss.at.x)
			ok = ok and (last < 0 or absi(was_at - squads[last].at.x - 2 * pitch) <= 3)  # the one before came on two pitches
			ok = ok and s.at.y == squads[i - 2].at.y and s.dir == squads[i - 2].dir and s.next == squads[i - 2].next
			ok = ok and (moves.is_empty() or moves.back() == pitch) and landing.is_empty()
			if end >= 0.0:
				late += 1
			moves.append(0)
			was_at = s.at.x
			last = i
			landing = made
			lands = made[0].slid_at + made[0].slid_for  # a slide time from its cycle's start, the boss's step
			ok = ok and lands - round.clock > board.slide_time() - Brick.TICK and lands - round.clock < board.slide_time() + Round.WAVE_NOTICE + Brick.TICK
			launched_at = round.clock
		if landing and (landing.any(func(b: Brick) -> bool: return not b.ghost) or round.clock > lands + sweep):
			ok = ok and landing.all(func(b: Brick) -> bool: return board.holds(b)) and round.clock >= lands - Brick.TICK  # or a sweep's tick later
			landing = []
		if boss.at.x != was and was > board.cols * 0.5:  # its steps from the middle on are the field's (Round, THE BOSS)
			if moves and moves.back() < pitch:
				moves[-1] += was - boss.at.x
				var gap: int = boss.at.x - end_of.call(last)
				ok = ok and moves.back() <= pitch and (gap == Board.MOAT or (moves.back() == pitch and gap > Board.MOAT))
			elif loose < 0.0:
				loose = round.clock
		was = boss.at.x
	ok = ok and (loose < 0.0 or loose > launched_at)  # it steps outside a move only once it has launched them all
	t.check(ok and late == 0 and moves.size() > 2,
			"at rank %d of Brick Density, level 8's boss starts out of view at column %d and launches each squadron whole, a ghost landing solid in its time, the first at its moat and each next a pitch behind the last, in step with the one two ahead; after each it moves a pitch, the moat in front of it, while the last comes on two pitches; and none past the middle: moves %s, %d late"
			% [rank, start, moves, late])
