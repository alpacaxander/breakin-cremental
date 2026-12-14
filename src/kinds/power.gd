extends BrickKind
## A power brick (the Zap Brick, the Blast Brick, the Valve Brick, the Volley Brick, the Multiply Brick): breaking it leaves a drop of its power that moves to the paddle
## (Round.drop); caught, the power joins the queue (Round, POWERS).

## The power it drops.
@export var power: AbilityKind


## Its own count (its power's unlock raises it), and once that is 1 or more, int(stats.power_bricks) more.
func count(stats: Balance) -> int:
	var n := super(stats)
	return n + int(stats.power_bricks) if n > 0 else 0


func on_broken(round: Round, cell: Vector2i, _brick: Brick, _cause: Round.Cause, _dir: Vector2, _ball: Ball) -> void:
	round.drop(cell, power.id)
