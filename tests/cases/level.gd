extends RefCounted
## The level screen, driven through the real scene under the real Main: the seam with the effects, placing in
## Setup, the paddle in Play, the abilities in Play, the three ends, the Summary, Retry and the ways back.
##
## Every upgrade is owned, so every placeable on the web is in the tray, special bricks are rolled and both
## abilities are unlocked. The CRT is off, so a mouse position pushed here is the position the screen gets.

const ORIGIN := Vector2(154, 110)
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
var heard: Array[StringName] = []
var paid := [0]


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	for u in Progress.upgrades():
		Progress.ranks[u.id] = 1  # one rank of each: the checks count one of every item and special brick
	# A longer paddle has no room for the moves _paddle makes.
	Progress.ranks[&"paddle_size"] = 0
	Progress.ranks[&"spare_ball"] = 0  # so losing the last ball ends the round (_ends)
	Progress.ranks[&"booster"] = 2  # two Boosters: one to place, one to turn
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	var on_played := func(cue: StringName, _player: AudioStreamPlayer) -> void: heard.append(cue)
	var on_paid := func(_coins: int) -> void: paid[0] += 1
	Sfx.played.connect(on_played)
	Progress.coins_changed.connect(on_paid)
	await _seam()
	await _placing()
	await _leaving()
	await _paddle()
	await _abilities()
	_heat()
	_punch()
	await _ends()
	await _cash_out()
	Sfx.played.disconnect(on_played)
	Progress.coins_changed.disconnect(on_paid)
	Input.action_release(&"paddle_up")
	Input.action_release(&"paddle_down")
	main.free()


## What play.gd and fx.gd say the level's root and its tree are.
func _seam() -> void:
	await _open(3)
	var round: Round = level.round
	var arena: Node2D = level.get_node("Arena")
	t.check(level.level == 3 and round != null and level.fx is Fx and level.has_method("start"), "the root has level, round, fx and start")
	t.check(level.phase == SETUP and not round.over and round.clock == 0.0, "a level opens in Setup, on a round that has not begun")
	t.check(arena.position == ORIGIN and arena.scale.is_equal_approx(Vector2.ONE * 16.0 / 20.0), "Arena is at (154, 110), scaled by the level's zoom")
	t.check(arena.get_child(-1) == level.fx and level.fx.z_index == 0 and arena.z_index == 0, "Fx is the last child of Arena, and both are at z 0")
	for child: Node2D in arena.get_children():
		if child.name == &"Ghost":
			t.check(child.z_index > (level.get_node("SetupUi") as Control).z_index, "the ghost draws over SetupUi, so a held item shows over the tray")
		else:
			t.check(child == level.fx or child.z_index in [0, 10, 20], "%s is at z 0, 10 or 20" % child.name)
	t.check(arena.get_child_count() < 10 and round.board.bricks.size() == 200 + Board.BOSS.x * Board.BOSS.y, "200 bricks and the boss are drawn by one node, not by 200")
	for part: String in ["Hud", "SetupUi", "Summary"]:
		t.check((level.get_node(part) as Control).z_index == 100, "%s is at z 100" % part)
	var rolled: int = Kinds.bricks().reduce(func(n: int, k: BrickKind) -> int: return n + k.rolls(round.stats.count(k.id), 140), 25)  # 25 painted gold on top of the rolls, on the 140 others on screen
	t.check(rolled > 4 and _specials(round).size() == rolled, "Setup shows this attempt's special bricks (%d of %d)" % [_specials(round).size(), rolled])
	# Called by hand, here and for the freeze below: the real effects set shake and frozen themselves every frame.
	level.fx.shake = Vector2(3, -2)
	arena._process(0.0)
	t.check(arena.position == ORIGIN + Vector2(3, -2), "Arena follows the effects' shake")
	level.fx.shake = Vector2.ZERO
	# Level 3 has 1 and 2 HP bricks, and the tough brick rolled on it has 3: it shows as its HP step, not by name.
	level.start(7)
	var legend: Array = _texts(level.get_node("Hud")._legend).filter(func(s: String) -> bool: return s.ends_with("HP"))
	t.check(legend == ["1 HP", "2 HP", "3 HP"] and not _texts(level.get_node("Hud")._legend).has("TOUGH"),
			"Play's legend lists every HP step up to the board's toughest brick, a tough brick's too, and no TOUGH entry (%s)" % [legend])
	# No level has a brick over 2 HP, so the top step is checked on a brick made tougher than the palette goes.
	(round.board.bricks.values().filter(func(b: Brick) -> bool: return b.kind == &"")[0] as Brick).hp = 6
	level.get_node("Hud").show_round(round, Levels.read(3), false, true)
	legend = _texts(level.get_node("Hud")._legend).filter(func(s: String) -> bool: return s.ends_with("HP"))
	t.check(legend == ["1 HP", "2 HP", "3 HP", "4+ HP"], "the legend stops at the palette's top step, 4+ HP (%s)" % [legend])

	# The hint names turning only when something in the tray turns: of the placeables only the Booster does.
	var ranks := Progress.ranks.duplicate()
	for only: Array in [[&"splitter", false], [&"booster", true]]:
		Progress.ranks.clear()
		Progress.ranks[only[0]] = 1
		await _open(1)
		var hint: String = level.get_node("Hud")._hint.text.replace("\n", " / ")
		t.check(hint.containsn("right-click removes one") and hint.contains("turns") == only[1],
				"with only a %s, Setup's hint %s turning (%s)" % [only[0], "names" if only[1] else "leaves out", hint])
	Progress.ranks = ranks


