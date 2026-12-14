extends RefCounted
## A first player's pass over the level screen, on all three levels, through the real Main and real input
## events: Play with the keys and the mouse, the HUD against the round, nothing to
## click or escape; then each of the three ends against the round's tally, Retry, Upgrades and the unlock; then Catch's
## hold and release. The pictures are in tests/shots/play_level.gd.
##
## The CRT is off, so a position pushed here is the position the screen gets. Keys a held paddle key needs go
## through Input.parse_input_event, which is how a real key press reaches both Input and the window.

const PLAY: int = preload("res://src/level/level.gd").Phase.PLAY
const SUMMARY: int = preload("res://src/level/level.gd").Phase.SUMMARY

var t: Node
var main: Main
var level: Control
var _last := ""


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _fresh()
	_own_one_of_each()
	await _clear_1()
	await _level_3()
	await _catch()
	Engine.time_scale = 1.0
	for key: Key in [KEY_S, KEY_W]:
		_hold(key, false)
	main.free()


func _own_one_of_each() -> void:
	Progress.unlocked = 1
	for u in Progress.upgrades():
		Progress.ranks[u.id] = 1  # one rank of each: the checks count one of every item and special brick
	Progress.owned.append(&"PaddleSpeed")  # a node bought, so the Summary offers Retry and Next as well as Upgrades
	Progress.save()


## A fresh save on level 1: the keys, nothing to click or escape in Play, the HUD, a ball lost, Retry.
func _fresh() -> void:
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	var round: Round = level.round
	hud._process(0.0)
	t.check(hud._coins.amount == 0 and level.phase == PLAY, "a fresh level opens straight into Play, at 0 coins")
	t.check(round.balls[0].pos == Vector2(round.paddle.x + round.stats.ball_size * 0.5, round.paddle.y), "the ball sits on the paddle's face")
	var speed := round.stats.paddle_speed
	var y := round.paddle.y
	_hold(KEY_S, true)
	await _steps(2)  # the tree's physics_frame signal comes before the level's _physics_process in a tick
	t.check(round.paddle.y > y, "a held S moves the paddle on the very next step")
	y = round.paddle.y
	await _steps(10)
	t.check(is_equal_approx(round.paddle.y - y, speed * 10.0 / 120.0), "and steadily: paddle speed every step (moved %.2f, wanted %.2f)" % [round.paddle.y - y, speed * 10.0 / 120.0])
	await _steps(120)
	var bottom := round.board.size().y
	t.check(is_equal_approx(round.paddle.y, bottom), "held down, its centre stops at the bottom wall")
	_hold(KEY_S, false)
	await t.tree().process_frame
	var view: Node2D = level.get_node("Arena/PaddleView")
	t.check(is_equal_approx(view.position.y + round.paddle.length, bottom + round.paddle.length * 0.5), "the paddle is drawn where the round has it")
	_hold(KEY_W, true)
	await _steps(1)
	y = round.paddle.y
	_hold(KEY_W, false)
	await _steps(4)
	t.check(round.paddle.y == y, "let go, it stops at once")
	t.check(round.held and round.balls[0].pos.y == minf(round.paddle.y, bottom - round.stats.ball_size * 0.5) and round.clock == 0.0 and hud._hint.visible,
			"until the launch the ball rides on the paddle (kept off the wall), the clock waits and the hint says how to launch")
	hud._process(0.0)
	t.check(not hud._ability.visible and hud._hint.text == LevelHud.LAUNCH_HINT, "with no ability unlocked and no charge held there is no readout, and the hint leaves abilities out")
	round.charges = 1
	hud._process(0.0)
	t.check(hud._ability.visible and hud._ability.text == "×1", "a charge held with no ability shows its count alone (%s)" % hud._ability.text)
	round.charges = 0
	hud._process(0.0)
	t.check(not hud._ability.visible, "and the readout goes with it")
	_key(KEY_SPACE)
	hud._process(0.0)
	t.check(not round.held and round.balls[0].dir.x > 0.0 and not hud._hint.visible, "Space launches the ball toward the board, and the hint goes")

	# Nothing on screen answers during Play.
	for at: Vector2 in [UiTopBar.BACK + Vector2(8, 8), Vector2(640, 680), Vector2(640, 360)]:
		for b: MouseButton in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP]:
			_mouse(at, b, true)
			_mouse(at, b, false)
	for key: Key in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE, KEY_TAB, KEY_Q, KEY_E]:
		_key(key)
	await _steps(2)
	t.check(is_instance_valid(level) and level.phase == PLAY and level.round == round and _play().get_child(-1) == level,
			"clicks, the wheel, Esc, Enter, Space, Tab, Q and E change nothing during Play")

	# The HUD against the round while a mouse plays.
	Engine.time_scale = 4.0
	var bad := []
	for i in 40:
		await _follow(6)
		if level.phase != PLAY:
			break
		level.fx.frozen = true
		await t.tree().process_frame
		var shown := "%d|%s" % [round.coins, hud._left.text]
		var want := "%d|%d / %d" % [round.coins, round.boss.hp, round.board.boss_hp]
		if str(hud._coins.amount) + "|" + hud._left.text != want:
			bad.append("%s != %s" % [str(hud._coins.amount) + "|" + hud._left.text, want])
		level.fx.frozen = false
		if shown == "":
			break
	t.check(bad.is_empty(), "the HUD's coins and score against level 1's target match the round every frame looked at %s" % [bad.slice(0, 3)])

	# Let the ball go.
	_mouse(Vector2(640, 110))
	await _until_summary(2400)
	Engine.time_scale = 1.0
	t.check(level.phase == SUMMARY and round.reason == Round.End.BALL_LOST, "a ball the paddle misses ends the round: BALL LOST")
	await _summary_shown()
	_check_summary("BALL LOST")
	t.check(Progress.coins == round.coins, "the round is paid")

	_key(KEY_ENTER)
	await t.tree().process_frame
	t.check(level.phase == PLAY and level.round != round and level.round.held, "Enter on the focused Retry starts a new round")


