extends "res://tests/clips/tb2_ch8_fight.gd"
## Trailer 8a, version: all in (plan/189). The close call, the swarm and the throws at once: the boss near the
## paddle, eight balls in the gap and its checkerboard thrown at them every 0.6 s.


func _init() -> void:
	super._init()
	seconds = 120.0
	calm = 0.4
	inside = 0.15
	balls = 7
	gap = 0.6
	hold = 1.0
	linger = 5.0
