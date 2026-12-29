extends RefCounted
## Hints (src/autoload/hints.gd): the table's rules on a table of test rows, the seen counts through the save, a
## pulse that starts and stops; then O1, O5 and O16 on the real level screen, with input events. The picture is in
## tests/shots/hints.gd.

var t: Node
var level: Control


func run(p_t: Node) -> void:
	t = p_t
	var real := Hints.rows
	await _table()
	Hints.rows = real
	_old_save()
	Settings.crt = false
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _o1_o5()
	await _o16()
	await _leave()
	main.free()


func _table() -> void:
	var box := Control.new()
	box.name = "HintsTestBox"
	box.size = Vector2(40, 20)
	t.add_child(box)
	Hints.rows = [
		{"id": &"first", "on": &"a", "at": &"p", "text": "A {n} {later}", "until": &"b", "times": 2,
				"when": func(c: Dictionary) -> bool: return c.n > 0},
		{"id": &"second", "on": &"a", "at": &"p", "text": "second"},
		{"id": &"pulse", "on": &"a", "at": &"q", "pulse": ["HintsTest*"], "times": 9},
	]
	var heard: Array[StringName] = []
	var listen := func(place: StringName) -> void: heard.append(place)
	Hints.changed.connect(listen)

	Hints.moment(&"a", {n = 0})
	t.check(Hints.showing(&"p") == &"second", "a row whose condition fails is skipped; the next one for the place shows")
	Hints.moment(&"a", {n = 1})
	t.check(Hints.text(&"p") == "A 1 {later}", "on its moment a row shows, with ctx filled in and a placeholder ctx lacks left for the place (%s)" % Hints.text(&"p"))
	t.check(Hints.seen(&"first") == 1 and Hints.seen(&"second") == 1, "one at a time per place: the second row waits")
	t.check(heard.has(&"p") and heard.has(&"q"), "changed names each place that was decided")
	Hints.moment(&"z")
	t.check(Hints.showing(&"p") == &"first", "a moment no row is on leaves the place alone")
	Hints.moment(&"a", {n = 1})
	Hints.moment(&"a", {n = 1})
	t.check(Hints.seen(&"first") == 2 and Hints.showing(&"p") == &"", "a row shows `times` times, and then the place is empty (second has had its one)")

	Progress.hints.erase(&"first")
	Hints.moment(&"a", {n = 1})
	t.check(box.has_meta(&"swell"), "a row's pulse swells the matching controls while it shows")
	heard.clear()
	Hints.moment(&"b")
	t.check(Hints.showing(&"p") == &"" and Hints.seen(&"first") == 2 and heard == [&"p"], "its `until` retires a showing row for good")
	Hints.moment(&"a", {n = 1})
	t.check(Hints.showing(&"p") == &"" and Hints.showing(&"q") == &"pulse", "a retired row does not come back")

	var scale := box.scale
	Hints.rows[2].times = 0
	Hints.moment(&"a", {n = 1})
	t.check(not box.has_meta(&"swell") and box.scale == scale and Hints.showing(&"q") == &"", "when the place is decided again the pulse stops and the control is at rest")

	Progress.use(Progress.path)
	t.check(Hints.seen(&"first") == 2 and Hints.seen(&"second") == 1 and Hints.seen(&"pulse") == 6, "seen counts survive a save and reload")
	Progress.reset()
	t.check(Hints.seen(&"first") == 0, "a reset brings them back")
	Progress.save()
	Hints.changed.disconnect(listen)
	box.free()


## A save from before hints has none seen, and loads without a complaint.
func _old_save() -> void:
	var f := FileAccess.open(Progress.path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 2, "coins": 5, "unlocked": 1}))
	f.close()
	Progress.use(Progress.path)
	t.check(Progress.coins == 5 and Progress.hints.is_empty(), "a save with no hints field reads as nothing seen")


