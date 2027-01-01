extends "res://src/sim/laying/columns.gd"
## Level 3, Checkerboard (370's round 3; 417): the boss's cycle is Columns' (columns.gd). It holds while the field
## comes on until the room in front of it holds the next copy of the pattern (Board.repeat, a pair of columns of
## squares) at its place and Board.MOAT columns, lays the pair in that last hold, and moves one repeat with the field,
## its 8 columns at each front beat, cut to end with a cycle, so it never moves and then holds in one cycle and the
## moat stands between it and the pair after each of its steps (12 while the pair's rear column is a step ahead). The
## pair comes out of its face, where it stands on its squares as the cycle is sorted, as the pattern steps: the front
## column of squares at the boss's own beat in the cycle (the front beat), the rear column at the field's next rear
## beat, which moves it into the front column's holes, each a ghost for its slide (Round.haunt_as_one). It starts
## where it holds as near half the field's columns before the cycle whose step takes its front to the middle as gets
## it to Board.length by then, its first move after a lay cut by whole cycles if that is what it takes, so it comes
## on at half the field's speed to there at whatever length the level's size gives it (Board.schedule). Where the
## pattern laid up front leaves it too little room for that (12 rows at the fewest bricks), it keeps the pattern's
## last painted copy, if that is out of view, to lay itself.

var _cut := 0  # columns off its move after its first lay (_start)
var _laid := false  # it laid in the cycle being stepped


func _walk(round: Round, m: int) -> int:
	var at := _start(round, m)
	while at >= 0 and round.board.length - at < floori(m * 0.5) and _withhold(round):
		at = _start(round, m)
	return at if at >= 0 else super(round, m)


# The place in the pattern it starts at, and _move and _cut for it, whose holds to Board.length come nearest half of
# `m`, the field's columns before the cycle whose step takes its front to the middle, of those that get it there by
# then; -1 for none.
func _start(round: Round, m: int) -> int:
	var board := round.board
	var by := board.advance.by
	var points: Array[int] = []  # where in the pattern it lays each copy, the painted pattern's last first
	var k := -1
	while round.copy_end(k) >= 0:
		points.append(round.copy_end(k) + Board.MOAT)
		k += 1
	if points.is_empty():
		return -1
	var half := roundi(m * 0.5)
	for d in 2 * (board.length - points[0] + half) + 1:  # holds half, half - 1, half + 1, half - 2, ...
		@warning_ignore("integer_division")
		var s := board.length - half + (d + 1) / 2 * (1 if d % 2 else -1)
		if s < points[0] or s > board.length:
			continue
		var moves := range(0, board.repeat + 1, by) if s in points else [0]
		for cut in range(0, board.repeat + 1, by):
			for mv: int in moves:
				if _on_time(points, board, s, mv, cut, m):
					_move = mv
					_cut = cut
					return s
	return -1


# True if from the place `s` in the pattern, `mv` columns still to move and `cut` off the move after its first lay,
# run a cycle at a time as step() runs it, it is at Board.length within `m` columns and never moves and then holds in
# one cycle.
static func _on_time(points: Array[int], board: Board, s: int, mv: int, cut: int, m: int) -> bool:
	var by := board.advance.by
	var at := s
	var j := points.bsearch(s, false)  # the next point past s
	var field := 0
	while at < board.length:
		if field >= m:
			return false
		var left := by
		var moving := false
		var laid := false
		while left > 0 and at < board.length:
			if mv > 0:
				var n := mini(left, mv)
				mv -= n
				left -= n
				moving = true
				continue
			if moving:
				return false
			var to := mini(points[j], board.length) if j < points.size() else board.length
			var n := clampi(to - at, 0, left)
			at += n
			left -= n
			if at >= to and j < points.size():
				j += 1
				mv = board.repeat
				laid = true
		mv -= posmod(mv, by)  # as step() cuts it
		if laid and cut > 0:
			mv = maxi(mv - cut, 0)
			cut = 0
		field += by
	return true


func step(round: Round) -> int:
	_laid = false
	var n := super(round)
	_move -= posmod(_move, round.board.advance.by)  # a move ends with a cycle
	if _laid and _cut > 0:
		_move = maxi(_move - _cut, 0)
		_cut = 0
	return n


# Takes the pattern's last painted copy off the board for the boss to lay (Round.lay lays its seeds a repeat
# sooner), if it is wholly out of view, with a copy in front of it and no body across the two. False if not.
# ponytail: reaches into Round's seeds; a Round.withhold() if another rule needs it.
func _withhold(round: Round) -> bool:
	var board := round.board
	var seeds: Array[Array] = round._seeds
	if seeds.is_empty():
		return false
	var front: int = seeds.map(func(s: Array) -> int: return s[0].x).min() - board.repeat
	var held: Array[Brick] = []
	var before := false
	for b in board.bricks:
		if b.at.x >= front:
			held.append(b)
		elif int(b.rect().end.x / Board.SQUARE) > front:
			return false
		else:
			before = true
	if not before or front < board.cols:
		return false
	for b in held:
		board.take(b)
	for s in seeds:
		s[0] -= Vector2i(board.repeat, 0)
	return true


func _lay(round: Round, _face: int) -> void:
	_laid = true
	var laid := round.lay()
	if laid.is_empty():
		return
	var back: int = laid.map(func(b: Brick) -> int: return b.at.x).min() + round.board.advance.size  # the rear column's
	var face := round.boss.rect().position.x  # on its squares, a step of the cycle still to come
	var beat := round.boss.next_at
	for b in laid:
		# The rear column held at the face till the next rear beat, about half a cycle on, slides it out (Board.move).
		var at := beat + (round.board.advance.every * 0.5 if b.at.x >= back else 0.0)
		round.haunt_as_one([b], face - b.at.x * Board.SQUARE, at, round.board.slide_time())
