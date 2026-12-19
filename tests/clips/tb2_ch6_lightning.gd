extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Chain Lightning (plan/172): its line maxed (Arcs, Static, Capacitor, Lightning Damage) and Multiball's
## volley; no other proc.


func _init() -> void:
	level = 3
	start = 13
	add = [&"ChainLightning", &"Arcs", &"LightningDamage", &"Static", &"Capacitor", &"Multiball"]