## A fresh save on level 1: O1 as the first round waits, then O5's launch line for three rounds, gone after a click.
func _o1_o5() -> void:
	Progress.use(Progress.path)
	Progress.reset()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	t.check(hud._lead.visible and hud._lead.text == "Defeat the boss to clear the level", "O1: level 1's first round says what clears it (%s)" % hud._lead.text)
	t.check(hud._hint.text == LevelHud.LAUNCH_HINT and hud._hint.max_lines_visible == 1 and hud._hint.lines_skipped == 0,
			"under it, the screen's own first line in secondary text")
	_key(KEY_SPACE)
	await t.tree().process_frame
	t.check(not hud._lead.visible and Hints.seen(&"launch") == 0, "Space launches; the line goes with the ball, and O1 took the launch line's place")
	for i in 3:
		level._retry()
		t.check(hud._lead.visible and hud._lead.text == LevelHud.LAUNCH_HINT.get_slice("\n", 0) and hud._hint.lines_skipped == 1,
				"O5: with the ball waiting, the launch line is in primary text over the paddle line, round %d" % (i + 2))
		_key(KEY_SPACE)
	level._retry()
	t.check(not hud._lead.visible and hud._hint.max_lines_visible == -1 and Hints.seen(&"launch") == 3, "and not a fourth time: the screen's own two lines")
	_key(KEY_SPACE)

	Progress.hints.erase(&"launch")
	level._retry()
	t.check(hud._lead.visible, "a new save's launch line")
	_click(Vector2(640, 400))
	t.check(Hints.seen(&"launch") == 3 and Hints.showing(&"hud") == &"", "goes for good after one click launch")
	level._retry()
	t.check(not hud._lead.visible, "and the next round has none")


## O16: a ball come back to the paddle mid-round. The first one says to launch it at once, every later one once it
## has waited UNFIRED s unfired, and the hint goes as the ball is fired. The test steps the screen's wait by hand.
func _o16() -> void:
	Progress.reset()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	_fire()
	_back()
	t.check(hud._lead.visible and hud._lead.text == "Click to launch the ball" and not hud._hint.visible,
			"O16: the first ball come back says to launch it, at once and alone (%s)" % hud._lead.text)
	hud._combos = true
	hud._waiting()
	t.check(not hud._times.visible, "a running combo gives way to it")
	_fire()
	t.check(not hud._lead.visible and hud._times.visible and Hints.showing(&"hud") == &"", "it goes as the ball is fired, and the combo is back")
	_back()
	level._come_back(level.UNFIRED - 0.1)
	t.check(not hud._lead.visible, "a later one shows nothing at first")
	level._come_back(0.2)
	t.check(hud._lead.visible and Hints.showing(&"hud") == &"fire_again", "but once it has waited %s s unfired" % level.UNFIRED)
	_fire()
	t.check(not hud._lead.visible, "and goes as it is fired")
	_back()
	level._come_back(level.UNFIRED - 1.0)
	_fire()
	level._come_back(2.0)
	t.check(not hud._lead.visible and Hints.seen(&"fire_again") == 1, "one fired sooner shows nothing")
	_back()
	level._come_back(level.UNFIRED)
	t.check(hud._lead.visible and Hints.seen(&"fire") == 1 and Hints.seen(&"fire_again") == 2, "and it comes back every time after")
	_fire()


## A ball comes back to the paddle, and the screen sees it, with the round held still.
func _back() -> void:
	level.paused = true
	level.round._respawn_ball()
	level._come_back(0.0)


## Space fires the waiting ball.
func _fire() -> void:
	level.paused = false
	_key(KEY_SPACE)
	level.paused = true


## A place keeps its ctx while its hint shows, past the level screen: it must not keep the round.
func _leave() -> void:
	Progress.reset()
	Progress.save()
	await _open(1)
	var round: WeakRef = weakref(level.round)
	Main.show_hub()
	level = null
	for i in 3:
		await t.tree().process_frame
	t.check(Hints.showing(&"hud") == &"target" and round.get_ref() == null, "leaving a round while its hint shows frees the round")


func _open(number: int) -> void:
	level = Main.show_level(number)
	await t.tree().process_frame
	await t.tree().process_frame


func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


func _click(at: Vector2) -> void:
	for down: bool in [true, false]:
		_mouse(at, MOUSE_BUTTON_LEFT, down)


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false) -> void:
	var event: InputEventMouse
	if button == MOUSE_BUTTON_NONE:
		event = InputEventMouseMotion.new()
	else:
		var b := InputEventMouseButton.new()
		b.button_index = button
		b.pressed = pressed
		event = b
	event.position = at
	event.global_position = at
	t.get_viewport().push_input(event, true)