## Setup: drag to place, move and remove; refusals; rotation; snapping; each change saved.
func _placing() -> void:
	await _open(1)
	var at := Vector2(300, 100)
	var arena: LevelArena = level.get_node("Arena")
	var stepped := arena._stepped[0]
	arena._process(3.5)  # past level 1's first step at 3 s
	arena._process(0.0)
	t.check(arena._stepped[0] > stepped, "in Setup the backdrop's motif steps on its own, though the bricks stand still")
	_mouse(_slot(BOOSTER), MOUSE_BUTTON_LEFT, true)
	t.check(arena._ghost != null and arena._ghost_fits, "a press on a tray slot shows the item at once, in the look of one that fits")
	_mouse(_slot(BOOSTER), MOUSE_BUTTON_LEFT, false)
	t.check(arena._ghost == null and _items().is_empty(), "let go over the tray, it goes back")
	heard.clear()
	await _drag(_slot(BOOSTER), _screen(at))
	var items := _items()
	t.check(items.size() == 1 and items[0].kind.id == &"booster" and items[0].pos.is_equal_approx(at), "a drag from the tray places the item where it is dropped")
	t.check(Progress.layout(1).count(&"booster") == 1 and _saved().layouts["1"].size() == 1, "placing saves the level's layout")
	await t.tree().create_timer(0.15).timeout
	t.check(heard.has(Sfx.PLACE_ITEM), "putting an item down plays PLACE_ITEM")
	for spot: Vector2 in [Vector2(-30, 100), Vector2(554, 100), Vector2(30, 200), Vector2(300, 100)]:
		await _drag(_slot(BOOSTER), _screen(spot))
		t.check(_items().size() == 1, "a booster at %s is refused: the lane, a brick, the launch path, another item" % spot)
	await _drag(_screen(at), _screen(Vector2(400, 200)))
	t.check(_items().size() == 1 and _items()[0].pos.is_equal_approx(Vector2(400, 200)), "a placed item can be dragged somewhere else")
	await _drag(_screen(Vector2(400, 200)), _screen(Vector2(554, 100)))
	t.check(_items().size() == 1 and _items()[0].pos.is_equal_approx(Vector2(400, 200)), "moved onto a brick, it goes back where it was")
	await _drag(_screen(Vector2(400, 200)), Vector2(640, 50))
	t.check(_items().is_empty() and Progress.layout(1).items.is_empty(), "dragged out of the arena, it is removed")
	await _drag(_slot(BOOSTER), _screen(at))
	_mouse(_screen(at), MOUSE_BUTTON_RIGHT, true)
	t.check(_items().is_empty(), "a right click removes the item under it")
	await _drag(_slot(BOOSTER), _screen(at))

	# Rotation: the wheel while dragging, then Q and E over the placed item.
	var second := Vector2(400, 300)
	_mouse(_slot(BOOSTER), MOUSE_BUTTON_LEFT, true)
	_mouse(_screen(second))
	_mouse(_screen(second), MOUSE_BUTTON_WHEEL_DOWN, true)
	_mouse(_screen(second), MOUSE_BUTTON_LEFT, false)
	await t.tree().process_frame
	var step: float = level.round.stats.rotate_step
	t.check(_at(second).rot == step, "the wheel turns the item being dragged by one step")
	_key(KEY_E)
	_key(KEY_E)
	t.check(_at(second).rot == step * 3.0, "E turns the item under the cursor clockwise")
	_key(KEY_Q)
	t.check(_at(second).rot == step * 2.0 and is_equal_approx(_saved().layouts["1"][1].rot, step * 2.0), "Q turns it back, and the turn is saved")
	_mouse(_screen(at))
	_key(KEY_E)
	t.check(_at(at).rot == step, "and so does the first Booster, under the cursor")

	# A placeable brick snaps to its cell.
	await _drag(_slot(SPLITTER), _screen(Vector2(333, 140)))
	var brick: Brick = level.round.board.brick(Vector2i(20, 2))
	t.check(brick != null and brick.placed and brick.kind == &"splitter", "a Splitter snaps to the brick cell under the cursor")
	t.check(level.get_node("SetupUi")._slots[BOOSTER].left == 0 and level.get_node("SetupUi")._slots[SPLITTER].left == 0, "the tray counts what is left to place")


## Esc goes back to the hub and no further, and the layout is there on the way back in.
func _leaving() -> void:
	var was: Control = level
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	var play := main.screen.get_child(0) as Play
	t.check(play != null and play._hub.visible and not is_instance_valid(was), "Esc in Setup goes to the hub, and one Esc goes no further")
	Progress.use(Progress.path)  # from the file, as a new session would
	await _open(1)
	t.check(_items().size() == 3 and _at(Vector2(400, 300)).rot == level.round.stats.rotate_step * 2.0, "the layout is on the board when the level is opened again")
	var back: Button = level.get_node("SetupUi").find_child("Back", true, false)
	back.pressed.emit()
	await t.tree().process_frame
	t.check(play._hub.visible and not is_instance_valid(level), "the back button goes to the hub too")
	await _open(1)


