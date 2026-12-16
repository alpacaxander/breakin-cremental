class_name Brick
extends RefCounted
## One brick on a Board. Bricks are not nodes; BoardView draws them all from the board.

## HP left: a hit takes its damage off, at most what is left (Round.hit_brick). Not rounded, so it can be a
## fraction. At 0 the brick is broken and erased from the board.
var hp := 1.0
## The HP it had whole. Its hole (LevelArena.holed) is the share lost since.
var max_hp := 1.0
## True for the boss (Round, THE BOSS), which is drawn in its own colour (Palette.brick).
var boss := false
## True for an explosive brick (Explosion): it blasts the bricks around it when it breaks (Round, PROCS AND CHAINS), and
## is drawn red (Palette.brick).
var explosive := false
## Burning (Burn): the damage of the ball's hit that started its chain, which its ticks deal a share of (Round,
## PROCS AND CHAINS); 0 while it is not burning.
var burn := 0.0
## Thrown by the boss (Round, THE BOSS): a level brick whose HP pays nothing.
var thrown := false
## True for a splitter (Splitter): it takes 1 damage a hit whatever the hit's and splits a ball that hits it (Round,
## SPLITTERS), and is drawn blue (Palette.brick).
var splitter := false
## True for a shove brick (Shove): its break pushes the field back a column (Round, KNOCKBACK), and it is drawn green
## (Palette.brick).
var shove := false
## A pair of small splitters (Splitter Split), one Brick in one cell: which halves still stand, 1 the top, 2 the
## bottom, 3 both, each 1 hit (hp counts them); 0 for a whole brick. Board.brick_rects is what stands.
# ponytail: a cell holds one Brick, so two small bricks share one; give Board half cells if more small bricks come.
var halves := 0
## A Fracture brick's piece (Round, FRACTURE): how many more times it breaks into two smaller pieces once its HP is
## gone, 1, or 2 with Fault Lines, for the piece a whole one starts as; 0 for any other.
var fracture := 0
## A Fracture brick: the pieces standing in its cell, top first, each a Brick with its own hp, max_hp, fracture and
## span; one, the whole cell, while it is whole; empty for any other kind. Its hp is theirs added up.
## Board.brick_rects is what stands.
var pieces: Array[Brick] = []
## A piece's place in its cell, in quarters of it from the top: Vector2i(first, count). (0, 4) is the whole cell.
var span := Vector2i(0, 4)
## Points each HP taken off it pays (Round, ONE BRICK HIT): 1, but a splitter's few hits pay its column's HP between them.
var worth := 1.0
## A level brick on a moving level: the index in Board.moves of the group it moves with. -1 stands still.
var group := -1


func _init(p_hp := 1.0) -> void:
	hp = p_hp
	max_hp = p_hp


func copy() -> Brick:
	var b := Brick.new(hp)
	b.max_hp = max_hp
	b.boss = boss
	b.explosive = explosive
	b.thrown = thrown
	b.splitter = splitter
	b.shove = shove
	b.halves = halves
	b.fracture = fracture
	b.span = span
	for p in pieces:
		b.pieces.append(p.copy())
	b.worth = worth
	b.group = group
	return b
