class_name Laying
extends Resource
## How the boss lays its level as it comes on (Round, THE BOSS; 414). A pattern's advance names its own
## (LevelMove.lays), a script of its own in src/sim/laying/ that extends this one; with none the boss lays nothing and
## comes on with the field from Board.length. Round gives each round its own copy, so a rule keeps its state here, and
## calls it until the boss's front reaches the arena's middle: from there it lays nothing more and steps with the
## field. A rule lays with Round.lay (the pattern's next copy) and Round.haunt (as ghosts out of the boss's face), or
## Round.imprint (as ghosts in their places).


## As the round is built, before the boss is put: the column it starts at, as painted. A rule lays here what is laid
## before it starts (Round.lay, solid), and may set when the first cycle begins (the round's own LevelMove.first).
func start(round: Round) -> int:
	return round.board.length


## The seconds from the first cycle's start to the boss's front at the arena's middle, for a boss that comes in at
## `length` and steps with the field (before 414, which every rule keeps to; Board.schedule): the cycles until the one
## whose step takes it there, then its wave's time (no later than the next cycle's sorting, which takes a step still
## owed) and the share of its slide that reaches the middle. `line` is the loss line (Round.loss_line): on a level of
## lanes its wave counts from the frontmost lane still standing then.
func reaches(board: Board, length: int, line: float) -> float:
	var move := board.advance
	var d := length - board.cols * 0.5  # the columns its front comes on to the middle
	var n := maxi(ceili(d / move.by), 1)
	var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min() if board.bricks else 0
	var side := board.boss_size().x
	var rear := move.lane(length + side - 1, first)
	var front := 1 << 30  # the frontmost lane of the bodies as painted, or their copies, not yet over the line then
	var over := ceili(line / Board.SQUARE) + (n - 1) * move.by
	for b in board.bricks:
		var x := b.at.x + (maxi(ceili(float(over - b.at.x) / board.repeat), 0) * board.repeat if board.repeat > 0 else 0)
		if x >= over:
			front = mini(front, move.lane(x + int(b.rect().size.x / Board.SQUARE) - 1, first))
	var wave := move.wave_at(Rect2i(length, 0, side, side), first, front, rear, board.repeat, board.rows * 2, n - 1)
	wave = minf(wave, move.every - Round.notice(move))
	return (n - 1) * move.every + wave + (d - (n - 1) * move.by) / move.by * move.slide_time()


## As each cycle is sorted, once Round.moved counts its step: the columns the boss steps in it, from 0 to
## LevelMove.by, at its wave's time (Brick.next_at). A rule lays here what it lays in the cycle.
func step(round: Round) -> int:
	return round.board.advance.by


## As the boss takes the step of the cycle sorted last: the seconds it slides over, the level's slide time
## (Board.slide_time) unless the rule's own.
func slide(round: Round) -> float:
	return round.board.slide_time()
