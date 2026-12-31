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


## As each cycle is sorted, once Round.moved counts its step: the columns the boss steps in it, from 0 to
## LevelMove.by, at its wave's time (Brick.next_at). A rule lays here what it lays in the cycle.
func step(round: Round) -> int:
	return round.board.advance.by


## As the boss takes the step of the cycle sorted last: the seconds it slides over, the level's slide time
## (Board.slide_time) unless the rule's own.
func slide(round: Round) -> float:
	return round.board.slide_time()
