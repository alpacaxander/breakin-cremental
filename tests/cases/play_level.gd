extends RefCounted
## A first player's pass over the level screen, on all three levels, through the real Main and real input
## events: placing every kind of item where it may and may not go, moving, removing and turning them, the count
## limit, leaving and coming back; then Play with the keys and the mouse, the HUD against the round, nothing to
## click or escape; then each of the three ends against the round's tally, Retry, Upgrades and the unlock; then Catch's
## hold and release. The pictures are in tests/shots/play_level.gd.
##
## The CRT is off, so a position pushed here is the position the screen gets. Keys a held paddle key needs go
## through Input.parse_input_event, which is how a real key press reaches both Input and the window.

const SETUP := 0
const PLAY := 1
const SUMMARY := 2
## Tray slots, in Kinds.placeables() order.
const BOOSTER := 0
const CANNON := 1
const SPLITTER := 2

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
	await _placing()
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
	Progress.ranks[&"booster"] = 2  # two Boosters: one to move and take off, one to turn
	Progress.owned.append(&"PaddleSpeed")  # a node bought, so the Summary offers Retry and Next as well as Upgrades
	Progress.save()


## A fresh save on level 1: Setup, the keys, nothing to click or escape in Play, the HUD, a ball lost, Retry.
func _fresh() -> void:
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	var round: Round = level.round
	hud._process(0.0)
	t.check(hud._time.text == "20.0" and hud._time_tag.text == "TIME" and hud._coins.amount == 0 and hud._setup_title.visible,
			"fresh Setup: TIME 20.0, SETUP, 0 coins")
	t.check(round.balls[0].pos == Vector2(round.paddle.x + round.stats.ball_size * 0.5, round.paddle.y), "the ball sits on the paddle's face")

	_key(KEY_SPACE)
	t.check(level.phase == PLAY, "Space starts the round")
	round = level.round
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
	t.check(round.held and round.balls[0].pos.y == minf(round.paddle.y, bottom - round.stats.ball_size * 0.5) and round.time_left == round.stats.round_time and hud._hint.visible,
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
	var start := level.get_node("SetupUi").find_child("Start", true, false) as Control
	var back := level.get_node("SetupUi").find_child("Back", true, false) as Control
	for at: Vector2 in [start.get_global_rect().get_center(), back.get_global_rect().get_center(), Vector2(640, 360)]:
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
		var shown := "%.1f|%d|%s" % [round.time_left, round.coins, hud._left.text]
		var want := "%.1f|%d|%d / %d" % [round.time_left, round.coins, Coins.points(round.tally, round.stats), round.target]
		if hud._time.text + "|" + str(hud._coins.amount) + "|" + hud._left.text != want:
			bad.append("%s != %s" % [hud._time.text + "|" + str(hud._coins.amount) + "|" + hud._left.text, want])
		level.fx.frozen = false
		if shown == "":
			break
	t.check(bad.is_empty(), "the HUD's time, coins and score against level 1's target match the round every frame looked at %s" % [bad.slice(0, 3)])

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
	t.check(level.phase == SETUP and level.get_node("SetupUi").visible, "Enter on the focused Retry goes back to Setup")


## A maxed save on level 1: every placeable, legal and not, the count, moving, removing, turning.
func _placing() -> void:
	Main.show_hub()
	await _open(1)
	var setup: LevelSetupUi = level.get_node("SetupUi")
	t.check(setup._slots.size() == 5, "a maxed save has five slots in the tray (Booster, Cannon, Splitter, Valve, Black Hole)")
	var start := setup.find_child("Start", true, false) as Control
	t.check(start.get_global_rect().end.x <= LevelHud.FOOTER.end.x + 0.5, "with every slot and this run's special bricks the footer holds Start (its right edge is at %d)" % start.get_global_rect().end.x)
	await _scrolling(setup)
	var ok_spots := {
		BOOSTER: [Vector2(400, 200), Vector2(620, 200)],
		CANNON: [Vector2(250, 100)],
		SPLITTER: [Vector2(620, 340)],
	}
	## Refused wherever the layout stands: off the grid, in the paddle lane, on the launch path, on a brick.
	var refused := {
		BOOSTER: [Vector2(-30, 100), Vector2(30, 200), Vector2(554, 300), Vector2(300, 32), Vector2(40, 194)],
		CANNON: [Vector2(554, 100), Vector2(-30, 100), Vector2(250, 4)],
		SPLITTER: [Vector2(554, 100), Vector2(24, 200), Vector2(800, 100)],
	}
	## Refused once the first ok spot is taken: on top of it.
	var on_first := {BOOSTER: Vector2(410, 210), CANNON: Vector2(270, 104), SPLITTER: Vector2(620, 340)}
	for slot: int in ok_spots:
		var title := setup._slots[slot].kind.title
		for spot: Vector2 in refused[slot]:
			var before := _items().size()
			await _drag(_slot(slot), _screen(spot))
			t.check(_items().size() == before, "%s at %s is refused" % [title, spot])
		for spot: Vector2 in ok_spots[slot]:
			var before := _items().size()
			await _drag(_slot(slot), _screen(spot))
			t.check(_items().size() == before + 1, "%s at %s is placed" % [title, spot])
			if spot == ok_spots[slot][0]:
				await _drag(_slot(slot), _screen(on_first[slot]))
				t.check(_items().size() == before + 1, "%s on top of the one just placed is refused" % title)
		t.check(setup._slots[slot].left == 0, "%s: none left in the tray" % title)
		var before := _items().size()
		await _drag(_slot(slot), _screen(Vector2(200, 300)))
		t.check(_items().size() == before and level.get_node("Arena")._ghost == null, "%s: one more than the count cannot be taken from the tray" % title)

	# Turning: the wheel and Q / E, and a turn that would hit something is not made.
	var wall := _item_at_pos(Vector2(620, 200))
	var step: float = level.round.stats.rotate_step
	_mouse(_screen(Vector2(620, 200)), MOUSE_BUTTON_WHEEL_DOWN, true)
	_mouse(_screen(Vector2(620, 200)), MOUSE_BUTTON_WHEEL_DOWN, false)
	t.check(wall != null and wall.rot == step, "the wheel turns a placed Booster")
	_key(KEY_E)
	_key(KEY_Q)
	_key(KEY_Q)
	t.check(wall.rot == 0.0, "E and Q turn it each way")
	var low := _item_at_pos(Vector2(620, 200))
	for i in 6:
		_mouse(_screen(Vector2(620, 200)))
		_key(KEY_E)
	t.check(low != null and _fits_now(low), "turning never leaves an item where it does not fit")
	low.rot = 0.0
	level._on_edited(true)

	# Move one, remove one.
	await _drag(_screen(Vector2(400, 200)), _screen(Vector2(450, 300)))
	t.check(_item_at_pos(Vector2(450, 300)) != null and _item_at_pos(Vector2(400, 200)) == null, "a placed Booster can be dragged elsewhere")
	_mouse(_screen(Vector2(450, 300)), MOUSE_BUTTON_RIGHT, true)
	_mouse(_screen(Vector2(450, 300)), MOUSE_BUTTON_RIGHT, false)
	t.check(_item_at_pos(Vector2(450, 300)) == null and setup._slots[BOOSTER].left == 1, "a right click takes it off, back to the tray")

	# Leave and come back.
	var kept := JSON.stringify(level.round.layout.to_data())
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	await _open(1)
	t.check(JSON.stringify(level.round.layout.to_data()) == kept, "leaving and coming back keeps the layout exactly")
	await _open(2)
	t.check(level.round.layout.items.is_empty(), "level 2 has a layout of its own")
	await _open(1)


## Eight more slots than the web has: the tray scrolls inside the footer, a slot at a time, with the arrows or
## the wheel, and a slot out of view cannot be picked. Then the extra slots go.
func _scrolling(setup: LevelSetupUi) -> void:
	var start := setup.find_child("Start", true, false) as Control
	var arrows := setup._next.visible  # whether four slots fit depends on this run's special bricks beside them
	var extra: Array[Node] = []
	for i in 8:
		var slot := LevelSetupUi.Slot.new(setup._slots[i % 2].kind, 1)
		setup._tray.add_child(slot)
		setup._slots.append(slot)
		extra.append(slot)
	await t.tree().process_frame
	await t.tree().process_frame
	t.check(setup._prev.visible and setup._next.visible, "twelve slots overflow: the arrows show")
	t.check(setup._prev.disabled and not setup._next.disabled, "at the start only the right arrow works")
	t.check(start.get_global_rect().end.x <= LevelHud.FOOTER.end.x + 0.5, "the tray scrolls instead of pushing Start out of the footer")
	var last := setup._slots[-1] as Control
	setup._mouse = last.get_global_rect().get_center()
	t.check(setup._slot_at() == null, "a slot out of view cannot be picked")
	for i in setup._slots.size():
		if setup._next.disabled:
			break
		await _click(setup._next)
	t.check(setup._next.disabled and not setup._prev.disabled, "the right arrow steps to the end")
	t.check(last.get_global_rect().end.x <= setup._scroll.get_global_rect().end.x + 0.5, "at the end the last slot is in view")
	var was := setup._scroll.scroll_horizontal
	_mouse(setup._scroll.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP, true)
	await t.tree().process_frame
	t.check(setup._scroll.scroll_horizontal < was, "the wheel over the tray scrolls it")
	for slot in extra:
		setup._slots.erase(slot)
		slot.free()
	await t.tree().process_frame
	await t.tree().process_frame
	t.check(setup._next.visible == arrows and setup._scroll.scroll_horizontal == 0, "back to three slots, the tray is as it was")


## Level 1 maxed, everything placed: a real start, some real play, then every brick broken. The Summary, the
## unlock, Upgrades.
func _clear_1() -> void:
	var specials := _specials(level.round)
	(level.get_node("SetupUi").find_child("Start", true, false) as Button).pressed.emit()
	var round: Round = level.round
	round.launch()
	t.check(level.phase == PLAY and round.layout.items.size() == 3 and _specials(round) == specials, "Start plays the board Setup showed")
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


## Level 3, zoomed: the frame and the HUD where level 1 has them, placing in round units, a TIME end, a clear.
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
	await _drag(_slot(BOOSTER), Vector2(600, 243))
	var items := _items()
	t.check(items.size() == 1 and items[0].pos.is_equal_approx((Vector2(600, 243) - LevelArena.ORIGIN) * 20.0 / 16.0),
			"a drop on level 3 lands under the cursor (%s)" % [items.map(func(i: Layout.Item) -> Vector2: return i.pos)])
	# Whether a maxed level 3 can be cleared at all is a question for tuning (step 6, data/ only), not a check
	# here: it cannot yet, and tests/cases/contracts.gd prints how far a maxed round gets on every run. The
	# bot (tests/run.sh bot) is the tool for it.
	_key(KEY_SPACE)
	var round: Round = level.round
	round.launch()
	# Three frames: the round's seed is random and a ball off level 3's paddle is sometimes lost within half a
	# second, which ended this round BALL LOST about once in twenty runs. No ball gets past the paddle this fast.
	round.time_left = 0.05
	await _follow(120)
	t.check(round.reason == Round.End.TIME, "the clock running out ends the round: TIME UP")
	await _summary_shown()
	_check_summary("TIME UP")
	await _click(level.get_node("Summary").find_child("Retry", true, false))
	_key(KEY_SPACE)
	round = level.round
	for cell: Vector2i in round.board.bricks.keys():
		while not round.over and round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	await _until_summary(240)
	await _summary_shown()
	_check_summary("LEVEL CLEARED")
	t.check(_texts(level.get_node("Summary")).has("Every brick broken"), "clearing the last level says every brick broken")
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
	_key(KEY_SPACE)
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
		t.check(texts.has("%d / %d" % [round.tally.score, round.tally.target]), "it says the score against the target (%d of %d)" % [round.tally.score, round.tally.target])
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
	for path: String in ["Hud", "SetupUi"]:
		for c: Control in level.get_node(path).find_children("*", "Control", true, false):
			if c.is_visible_in_tree() and not c is LevelSetupUi.Slot and c.get_parent() is not LevelSetupUi.Slot and not c.get_parent().get_parent() is LevelSetupUi.Slot:
				if c.name in ["Back", "Start"] or c.get_parent() == level.get_node("Hud"):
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
			_last = "ball %s dir %s, paddle y %.1f, %.2f s in" % [ball.pos.round(), ball.dir, round.paddle.y, round.stats.round_time - round.time_left]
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


func _slot(index: int) -> Vector2:
	return (level.get_node("SetupUi")._slots[index] as Control).get_global_rect().get_center()


func _items() -> Array[Layout.Item]:
	return level.round.layout.items


func _item_on(cell: Vector2i, kind: StringName) -> Layout.Item:
	for item in _items():
		if item.kind.id == kind and item.cell == cell:
			return item
	return null


func _item_at_pos(pos: Vector2) -> Layout.Item:
	for item in _items():
		if item.kind.placement == PlaceableKind.Placement.FREE and item.pos.is_equal_approx(pos):
			return item
	return null


func _fits_now(item: Layout.Item) -> bool:
	var layout: Layout = level._layout
	layout.remove(item)
	var ok := layout.fits(item, level._data.board, level._stats)
	layout.add(item)
	return ok


func _specials(round: Round) -> Dictionary:
	var out := {}
	for cell: Vector2i in round.board.bricks:
		if round.board.bricks[cell].kind and not round.board.bricks[cell].placed:
			out[cell] = round.board.bricks[cell].kind
	return out


func _texts(under: Node) -> Array:
	return under.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	_mouse(at)
	for pressed: bool in [true, false]:
		_mouse(at, MOUSE_BUTTON_LEFT, pressed)
		await t.tree().process_frame


func _drag(from: Vector2, to: Vector2) -> void:
	_mouse(from)
	_mouse(from, MOUSE_BUTTON_LEFT, true)
	_mouse(from.lerp(to, 0.5))
	_mouse(to)
	_mouse(to, MOUSE_BUTTON_LEFT, false)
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
