extends BrickKind
## The hourglass brick: it holds a running combo's window when it breaks.
# ponytail: the round has no timer now, so `seconds` and stats.hourglass_time do nothing until ticket 036 gives
# the hourglass its new job (Knockback); drop them then.

## Seconds it added to the old timer, before stats.hourglass_time. Read by nothing.
@export var seconds := 0.0


func on_broken(round: Round, _cell: Vector2i, _brick: Brick, _cause: Round.Cause, _dir: Vector2, _ball: Ball) -> void:
	if round.combo.count > 0:
		round.combo.held = maxf(round.combo.held, round.stats.hourglass_freeze)
