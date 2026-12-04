extends RefCounted
## Level 2 (Pairs) on arrival, the nodes the Admin preset "Level 2.1" owns, from the launch on: one ball, a Black
## Hole and a Booster. The left half of a side-by-side with maxed_l2.gd, which plays the same seed and the same
## layout (Kit.PLACED_2, as much of it as each save can place) with every node owned.

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 10.0
var size := Vector2i(1920, 1080)
var start := 2  # the round's seed, shared with maxed_l2.gd
var longest := 10.0


func record(main: Main) -> void:
	Kit.preset("Level 2.1", 2, Kit.PLACED_2)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 2, start)
	await kit.play(roundi(longest * 120))
