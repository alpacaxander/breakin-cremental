extends RefCounted
## The boss reaches the arena's middle on schedule (414, the owner's balance test): on every level, at every Brick
## Density rank, on an untouched field (no ball in the way), its front reaches the middle on the tick it did before
## 414. The times are tests/middle.json, one line a level, recorded by 415 before anything changed (the boss's throws
## included), so a level's ticket never edits it, but where the owner moves its schedule: level 3's line is its time
## laid with no throws (417), and level 8's its time with no laying and no throws (431). A level whose boss does not lay
## its level yet (LevelMove.lays) moves as before, but with no throws: that moved levels 3, 5 and 8, and level 5's time
## without them is under "unlaid".

const TIMES := "res://tests/middle.json"


func run(t: Node) -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TIMES))
	for n in range(1, Levels.count() + 1):
		var board := Levels.read(n).board
		var was: Array = want[str(n)] if board.advance.lays else want.unlaid.get(str(n), want[str(n)])
		var got: Array[float] = []
		for rank in board.fills.size():
			got.append(middle(board, rank))
		var same := got.size() == was.size()
		for i in mini(got.size(), was.size()):
			same = same and absf(got[i] - was[i]) < Brick.TICK * 0.5
		t.check(same, "level %d's boss reaches the middle at today's time at every Brick Density rank: %s s, today %s s" % [n, got, was])


## The round's clock at the first tick the boss's front stands on or past the arena's middle, on an untouched field of
## `board` at Brick Density `rank`.
static func middle(board: Board, rank: int) -> float:
	var round := untouched(board, rank)
	var mid := round.board.size().x * 0.5
	while round.boss.place(round.clock).position.x > mid and not round.over:
		round.step(Brick.TICK, round.paddle.y)
	return snappedf(round.clock, 0.001)


## A round of `board` at Brick Density `rank` on an untouched field: no ball in the way (each lays_<pattern>.gd's too).
static func untouched(board: Board, rank: int) -> Round:
	var stats: Balance = Progress.balance.duplicate()
	stats.ball_speed = 0.0
	stats.brick_density = rank
	return Round.new(board, stats, 1)
