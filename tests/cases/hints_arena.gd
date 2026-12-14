extends RefCounted
## The arena's hints on the real level screen: O6's "CATCH IT" over a drop (missed, two at once, caught), O7's
## "CLICK TO FIRE ZAP" by the power queue (knocked down by a new drop, fired, after a round left from the pause
## panel), the label inside the walls on level 3's zoom, and O11's line on the pause panel. The
## pictures are in tests/shots/hints_arena.gd.

var t: Node
var level: Control
var fx: Fx


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _catch()
	await _fire()
	await _zoomed()
	main.free()


## O6 on level 1, with no power owned and so no power brick: the only drops are the test's.
func _catch() -> void:
	await _play(1, [])
	var round: Round = level.round
	var drop := round.drop(Vector2i(40, 6), &"zap")
	var label := fx.hint()
	t.check(label and label[0] == "CATCH IT" and Hints.seen(&"catch") == 1, "O6: the first drop has the label (%s)" % [label])
	var box := _px(drop.rect())
	t.check(label and label[1].y < box.position.y and absf(label[1].x + _width(label[0]) * 0.5 - box.get_center().x) < 1.0,
			"above the drop, centred on it")
	await _steps(10)
	t.check(fx.hint() and fx.hint()[1].x < label[1].x, "and travels with it")

	drop.pos = Vector2(40.0, 20.0)  # out of the paddle's way, near the top wall
	t.check(fx.hint()[1].y > _px(drop.rect()).end.y, "under it when the wall leaves no room above")
	await _until(func() -> bool: return round.drops.is_empty())
	t.check(fx.hint().is_empty() and round.queue.is_empty(), "a drop missed takes its label with it")
	var a := round.drop(Vector2i(20, 2), &"zap")
	var b := round.drop(Vector2i(44, 12), &"zap")
	label = fx.hint()
	t.check(label and absf(label[1].x + _width(label[0]) * 0.5 - _px(b.rect()).get_center().x) < 1.0 and Hints.seen(&"catch") == 3,
			"the next drop has it again; of two at once the later has it, and each counts a showing")
	a.pos = Vector2(40.0, round.paddle.y)  # the other one is caught
	await _until(func() -> bool: return not round.queue.is_empty())
	t.check(Hints.showing(&"arena") == &"fire" and Hints.seen(&"catch") == 3, "a catch retires O6, whichever drop it was")
	round.drops.clear()


## O7, going on from _catch: one power queued, caught while a ball is in play.
func _fire() -> void:
	var round: Round = level.round
	var label := fx.hint()
	t.check(label and label[0] == "CLICK TO FIRE ZAP" and Hints.seen(&"fire") == 1, "O7: the first power caught names it (%s)" % [label])
	var icon := _px(LevelArena.queue_slot(round, 0, round.paddle.y))
	t.check(label and label[1].x > round.paddle.x * round.board.zoom() and label[1].y < icon.position.y,
			"above the queue's icon behind the paddle, out from the paddle's face")
	round.drop(Vector2i(30, 4), &"blast")
	t.check(fx.hint().is_empty() and Hints.seen(&"fire") == 1, "a new drop takes the place, and O6, retired, does not come back: the arena is empty")
	round.drops[0].pos = Vector2(40.0, round.paddle.y)
	await _until(func() -> bool: return round.drops.is_empty())
	t.check(round.queue.size() == 2 and fx.hint() and fx.hint()[0] == "CLICK TO FIRE ZAP" and Hints.seen(&"fire") == 2,
			"the next catch brings it back, still naming the first power caught")
	var before := round.balls.size()
	_click(Vector2(640, 400))
	await _steps(1)
	t.check(round.balls.size() == before + 1 and round.balls.back().charge == &"zap" and Hints.seen(&"fire") == 3
			and Hints.showing(&"arena") == &"", "a click fires it and retires O7")
	await _steps(2)
	t.check(round.queue == ([&"blast"] as Array[StringName]) and fx.hint().is_empty(), "the power still queued has none")

	# A round left from the pause panel with the label up: it must not be retired by the next round's first launch.
	Progress.hints.erase(&"fire")
	round.drop(Vector2i(30, 4), &"zap").pos = Vector2(40.0, round.paddle.y)
	await _until(func() -> bool: return Hints.showing(&"arena") == &"fire")
	level.pause(true)
	t.check(fx.hint() and fx.hint()[0] == "CLICK TO FIRE BLAST", "paused, the label stays, naming the queue's first")
	var unpaid: Label = level.get_node("Pause").find_child("Unpaid", true, false)
	var retry: Control = level.get_node("Pause").find_child("Retry", true, false)
	await t.tree().process_frame  # the panel lays out
	t.check(unpaid and unpaid.is_visible_in_tree() and unpaid.text.contains("nothing paid") and unpaid.theme_type_variation == &"Hint"
			and unpaid.get_global_rect().position.y >= retry.get_global_rect().end.y and unpaid.mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"O11: the pause panel says, under its buttons, that leaving pays nothing")
	level._retry()
	level.start(7)
	t.check(Hints.showing(&"arena") == &"" and fx.hint().is_empty(), "the next round starts with the arena clear")
	_key(KEY_SPACE)
	t.check(Hints.seen(&"fire") == 1, "and its launch does not retire O7")


## Level 3 at 80%: the label keeps its pixel size and stays inside the walls, by the back wall and over the paddle
## at the top.
func _zoomed() -> void:
	Progress.reset()
	await _play(3, [])
	var round: Round = level.round
	var field := _px(round.board.field())
	var drop := round.drop(Vector2i(round.board.cols - 1, 0), &"zap")
	var label := fx.hint()
	t.check(label and label[1].x + _width(label[0]) <= field.end.x and label[1].y > _px(drop.rect()).end.y,
			"by the back wall in the top row, the label is inside the walls and under the drop")
	t.check(is_equal_approx(fx._text.scale.x, 1.0 / round.board.zoom()), "drawn in screen pixels, not zoomed with the board")
	round.paddle.y = 0.0
	drop.pos = Vector2(10.0, 10.0)
	await _until(func() -> bool: return Hints.showing(&"arena") == &"fire")
	label = fx.hint()
	t.check(label and label[1].y - Fx.POP_TALL >= field.position.y and label[1].x + _width(label[0]) <= field.end.x,
			"with the paddle at the top the queue's label is inside the walls too")


func _play(number: int, owned: Array) -> void:
	for id: StringName in owned:
		Progress.ranks[id] = 1
	level = Main.show_level(number)
	await t.tree().process_frame
	fx = level.fx
	level.start(7)
	_key(KEY_SPACE)


## Steps the round `n` times with its first ball kept in play, far from the paddle.
func _steps(n: int) -> void:
	for i in n:
		if not level.round.balls.is_empty() and level.round.balls[0] != level.round.waiting:
			level.round.balls[0].put(Vector2(500, 30), Vector2.RIGHT)
		await t.tree().physics_frame


func _until(done: Callable) -> void:
	for i in 240:
		if done.call():
			return
		await _steps(1)


## A rect in round units in the pop-up layer's screen pixels.
func _px(r: Rect2) -> Rect2:
	var zoom: float = level.round.board.zoom()
	return Rect2(r.position * zoom, r.size * zoom)


func _width(text: String) -> float:
	return UiTheme.numbers().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.number_size(Fx.POP_SIZE)).x


func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


func _click(at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		t.get_viewport().push_input(event, true)