## Start, and the paddle under the keys and the mouse.
func _paddle() -> void:
	var shown := _specials(level.round)
	var setup_round: Round = level.round
	var start: Button = level.get_node("SetupUi").find_child("Start", true, false)
	t.check(start.is_in_group(Sfx.QUIET), "Start plays no click: the round start is its sound")
	var hud: LevelHud = level.get_node("Hud")
	hud._process(0.0)
	t.check(not hud._ability.visible and not hud._ability_tag.visible, "Setup has no ability readout, though abilities are unlocked")
	var rest := setup_round.balls[0].pos
	Input.action_press(&"paddle_down")
	await _steps(12)
	Input.action_release(&"paddle_down")
	var setup_y := setup_round.paddle.y
	rest = setup_round.balls[0].pos
	t.check(setup_y > setup_round.board.size().y * 0.5 and rest == Vector2(setup_round.paddle.x + setup_round.stats.ball_size * 0.5, setup_y) and level.round == setup_round,
			"in Setup a key moves the paddle and the ball rides on its face")
	level.start()
	var round: Round = level.round
	t.check(round.paddle.y == setup_y and round.balls[0].pos == rest and round.held, "Start keeps the paddle where Setup left it, with the ball held on it")
	t.check(level.phase == PLAY and round != setup_round and _specials(round) == shown, "start() goes to Play on a new round with the special bricks Setup showed")
	t.check(round.layout.items.size() == 3 and round.ball_bounced.is_connected(Sfx._on_ball_bounced) and round.ended.get_connections().size() >= 2,
			"start() is complete when it returns: the round has the layout, and the sound and the screen are listening")
	t.check(not level.get_node("SetupUi").visible, "Setup's tray is gone in Play")
	level.start(3)
	t.check(level.round == round, "start() does nothing outside Setup")
	var speed := round.stats.paddle_speed
	var y := round.paddle.y

	await _steps(12)
	t.check(round.paddle.y == y, "the paddle waits where it is until the player moves")
	Input.action_press(&"paddle_up")
	await _steps(12)
	t.check(absf((y - round.paddle.y) - speed * 0.1) < speed * 0.02, "a held key moves the paddle at paddle speed, from the first step")
	Input.action_release(&"paddle_up")
	y = round.paddle.y
	await _steps(6)
	t.check(round.paddle.y == y, "the paddle stops when the key is let go")

	_mouse(_screen(Vector2(0, 300)))
	await _steps(6)
	t.check(round.paddle.y - y > speed * 0.03 and round.paddle.y - y < speed * 0.06, "the paddle chases the mouse's height at paddle speed, from the first step")
	await _steps(120)
	t.check(is_equal_approx(round.paddle.y, 300.0), "it stops on the mouse's height, without overshooting")
	await _steps(6)
	t.check(is_equal_approx(round.paddle.y, 300.0), "and stays there")

	Input.action_press(&"paddle_up")
	await _steps(12)
	Input.action_release(&"paddle_up")
	y = round.paddle.y
	t.check(y < 300.0 - speed * 0.08, "a key takes the paddle from the mouse at once")
	_mouse(_screen(Vector2(0, 300)) + Vector2(0, 2))
	await _steps(12)
	t.check(round.paddle.y == y, "after a key, a mouse that only trembles does not pull the paddle back")
	_mouse(_screen(Vector2(0, 250)))
	await _steps(4)
	t.check(round.paddle.y != y, "a mouse that moves takes the paddle back")

	# The pointer leaves the window low down: Main clears hover with a motion far outside the frame.
	_mouse(_screen(Vector2(0, 400)))
	await _steps(240)
	y = round.paddle.y
	main._notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	await _steps(120)
	t.check(y > 300.0 and round.paddle.y == y, "the pointer leaving the window leaves the paddle where it was (%.0f, then %.0f)" % [y, round.paddle.y])
	# Only that motion is ignored. A real pointer outside the frame is in a wide screen's bars, or at the left
	# edge, which the CRT's curve puts a few pixels outside: the paddle's own edge.
	_mouse(Vector2(-40, _screen(Vector2(0, 200)).y))
	await _steps(240)
	t.check(is_equal_approx(round.paddle.y, 200.0), "a pointer left of the frame still steers the paddle (%.0f)" % round.paddle.y)

	_key(KEY_ESCAPE)
	await _steps(2)
	t.check(is_instance_valid(level) and level.phase == PLAY and level.paused and level.get_node("Pause").visible
			and not (main.screen.get_child(0) as Play)._hub.visible, "Esc during Play pauses it, and goes no further")
	round.launch()
	var held := round.clock
	level._physics_process(1.0 / 120.0)
	t.check(round.clock == held and level.get_node("Arena").process_mode == Node.PROCESS_MODE_DISABLED, "a paused round does not step, and the arena holds still")
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	t.check(not level.paused and not level.get_node("Pause").visible, "Esc again resumes")
	level.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	t.check(level.paused, "the window losing focus pauses Play")
	(level.find_child("Resume", true, false) as Button).pressed.emit()
	await t.tree().process_frame
	t.check(not level.paused and level.phase == PLAY, "Resume resumes")
	var left := round.clock
	level.fx.frozen = true
	level._physics_process(1.0 / 120.0)
	t.check(round.clock == left, "the round does not step while the effects hold a freeze")
	level.fx.frozen = false
	level._physics_process(1.0 / 120.0)
	t.check(round.clock > left, "and steps again after it")


## Play's abilities, through real input where input is the point: the wheel, Q and E cycle the selection and
## turn nothing Setup placed; a drop is drawn and caught, its charge rides the paddle with the lemon rim, and a
## click fires it carrying the selected ability; the HUD's readout follows. _ends checks the selection is kept.
func _abilities() -> void:
	var round: Round = level.round
	var hud: LevelHud = level.get_node("Hud")
	var arena: LevelArena = level.get_node("Arena")
	var item: Layout.Item = _items().filter(func(i: Layout.Item) -> bool: return i.kind.id == &"booster")[1]
	var rot := item.rot
	t.check(round.ability == &"zap" and not round.held and round.waiting == null, "with Zap and Blast unlocked, Play starts on Zap")
	t.check(hud._hint.text.contains("picks the ability"), "the launch hint says how to pick the ability (%s)" % hud._hint.text)
	hud._process(0.0)
	t.check(hud._ability.visible and hud._ability.text == "ZAP ×0", "the readout shows the ability with no charge held (%s)" % hud._ability.text)
	var on_item := _screen(item.pos)
	_mouse(on_item, MOUSE_BUTTON_WHEEL_DOWN, true)
	_mouse(on_item, MOUSE_BUTTON_WHEEL_DOWN, false)
	t.check(round.ability == &"blast" and item.rot == rot, "a wheel notch down picks the next ability, and turns no placed item under the cursor")
	_key(KEY_E)
	t.check(round.ability == &"zap", "E picks the next one, wrapping round")
	_key(KEY_Q)
	t.check(round.ability == &"blast", "Q picks the one before")
	_mouse(on_item, MOUSE_BUTTON_WHEEL_UP, true)
	_mouse(on_item, MOUSE_BUTTON_WHEEL_UP, false)
	t.check(round.ability == &"zap" and item.rot == rot, "and so does a wheel notch up")

	# A drop put in the paddle's way, driven by the round: catching it is the paddle's part, not the player's.
	var caught: Array[Drop] = []
	round.caught.connect(func(d: Drop) -> void: caught.append(d))
	var drop := round.drop(Vector2i(0, 0))
	drop.pos = Vector2(40.0, round.paddle.y)
	await _steps(2)  # the tree signals a physics frame before the level steps in it
	t.check(round.drops.has(drop) and arena._was_drops.has(drop.id), "a drop in flight is drawn, between steps as the balls are")
	for i in 60:
		if not caught.is_empty():
			break
		await _steps(1)
	var charge := round.waiting
	hud._process(0.0)
	t.check(caught.size() == 1 and caught[0] == drop and round.drops.is_empty() and charge != null and not round.held,
			"the paddle catches it, and its charge goes onto the paddle at once")
	t.check(LevelArena.charged(round, charge) and charge.charge == &"", "the charge on the paddle has the lemon rim before it carries anything")
	t.check(hud._ability.text == "ZAP ×1", "the readout counts the charge on the paddle (%s)" % hud._ability.text)
	round.add_charge()
	hud._process(0.0)
	t.check(hud._ability.text == "ZAP ×2", "and the ones in reserve (%s)" % hud._ability.text)
	_key(KEY_E)
	_mouse(_screen(Vector2(500, 200)), MOUSE_BUTTON_LEFT, true)
	_mouse(_screen(Vector2(500, 200)), MOUSE_BUTTON_LEFT, false)
	t.check(round.waiting != charge and charge.charge == &"blast" and charge.dir.x > 0.0 and LevelArena.charged(round, charge),
			"a click fires the charge toward the board, carrying the selected ability, rim and all")
	hud._process(0.0)
	t.check(hud._ability.text == "BLAST ×1", "the readout shows the new selection and the charge left (%s)" % hud._ability.text)


