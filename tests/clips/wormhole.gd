extends "res://tests/clips/mechanic.gd"
## The Wormhole: a held ball leaves from another Black Hole, and two more copies of it from others. Three Black
## Holes, the first on the opening ball's line.


func _init() -> void:
	ranks = {&"black_hole": 3, &"wormhole": 3, &"black_hole_speed": 1}
	placed = [
		{"kind": "black_hole", "x": 250.0, "y": 418.0, "rot": 0.0},
		{"kind": "black_hole", "x": 430.0, "y": 150.0, "rot": 0.0},
		{"kind": "black_hole", "x": 430.0, "y": 560.0, "rot": 0.0},
	]
