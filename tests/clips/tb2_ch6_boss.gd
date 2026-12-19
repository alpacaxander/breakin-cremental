extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, the boss throwing bricks (plan/172): a save that reaches the boss, every node it owns, played until it
## throws: level 1's phase 3 save (the boss reached), joined 71 s in, as the boss comes into reach.


func _init() -> void:
	level = 1
	save = Vector2i(1, 3)
	keep = MECHANICS
	start = 2
	skip = 71.0
	seconds = 11.0
