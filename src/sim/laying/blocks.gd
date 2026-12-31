extends Laying
## Level 10, Blocks (373's round 3; 424): the boss lays the pattern by its sections (Board._blocks: a space, then a
## block, LevelMove.size columns), standing while it lays one and moving one with the field, by turns. While it stands
## each shove opens columns behind the field, and it lays each body there once its back column is open: put where it
## stands before the cycle's step, it comes out of the boss's face as a ghost with its lane's own step (Round.haunt), so
## the field's back is Board.MOAT columns in front of the boss after every shove. Once a block's back column is laid
## it moves a section with the field, in the field's steps, and stands again: so it comes on at half the field's speed.
## Once its place in the pattern is Board.length, where it came in before 414, it has laid the whole level (its last
## stand lays to the pattern's end, the cut block), and from there it steps with the field. It starts where running
## that cycle from the round's start brings it to Board.length on the step before its front reaches the arena's
## middle, so it gets there when it did before 414; the bodies behind its moat there wait off the board to be laid.

var _held: Array[Brick] = []  # the bodies still to lay, by their back column as painted, the rearmost first
var _move := 0  # columns it still moves with the field before it stands again
var _first := 0  # the pattern's front column as painted


func start(round: Round) -> int:
	var board := round.board
	var by := board.advance.by
	var size := board.advance.size
	_first = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var stop := _first + Board.BLOCK + Board.MOAT  # where it stands once the first block's back column is laid
	var front := _first + Board.MOAT  # where it would stand to lay the pattern's front column
	# The field's columns before the cycle whose step takes its front to the middle, as before 414.
	var m := maxi(by * (ceili((board.length - board.cols * 0.5) / by) - 1), 0)
	# Back from Board.length, the cycle run backward: a stand back to each block's back before it, a move of a
	# section before that.
	var at := board.length
	while true:
		var back := maxi(stop + (ceili(float(at - stop) / size) - 1) * size, front)
		if at - back >= m:
			at -= m
			break
		m -= at - back
		at = back
		if at == front or m <= size:  # past the pattern's front it would start ahead of its cycle, so on time
			_move = m
			break
		m -= size
	for b in board.bricks.duplicate():
		if _back(b) >= at - Board.MOAT:
			board.take(b)
			_held.append(b)
	_held.sort_custom(func(a: Brick, b: Brick) -> bool: return _back(a) > _back(b))
	return at


func step(round: Round) -> int:
	var board := round.board
	var size := board.advance.size
	var stop := _first + Board.BLOCK + Board.MOAT
	var left := board.advance.by
	var at := round.boss.at.x - round.boss.owed + round.moved - left  # its place in the pattern as the cycle began
	var from := at
	while left > 0 and at < board.length:
		if _move > 0:
			var n := mini(left, _move)
			_move -= n
			left -= n
			continue
		var to := mini(stop + (floori(float(at - stop) / size) + 1) * size, board.length)  # the next block's back laid
		var n := mini(to - at, left)
		at += n
		left -= n
		if at == to and to < board.length:
			_move = size
	var made: Array[Brick] = []
	while _held and _back(_held.back()) < at - Board.MOAT:
		var b: Brick = _held.pop_back()
		var r := b.rect()  # as painted: its lane's wave (SHOVE reads only the span)
		var span := Rect2i(Board.square_at(r.position), Vector2i(r.size / Board.SQUARE))
		b.next_at = round.boss.next_at + board.advance.wave_at(span, _first, 0, 0, board.repeat, board.rows * 2, 0)
		made.append(board.put(b, b.at - Vector2i(round.moved - board.advance.by, 0)))
	round.haunt(made, round.boss.at.x + round.moved)
	return board.advance.by - (at - from)


# The rearmost column of `b`'s squares.
static func _back(b: Brick) -> int:
	return Board.square_at(b.rect().end).x - 1
