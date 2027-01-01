extends Laying
## Level 1, Columns (368's round 3; 415): the boss lays one repeat of the pattern (Board.repeat, a wall) at a time out
## of its face. It holds while the field comes on, until the room in front of it holds the next wall at its place in
## the pattern and Board.MOAT columns; lays it (Round.lay), a ghost sliding out of its face, front column first,
## LevelMove.apart s apart (Round.haunt); and moves one repeat with the field, in the field's steps. So it comes on at
## half the field's speed, the moat in front of it after every wall. Once its place in the pattern is Board.length,
## where it came in before 414, it has laid the whole level: the last hold opens what room the pattern ends with, and
## from there it steps with the field. It starts where running that cycle from the round's start brings it to
## Board.length on the step before its front reaches the arena's middle, so it gets there when it did before 414.

var _move := 0  # columns it still moves with the field before it holds again


func start(round: Round) -> int:
	var by := round.board.advance.by
	# The field's columns before the cycle whose step takes its front to the middle, as before 414.
	var at := _walk(round, by * (ceili((round.board.length - round.board.cols * 0.5) / by) - 1))
	while round.copy_end() >= 0 and round.copy_end() + Board.MOAT <= at:
		round.lay()
	return at


## Where in the pattern it starts, and so _move, for the cycle run from the round's start to bring it to
## Board.length after `m` columns of the field: the cycle walked back from there.
func _walk(round: Round, m: int) -> int:
	var board := round.board
	_move = 0
	var points := _points(round)
	var at := board.length
	var j := points.size() - 1
	while j >= 0 and points[j] >= at:
		j -= 1
	if m <= 0 or j < 0:
		return at
	# Back from there, the cycle run backward: a hold back to each lay before it, a move of a repeat before that.
	while true:
		if at - points[j] >= m:
			at -= m
			break
		m -= at - points[j]
		at = points[j]
		if board.repeat >= m:
			_move = m
			break
		m -= board.repeat
		j -= 1
		if j < 0:  # it would start in front of its painted pattern: just behind it, ahead of the cycle, so on time
			_move = board.repeat
			break
	return at


# Where in the pattern it lays each copy (Round.copy_end), the moat in front of it: the painted pattern's own first.
static func _points(round: Round) -> Array[int]:
	var points: Array[int] = []
	var k := -1
	while round.copy_end(k) >= 0:
		points.append(round.copy_end(k) + Board.MOAT)
		k += 1
	return points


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
		var end := round.copy_end()
		var to := end + Board.MOAT if end >= 0 else board.length
		var n := clampi(to - at, 0, left)
		at += n
		left -= n
		if at >= to and end >= 0:
			_lay(round, at)
			_move = board.repeat
	return board.advance.by - (at - from)  # every column but those it held for


## Lays the pattern's next copy, the boss's face at the column `face` as painted: ghosts sliding out of it (Round.haunt).
func _lay(round: Round, face: int) -> void:
	round.haunt(round.lay(), face)
