class_name Brick
extends RefCounted
## One brick on a Board. Bricks are not nodes; BoardView draws them all from the board.

## Hits left. A hit takes 1. At 0 the brick is broken and erased from the board.
var hp := 1
## The hits it had whole. Its hole (LevelArena.holed) is the share lost since.
var max_hp := 1
## True for the boss (Round, THE BOSS), which is drawn in its own colour (Palette.brick).
var boss := false
## A level brick on a moving level: the index in Board.moves of the group it moves with. -1 stands still.
var group := -1


func _init(p_hp := 1) -> void:
	hp = p_hp
	max_hp = p_hp


func copy() -> Brick:
	var b := Brick.new(hp)
	b.max_hp = max_hp
	b.boss = boss
	b.group = group
	return b
