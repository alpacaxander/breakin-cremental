extends Laying
## Level 5, Stairs (372's round 3; 419): the boss lays the next step of every staircase at a time out of its face, the
## steps of the stairs (Board._stairs) whose backs fall in the section's Board.slope columns, a staircase's steps being
## that far apart: at 25% and 33% a column of squares and gaps, a square a staircase. It holds while the field comes
## on, until the room in front of it holds the section and Board.MOAT columns, the moat behind its rearmost step (at
## 12 rows the repeat may leave a section's slope columns short of one, 442); lays it (Round.lay), each step a ghost
## sliding out of its face whole, its front first; and moves Board.slope columns with the field, in the field's steps.
## So it comes on at half the field's speed. Its last section holds the steps the pattern's end cuts, laid with the
## moat at Board.length, where it came in before 414: from there it steps with the field. It starts where running
## that cycle from the round's start brings it to Board.length on the step before its front reaches the arena's
## middle, so it gets there when it did before 414 (as Columns'); but never in front of a painted step's section, so
## the period Board._stairs paints stays whole (442: at 12 rows and 67% it reaches 60 of the boss's 59), ahead of the
## cycle, so on time.

var _first := 0  # the pattern's front column
var _band := 0  # a step's columns
var _sections: Array[Vector2i] = []  # x: its back, as painted, it lays every step that ends by; y: its face's place then
var _k := 0  # the next section to lay
var _move := 0  # columns it still moves with the field before it holds again


func start(round: Round) -> int:
	var board := round.board
	var by := board.advance.by
	var end := board.pattern_end()
	_first = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	_band = range(_first, _first + board.repeat).filter(func(x: int) -> bool: return board.squares.has(Vector2i(x, 0))).size()
	var backs := {}  # every step's back, the pattern's end cutting those past it
	@warning_ignore("integer_division")
	for r in board.rows / 2:
		var b := _first + posmod(board.slope * r + _band, board.repeat)
		while b - _band < end:
			backs[mini(b, end)] = true
			b += board.repeat
	var lo := _first
	for e in range(_first + _band, end + board.slope, board.slope):  # the front staircase's first step, then a slope on
		var face: int = backs.keys().reduce(func(m: int, b: int) -> int: return maxi(m, b) if b > lo and b <= e else m, -1)
		if face >= 0:
			_sections.append(Vector2i(e, face + Board.MOAT))
		lo = e
	# The field's columns before the cycle whose step takes its front to the middle, as before 414.
	var m := by * (ceili((board.length - board.cols * 0.5) / by) - 1)
	var at := board.length
	var j := _sections.size() - 1
	while j >= 0 and _sections[j].y >= at:
		j -= 1
	# Back from there, the cycle run backward: a hold back to each lay before it, a move of a section before that.
	while m > 0 and j >= 0:
		if at - _sections[j].y >= m:
			at -= m
			break
		m -= at - _sections[j].y
		at = _sections[j].y
		if board.slope >= m:
			_move = m
			break
		m -= board.slope
		j -= 1
		if j < 0:  # it would start in front of its painted pattern: just behind it, ahead of the cycle, so on time
			_move = board.slope
	var painted := -1  # the rearmost painted step's back
	for b: Brick in board.bricks:
		for s in b.squares():
			painted = maxi(painted, _back(board, s, end))
	for s in _sections:
		if s.x >= painted:
			if at < s.y:  # as if it had just laid that step's section: ahead of the cycle, so on time
				at = s.y
				_move = board.slope
			break
	while _k < _sections.size() and _sections[_k].y <= at:
		_lay(round)
	return at


func step(round: Round) -> int:
	var board := round.board
	var left := board.advance.by
	var at := round.boss.at.x - round.boss.owed + round.moved - left  # its place in the pattern as the cycle began
	var from := at
	while left > 0 and at < board.length:  # short of Board.length it has more to lay
		if _move > 0:
			var n := mini(left, _move)
			_move -= n
			left -= n
			continue
		var to := _sections[_k].y if _k < _sections.size() else board.length
		var n := clampi(to - at, 0, left)
		at += n
		left -= n
		if at >= to:
			if _k < _sections.size():
				for b in _lay(round):  # each step whole, its front at the face
					round.haunt([b], at + _into(board, b.at + Vector2i(round.moved, 0)))
			_move = board.slope
	return board.advance.by - (at - from)  # every column but those it held for


# The next section (Round.lay): every step that ends by its back, the pattern's end cutting the last.
func _lay(round: Round) -> Array[Brick]:
	var board := round.board
	var end := board.pattern_end()
	var to := _sections[_k].x
	_k += 1
	return round.lay(func(at: Vector2i) -> bool: return _back(board, at, end) <= to)


# The back of the step of the stairs the square `at` as painted is on, the pattern's end `end` cutting it.
func _back(board: Board, at: Vector2i, end: int) -> int:
	return mini(at.x + _band - _into(board, at), end)


# Columns into its step of the stairs (Board._stairs) the square `at` as painted is, a brick row being 4 squares.
func _into(board: Board, at: Vector2i) -> int:
	@warning_ignore("integer_division")
	return posmod(at.x - _first - board.slope * (at.y / 4), board.repeat)
