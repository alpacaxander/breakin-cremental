extends "res://tests/clips/tb2_ch6_boostline.gd"
## Chapter 6a.4's alternative (plan/188): tb2_ch6_boostline with every booster given a charge for each ball of the
## volley (7, where the game's most is 4), so the whole line comes out the back fast, none through a hole.


func _init() -> void:
	super._init()
	charges = 7
