extends RefCounted
## Cold open: level 3 late in the demo, every node owned and every item placed (tests/shots/store.gd, PLACED_3),
## joined `skip` seconds into the round, when the Splitters, Wormholes and Black Holes have filled the board with
## balls, and played by the bot (tests/clips/_kit.gd) for up to `longest` seconds.

const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 10.0
var size := Vector2i(1920, 1080)
var start := 5  # the round's seed
var skip := 4.0
var longest := 10.0


func record(main: Main) -> void:
	Kit.maxed(3, Store.PLACED_3)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 3, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