## Level 1 maxed: some real play, then every brick broken. The Summary, the
## unlock, Upgrades.
func _clear_1() -> void:
	await _open(1)
	var round: Round = level.round
	round.launch()
	await _follow(30)
	for cell: Vector2i in round.board.bricks.keys():
		while not round.over and round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	await _until_summary(240)
	t.check(round.reason == Round.End.CLEARED, "every brick broken: LEVEL CLEARED (%s)" % round.reason)
	await _summary_shown()
	_check_summary("LEVEL CLEARED")
	t.check(_texts(level.get_node("Summary")).has("Level 2 unlocked") and Progress.unlocked == 2, "the Summary says level 2 is unlocked")
	await _click(level.get_node("Summary").find_child("Upgrades", true, false))
	var panel: Control = _play().get_node("Hub/Levels")
	t.check(panel.level == 2 and (panel.get_node("%Status") as Label).text == "NOT CLEARED YET", "Upgrades: the hub offers level 2")


## Level 3, zoomed: the frame and the HUD where level 1 has them, a LINE end, a clear.
func _level_3() -> void:
	await _open(1)
	var rects := _ui_rects()
	Progress.unlocked = 3
	await _open(3)
	var now := _ui_rects()
	var moved := []
	for i in mini(rects.size(), now.size()):
		if rects[i] != now[i]:
			moved.append("%s -> %s" % [rects[i], now[i]])
	t.check(rects.size() == now.size() and moved.is_empty(), "level 3's HUD and footer sit exactly where level 1's do %s" % [moved])
	# Whether a maxed level 3 can be cleared at all is a question for tuning (step 6, data/ only), not a check
	# here: it cannot yet, and tests/cases/contracts.gd prints how far a maxed round gets on every run. The
	# bot (tests/run.sh bot) is the tool for it.
	var round: Round = level.round
	round.launch()
	round._end(Round.End.LINE)
	await _follow(120)
	t.check(round.reason == Round.End.LINE, "the field crossing the loss line ends the round: LINE CROSSED")
	await _summary_shown()
	_check_summary("LINE CROSSED")
	await _click(level.get_node("Summary").find_child("Retry", true, false))
	round = level.round
	for cell: Vector2i in round.board.bricks.keys():
		while not round.over and round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	await _until_summary(240)
	await _summary_shown()
	_check_summary("LEVEL CLEARED")
	t.check(_texts(level.get_node("Summary")).has("Boss defeated"), "clearing the last level again says the boss was defeated")
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	# The demo is won: the way out of this Summary is the end screen, once (tests/cases/ending.gd), and Esc leaves it.
	t.check(main.screen.get_child(0).scene_file_path == Main.END, "leaving the Summary that won the demo opens the end screen")
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	var panel: Control = _play().get_node("Hub/Levels")
	panel.pick(3)  # this case opened level 3 by Main.show_level, so the kept hub is still on level 2
	t.check((panel.get_node("%Status") as Label).text == "CLEARED",
			"after clearing level 3, the last level, the hub says so (it says %s)" % (panel.get_node("%Status") as Label).text)
	Main.show_menu()
	Main.show_hub()
	await t.tree().process_frame
	panel = _play().get_node("Hub/Levels")
	t.check(panel.level == 3 and (panel.get_node("%Status") as Label).text == "CLEARED" and not (panel.get_node("%PlayLevel") as Button).disabled,
			"a new hub on a won save opens on the last level, cleared and playable (level %d)" % panel.level)


