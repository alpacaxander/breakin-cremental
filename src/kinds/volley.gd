extends AbilityKind
## Volley: fired off the queue, `balls` plain balls leave the paddle's face at once, fanned `spread` degrees apart
## around the launch line (Round.fire_charge).
# ponytail: a fan wider than 90° in all would send its outer ball back at the paddle; widen with care.

@export var balls := 3
@export var spread := 20.0


func use(round: Round) -> void:
	for i in balls:
		round.fire_charge(&"", spread * (i - (balls - 1) * 0.5))
