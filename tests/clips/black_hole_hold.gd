extends "res://tests/clips/mechanic.gd"
## The Black Hole: it pulls a ball in, holds it, and sends it out the way it came, faster. One sits on the opening
## ball's line, another where the balls come back.


func _init() -> void:
	ranks = {&"black_hole": 2, &"black_hole_speed": 2, &"multiball": 1}
	placed = [
		{"kind": "black_hole", "x": 250.0, "y": 418.0, "rot": 0.0},
		{"kind": "black_hole", "x": 480.0, "y": 230.0, "rot": 0.0},
	]
