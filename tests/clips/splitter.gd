extends "res://tests/clips/mechanic.gd"
## The Splitter: a placed brick that splits each ball that hits it. Five, with Splitter Health and Respawn, in a
## wall in front of the checkerboard where the opening volley lands.


func _init() -> void:
	ranks = {&"splitter": 5, &"splitter_health": 2, &"splitter_respawn": 3, &"multiball": 1}
	for row in range(5, 10):
		placed.append({"kind": "splitter", "col": 36, "row": row})
