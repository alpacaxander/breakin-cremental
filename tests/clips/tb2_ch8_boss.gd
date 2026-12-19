extends "res://tests/clips/tb2_ch8_kill.gd"
## tb2_ch8_kill without the boss upgrades (Boss Damage, Deep Strike, Execute, Boss Rush, Boss Slow): the full build
## kills the boss as it peeks in at the grid's edge, this one lets it come on screen first.


func _init() -> void:
	drop = "boss_damage,deep_strike,execute,boss_rush,boss_slow"
	chaos = 4.0
	seconds = 120.0
	longest = 240.0
