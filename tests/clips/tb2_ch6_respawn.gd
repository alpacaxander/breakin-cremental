extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, Multiball and the Guide (plan/172): the first ball waits with the guide line swaying, bouncing off walls
## and bricks, then the volley goes; a lost ball comes back on the paddle, guide and all, and waits a beat. On level 3's
## phase 2 save, where the bot loses a ball early enough for one to come back by 11 s.


func _init() -> void:
	level = 3
	save = Vector2i(3, 2)
	start = 4
	seconds = 13.0
	hold = 1.5
	wait = 0.6
	add = [&"Multiball", &"Guide", &"GuideBounces"]
