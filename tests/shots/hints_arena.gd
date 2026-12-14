extends RefCounted
## The arena's hints (Fx.hint) on a fresh save with Zap owned: O6's "CATCH IT" riding over the first drop, O7's
## "CLICK TO FIRE ZAP" by the power queue behind the paddle, both again on level 3's 80% zoom (the label keeps its pixel size),
## the drop's label under it by the top wall, and O11, the pause panel's line under its buttons (with O7 still up).
## The checks are in tests/cases/hints_arena.gd.


func shots() -> Array[Dictionary]:
	return [
		{"name": "o6_catch", "setup": func(main: Main) -> void: await _drop(main, 1, Vector2i(40, 6))},
		{"name": "o6_catch_top", "setup": func(main: Main) -> void: await _drop(main, 1, Vector2i(40, 0))},
		{"name": "o7_fire", "setup": func(main: Main) -> void: await _charge(main, 1)},
		{"name": "o6_catch_level3", "setup": func(main: Main) -> void: await _drop(main, 3, Vector2i(70, 9))},
		{"name": "o7_fire_level3", "setup": func(main: Main) -> void: await _charge(main, 3)},
		{"name": "o11_paused", "setup": func(main: Main) -> void: (await _charge(main, 1)).call("pause", true)},
	]


## Level `number` in Play with Zap owned and the first ball launched a moment ago.
func _play(main: Main, number: int) -> Control:
	Progress.ranks[&"zap"] = 1
	var level := Main.show_level(number)
	await main.get_tree().process_frame
	level.start(7)
	(level.get("round") as Round).launch()
	for i in 20:
		await main.get_tree().physics_frame
	return level


func _drop(main: Main, number: int, cell: Vector2i) -> void:
	(await _play(main, number)).get("round").drop(cell, &"zap")


## The first power caught and queued behind the paddle.
func _charge(main: Main, number: int) -> Control:
	var level := await _play(main, number)
	var round: Round = level.get("round")
	var drop := round.drop(Vector2i(0, 0), &"zap")
	for i in 90:
		drop.pos.y = round.paddle.y  # the paddle chases the mouse: keep the drop in its way
		await main.get_tree().physics_frame
		if Hints.showing(&"arena") == &"fire":
			break
	return level
