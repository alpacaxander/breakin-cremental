extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 7, level 1, Columns, as it is now (plan/172): from the launch, on its own phase 2 save, every node it owns.


func _init() -> void:
	level = 1
	save = Vector2i(1, 2)
	keep = MECHANICS
	seconds = 7.0
