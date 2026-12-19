extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 7, level 2, March, as it is now (plan/172): from the launch, on its own phase 2 save, every node it owns.


func _init() -> void:
	level = 2
	save = Vector2i(2, 2)
	keep = MECHANICS
	seconds = 7.0
