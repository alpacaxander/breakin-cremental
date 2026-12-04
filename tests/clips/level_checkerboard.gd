extends RefCounted
## Level 3, Checkerboard, moving: its brick squares step in a stagger, one group every 0.4 s. The nodes the Admin
## preset "Level 3.2" owns with Store.PLACED_3 as far as it fits, joined `skip` seconds in and played by the bot
## (tests/clips/_kit.gd).

const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 8.0
var size := Vector2i(1920, 1080)
var start := 1  # the round's seed
var skip := 3.0
var longest := 8.0


func record(main: Main) -> void:
	Kit.preset("Level 3.2", 3, Store.PLACED_3)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 3, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
