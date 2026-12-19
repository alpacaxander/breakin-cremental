extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Frag (plan/172): its line maxed (9 shards, 5 charges a load) and Multiball's volley; no other proc.


func _init() -> void:
	level = 3
	start = 7
	add = [&"Frag", &"Shards", &"Magazine", &"FragDamage", &"Multiball"]
