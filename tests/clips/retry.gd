extends RefCounted
## Retry: level 1 (the Admin preset "Level 1.2": a Booster owned, none placed) runs out of time short of its
## target, the Summary counts up, Retry goes back to Setup, a Booster is dragged from the tray onto the board, and
## the next attempt beats the first and clears. The rounds are played by the bot (tests/clips/_kit.gd); the clicks
## and the drag are mouse events, as a player's. Round 2 is cut once, from its opening to just before it clears.

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 14.0
var size := Vector2i(1920, 1080)
var first := 6  # round 1's seed: time runs out at 26 of the 40 points
var lead := 2.0  # seconds of round 1 before its time runs out
var summary := 2.6  # seconds the Summary is watched before Retry
var drop := Vector2(300, 190)  # where the Booster goes, in round units
var tries := 40  # seeds tried for round 2, which is played from the first that clears soonest
var opening := 2.0  # seconds of round 2 before the cut
var close := 2.0  # seconds of round 2 after the cut, up to the clear
var after := 1.5  # seconds after the clear


func record(main: Main) -> void:
	Kit.preset("Level 1.2", 1, [], 0)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 1, first)
	var stats: Balance = kit.level.get("_stats")
	var end := kit.find(60 * 120, func(r: Round) -> bool: return r.over)
	kit.skip(end - roundi(lead * 120))
	await kit.play(roundi(lead * 120) + 10)
	var beat := Coins.points(kit.round.tally, stats)
	await kit.wait(summary)

	var retry: Button = kit.level.find_child("Retry", true, false)
	await _click(main, retry.get_global_rect().get_center())
	await kit.wait(0.5)

	var slot: Control = kit.level.get_node("SetupUi").get("_slots")[0]
	var from := slot.get_global_rect().get_center()
	var to: Vector2 = LevelArena.ORIGIN + drop * kit.round.board.zoom()
	_mouse(main, from)
	_mouse(main, from, MOUSE_BUTTON_LEFT, true)
	for i in 30:
		await main.get_tree().process_frame
		_mouse(main, from.lerp(to, ease((i + 1) / 30.0, -2.0)))
	_mouse(main, to, MOUSE_BUTTON_LEFT, false)
	await kit.wait(0.6)

	# The next attempt clears with the Booster where it went: the seed that clears soonest of the first `tries`.
	var best := [-1, 1 << 30]
	for s in tries:
		kit.level.set("_seed", s)
		var at := kit.find(30 * 120, func(r: Round) -> bool: return Coins.points(r.tally, stats) >= maxi(beat + 1, kit.round.target))
		if at > 0 and at < best[1]:
			best = [s, at]
	if best[0] < 0:
		push_error("retry: no seed of %d clears with the Booster at %s" % [tries, drop])
		return
	print("retry: round 1 scored %d; round 2 seed %d clears at %.2f s" % [beat, best[0], best[1] / 120.0])
	kit.begin(best[0])
	await kit.play(roundi(opening * 120))
	kit.skip(maxi(0, best[1] - roundi(close * 120) - roundi(kit.round.clock * 120)))
	await kit.play(roundi((close + after) * 120))


func _click(main: Main, at: Vector2) -> void:
	_mouse(main, at)
	await main.get_tree().process_frame
	_mouse(main, at, MOUSE_BUTTON_LEFT, true)
	await main.get_tree().process_frame
	_mouse(main, at, MOUSE_BUTTON_LEFT, false)


## As tests/shots/play_level.gd's: one mouse event into the game's view.
func _mouse(main: Main, at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false) -> void:
	var event: InputEventMouse
	if button == MOUSE_BUTTON_NONE:
		event = InputEventMouseMotion.new()
	else:
		var click := InputEventMouseButton.new()
		click.button_index = button
		click.pressed = pressed
		event = click
	event.position = at
	event.global_position = at
	main.view.push_input(event, true)
