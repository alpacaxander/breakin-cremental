extends RefCounted
## The store page's first clip (docs/demo-release.md, items 17 and 27): level 3 with every upgrade owned and every
## item placed (tests/shots/store.gd, PLACED_3), played by the balance bot's good player through the mouse for
## `longest` seconds, or until the round ends and `after` seconds more, for its last cash-out and the Summary.

const Store := preload("res://tests/shots/store.gd")

var seconds := 16.0
var size := Vector2i(1920, 1080)
var longest := 13.0
var after := 2.5
var start := 7  # the round's seed


func record(main: Main) -> void:
	Progress.coins = 99999
	Progress.unlocked = Levels.count() + 1
	HubWeb.own_first(1 << 16)  # every node
	Progress.layouts[3] = Store.PLACED_3
	var level := Main.show_level(3)
	level.call("start", start)
	var round: Round = level.get("round")
	round.launch()
	Store.play(main, level, round)
	var steps := 0
	while not round.over and steps < longest * Engine.physics_ticks_per_second:
		await main.get_tree().physics_frame
		steps += 1
	print("played %.2f s, round over: %s" % [steps / float(Engine.physics_ticks_per_second), round.over])
	if round.over:
		await main.get_tree().create_timer(after).timeout
