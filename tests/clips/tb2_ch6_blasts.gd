extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Explosion's small blasts (plan/172): 1 x 1 explosive bricks, the most of them, at full Explosion Size,
## setting each other off, and Multiball's volley to break them; no other proc.


func _init() -> void:
	level = 3
	start = 14
	add = [&"Explosion", &"ExplosionDamage", &"ExplosionSize", &"Multiball"]
