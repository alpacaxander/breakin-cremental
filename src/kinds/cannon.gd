extends BrickKind
## The Cannon Brick: when it goes off it lets out a small Cannon (`turret`) that falls toward the paddle side and sets
## itself up just right of the loss line (Round.drop_cannon, SHOTS).

## The Cannon it lets out.
@export var turret: PlaceableKind


func on_broken(round: Round, cell: Vector2i, _brick: Brick, _cause: Round.Cause, _dir: Vector2, _ball: Ball) -> void:
	round.drop_cannon(cell, turret)
