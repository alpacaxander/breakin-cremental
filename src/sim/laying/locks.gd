extends Laying
## Level 9, Locks (376's round 3; 423): the boss lays the level a unit at a time, an A frame and a B door with the room
## in front of them (Board._locks, slab), out of its face. It holds while the field comes on, the room in front of it
## opening, until the next unit fits there with Board.MOAT columns to spare; then it moves a unit's length with the
## field, in the field's steps, and holds again. So it comes on at half the field's speed, the moat behind the last
## door whenever it moves. The unit comes out as the next cycle begins, while the field stands: as one, a
## ghost sliding out of the boss's face over Round.DOOR_BEAT of the cycle (Round.haunt_as_one), to its place as the
## beat began, and it steps with the field half a cycle on. On a close its door shuts with the others as it comes out,
## a ghost till shut (Round, LOCKS); while the doors stand shut, with no lock in the cycle, it comes out shut
## (Round.shut_laid). The last unit is flush to the moat (Board._locks), so once it fits the boss's place in the pattern
## is Board.length, where it came in before 414, and from there it steps with the field. It starts where running that
## cycle from the round's start brings it there on the step before its front reaches the arena's middle, so it gets
## there when it did before 414. The units in front of its start are laid up front; the rest wait off the board, built
## and filled as the round was, until laid.

var _units: Array[Array] = []  # the level's units, front to back: each its bodies, at their squares as painted
var _ends: Array[int] = []  # the column just behind each unit's door, as painted
var _laid := 0  # the units on the board
var _held := 0  # the unit whose fit ends the boss's next hold
var _move := 0  # columns it still moves with the field before it holds again


func start(round: Round) -> int:
	var board := round.board
	var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	for b in board.bricks:
		var k := floori(board.slab(b.at.x, first) / 2.0)
		while _units.size() <= k:
			_units.append([])
			_ends.append(0)
		_units[k].append(b)
		for s in b.squares():
			_ends[k] = maxi(_ends[k], s.x + 1)
	var by := board.advance.by
	# The field's columns before the cycle whose step takes its front to the middle, as before 414.
	var m := by * (ceili((board.length - board.cols * 0.5) / by) - 1)
	# Back from there, the cycle run backward: a hold back to the fit of the unit before, a move of a unit before that.
	var at := board.length
	_held = _ends.size() - 1
	while m > 0 and _held > 0:  # ponytail: on Locks' places it starts some units in, never back at the first
		var hold := mini(at - _ends[_held - 1] - Board.MOAT, m)
		at -= hold
		m -= hold
		_move = mini(2 * board.advance.size + board.room, m)
		m -= _move
		if m > 0:
			_move = 0
			_held -= 1
	while _laid < _units.size() and _ends[_laid] + Board.MOAT <= at:
		_laid += 1
	for k in range(_laid, _units.size()):
		for b: Brick in _units[k]:
			board.take(b)
	return at


func step(round: Round) -> int:
	var board := round.board
	var boss := round.boss
	var move := board.advance
	var back := round.moved - move.by  # the field's columns as the cycle began
	var face := boss.at.x - boss.owed + back  # the boss's place in the pattern as the cycle began
	while _laid < _units.size() and _ends[_laid] + Board.MOAT <= face:
		var unit: Array[Brick] = []
		unit.assign(_units[_laid])
		for b in unit:
			board.put(b, b.at - Vector2i(back, 0))
			b.next_at = boss.next_at  # it steps with the field
		var beat := boss.next_at - move.every * 0.5  # the field steps half a cycle on (LevelMove.wave_at)
		round.haunt_as_one(unit, (face - _ends[_laid] + 2 * move.size) * Board.SQUARE, beat, move.every * Round.DOOR_BEAT)
		round.shut_laid(unit)
		_laid += 1
	var n := 0  # the columns it steps
	for i in move.by:
		if _move == 0 and _held < _ends.size() and face >= _ends[_held] + Board.MOAT:  # the next unit fits
			_held += 1
			_move = 2 * move.size + board.room
		if _move > 0 or _held >= _ends.size():
			_move = maxi(_move - 1, 0)
			n += 1
		else:
			face += 1
	return n