## The combo's fire on the HUD: the count and the ×N in fire_text, which runs behind the fire and stops short of
## orange, and the window's bar in the whole ramp, over the dim of gold.
func _heat() -> void:
	var round: Round = level.round
	var hud: LevelHud = level.get_node("Hud")
	for count: int in [1, 60, Fx.COMBO_TOP]:
		round.combo.count = count
		round.combo.multiplier = 5
		hud._process(0.0)
		var heat := Fx.heat_of(count)
		var text := Palette.fire_text(heat)
		var small := hud._count.get_theme_color(&"font_color")
		t.check(hud._times.visible and hud._times.get_theme_color(&"font_color") == Palette.lit(text)
				and (small == Palette.lit(text, Palette.LIT_TEXT) or small == Palette.lit(text, Palette.LIT)),
				"at a combo of %d the ×N and the count are in the fire of their text" % count)
		t.check(hud._combo_bar.colour == Palette.fire(heat) and hud._combo_bar.meaning == &"coins", "and the window's bar in the fire, over gold's dim")
	t.check(hud._times.get_theme_color(&"font_color").is_equal_approx(Palette.lit(Palette.fire(Palette.HEAT_TEXT))) and hud._combo_bar.colour.is_equal_approx(Palette.HEAT[3]),
			"at the top the numbers are held short of orange and the bar red")
	round.combo.count = 0
	round.combo.multiplier = 1
	hud._process(0.0)
	t.check(hud._times.get_theme_color(&"font_color") == Palette.COINS_DIM, "no combo is gold's dim")


## The counter punch (docs/combo-effects.md, Big ×N and B): the ×N is the big number and the count the small one
## beside it, "×1" dim at no combo; the count kicks on a hit and trembles when hot, the ×N slams on a step, the
## label names the tier and the window's bar blinks when it runs low.
func _punch() -> void:
	var round: Round = level.round
	var hud: LevelHud = level.get_node("Hud")
	var combo := round.combo
	t.check(hud._times.visible and hud._times.text == "×1" and not hud._count.visible and hud._tier.text == "",
			"at no combo the big number is ×1, the count is hidden and the label has no tier (%s)" % hud._times.text)
	combo.count = 7
	combo.multiplier = 2
	combo.window = 2.0
	combo.time_left = 2.0
	hud._process(0.0)
	t.check(hud._times.text == "×2" and hud._times.theme_type_variation == &"ComboNumber" and hud._count.visible and hud._count.text == "7"
			and hud._count.theme_type_variation == &"Number", "in a combo the big number is the ×N and the count is the small one")
	t.check(is_equal_approx(hud._count.scale.x, LevelHud.KICK)
			and is_equal_approx(hud._times.scale.x, LevelHud.SLAM), "the count kicks to %.1f on a hit and the ×N slams to %.1f on a step" % [LevelHud.KICK, LevelHud.SLAM])
	hud._process(0.1)
	t.check(hud._count.scale.x > 1.0 and hud._count.scale.x < LevelHud.KICK and hud._times.scale.x > 1.0 and hud._times.scale.x < LevelHud.SLAM,
			"both settle (%.2f, %.2f)" % [hud._count.scale.x, hud._times.scale.x])
	hud._process(0.2)
	t.check(hud._count.scale.x == 1.0 and hud._times.scale.x == 1.0, "the kick by 1/7 s and the slam by 1/4 s")
	combo.count = 8
	hud._process(0.0)
	t.check(is_equal_approx(hud._count.scale.x, LevelHud.KICK) and hud._times.scale.x == 1.0, "a hit with no step kicks the count alone")
	# The count's right end clears the big ×N's, at its widest and slammed, and the column's edge.
	combo.count = 999
	combo.multiplier = 200
	hud._process(0.0)
	var font := hud._times.get_theme_font(&"font")
	var half := font.get_string_size("×200", HORIZONTAL_ALIGNMENT_LEFT, -1, hud._times.get_theme_font_size(&"font_size")).x * 0.5 * LevelHud.SLAM
	var tremble := LevelHud.tremble(1.0)
	t.check(hud._count.position.x >= LevelHud.CENTRE + half + LevelHud.COUNT_GAP - tremble - 0.01
			and hud._count.position.x + hud._count.get_minimum_size().x * LevelHud.KICK + tremble < LevelHud.RIGHT - LevelHud.COLUMN,
			"at 999 and ×200, slammed, the count sits right of the ×N and short of the coins (%d)" % hud._count.position.x)
	t.check(LevelHud.tremble(0.45) == 0.0 and LevelHud.tremble(Fx.heat_of(33)) == 0.0 and LevelHud.tremble(Fx.heat_of(34)) > 0.0
			and is_equal_approx(LevelHud.tremble(1.0), 4.4), "the count trembles above heat 0.45 (a combo of 34), by 4.4 px at the top")
	Settings.reduce_flashing = true
	t.check(is_equal_approx(LevelHud.tremble(1.0), 2.2), "half as far under reduce flashing")
	Settings.reduce_flashing = false
	var tiers := {4: "", 5: "WARM", 24: "WARM", 25: "HOT", 59: "HOT", 60: "BLAZING", 119: "BLAZING", 120: "MELTDOWN", 999: "MELTDOWN"}
	var wrong := tiers.keys().filter(func(n: int) -> bool: return LevelHud.tier(n) != tiers[n])
	t.check(wrong.is_empty(), "the tiers start at 5, 25, 60 and 120 %s" % [wrong])
	combo.count = 30
	hud._process(0.0)
	t.check(hud._tier.text == " · HOT" and hud._tier.get_theme_color(&"font_color") == Palette.lit(Palette.fire_text(Fx.heat_of(30)), Palette.LIT_TEXT),
			"the label reads COMBO · HOT, the word in the fire (%s)" % hud._tier.text)
	# The window's bar: steady at 30% and over, then off for half of every 0.16 s.
	var shown := []
	for left: float in [0.62, 0.58, 0.55, 0.5, 0.42]:
		combo.time_left = left
		hud._process(0.0)
		shown.append(hud._combo_bar.value > 0.0)
	t.check(shown == [true, true, false, false, true], "under 30%% of the window left its bar blinks %s" % [shown])
	Settings.reduce_flashing = true
	combo.time_left = 0.5
	hud._process(0.0)
	t.check(is_equal_approx(hud._combo_bar.value, 0.25), "and stays lit under reduce flashing")
	Settings.reduce_flashing = false
	combo.count = 0
	combo.multiplier = 1
	combo.time_left = 0.0
	combo.window = 0.0
	hud._process(1.0)


