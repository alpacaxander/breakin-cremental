extends RefCounted
## Level 1, Columns, moving: its brick columns step every 3 s. The nodes the Admin preset "Level 2.3" owns (a save
## some way into level 2) with Kit.PLACED_1 as far as it fits: a Black Hole, two Boosters and a Cannon. Joined `skip`
## seconds in, so the clip holds the moves at 3, 6 and 9 s, and played by the bot (tests/clips/_kit.gd).

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 9.0
var size := Vector2i(1920, 1080)
var start := 2  # the round's seed
var skip := 2.0
var longest := 9.0


func record(main: Main) -> void:
	Kit.preset("Level 2.3", 1, Kit.PLACED_1)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 1, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
