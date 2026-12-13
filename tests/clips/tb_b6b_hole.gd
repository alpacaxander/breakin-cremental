extends "res://tests/clips/mechanic.gd"
## Trailer beat 6, version b6b: Black Holes with Wormhole on the opening volley's line. The four balls are pulled
## in and held, then leave from the other holes, each with copies, in a burst.


func _init() -> void:
	seconds = 6.0
	ranks = {&"black_hole": 3, &"wormhole": 3, &"black_hole_speed": 2, &"multiball": 3}
	placed = [
		{"kind": "black_hole", "x": 250.0, "y": 418.0, "rot": 0.0},
		{"kind": "black_hole", "x": 430.0, "y": 150.0, "rot": 0.0},
		{"kind": "black_hole", "x": 430.0, "y": 560.0, "rot": 0.0},
	]
