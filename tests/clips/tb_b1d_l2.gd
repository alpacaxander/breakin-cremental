extends "res://tests/clips/mechanic.gd"
## Trailer beat 1, shot 3 (level 2): a mid-game Pairs build with five balls in play, Multiball's four-ball volley
## and a charge, fired as soon as it waits on the paddle, whose Blast goes off on the bricks at 3.70 s.
# ponytail: the charge is added at charge_at, not caught: on this seed the first Power Brick drop is caught at 6.6 s.

var fire_at := 0.0  # seconds: a charge waiting on the paddle is fired from then on
var charge_at := 2.4  # seconds: a charge is added then (-1: only caught ones)


func _init() -> void:
	level = 2
	start = 7
	seconds = 5.0
	ranks = {&"multiball": 3, &"power_brick": 2, &"blast": 1, &"blast_size": 1, &"explosion_damage": 1,
			&"booster": 2, &"booster_speed": 1}
	placed = [
		{"kind": "booster", "x": 320.0, "y": 400.0, "rot": 90.0},
		{"kind": "booster", "x": 330.0, "y": 120.0, "rot": 45.0},
	]


func _tick(round: Round) -> void:
	if charge_at >= 0.0 and _step == roundi(charge_at * 120):
		round.add_charge()
	if round.waiting and not round.held and _step >= fire_at * 120:
		print("%5.2f charge fired (%s) with %d balls in play" % [_step / 120.0, round.ability, round.balls.size() - 1])
		round.launch()
