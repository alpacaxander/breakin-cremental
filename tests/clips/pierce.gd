extends "res://tests/clips/mechanic.gd"
## Pierce: a ball goes through as many HP of bricks as its pierce, then bounces. Three copies, and the opening
## volley's four balls, one behind the other, drill a tunnel into level 3's checkerboard.


func _init() -> void:
	ranks = {&"pierce": 3, &"multiball": 3}
