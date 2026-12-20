extends "res://tests/clips/tb2_ch8_fight.gd"
## Trailer 8a, version: the boss fights back (plan/189). Once it is in it throws its checkerboard every 0.6 s, the
## procs tear each throw apart in front of it, and its hole tears open from nothing to its kill.


func _init() -> void:
	super._init()
	gap = 0.6
	hold = 1.0
	linger = 6.0
