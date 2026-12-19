extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, the booster (plan/172), 155's Valve: its line maxed but One-Way, so the balls pass through and speed up,
## with Multiball's volley; no proc.


func _init() -> void:
	level = 3
	start = 0
	add = [&"Booster", &"BoosterSpeed", &"BoosterCharges", &"Multiball"]
