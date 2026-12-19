extends "res://tests/clips/tb2_ch4_fresh.gd"
## Trailer chapter 5, the combo climbing (plan/171): one round of level `level` with every node owned, the bot's
## player at the mouse, in one take from the launch. It prints the clip's time at every change of the multiplier,
## so the jump cuts up the combo can be picked by the number.


func _init() -> void:
	maxed = 1
	level = 3
	seconds = 16.0
