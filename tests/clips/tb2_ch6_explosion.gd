extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Explosion at its biggest (plan/172): Payload's 4 x 4 explosive bricks, each a large blast that throws
## 2 x 2 fragments that throw 1 x 1s, and Multiball's volley to find them; no other proc.


func _init() -> void:
	level = 3
	start = 268
	add = [&"Explosion", &"ExplosionDamage", &"ExplosionSize", &"Cluster", &"Payload", &"Multiball"]
	seconds = 8.0