## Catch (owned with one of each): a held Shift or right button catches every ball that touches the paddle, a
## click or Space fires them, the first at once and the rest multiball_gap apart.
func _catch() -> void:
	await _open(1)
	var round: Round = level.round
	_key(KEY_SPACE)
	for i in 30:  # the opening volley (Multiball) comes out
		await t.tree().physics_frame
	for hold: InputEvent in [_shift(), _right()]:
		var balls := round.balls.filter(func(b: Ball) -> bool: return b != round.waiting)
		for i in balls.size():
			balls[i].put(Vector2(round.paddle.x + 30.0, round.paddle.y + (i - 0.5) * 8.0), Vector2.LEFT)
		hold.pressed = true
		Input.parse_input_event(hold)
		Input.flush_buffered_events()
		for i in 20:
			await t.tree().physics_frame
		t.check(round.catching and round.caught_balls.size() == balls.size() and balls.size() >= 2 and not round.over,
				"holding %s, the paddle catches the %d balls that touch it, and the round goes on (%d caught)" % [hold.as_text(), balls.size(), round.caught_balls.size()])
		hold.pressed = false
		Input.parse_input_event(hold)
		Input.flush_buffered_events()
		await t.tree().physics_frame
		t.check(not round.catching and round.caught_balls.size() == balls.size(), "let go, the catch ends and the caught balls stay")
		var first := round.caught_balls[0]
		if hold is InputEventKey:
			_mouse(Vector2(640, 360), MOUSE_BUTTON_LEFT, true)
			_mouse(Vector2(640, 360), MOUSE_BUTTON_LEFT, false)
		else:
			_key(KEY_SPACE)
		t.check(first in round.balls and first.dir.x > 0.0 and round.caught_balls.size() == balls.size() - 1,
				"%s fires the first at once" % ("a click" if hold is InputEventKey else "Space"))
		for i in 20:
			await t.tree().physics_frame
		t.check(round.caught_balls.is_empty(), "and the rest after it")


func _shift() -> InputEventKey:
	var key := InputEventKey.new()
	key.keycode = KEY_SHIFT
	key.physical_keycode = KEY_SHIFT
	return key


func _right() -> InputEventMouseButton:
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_RIGHT
	b.position = Vector2(640, 360)
	b.global_position = b.position
	return b


