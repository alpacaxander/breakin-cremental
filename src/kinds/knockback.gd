extends BrickKind
## The Knockback Brick: when it goes off, the whole field is pushed back `columns` (plus stats.knockback_distance)
## and the advance pauses for stats.knockback_freeze s (Round, KNOCKBACK).

## Columns it pushes the field back, before stats.knockback_distance.
@export var columns := 0


func on_broken(round: Round, _cell: Vector2i, _brick: Brick, _cause: Round.Cause, _dir: Vector2, _ball: Ball) -> void:
	round.knock_back(columns + int(round.stats.knockback_distance), round.stats.knockback_freeze)
