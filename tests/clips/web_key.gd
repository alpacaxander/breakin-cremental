extends "res://tests/clips/web_buy.gd"
## A verb (docs/demo-release.md, item 27): spending a key. Level 1 is cleared (its first clear paid one key) and
## its band of the phase table is owned (src/debug/phases.gd); the hand picks the Black Hole's key node, KEY on
## its strip and a gold frame round it, and presses Buy: the key count drops to 0 and the coins stay. web_buy.gd
## does the moves and has the knobs (its size, 1920 x 1080, is run.sh's default); this only sets them.


func _init() -> void:
	level = 2
	stage = 0  # level 1's three stages, none of level 2's
	node = "BlackHole"
	coins = 640
