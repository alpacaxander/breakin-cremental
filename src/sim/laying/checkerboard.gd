extends "res://src/sim/laying/columns.gd"
## Level 3, Checkerboard (370's round 3; 417): the boss's cycle is Columns' (columns.gd). It holds while the field
## comes on until the room in front of it holds the next copy of the pattern (Board.repeat, a pair of columns of
## squares) at its place and Board.MOAT columns, lays the pair in that last hold, and moves one repeat with the field,
## its 8 columns at each front beat, so the moat stands between it and the pair after each of its steps (12 while the
## pair's rear column is a step ahead). The pair comes out of its face as the pattern steps: the front column of
## squares at the boss's own beat in the cycle (the front beat), the rear column at the field's next rear beat, which
## moves it into the front column's holes, each a ghost for its slide (Round.haunt). It starts as Columns' boss does,
## but reaching Board.length as late as lets it hold no more than half the field's columns before the middle, so
## it comes on at half the field's speed to there even where the pattern's last copy, cut at its end, needs less room.


func _walk(round: Round, m: int) -> int:
	var at := super(round, m)
	var slack := 0  # columns it moves with the field from Board.length to the middle
	while round.board.length - at > m * 0.5 and slack < m:
		slack += round.board.advance.by
		at = super(round, m - slack)
	return at


func _lay(round: Round, at: int) -> void:
	var laid := round.lay()
	if laid.is_empty():
		return
	var back: int = laid.map(func(b: Brick) -> int: return b.at.x).min() + round.board.advance.size  # the rear column's
	var front: Array[Brick] = []
	var rear: Array[Brick] = []
	for b in laid:
		(rear if b.at.x >= back else front).append(b)
	var beat := round.boss.next_at
	round.haunt(front, at, beat, 0.0)
	round.haunt(rear, at, beat + round.board.advance.every, 0.0)  # held at the face till the next rear beat slides it out (Board.move)
