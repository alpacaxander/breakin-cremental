extends Laying
## Level 4, Scatter (371's round 3; 418): the noise has no repeat, so there is no section. The boss creeps on steadily
## at half the field's pace, a column every other cycle, each step sliding over two cycles (slide). It prints the room
## that opens in front of its moat, column by column from the front and down each: as each cycle is sorted, every body
## the print reaches (_point) short of where the moat's front stood as the cycle began, as ghosts in their places that
## go with the field and land as the cycle's step ends (Round.imprint). What it prints is today's level, the halftone
## Board._scatter lays to Board.pattern_end(): as the round is built (start), each body past the room the boss starts
## with is taken off to be printed, so by the middle the field is today's, brick for brick. It starts where its half
## pace brings it to the column next past the arena's middle as the cycle that takes it there begins, where the boss
## stood then before 414, and it steps that cycle with the field, so it reaches the middle on the same tick.
## ponytail: a field that steps a column a cycle (Scatter's `by`); more would need the half pace in steps of half of it.

var _start := 0  # the column it starts at
var _cycles := 0  # the field's steps until the one that takes the boss to the middle
var _held: Array[Brick] = []  # the bodies still to print, as painted, in the order the print reaches them
var _half := false  # its step of the cycle sorted last is a half pace's, sliding over two cycles


func start(round: Round) -> int:
	var board := round.board
	var next := floori(board.cols * 0.5) + 1  # the column next past the middle
	_cycles = board.length - next
	@warning_ignore("integer_division")
	_start = next + _cycles / 2
	for b in board.bricks.duplicate():
		if _point(board, b) >= _start - Board.MOAT:
			board.take(b)
			_held.append(b)
	_held.sort_custom(func(a: Brick, b: Brick) -> bool: return _point(board, a) < _point(board, b))
	return _start


func step(round: Round) -> int:
	var board := round.board
	var made: Array[Brick] = []
	while _held and _point(board, _held[0]) < _place(board, round.moved - 1) - Board.MOAT:
		var b: Brick = _held.pop_front()
		made.append(board.put(b, b.at - Vector2i(round.moved, 0)))
	round.imprint(made)
	var to := _place(board, round.moved) - round.moved  # where it stands as the cycle's step ends
	var at := round.boss.at.x - round.boss.owed  # where it stands once it has taken a step still owed (Round._sort)
	_half = to > at - 1
	return 1 if to < at else 0


func slide(round: Round) -> float:
	return round.board.slide_time() * (2.0 if _half else 1.0)


# The boss's front, in columns as painted, once the field has stepped `moved` columns: where it starts, then on at
# half the field's pace (standing the first cycle if the cycles to there are odd), and from there with it.
func _place(board: Board, moved: int) -> float:
	return minf(minf(_start + moved, board.length - (_cycles - moved) * 0.5), board.length)


# Where the print reaches the body `b`, in columns as painted: its back column, and its top's share of the height.
static func _point(board: Board, b: Brick) -> float:
	var r := b.box()
	return r.end.x / Board.SQUARE - 1.0 + r.position.y / board.size().y