## The three ends: each reaches the Summary and pays once. Retry, and the clear that unlocks level 2.
func _ends() -> void:
	# The last ball lost, with something broken first: it is still paid.
	var round: Round = level.round
	var coins := Progress.coins
	paid[0] = 0
	for row in 6:  # column 42 is 1 HP; one that is still a standard brick
		if round.board.brick(Vector2i(42, row)).kind == &"":
			round.hit_brick(Vector2i(42, row), Round.Cause.BALL, Vector2.RIGHT)
			break
	# Only the first ball is left: Multiball's volley ball and the charge _abilities fired go, unannounced, and
	# nothing is held or falling that would keep the round alive.
	round.balls.resize(1)
	round.waiting = null
	round.charges = 0
	round.drops.clear()
	round.balls[0].put(Vector2(-20.0, 20.0 if round.paddle.y > 192.0 else 364.0), Vector2.LEFT)
	await _until_summary()
	t.check(level.phase == SUMMARY and round.reason == Round.End.BALL_LOST, "losing the last ball ends the round in the Summary")
	await _steps(12)
	t.check(round.coins > 0 and Progress.coins == coins + round.coins and paid[0] == 1 and _saved().coins == Progress.coins, "the round is paid once, and saved")
	t.check(Progress.unlocked == 1, "a round that is not cleared unlocks nothing")
	heard.clear()
	await t.tree().create_timer(2.5).timeout
	var summary: Control = level.get_node("Summary")
	t.check(summary.visible and _texts(summary).has("BALL LOST"), "the Summary says how the round ended")
	t.check(_texts(summary).has("Bricks") and _texts(summary).has(str(round.coins)), "it lists the bricks broken and the coins paid")
	t.check(heard.has(Sfx.TALLY_TICK), "the tally ticks as it counts")
	var hud: LevelHud = level.get_node("Hud")
	t.check(hud._coins.amount == Progress.coins and summary._coins.amount == Progress.coins and _texts(summary).has("+%d" % round.coins),
			"the HUD's counter and the Summary's main figure end on the balance, and the Summary shows the round's gain")

	# Retry: Setup again, a new round, the special bricks rolled again, the layout still there.
	var before := _specials(round)
	(summary.find_child("Retry", true, false) as Button).pressed.emit()
	await t.tree().process_frame
	t.check(level.phase == SETUP and level.round != round and not level.round.over and level.round.clock == 0.0, "Retry goes back to Setup with a new round")
	t.check(Progress.coins > 0 and hud._coins.amount == Progress.coins, "Setup's counter shows the balance")
	t.check(_specials(level.round) != before and _specials(level.round).size() == before.size(), "Retry rolls the special bricks again")
	t.check(_items().size() == 3 and not summary.visible and level.get_node("SetupUi").visible, "the layout is still on the board after Retry")

	# The timer running out. Start is pressed this time.
	(level.get_node("SetupUi").find_child("Start", true, false) as Button).pressed.emit()
	round = level.round
	t.check(round.ability == &"blast", "the next round starts on the ability the last one had selected (%s)" % round.ability)
	round.launch()
	t.check(level.phase == PLAY, "the Start button starts the round")
	coins = Progress.coins
	paid[0] = 0
	round._end(Round.End.LINE)
	await _until_summary()
	await _steps(12)
	t.check(round.reason == Round.End.LINE and paid[0] == 1 and Progress.coins == coins + round.coins, "the field crossing the loss line ends the round in the Summary, paid once")
	_key(KEY_SPACE)
	t.check(level.phase == SUMMARY, "Space starts nothing outside Setup")
	(level.get_node("Summary").find_child("Retry", true, false) as Button).pressed.emit()
	_key(KEY_SPACE)
	t.check(level.phase == PLAY, "Space starts the round in Setup")
	# The pause panel's Retry: Setup again, with the round dropped unpaid.
	round = level.round
	coins = Progress.coins
	paid[0] = 0
	round.hit_brick(round.board.bricks.keys()[0], Round.Cause.BALL, Vector2.RIGHT)
	level.pause(true)
	(level.find_child("Retry", true, false) as Button).pressed.emit()
	await _steps(12)
	t.check(level.phase == SETUP and not level.paused and level.round != round and paid[0] == 0 and Progress.coins == coins,
			"the pause panel's Retry goes back to Setup and pays nothing")
	t.check(hud._coins.amount == Progress.coins, "and the counter falls back to the balance")
	_key(KEY_SPACE)

	# Every brick broken.
	round = level.round
	coins = Progress.coins
	paid[0] = 0
	for cell: Vector2i in round.board.bricks.keys():
		while round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	await _until_summary()
	await _steps(12)
	t.check(round.reason == Round.End.CLEARED and paid[0] == 1 and Progress.coins == coins + round.coins, "clearing the level ends the round in the Summary, paid once")
	t.check(Progress.unlocked == 2 and _saved().unlocked == 2, "clearing level 1 unlocks level 2")
	await t.tree().create_timer(LevelHud.CASH_END + 0.2).timeout  # a combo runs to the end: the Summary waits for its cash-out
	t.check(_texts(level.get_node("Summary")).has("LEVEL CLEARED") and _texts(level.get_node("Summary")).has("Level 2 unlocked"), "the Summary says the level was cleared and what it unlocked")
	var upgrades := level.get_node("Summary").find_child("Upgrades", true, false) as Button
	t.check(upgrades.has_focus() and upgrades.get_parent().get_child_count() == 1, "a first clear, which pays keys, offers only Upgrades, focused")
	var was: Control = level
	_key(KEY_ESCAPE)
	await t.tree().process_frame
	var play := main.screen.get_child(0) as Play
	t.check(play != null and play._hub.visible and not is_instance_valid(was), "Esc in the Summary goes to the hub, and no further")
	t.check(is_equal_approx(main.env.glow_intensity, Main.GLOW), "leaving puts the bloom back to rest")

	# Next: clear level 1 again, and Next opens level 2 in Setup.
	await _open(1)
	_key(KEY_SPACE)
	round = level.round
	for cell: Vector2i in round.board.bricks.keys():
		while round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
	await _until_summary()
	await t.tree().create_timer(LevelHud.CASH_END + 0.2).timeout
	was = level
	var next := level.get_node("Summary").find_child("Next", true, false) as Button
	t.check(next != null and next.has_focus() and level.get_node("Summary").find_child("Retry", true, false) == null, "a later clear offers Next, focused, in Retry's place")
	next.pressed.emit()
	await t.tree().process_frame
	level = play._level
	t.check(level != null and level.level == 2 and level.phase == SETUP and not is_instance_valid(was), "Next opens level 2 in Setup and frees level 1")
	t.check(is_equal_approx(main.env.glow_intensity, Main.GLOW), "Next puts the bloom back to rest")

	# The pause panel's Upgrades: the hub, with the round dropped unpaid.
	_key(KEY_SPACE)
	coins = Progress.coins
	paid[0] = 0
	was = level
	level.pause(true)
	(level.find_child("Upgrades", true, false) as Button).pressed.emit()
	await t.tree().process_frame
	t.check(play._hub.visible and not is_instance_valid(was) and paid[0] == 0 and Progress.coins == coins, "the pause panel's Upgrades goes to the hub and pays nothing")


