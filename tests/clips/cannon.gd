extends "res://tests/clips/mechanic.gd"
## The Cannon: every hit on the bar fires a piercing shot along it. The opening volley's three balls hit its top,
## and their shots go through a Booster (Booster Shot), so each brick they hit blasts.


func _init() -> void:
	ranks = {&"cannon": 1, &"cannon_pierce": 2, &"booster": 1, &"booster_shot": 1, &"multiball": 2}
	placed = [
		{"kind": "cannon", "x": 370.0, "y": 470.0, "rot": 0.0},
		{"kind": "booster", "x": 470.0, "y": 470.0, "rot": 0.0},
	]
