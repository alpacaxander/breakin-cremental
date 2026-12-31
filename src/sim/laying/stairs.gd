extends Laying
## Level 5, Stairs (372's round 3; 419): the boss lays the next step of every staircase at a time out of its face, the
## steps of the stairs (Board._stairs) whose backs fall in the section's Board.slope columns, a staircase's steps being
## that far apart: at 25% and 33% a column of squares and gaps, a square a staircase. It holds while the field comes
## on, until the room in front of it holds the section and Board.MOAT columns; lays it (Round.lay), each step a ghost
## sliding out of its face whole, its front first; and moves the section's columns with the field, in the field's
## steps. So it comes on at half the field's speed. Its last section holds the steps the pattern's end cuts, laid with
## the moat at Board.length, where it came in before 414: from there it steps with the field. It starts where running
## that cycle from the round's start brings it to Board.length on the step before its front reaches the arena's
## middle, so it gets there when it did before 414 (as Columns').

var _first := 0  # the pattern's front column
var _band := 0  # a step's columns
var _end := 0  # the next section's back, as painted: it lays every step that ends by it
var _move := 0  # columns it still moves with the field before it holds again


func start(round: Round) -> int:
	var board := round.board
	var by := board.advance.by
	var end := board.pattern_end()
	_first = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	_band = range(_first, _first + board.repeat).filter(func(x: int) -> bool: return board.squares.has(Vector2i(x, 0))).size()
	_end = _first + _band  # the front staircase's first step
	# The field's columns before the cycle whose step takes its front to the middle, as before 414.
	var m := by * (ceili((board.length - board.cols * 0.5) / by) - 1)
	var points: Array[int] = []  # where its face stands as it lays each section, the moat behind it
	for e in range(_end, end + board.slope, board.slope):
		points.append(mini(e, end) + Board.MOAT)
	var at := board.length
	var j := points.size() - 1
	while j >= 0 and points[j] >= at:
		j -= 1
	# Back from there, the cycle run backward: a hold back to each lay before it, a move of a section before that.
	while m > 0 and j >= 0:
		if at - points[j] >= m:
			at -= m
			break
		m -= at - points[j]
		at = points[j]
		if board.slope >= m:
			_move = m
			break
		m -= board.slope
		j -= 1
		if j < 0:  # it would start in front of its painted pattern: just behind it, ahead of the cycle, so on time
			_move = board.slope
	while _end < end + board.slope and mini(_end, end) + Board.MOAT <= at:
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
		var to := mini(_end, board.pattern_end()) + Board.MOAT
		var n := clampi(to - at, 0, left)
		at += n
		left -= n
		if at >= to:
			for b in _lay(round):  # each step whole, its front at the face
				round.haunt([b], at + _into(board, b.at + Vector2i(round.moved, 0)))
			_move = board.slope
	return board.advance.by - (at - from)  # every column but those it held for


# The next section (Round.lay): every step that ends by _end, the pattern's end cutting the last.
func _lay(round: Round) -> Array[Brick]:
	var board := round.board
	var end := board.pattern_end()
	var made := round.lay(func(at: Vector2i) -> bool: return mini(at.x + _band - _into(board, at), end) <= _end)
	_end += board.slope
	return made


# Columns into its step of the stairs (Board._stairs) the square `at` as painted is, a brick row being 4 squares.
func _into(board: Board, at: Vector2i) -> int:
	@warning_ignore("integer_division")
	return posmod(at.x - _first - board.slope * (at.y / 4), board.repeat)
