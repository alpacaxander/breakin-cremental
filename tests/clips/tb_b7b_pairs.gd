extends RefCounted
## Trailer beat 7, version b (the tour): level 2, Pairs, from the launch, on the nodes the Admin preset `preset`
## owns with Kit.PLACED_2 as far as it fits. A lighter save than level_pairs.gd, so the combo's milestone text and
## the chain lightning hold off long enough to show the rows of pairs whole while a few balls work into them.

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 8.0
var size := Vector2i(1920, 1080)
var start := 3  # the round's seed
var preset := "Level 2.3"


func record(main: Main) -> void:
	Kit.preset(preset, 2, Kit.PLACED_2)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 2, start)
	await kit.play(roundi(seconds * 120))
