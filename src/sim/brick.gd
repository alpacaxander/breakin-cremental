class_name Brick
extends RefCounted
## One brick on a Board. Bricks are not nodes; BoardView draws them all from the board.

## Hits left. A hit takes 1. At 0 the brick is broken and erased from the board.
var hp := 1
## The hits it had whole: as made, or its kind's once it became a special brick. Its hole (LevelArena.holed) is
## the share lost since.
var max_hp := 1
## &"" for a standard brick. Otherwise the id of its kind: a special brick (a BrickKind, such as &"gold") or
## a placed brick (a PlaceableKind whose placement is BRICK, such as &"refresh"). Look it up with Kinds.of().
var kind: StringName = &""
## True if the player put this brick there. A placed brick pays nothing and does not count toward a clear, but
## breaking it still extends the combo.
var placed := false
## A placed block with a cooldown (Refresh): the round.clock at which it is ready again. 0 is ready from the start.
var ready_at := 0.0
## A level brick on a moving level: the index in Board.moves of the group it moves with. -1 stands still.
var group := -1


func _init(p_hp := 1, p_kind: StringName = &"") -> void:
	hp = p_hp
	max_hp = p_hp
	kind = p_kind


## A standard level brick: no kind (so not a special brick or the boss) and not placed. Only these become special.
func plain() -> bool:
	return kind == &"" and not placed


func copy() -> Brick:
	var b := Brick.new(hp, kind)
	b.max_hp = max_hp
	b.placed = placed
	b.ready_at = ready_at
	b.group = group
	return b
