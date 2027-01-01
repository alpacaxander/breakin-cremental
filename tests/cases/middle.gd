extends RefCounted
## The boss reaches the arena's middle on schedule (438, the owner's): on every level, at 12 to 32 rows and every Brick
## Density rank, on an untouched field (no ball in the way), its front reaches the middle at Levels.MIDDLE s, within
## half a tick, and the field comes on at rows / 12 columns a second (Board.schedule); on Blocks, in whole blocks, as
## near Levels.MIDDLE as they come (within half a cycle), at Board.CONVEYOR times that pace (Board._conveyor, 444).
## Every level at every rank at 12 rows, then each larger size at one rank a level, so the levels share the ranks out;
## MIDDLE_ALL=1 runs every size at every rank (about 6 min).


func run(t: Node) -> void:
	var all := OS.get_environment("MIDDLE_ALL") == "1"
	for n in range(1, Levels.count() + 1):
		var board := Levels.read(n).board
		var blocks := board.advance.waves == LevelMove.Waves.SHOVE
		var off := []  # [rows, rank, the time, columns a second] off schedule
		var times := []  # Blocks': [rows, rank, the time]
		for extra in range(0, Board.MAX_ROWS - Board.ROWS + 1, 4):
			for rank in board.fills.size():
				@warning_ignore("integer_division")
				if extra > 0 and not all and not blocks and rank != (n + extra / 4) % board.fills.size():
					continue
				var round := untouched(board, rank, extra)
				var move := round.board.advance
				var pace := move.by / move.every
				var got := middle(round)
				times.append([round.board.rows, rank, got])
				var late := move.every * 0.5 if blocks else 0.0
				if absf(got - Levels.MIDDLE) >= late + Brick.TICK * 0.5 or not is_equal_approx(pace, round.board.rows / float(Board.ROWS) * (Board.CONVEYOR if blocks else 1.0)):
					off.append([round.board.rows, rank, got, pace])
		t.check(off.is_empty(), "level %d's boss reaches the middle at %s s at a column a second per 12 rows%s: off at %s (rows, rank, s, columns a second)"
				% [n, Levels.MIDDLE, " (Blocks: twice, the nearest whole blocks come, %s)" % [times] if blocks else "", off])


## The round's clock at the first tick the boss's front stands on or past the arena's middle, on `round`'s untouched field.
static func middle(round: Round) -> float:
	var mid := round.board.size().x * 0.5
	while round.boss.place(round.clock).position.x > mid and not round.over:
		round.step(Brick.TICK, round.paddle.y)
	return snappedf(round.clock, 0.001)


## A round of `board` at Brick Density `rank` and `extra` rows of Arena Size on an untouched field: no ball in the way
## (each lays_<pattern>.gd's too).
static func untouched(board: Board, rank: int, extra := 0) -> Round:
	var stats: Balance = Progress.balance.duplicate()
	stats.ball_speed = 0.0
	stats.brick_density = rank
	stats.arena_rows = extra
	return Round.new(board, stats, 1)
