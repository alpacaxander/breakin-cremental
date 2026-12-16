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
## An explosive brick's side in grid squares, 1, 2 or 4 (Round, PROCS AND CHAINS). One the round cuts is a piece of
## every cell it covers, the same Brick in each. 1 for any other.
var size := 1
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
## A Vault's core (Round, VAULTS): a piece of 1 HP whose break pays 1 gold and that leaves the combo alone; drawn gold
## (Palette.brick).
var core := false
## A piece of a Fracture brick, or of a splitter with Splitter Split (Round, FRACTURE): how many more times it breaks
## into two smaller pieces once its HP is gone, 1, or 2 with Fault Lines on a Fracture brick, for the piece a whole one
## starts as; 0 for any other.
var fracture := 0
## A Fracture brick, or a splitter with Splitter Split: the pieces standing in its cell, top first, each a Brick with
## its own hp, max_hp, fracture and span; one, the whole cell, while it is whole; empty for any other brick. Its hp is
## theirs added up. Board.brick_rects is what stands.
# ponytail: a cell holds one Brick, so its pieces share one; give Board smaller cells if pieces ever need their own.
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


# ponytail: an explosive brick of several cells is copied once a cell; only boards before a round cuts them are copied.
func copy() -> Brick:
	var b := Brick.new(hp)
	b.max_hp = max_hp
	b.boss = boss
	b.explosive = explosive
	b.size = size
	b.thrown = thrown
	b.splitter = splitter
	b.shove = shove
	b.core = core
	b.fracture = fracture
	b.span = span
	for p in pieces:
		b.pieces.append(p.copy())
	b.worth = worth
	b.group = group
	return b
