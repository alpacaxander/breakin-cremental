extends RefCounted
## Level 2, Pairs, moving: its rows of brick pairs slide every few seconds. The nodes the Admin preset "Level 3.2"
## owns with Kit.PLACED_2 as far as it fits, joined `skip` seconds in and played by the bot (tests/clips/_kit.gd).

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 9.0
var size := Vector2i(1920, 1080)
var start := 3  # the round's seed
var skip := 2.0  # the rows slide at 3, 5, 8 and 10 s; by 20 s the board is mostly broken
var longest := 9.0


func record(main: Main) -> void:
	Kit.preset("Level 3.2", 2, Kit.PLACED_2)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 2, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
