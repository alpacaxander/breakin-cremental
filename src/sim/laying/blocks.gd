extends Laying
## Level 10, Blocks (437 round 8; Board._conveyor, Board._blocks): a conveyor of square blocks, a lane each, stepping a
## lane a cycle. The first block stands at the back of the arena as the round starts; the boss holds two lanes behind
## it, out of sight past the back wall, and each cycle lays the next block whole a lane in front of itself, solid and
## out of sight too, which comes on with that cycle's step. It steps with the field from the cycle it lays the last, so
## it follows a lane behind it as each block follows the one before: a cycle out of sight, a cycle at the back, a cycle
## just short of the loss line, then over it.

var _held: Array[Array] = []  # the blocks still to lay, front first, each its bodies


func start(round: Round) -> int:
	var board := round.board
	var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	for b in board.bricks.duplicate():
		var k := board.advance.lane(b.at.x, first)
		if k > 0:
			while _held.size() < k:
				_held.append([])
			_held[k - 1].append(b)
			board.take(b)
	board.advance.first = board.advance.every - board.slide_time()  # a cycle's stand for the first block, not Round's 75 s
	return first + board.advance.size * (2 if _held else 1)


## A boss at `length` as painted (Board._blocks' blocks before it): the cycles to the one whose step takes it from the
## back of the arena toward `stop`, then the share of the slide that brings its front to the middle.
func reaches(board: Board, length: int, _line: float) -> float:
	var move := board.advance
	var blocks := maxi(floori(float(length - board.stop) / move.size) - 1, 1)
	return blocks * move.every + move.slide_time() * (board.stop + move.size - board.cols * 0.5) / move.size


func step(round: Round) -> int:
	var by := round.board.advance.by
	if _held.is_empty():
		return by
	for b: Brick in _held.pop_front():  # a lane in front of the boss: where it stands before the cycle's step
		round.board.put(b, b.at - Vector2i(round.moved - by, 0))
		b.next_at = round.boss.next_at
	return by if _held.is_empty() else 0
