extends "res://tests/clips/mechanic.gd"
## The Booster: a gate that speeds up every ball through it, for the rest of the round. Two, with Booster Speed,
## on the opening volley's line: each ball pulls away from the one behind it as it goes through.


func _init() -> void:
	ranks = {&"booster": 2, &"booster_speed": 2, &"multiball": 3}
	placed = [
		{"kind": "booster", "x": 200.0, "y": 401.0, "rot": 0.0},
		{"kind": "booster", "x": 420.0, "y": 476.0, "rot": 0.0},
	]