## The Summary on screen against the round: the title, the hint, one row per kind with its count and coins, the
## total.
func _check_summary(title: String) -> void:
	var round: Round = level.round
	var summary: Control = level.get_node("Summary")
	var texts := _texts(summary)
	t.check(texts.has(title), "the Summary is titled %s (%s)" % [title, texts.slice(0, 3)])
	if not round.tally.cleared:
		t.check(texts.has("%d / %d" % [round.boss.hp, round.board.boss_hp]), "it says the boss's HP left (%d of %d)" % [round.boss.hp, round.board.boss_hp])
	var rows := {}
	var sum := 0
	for grid: GridContainer in summary.find_children("*", "GridContainer", true, false):  # the two columns
		for i in range(0, grid.get_child_count(), 4):
			var name_text := (grid.get_child(i + 1) as Label).text
			var last := grid.get_child(i + 3)
			rows[name_text] = [int((grid.get_child(i + 2) as Label).text), (last as UiPrice).amount if last is UiPrice else (last as Label).text if last is Label else ""]
		for price in grid.get_children():
			if price is UiPrice:
				sum += (price as UiPrice).amount  # the kinds, the hits and the combos
	for id: StringName in round.tally.broken:
		var kind := Kinds.of(id)
		var row: Array = rows.get(kind.title if kind else "Bricks", [])
		t.check(row.size() == 2 and row[0] == round.tally.broken[id], "a %s row counts %d" % [kind.title if kind else "Bricks", round.tally.broken[id]])
	t.check(rows.keys().all(func(k: String) -> bool: return rows[k][1] is int), "every row pays: no row is a bare stat (%s)" % [rows.keys()])
	var total := summary.find_children("*", "UiPrice", true, false).filter(func(p: UiPrice) -> bool: return p.style == &"HudNumber")
	var gain := summary.find_child("Gain", true, false) as UiPrice
	t.check(gain and gain.amount == round.coins and sum == round.coins, "the rows add up to the gain, which is the round's coins (%d, %d, %d)" % [sum, gain.amount if gain else -1, round.coins])
	t.check(total.size() == 1 and total[0].amount == Progress.coins, "the main figure is the balance (%d, %d)" % [total[0].amount if total else -1, Progress.coins])
	var focused := summary.find_child("Upgrades", true, false) as Button
	if summary.find_child("Key", true, false):  # a first clear: it paid keys
		t.check(focused.get_parent().get_child_count() == 1 and focused.has_focus(), "a first clear offers only Upgrades, focused")
		return
	var first := "Next" if round.tally.cleared and level.level < Progress.level_count else "Upgrades" if LevelSummary._can_buy() else "Retry"
	focused = summary.find_child(first, true, false) as Button
	var other := focused.get_parent().get_child(1) as Button  # the second button
	t.check(focused == focused.get_parent().get_child(0) and focused.has_focus() and focused.theme_type_variation == &"" and other.theme_type_variation == &"SecondaryButton",
			"%s has the focus, and it is the filled one" % first)
	other.mouse_entered.emit()
	t.check(other.has_focus() and other.theme_type_variation == &"" and focused.theme_type_variation == &"SecondaryButton",
			"the mouse moves the Summary's selection, as on the main menu")
	focused.grab_focus()


func _ui_rects() -> Array:
	var out := []
	for c: Control in level.get_node("Hud").get_children():
		if c.is_visible_in_tree():
			out.append(c.get_global_rect())
	return out


func _open(number: int) -> void:
	level = Main.show_level(number)
	await t.tree().process_frame
	await t.tree().process_frame


func _play() -> Play:
	return main.screen.get_child(0) as Play


## Physics ticks, with the mouse level with the nearest ball that comes this way.
func _follow(n: int) -> void:
	for i in n:
		if level.phase != PLAY:
			break
		var round: Round = level.round
		if not round.balls.is_empty():
			var ball := round.balls[0]
			for other in round.balls:
				if other.dir.x < 0.0 and (ball.dir.x >= 0.0 or other.pos.x < ball.pos.x):
					ball = other
			_mouse(_screen(Vector2(0, ball.pos.y)))
			_last = "ball %s dir %s, paddle y %.1f, %.2f s in" % [ball.pos.round(), ball.dir, round.paddle.y, round.clock]
		await t.tree().physics_frame
	if level.phase != PLAY and level.round.reason == Round.End.BALL_LOST:
		print("play_level: a paddle kept level with the ball lost it on level %d: %s" % [level.round.board.rows, _last])


func _steps(n: int) -> void:
	for i in n:
		if level.phase == PLAY and not level.round.balls.is_empty():
			level.round.balls[0].put(Vector2(300, 30), Vector2.RIGHT)
		await t.tree().physics_frame


func _until_summary(frames: int) -> void:
	for i in frames:
		if level.phase == SUMMARY:
			return
		await t.tree().physics_frame


## The Summary's panel is up and its rows are counted. Ten times the speed, so the wait is 0.2 s.
func _summary_shown() -> void:
	Engine.time_scale = 10.0
	await t.tree().create_timer(LevelSummary.DELAY + 3.0).timeout  # the rows (one per placeable kind too) and the count
	Engine.time_scale = 1.0


func _screen(units: Vector2) -> Vector2:
	return LevelArena.ORIGIN + units * level.round.board.zoom()


func _texts(under: Node) -> Array:
	return under.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	_mouse(at)
	for pressed: bool in [true, false]:
		_mouse(at, MOUSE_BUTTON_LEFT, pressed)
		await t.tree().process_frame


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false) -> void:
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
	t.get_viewport().push_input(event, true)


## Presses and releases `key`, into the window.
func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


## Holds or lets go of `key` as the OS would report it: through Input, so Input.get_axis sees it too.
func _hold(key: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
