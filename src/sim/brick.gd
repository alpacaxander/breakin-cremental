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
	b.group = group
	return b
