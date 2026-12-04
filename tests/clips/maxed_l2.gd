extends RefCounted
## Level 2 (Pairs) with every node owned and the whole layout placed (Kit.PLACED_2), from the launch on. The right
## half of a side-by-side with fresh_l2.gd: the same seed and layout on a save that has just arrived.

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 10.0
var size := Vector2i(1920, 1080)
var start := 2  # the round's seed, shared with fresh_l2.gd
var longest := 10.0


func record(main: Main) -> void:
	Kit.maxed(2, Kit.PLACED_2)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 2, start)
	await kit.play(roundi(longest * 120))
