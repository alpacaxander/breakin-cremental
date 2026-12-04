extends RefCounted
## A Gold Brick breaking (its gold ring and sparks; it is worth 20 points to the combo, not 1) and, a few seconds
## on, the combo it fed cashing out into the coins. Level 3 on arrival (the Admin preset "Level 3.1"), where few
## enough balls fly that one brick can be followed: Checkerboard paints 25 gold. Joined `skip` seconds into the
## round and played by the bot (tests/clips/_kit.gd).

const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 6.5
var size := Vector2i(1920, 1080)
# ponytail: the moments are read off this seed by hand (gold breaks at 2.61 s and 2.73 s, the ×4 combo cashes out
# at 5.58 s); a change to the rules moves them, so re-scan seeds then.
var start := 5
var skip := 1.3
var longest := 6.5


func record(main: Main) -> void:
	Kit.preset("Level 3.1", 3, Store.PLACED_3)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 3, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
