extends "res://tests/clips/mechanic.gd"
## The Valve: a one-way wall. Two long ones stand in front of level 1's first column, either side of the launch
## line: the balls pass them going in and bounce off them coming out, back into the bricks.

var vx := 250.0  # where both stand
var vy := 96.0  # the top valve's centre
var dy := 192.0  # from the top valve to the bottom one


func _init() -> void:
	level = 1
	ranks = {&"valve": 2, &"valve_size": 2, &"valve_cooldown": 2, &"multiball": 1}


func record(main: Main) -> void:
	placed = [
		{"kind": "valve", "x": vx, "y": vy, "rot": 0.0},
		{"kind": "valve", "x": vx, "y": vy + dy, "rot": 0.0},
	]
	await super(main)
