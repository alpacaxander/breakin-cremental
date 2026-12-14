class_name AbilityKind
extends Kind
## A power: what a click does with it once its drop is caught and it comes up in the queue (Round, POWERS). Its
## brick is a power brick (src/kinds/power.gd) that names it, whose count its unlock raises.


## Fired off the queue (Round.launch). By default a new ball leaves the paddle carrying this power (Round.fire_charge),
## and its first hit on a level brick calls `fire` there.
func use(round: Round) -> void:
	round.fire_charge(id)


## The charged ball's first hit on a level brick, at `cell`. The ball's hit has already landed, so the brick may
## be gone. `dir` is the way the ball was moving before it bounced.
func fire(_round: Round, _cell: Vector2i, _dir: Vector2, _ball: Ball) -> void:
	pass
