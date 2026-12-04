extends "res://tests/clips/mechanic.gd"
## Shockwave: a Blast throws every ball inside it away from its centre, faster. The round starts holding a charge
## (as if a Power Brick's drop had been caught), fired with Blast right behind the opening volley.

var charge_at := 0.7  # seconds into the round


func _init() -> void:
	ranks = {&"blast": 1, &"blast_size": 2, &"explosion_damage": 2, &"shockwave": 1, &"power_brick": 1, &"multiball": 3}


func _tick(round: Round) -> void:
	if _step == 0:
		round.ability = &"blast"
		round.add_charge()  # ponytail: a charge handed over, not caught; a Power Brick's drop takes too long for a short clip
	elif _step == int(charge_at * 120) and round.waiting:
		round.launch()
