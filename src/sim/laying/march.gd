extends Laying
## Level 2, March (369's round 3; 416). The bands ladder (LevelMove.ladder): the even bands and the odd step a whole
## repeat by turns, half a cycle apart. The boss's cycle is two of the field's. In the first it holds, and lays each
## band's next group of the pattern as the band steps, a ghost sliding out of its face into the room the step opens
## (Round.lay_at). In the second it moves the repeat with the field, half with each set (Round, THE BOSS). So it comes
## on at half the field's speed, at rest the set that steps first the moat from it and the other half a repeat
## further; once nothing is left to lay it moves every cycle. It starts with the pattern laid to the moat in front of
## it, that set's last group at the moat, and sets when the field's first step comes (LevelMove.first, no sooner than
## Round.WAVE_NOTICE, so its sorting comes in the round) and which set takes it (the sign of LevelMove.apart), so that its front reaches the arena's middle
## when March's zipper brought it there before 416 (ZIP).

## Before 416 March zipped: the bands by turns, ZIP.x columns a step every ZIP.x columns' time, the
## second turn and the boss ZIP.y of a column's time on, each step sliding over half its cycle, the boss in at
## Board.length. ponytail: the old motion kept as numbers for its schedule; drop them if the owner retimes March.
const ZIP := Vector2(2.0, 0.15)

var _hold := true  # it holds and lays this cycle, rather than moves
var _next: Array[int] = []  # each band's next group's front column, as painted


func start(round: Round) -> int:
	var board := round.board
	var move := board.advance
	var p := board.repeat
	var fronts: Array[int] = [1 << 30, 1 << 30]  # the even bands' first group's front column, the odd bands'
	var right := 0  # the rightmost column the board holds
	for b in board.bricks:
		for s in b.squares():
			var par := _band(board, s) % 2
			fronts[par] = mini(fronts[par], s.x)
			right = maxi(right, s.x)
	var wide := 0  # a group's columns
	for b in board.bricks:
		for s in b.squares():
			if _band(board, s) == 0 and s.x < fronts[0] + p:
				wide = maxi(wide, s.x - fronts[0] + 1)
	var mid := board.cols * 0.5
	var due := move.first + reaches(board, board.length, 0.0)
	var pick := [INF, 0, board.length, true]  # the first step's time, its set (1 odd), the start column, a hold first
	var late := [-INF, 0, board.length, true]  # the nearest if none is due once the first cycle can be sorted
	for odd in 2:
		for k in ceili(float(board.length) / p) + 1:
			var at := fronts[odd] + k * p + wide + Board.MOAT
			if at - Board.MOAT <= right:
				continue
			var holds := 0  # the cycles it holds and lays: till the band last to run out has its last group laid
			for par in 2:
				var x := fronts[par] + ceili(float(at - Board.MOAT - wide - fronts[par] + 1) / p) * p
				holds = maxi(holds, ceili(float(board.pattern_end() - x) / p))
			for hold in [true, false]:
				var first := due - _middle(at, hold, holds, p, move.every, move.slide_time(), mid)
				if first >= Round.WAVE_NOTICE - Round.TIME_SLOP and first < pick[0]:
					pick = [first, odd, at, hold]
				elif first > late[0]:
					late = [first, odd, at, hold]
	if pick[0] == INF:  # ponytail: too little room for the painted pattern (12 rows at rank 0): the first cycle is
		pick = late  # sorted at once, as if begun before the round, and steps as soon as it is due, a moment late
	var m: LevelMove = move.duplicate()
	m.first = pick[0]
	m.apart = absf(move.apart) * (-1.0 if pick[1] == 1 else 1.0)
	board.advance = m
	_hold = pick[3]
	for band in ceili(board.rows * 2.0 / move.size):  # the pattern laid to the moat, a group at a time
		var x: int = fronts[band % 2]
		while x + wide + Board.MOAT <= pick[2]:
			var to := x + p
			round.lay(func(s: Vector2i) -> bool: return _band(board, s) == band and s.x < to)
			x = to
		_next.append(x)
	return int(pick[2])


func step(round: Round) -> int:
	var board := round.board
	var left := _next.any(func(x: int) -> bool: return x < board.pattern_end())
	if not (_hold and left):
		_hold = true
		return board.advance.by
	_hold = false
	var face := round.boss.at.x - round.boss.owed + round.moved  # as painted: it holds
	var later := round.boss.next_at  # its own wave's step, the later set's
	for band in _next.size():
		var to := _next[band] + board.repeat
		var first := (band % 2 == 0) == (board.advance.apart > 0.0)  # in the set that steps first
		var at := later - absf(board.advance.apart) if first else later
		round.lay_at(at, face, func(s: Vector2i) -> bool: return _band(board, s) == band and s.x < to)
		_next[band] = to
	return 0


# The band (LevelMove.size square rows from the top) square `s` is in.
static func _band(board: Board, s: Vector2i) -> int:
	return floori(float(s.y) / board.advance.size)


# Seconds from the field's first cycle until the boss's front, from column `at`, reaches column `mid`: its cycle of
# two cycles of `every` s from a hold (`hold`) or a move, `holds` of them holds while it has groups to lay, then a move
# every cycle; a move of a ladder of repeat `p`, half (rounded down) with the first set and the rest half a cycle
# on, each sliding over `slide` s.
static func _middle(at: float, hold: bool, holds: int, p: int, every: float, slide: float, mid: float) -> float:
	var t := 0.0
	var half := floori(p * 0.5)
	while (hold and holds > 0) or at - p > mid:
		if hold and holds > 0:
			holds -= 1
		else:
			at -= p
		hold = not hold if holds > 0 else false
		t += every
	if at - half <= mid:
		return t + slide * (at - mid) / half
	return t + every * 0.5 + slide * (at - half - mid) / (p - half)


## The zipper's schedule (ZIP): from the first cycle, the boss in at `length` reaches the middle when the zipper's
## step that took its front there was half slid, a column being `every` over `by` s at any layout.
func reaches(board: Board, length: int, _line: float) -> float:
	var move := board.advance
	var mid := board.cols * 0.5
	var n := ceili((length - mid) / ZIP.x)  # the zipper's step that took its front to the middle
	return move.every / move.by * (ZIP.y + ZIP.x * (n - 1) + (length - ZIP.x * (n - 1) - mid) * 0.5)