## The cash-out (docs/combo-effects.md, G2). The round is driven by hand and the HUD's clock too (hud._process),
## with no frame awaited until the round's end, so each phase is checked at an exact time.
func _cash_out() -> void:
	Progress.coins = 0  # the counter is the balance plus the round: at 0 it is the round's alone, as these checks count
	await _open(2)
	level.start(7)
	level.round.launch()  # the combo shows only once the ball is off the paddle
	var round: Round = level.round
	var hud: LevelHud = level.get_node("Hud")
	var fx: Fx = level.fx
	var smashes := [0]
	hud.smashed.connect(func(_bloom: float, _shake: float) -> void: smashes[0] += 1)
	var plain: Array = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"" and round.board.brick(c).hp == 1)
	var hit := func(cell: Vector2i) -> void:
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		plain.erase(cell)
	var end := func() -> void:  # the window runs out, as Round.step would find it
		round.combo.tick(99.0)
		round.combo_changed.emit(0, 1)
	var ok := func() -> bool:  # the counter never shows more than the round has, nor less than it holds back
		return hud._coins.amount == round.coins - hud.held() and hud._coins.amount <= round.coins

	# A combo with a gold brick and a placed one in it, taken past ×2.
	var gold: Vector2i = plain[0]
	round.board.brick(gold).kind = &"gold"
	var placed: Vector2i = plain[1]
	round.board.brick(placed).placed = true
	hit.call(gold)
	hit.call(placed)
	var worth := Coins.worth(&"gold")
	var held := true
	while round.combo.multiplier < 3:
		worth += 1
		hit.call(plain[0])
		hud._process(0.0)
		held = held and hud._coins.amount == 0 and ok.call()
	var run: Tally.Run = round.tally.combos.back()
	var expected := floori(round.stats.coins_per_brick * worth * run.multiplier)
	t.check(held and round.coins == expected and fx._pops.is_empty(),
			"while a combo runs the counter holds back its coins (0 of %d), and no coin pops up over its bricks" % round.coins)
	t.check(run.worth == worth and LevelHud.pay(run, round.stats) == expected,
			"the combo's pay is its points at its multiplier: a gold brick %d, a placed brick 0 (%d at ×%d)" % [Coins.worth(&"gold"), expected, run.multiplier])
	var count := round.combo.count
	end.call()

	# Grow: the two numbers swell, the count much more than the ×N.
	hud._process(0.0)
	t.check(hud._cash == run and hud._cash_times.visible and hud._cash_count.visible and not hud._cash_number.visible
			and hud._cash_times.text == "×%d" % run.multiplier and hud._cash_count.text == str(count) and ok.call() and hud._coins.amount == 0,
			"as the combo ends its ×N and count stand in its place, and the counter still holds its coins back")
	hud._process(LevelHud.CASH_SMASH - 0.01)
	t.check(hud._cash_count.scale.x > LevelHud.GROW_COUNT - 0.05 and hud._cash_times.scale.x > LevelHud.GROW_TIMES - 0.05
			and hud._cash_count.get_rect().get_center().distance_to(hud._cash_from[1]) < LevelHud.GROW_TREMBLE * 1.5,
			"by %.2f s they have grown, the count to %.1f and the ×N to %.1f, where they were" % [LevelHud.CASH_SMASH, LevelHud.GROW_COUNT, LevelHud.GROW_TIMES])
	# Smash: they rush together, and meet midway.
	var apart := hud._cash_count.get_rect().get_center().distance_to(hud._cash_times.get_rect().get_center())
	hud._process(0.1)
	var closer := hud._cash_count.get_rect().get_center().distance_to(hud._cash_times.get_rect().get_center())
	t.check(closer < apart and hud._cash_times.visible and smashes[0] == 0, "then they rush together (%.0f px apart, from %.0f)" % [closer, apart])
	hud._process(LevelHud.CASH_NUMBER - LevelHud.CASH_SMASH - 0.085)  # to 0.455 s
	t.check(not hud._cash_times.visible and not hud._cash_count.visible and hud._cash_number.visible and hud._cash_number.text == str(expected),
			"at %.2f s they are one number, the combo's coins (%s)" % [LevelHud.CASH_NUMBER, hud._cash_number.text])
	t.check(smashes[0] == 1 and fx._kick > 0.0 and fx._strength >= LevelHud.SMASH_SHAKE and hud._ring_age < 0.02
			and hud._bits.size() == LevelHud.SMASH_SQUARES and hud._effects.get_index() == hud.get_child_count() - 1,
			"as they meet the bloom and shake kick, and the HUD draws the ring and %d squares over everything in it" % LevelHud.SMASH_SQUARES)
	t.check(hud._cash_number.scale.x > LevelHud.NUMBER_REST + 0.5 and hud._cash_number.get_rect().get_center().distance_to(hud._meet()) <= LevelHud.NUMBER_TREMBLE * 1.5,
			"slammed in at %.1f where they met" % LevelHud.NUMBER_SLAM)
	var hot := hud._cash_number.get_theme_color(&"font_color")
	var plus := ""
	for label: Label in [hud._cash_times, hud._cash_count, hud._cash_number]:
		plus += label.text.replace("×", "") if label.visible else ""
	t.check(not (plus.contains("+") or plus.contains("=")), "and there is no sum: no + and no =")

	# A new combo starts while the number shows: faint, and held back as well.
	hit.call(plain[0])
	hud._process(0.0)
	var faint := pow(LevelHud.FAINT, Fx.SCREEN_GAMMA)  # the alpha that shows FAINT of the way on screen
	t.check(is_equal_approx(hud._times.modulate.a, faint) and is_equal_approx(hud._count.modulate.a, faint)
			and is_equal_approx(hud._combo_bar.modulate.a, faint) and hud._coins.amount == 0 and ok.call(),
			"a combo that starts meanwhile shows %d%% of its unlit colour (alpha %.3f), and the counter holds both back" % [roundi(LevelHud.FAINT * 100), faint])
	hud._process(LevelHud.CASH_FLY - LevelHud.CASH_NUMBER - 0.01)
	t.check(is_equal_approx(hud._cash_number.scale.x, LevelHud.NUMBER_REST) and is_equal_approx(hud._times.modulate.a, faint),
			"the number settles to %.1f, and the new combo stays faint until it flies" % LevelHud.NUMBER_REST)
	# Fly: in an arc to the coin number, shrinking and cooling, while the new combo comes back.
	hud._process((LevelHud.CASH_LAND - LevelHud.CASH_FLY) * 0.5)
	var at := hud._cash_number.get_rect().get_center()
	var flown := LevelHud._ease((hud._cash_age - LevelHud.CASH_FLY) / (LevelHud.CASH_LAND - LevelHud.CASH_FLY))
	var straight := hud._meet().lerp(hud.landing(), flown)
	t.check(hud._cash_number.visible and at.distance_to(straight + Vector2(0, sin(flown * PI) * LevelHud.FLY_ARC)) < 0.01
			and at.y - straight.y > 1.0 and hud._cash_number.scale.x < LevelHud.NUMBER_REST
			and hud._cash_number.scale.x > 1.0 and hud._times.modulate.a > faint and hud._times.modulate.a < 1.0,
			"halfway it is %.0f px under the straight line, at %.2f, and the new combo is at %.2f" % [at.y - straight.y, hud._cash_number.scale.x, hud._times.modulate.a])
	t.check(hud._cash_number.get_theme_color(&"font_color") != hot, "cooling as it goes")
	t.check(hud._coins.amount == 0 and ok.call(), "the counter waits for it")
	hud._process((LevelHud.CASH_LAND - LevelHud.CASH_FLY) * 0.5 + 0.01)
	t.check(not hud._cash_number.visible and hud._cash == null and hud._coins.amount == expected and ok.call()
			and hud._coins.amount == round.coins - LevelHud.pay(round.tally.combos.back(), round.stats),
			"at %.2f s it lands: the counter takes its %d and holds back only the running combo" % [LevelHud.CASH_LAND, expected])
	t.check(hud._bits.filter(func(b: Array) -> bool: return b[5] == Palette.COINS and b[0] == hud.landing()).size() == LevelHud.LAND_SQUARES
			and hud._times.modulate.a == 1.0, "%d gold squares burst on the coin number, and the new combo is whole again" % LevelHud.LAND_SQUARES)
	hud._process(1.0)
	t.check(hud._bits.is_empty() and hud._ring_age > LevelHud.SMASH_RING_TIME, "the squares and the ring go by themselves")

	# Reduce flashing: no bloom kick, the number's tremble halved; the motion plays.
	while round.combo.multiplier < 2:
		hit.call(plain[0])
	end.call()
	hud._process(0.0)
	Settings.reduce_flashing = true
	fx._kick = 0.0
	hud._process(LevelHud.CASH_NUMBER)
	t.check(hud._cash_number.visible and fx._kick == 0.0 and fx._strength >= LevelHud.SMASH_SHAKE, "reduce flashing: the smash shakes and does not flash")
	var widest := 0.0
	for i in 60:
		hud._cash_age = LevelHud.CASH_NUMBER
		hud._show_cash()
		var off := hud._cash_number.get_rect().get_center() - hud._meet()
		widest = maxf(widest, maxf(absf(off.x), absf(off.y)))
	t.check(widest <= LevelHud.NUMBER_TREMBLE * LevelHud.TREMBLE_CALM + 0.01, "and the number trembles half as far (%.1f px)" % widest)
	Settings.reduce_flashing = false

	# A second combo that ends mid-cash-out: the first lands at once and the second starts.
	var first := hud._cash
	while round.combo.multiplier < 2:
		hit.call(plain[0])
	hud._process(0.0)
	t.check(hud._cash == first and ok.call(), "a combo running alongside a cash-out is held back with it")
	end.call()
	hud._process(0.0)
	t.check(hud._cash == round.tally.combos.back() and hud._cash != first and hud._cash_age == 0.0
			and hud._coins.amount == round.coins - LevelHud.pay(round.tally.combos.back(), round.stats) and ok.call(),
			"a combo that ends mid-cash-out: the one before lands at once and its own begins")

	# A small combo, which never reached ×2: its coins land at once.
	hud._process(LevelHud.CASH_LAND)
	var coins := round.coins
	hit.call(plain[0])
	hit.call(plain[0])
	hud._process(0.0)
	t.check(hud._coins.amount == coins and round.combo.multiplier == 1, "a small combo is held back while it runs")
	end.call()
	hud._process(0.0)
	t.check(hud._cash == null and not hud._cash_number.visible and not hud._cash_times.visible and hud._coins.amount == round.coins and round.coins == coins + 2,
			"and when it ends below ×%d its coins land at once, with no cash-out" % LevelHud.CASH_FROM)

	# The round's end: the cash-out under way lands at once, the combo still running is paid with its own, and the
	# Summary waits for it to land. `cashed` says each cash-out's count, once, as it starts.
	var counts: Array[int] = []
	hud.cashed.connect(func(c: int) -> void: counts.append(c))
	var payoffs: Array[StringName] = []  # the level screen wires cashed to Sfx.payoff
	var on_played := func(cue: StringName, _player: AudioStreamPlayer) -> void:
		if String(cue).begins_with("payoff_"):
			payoffs.append(cue)
	Sfx.played.connect(on_played)
	while round.combo.multiplier < 2:
		hit.call(plain[0])
	var first_count := round.combo.count
	end.call()
	hud._process(0.0)
	hud._process(0.5)
	while round.combo.multiplier < 2:
		hit.call(plain[0])
	hud._process(0.0)
	var last: Tally.Run = round.tally.combos.back()
	t.check(hud._cash != null and hud._cash != last and hud._coins.amount < round.coins and counts == [first_count],
			"a cash-out and a combo at ×2 are running as the round ends, and cashed said the first's count once (%s)" % [counts])
	var summary: Control = level.get_node("Summary")
	paid[0] = 0
	round._end(Round.End.LINE)
	await _until_summary()
	var ended := Time.get_ticks_msec()
	await t.tree().process_frame
	t.check(level.phase == SUMMARY and not hud.cashes_at_end() and hud._cash == last and counts == [first_count, last.count]
			and hud._coins.amount == round.coins - LevelHud.pay(last, round.stats) and hud._times.text == "×1",
			"at the round's end the one under way lands, the running combo's cash-out starts (cashed %d) and the counter holds its %d back"
			% [last.count, LevelHud.pay(last, round.stats)])
	t.check(round.coins == Coins.total(round.tally, round.stats) and paid[0] == 1, "round.coins is still the rules' total, and it is paid as the round ends")
	t.check(not summary.visible, "the Summary does not open while it cashes out")
	Sfx.played.disconnect(on_played)
	t.check(payoffs.size() == 2, "each cash-out plays its payoff as it starts, the round's last included (%s)" % [payoffs])
	await t.tree().create_timer(LevelHud.CASH_LAND).timeout
	t.check(hud._cash == null and hud._coins.amount == round.coins and counts.size() == 2,
			"it lands: the counter shows round.coins (%d)" % round.coins)
	for i in 300:
		if summary.get_child_count() > 0 and (summary.get_child(-1).get_child(0) as Control).visible:
			break
		await t.tree().process_frame
	var waited := (Time.get_ticks_msec() - ended) / 1000.0
	t.check(absf(waited - LevelHud.CASH_END) < 0.1, "the Summary's panel shows %.2f s after the end (%.2f)" % [LevelHud.CASH_END, waited])
	await t.tree().create_timer(1.5).timeout
	t.check(_texts(summary).has(str(round.coins)), "and the Summary pays it")

	# A combo under ×2 at the end lands at once, with no cash-out and no wait.
	summary.retry_pressed.emit()
	level.start(7)
	level.round.launch()
	round = level.round
	plain = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"" and round.board.brick(c).hp == 1)
	round.hit_brick(plain[0], Round.Cause.BALL, Vector2.RIGHT)  # not `hit`: it holds the last round
	await t.tree().process_frame  # the HUD sees the combo running before the round ends
	round._end(Round.End.LINE)
	await _until_summary()
	await t.tree().process_frame
	t.check(summary.visible and hud._cash == null and hud._coins.amount == Progress.coins and counts.size() == 2,
			"a combo under ×%d at the round's end lands at once, and the Summary opens as ever" % LevelHud.CASH_FROM)

	# Esc while the Summary waits: the hub, with the round paid, and the wait goes with the screen.
	summary.retry_pressed.emit()
	level.start(7)
	level.round.launch()
	round = level.round
	plain = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"" and round.board.brick(c).hp == 1)
	while round.combo.multiplier < 2:
		round.hit_brick(plain.pop_back(), Round.Cause.BALL, Vector2.RIGHT)
	paid[0] = 0
	round._end(Round.End.LINE)
	await _until_summary()
	await t.tree().process_frame
	var was: Control = level
	t.check(hud._cash != null and not summary.visible, "a round that ends at ×2 waits for its cash-out")
	_key(KEY_ESCAPE)
	await t.tree().create_timer(LevelHud.CASH_END).timeout
	t.check(not is_instance_valid(was) and (main.screen.get_child(0) as Play)._hub.visible and paid[0] == 1,
			"Esc meanwhile goes to the hub, the round paid once, and no Summary follows")

	# No Combo upgrade: the counter climbs with every brick and the coins pop up, as before.
	Progress.ranks[&"combo"] = 0
	Progress.ranks[&"combo_window"] = 0
	await _open(2)
	level.start(7)
	round = level.round
	hud = level.get_node("Hud")
	plain = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"" and round.board.brick(c).hp == 1)
	for i in 8:  # not `hit`: it holds the first level's round
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	hud._process(0.0)
	t.check(round.combo.count == 0 and hud._coins.amount == hud._base + round.coins and round.coins == 8 and not level.fx._pops.is_empty() and hud.held() == 0,
			"with no Combo upgrade every brick's coins show at once and pop up (%d)" % hud._coins.amount)
	Progress.ranks[&"combo"] = 1
	Progress.ranks[&"combo_window"] = 1


