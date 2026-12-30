extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, the boss, the alternative to tb2_ch6_boss (plan/172; it threw bricks until 414): level 2, March, on its
## phase 3 save (the boss reached), every node it owns, joined 49 s in.


func _init() -> void:
	level = 2
	save = Vector2i(2, 3)
	keep = MECHANICS
	start = 1
	skip = 49.0
	seconds = 12.0
