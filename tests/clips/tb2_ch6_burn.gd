extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Burn (plan/172): its line maxed (Kindling, Burn Damage) and Multiball's volley to run the combo up; no
## other proc.


func _init() -> void:
	level = 3
	save = Vector2i(3, 2)
	start = 172
	add = [&"Burn", &"Kindling", &"BurnDamage", &"Multiball"]
	seconds = 10.0