func _open(number: int) -> void:
	level = Main.show_level(number)
	await t.tree().process_frame
	await t.tree().process_frame  # the footer is laid out


## Physics ticks with the ball held out of the way, so nothing ends the round meanwhile.
func _steps(n: int) -> void:
	for i in n:
		if level.phase == PLAY and not level.round.balls.is_empty():
			level.round.balls[0].put(Vector2(300, 30), Vector2.RIGHT)
		await t.tree().physics_frame


func _until_summary() -> void:
	for i in 120:  # a second: the effects may freeze the round for a moment on the last hit
		if level.phase == SUMMARY:
			return
		await t.tree().physics_frame


func _screen(units: Vector2) -> Vector2:
	return ORIGIN + units * level.round.board.zoom()


func _slot(index: int) -> Vector2:
	return (level.get_node("SetupUi")._slots[index] as Control).get_global_rect().get_center()


func _items() -> Array[Layout.Item]:
	return level.round.layout.items


## The placed item at `pos`, the one Setup dropped there (a turn may reorder the layout's items).
func _at(pos: Vector2) -> Layout.Item:
	return _items().filter(func(i: Layout.Item) -> bool: return i.pos.is_equal_approx(pos))[0]


## The special bricks of a round: brick cell -> kind id.
func _specials(round: Round) -> Dictionary:
	var out := {}
	for cell: Vector2i in round.board.bricks:
		var brick := round.board.bricks[cell]
		if brick.kind and not brick.placed and brick != round.boss:
			out[cell] = brick.kind
	return out


func _texts(under: Node) -> Array:
	return under.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _saved() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Progress.path))


func _drag(from: Vector2, to: Vector2) -> void:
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


func _key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	t.get_viewport().push_input(event, true)
