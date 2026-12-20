extends RefCounted
## What the contracts promise before any lane has written a rule: the project is wired up, the stubs run, and the
## few things that are finished (geometry, upgrade costs, the palette's lit rule, navigation) are right.
## Everything here stays true once the lanes are done.
##
## ACROSS THE LANES (_across and what it calls): the things two or three lanes typed by hand and that fail
## without a word in the game. A cue that names no sound is silence, and an upgrade whose stat is misspelt is
## bought and does nothing. They are checked here against the real files, on the real levels, through the real
## save.


func run(t: Node) -> void:
	_project(t)
	_numbers(t)
	_geometry(t)
	_round(t)
	_palette(t)
	await _walk(t)
	await _across(t)  # last: it owns every upgrade


func _project(t: Node) -> void:
	for action: StringName in [&"paddle_up", &"paddle_down"]:
		t.check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(), "the input map has %s" % action)
	for bus: StringName in [Settings.BUS_MUSIC, Settings.BUS_SOUND]:
		t.check(AudioServer.get_bus_index(bus) > 0, "the bus layout has a %s bus" % bus)
		t.check(AudioServer.get_bus_send(AudioServer.get_bus_index(bus)) == &"Master", "the %s bus feeds Master" % bus)
	t.check(AudioServer.get_bus_effect_count(0) == 1 and AudioServer.get_bus_effect(0, 0) is AudioEffectHardLimiter, "the master bus has a limiter")
	t.check(Engine.physics_ticks_per_second == 120, "the rules tick 120 times a second")
	t.check(OS.get_user_data_dir().begins_with(ProjectSettings.globalize_path("res://tests/out")), "this run's user:// is inside the checkout (use tests/run.sh)")
	for path: String in [Main.MENU, Main.SETTINGS, Main.PLAY, Play.HUB, Play.LEVEL]:
		t.check(ResourceLoader.exists(path), "the entry scene %s exists" % path)


func _numbers(t: Node) -> void:
	var base: Balance = load(Progress.BALANCE)
	t.check(base != null, "data/balance.tres is a Balance")
	for stat: StringName in [&"paddle_speed", &"paddle_size", &"ball_speed", &"ball_size",
			&"paddle_thickness", &"paddle_max_angle", &"combo_window",
			&"combo_window_shrink", &"combo_window_min", &"coins_per_brick"]:
		t.check(base.base(stat) > 0.0, "balance.tres gives %s a value" % stat)
	t.check(base.combo_breaks_per_step > 0, "balance.tres gives combo_breaks_per_step a value")
	t.check(base.combo_rank == 0.0, "combos start off")

	var copy := base.copy()
	copy.put(&"ball_speed", 1.0)
	t.check(copy.ball_speed == 1.0, "Balance.put sets a property by name")
	t.check(base.ball_speed > 1.0, "Balance.copy shares nothing with the original")

	t.check(Progress.coins == 0 and Progress.unlocked == 1, "a fresh save has 0 coins and level 1 unlocked")
	t.check(Progress.is_unlocked(1) and not Progress.is_unlocked(2), "a fresh save can play level 1 only")
	t.check(Progress.snapshot() != Progress.balance, "Progress.snapshot is a copy")
	Progress.level_count = 99
	Progress.use(Progress.path)
	t.check(Progress.level_count == Levels.count(), "Progress.use puts the level count back")

	var u := Upgrade.new()
	u.first_cost = 5
	t.check(range(5).map(u.cost) == [5, 9, 16, 29, 52], "Paddle Speed costs 5, 9, 16, 29, 52")
	u.first_cost = 20
	t.check(u.cost(2) == 65, "a node of first cost 20 and growth 1.8 costs 65 for its third rank")


func _geometry(t: Node) -> void:
	var base := Board.new()
	t.check(base.rows == 16 and base.cols == 60 and base.zoom() == Board.SCALE, "the base board is 60 x 16 at zoom %s" % Board.SCALE)
	t.check((Board.CELL * base.zoom()).is_equal_approx(Vector2(19, 38)), "its cells are whole pixels on screen, 19 x 38")
	t.check(base.put(Brick.new(), Board.square(Vector2i(53, 7))).rect() == Rect2(848, 448, 16, 64) and base.brick(Vector2i(53, 7)).squares().size() == 4,
			"a painted brick fills its brick cell, 16 x 64 units, 4 squares of 16")
	t.check(Board.square_at(Vector2(848, 448)) == Vector2i(53, 28) and Board.square_at(Vector2(847.9, 447.9)) == Vector2i(52, 27), "square_at finds the square under a point")
	t.check(base.has_cell(Vector2i(59, 7)) and not base.has_cell(Vector2i(60, 7)) and not base.has_cell(Vector2i(0, 8)), "the base board has 60 x 8 brick cells")
	t.check(base.field() == Rect2(-58, 0, 1018, 512), "the field runs from the open side to the back wall")
	for rows: int in [12, 16, 20, 24]:
		var b := Board.new(rows)
		t.check((b.size() * b.zoom()).is_equal_approx(Vector2(1140, 608)), "a %d-row grid is 1140 x 608 on screen" % rows)
		t.check(is_equal_approx(b.lane() * b.zoom(), Board.LANE_PX), "a %d-row level's paddle lane is %s pixels on screen" % [rows, Board.LANE_PX])
	t.check(is_equal_approx(LevelArena.FRAME.end.x, UiTopBar.RECT.end.x) and LevelArena.FRAME.position.y == 88.0,
			"the arena's back wall ends where the top bar does, and its top wall starts 4 px under the bar")


func _round(t: Node) -> void:
	var board := Board.new(18)
	board.put(Brick.new(3), Board.square(Vector2i(10, 4)))

	var stats := Progress.snapshot()
	var round := Round.new(board, stats, 7)
	for i in 240:
		round.step(1.0 / 120.0, 0.0)
	t.check(round.board != board and round.board.brick(Vector2i(10, 4)) != board.brick(Vector2i(10, 4)), "a round plays on its own copy of the board")
	t.check(round.stats == stats and round.paddle != null and round.combo != null and round.tally != null, "a round holds its stats, paddle, combo and tally")


func _palette(t: Node) -> void:
	for c: Color in [Palette.BASE, Palette.PANEL, Palette.WALL, Palette.BORDER, Palette.PADDLE, Palette.TEXT_DIM, Palette.TEXT]:
		var l := c.srgb_to_linear()
		t.check(maxf(l.r, maxf(l.g, l.b)) < 0.75, "the neutral %s is under the bloom threshold" % c.to_html(false))
	for meaning: StringName in Palette.MEANINGS:
		var l := Palette.lit(Palette.of(meaning)).srgb_to_linear()
		t.check(maxf(l.r, maxf(l.g, l.b)) > 0.75, "lit %s is over the bloom threshold" % meaning)
	t.check(Palette.lit(Palette.COINS, 1.0).is_equal_approx(Palette.COINS), "a boost of 1 leaves a colour as it is")
	t.check(Palette.brick(Brick.new(1)) == Palette.BRICK and Palette.brick(Brick.new(4)) == Palette.BRICK, "a level brick is one colour, whatever its HP")
	var boss := Brick.new(500)
	boss.boss = true
	var steps := [Palette.brick(boss)]
	boss.hp = 1
	steps.append(Palette.brick(boss))
	t.check(steps == [Palette.TOUGH, Palette.TOUGH], "the boss is deep violet, hit or not")
	t.check(boss.max_hp == 500 and boss.copy().max_hp == 500 and boss.copy().boss, "a brick keeps the HP it had whole, which its hole is measured against")


## The game can be walked from the menu to a level and back through Main's navigation.
func _walk(t: Node) -> void:
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	var screen := func() -> Node: return main.screen.get_child(0)
	t.check(main.screen.get_child_count() == 1 and screen.call().scene_file_path == Main.MENU, "the game opens on the main menu")
	Main.show_settings()
	t.check(screen.call().scene_file_path == Main.SETTINGS, "show_settings opens Settings")
	Main.show_hub()
	var play := screen.call() as Play
	t.check(play != null and play._hub.scene_file_path == Play.HUB and play._hub.visible, "show_hub opens the hub")
	var hub := play._hub
	var level := Main.show_level(1)
	t.check(screen.call() == play and play._hub == hub and not hub.visible, "show_level keeps the hub, hidden")
	t.check(level != null and level == play._level and level.scene_file_path == Play.LEVEL and level.get("level") == 1, "show_level opens the level scene with its number set, and returns it")
	t.check(main.screen.theme == UiTheme.build(), "the screens carry the one theme")
	Main.show_hub()
	await t.tree().process_frame
	t.check(not is_instance_valid(level) and play._hub == hub and hub.visible, "show_hub frees the level and shows the same hub again")
	Main.set_bloom(1.0)
	t.check(is_equal_approx(main.env.glow_intensity, Main.GLOW_MAX), "set_bloom(1) raises the bloom to its ceiling")
	Settings.reduce_flashing = true
	t.check(is_equal_approx(main.env.glow_intensity, Main.GLOW_MAX_CALM), "reduce flashing caps the bloom")
	Settings.crt = false
	t.check(main.crt.material.get_shader_parameter("enabled") == false and main.crt.visible, "the CRT setting only switches the shader's flag")
	Main.show_menu()
	t.check(screen.call().scene_file_path == Main.MENU and is_equal_approx(main.env.glow_intensity, Main.GLOW), "changing screen puts the bloom back to rest")
	await _input(t, main)
	main.free()
	t.check(Main._it == null, "a freed Main is forgotten")


## Input reaches the game through Main, with the mouse moved the way the CRT curves the picture.
func _input(t: Node, main: Main) -> void:
	var at := Vector2(60, 40)  # a point on the screen, near a corner, where the curve moves things most
	t.check(main._warp(at) == at, "with the CRT off the mouse is where it is")
	Settings.crt = true
	t.check(main._warp(at).distance_to(at) > 2.0 and main._warp(Main.FRAME / 2) == Main.FRAME / 2, "with the CRT on the mouse is moved, except at the centre")
	var button := Button.new()
	button.size = Vector2(8, 8)
	button.position = main._warp(at) - button.size / 2
	main.screen.add_child(button)
	var presses := [0]
	button.pressed.connect(func() -> void: presses[0] += 1)
	for pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = at
		click.global_position = at
		t.get_viewport().push_input(click, true)  # not Input.parse_input_event: headless, the window is 64 x 64
		await t.tree().process_frame
		await t.tree().process_frame
	t.check(presses[0] == 1, "a click lands on the button drawn under it")
	# A tooltip: View is fed by Main alone, and shows none unless Main has told it the pointer is over it.
	button.tooltip_text = "Tip"
	var hover := InputEventMouseMotion.new()
	hover.position = at
	hover.global_position = at
	t.get_viewport().push_input(hover, true)
	await t.tree().create_timer(ProjectSettings.get_setting("gui/timers/tooltip_delay_sec") + 0.3).timeout
	var tips := main.view.find_children("*", "PopupPanel", true, false).filter(func(p: Node) -> bool: return (p as Window).visible)
	t.check(tips.size() == 1, "hovering a control shows its tooltip")
	# Godot spends the first key pressed while a tooltip shows on closing the tooltip: no screen gets that key.
	var behind_tip := EscListener.new()
	main.screen.add_child(behind_tip)
	var first := InputEventKey.new()
	first.keycode = KEY_ESCAPE
	first.pressed = true
	t.get_viewport().push_input(first, true)
	await t.tree().process_frame
	t.check(behind_tip.heard == 0 and main.view.find_children("*", "PopupPanel", true, false).is_empty(), "a key pressed while a tooltip shows closes the tooltip and goes no further")
	behind_tip.free()
	for key: Key in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]:
		var press := InputEventKey.new()
		press.physical_keycode = key
		var action: StringName = {KEY_W: &"paddle_up", KEY_UP: &"paddle_up", KEY_S: &"paddle_down", KEY_DOWN: &"paddle_down"}[key]
		t.check(press.is_action(action), "%s is %s" % [OS.get_keycode_string(key), action])
	# Back (see main.gd): Esc reaches a screen's _unhandled_input, and a handled Esc stops at the first screen.
	var behind := EscListener.new()
	var front := EscListener.new()
	main.screen.add_child(behind)
	main.screen.add_child(front)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	t.get_viewport().push_input(esc, true)
	t.check(front.heard == 1 and behind.heard == 0, "Esc reaches the screen in front as ui_cancel, and stops there once it is handled")


class EscListener:
	extends Node
	var heard := 0

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed(&"ui_cancel"):
			heard += 1
			get_viewport().set_input_as_handled()


func _across(t: Node) -> void:
	_names(t)
	_web(t)
	_key_rule(t)
	_blasts_die_out(t)
	_snapshot(t)
	await _levels(t)


## Ids and names one lane wrote and another reads: cues (Sfx -> its wav files), colours (upgrades -> Palette),
## stats (upgrades -> Balance).
func _names(t: Node) -> void:
	var constants := (Sfx.get_script() as GDScript).get_script_constant_map()
	for constant: String in constants:
		if constants[constant] is StringName and constant != "QUIET":
			t.check(ResourceLoader.exists(Sfx.DIR.path_join("%s.wav" % constants[constant])), "Sfx.%s has a wav file" % constant)

	t.check(not Progress.upgrades().is_empty(), "data/upgrades holds upgrades")
	for u in Progress.upgrades():
		t.check(Palette.MEANINGS.has(u.meaning()), "the %s upgrade's category has a Palette meaning" % u.id)
		t.check(Progress.balance.get(u.stat) is float, "the %s upgrade's stat, \"%s\", is a Balance property" % [u.id, u.stat])


## docs/design/upgrades.md: an upgrade and what it needs first. No node of the first can be reached from the
## seed without passing through a node of the second.
const NEEDS := {&"combo_window": &"combo", &"combo_damage": &"combo", &"crit_damage": &"crit", &"explosion_size": &"explosion",
		&"explosion_damage": &"explosion", &"arcs": &"chain_lightning", &"static": &"chain_lightning", &"capacitor": &"chain_lightning",
		&"lightning_damage": &"chain_lightning", &"shards": &"frag", &"magazine": &"frag", &"frag_damage": &"frag",
		&"burn": &"combo", &"kindling": &"burn", &"burn_damage": &"burn", &"splitter_hits": &"splitter_chance", &"splitter_split": &"splitter_chance",
		&"cluster": &"explosion", &"payload": &"cluster"}


## The web scene (the hub lane) against the upgrades (the state lane): each upgrade has one node, one seed, every
## node can be bought in the scene's order, and nothing is reached before what it needs.
func _web(t: Node) -> void:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var nodes := web.nodes()
	for u in Progress.upgrades():
		var held := nodes.filter(func(n: HubNode) -> bool: return n.upgrade == u).size()
		t.check(held == 1, "the web has one node for %s, holding its copies (has %d)" % [u.id, held])
	t.check(nodes.all(func(n: HubNode) -> bool: return n.upgrade != null), "every web node sells an upgrade")
	var seeds := nodes.filter(func(n: HubNode) -> bool: return n.is_seed)
	t.check(seeds.size() == 1 and nodes[0].is_seed and nodes[0].cell == Vector2i.ZERO, "the web has one seed, first in the scene, at cell (0, 0)")
	# The layout stays readable: tiles 2 steps apart or more, and every link clear of the other tiles and links.
	var near := []
	for a in nodes:
		for b in nodes:
			var d := (a.cell - b.cell).abs()
			if a.name < b.name and maxi(d.x, d.y) < 2:
				near.append([a.name, b.name])
	t.check(near.is_empty(), "web nodes sit 2 steps apart or more (%s don't)" % [near])
	var over := []
	var links := web.links()
	for l in links:
		var p: Vector2 = l[0].home().get_center()
		var q: Vector2 = l[1].home().get_center()
		for n in nodes:
			var c := n.home().get_center()
			if n not in l and Geometry2D.get_closest_point_to_segment(c, p, q).distance_to(c) < HubNode.SIZE.x * 0.75:
				over.append([l[0].name, l[1].name, n.name])
		for m in links:
			if l[0].name < m[0].name and not (m[0] in l or m[1] in l) \
					and Geometry2D.segment_intersects_segment(p, q, m[0].home().get_center(), m[1].home().get_center()) != null:
				over.append([l[0].name, l[1].name, m[0].name, m[1].name])
	t.check(over.is_empty(), "no web link runs over a node or across another link (%s do)" % [over])
	# The scene's order is a buying order: HubWeb.own_first relies on it, and it makes every node reachable.
	for i in range(1, nodes.size()):
		t.check(web.neighbours(nodes[i]).any(func(m: HubNode) -> bool: return nodes.find(m) < i),
				"web node %s links to a node before it in the scene, so it can be reached from the seed" % nodes[i].name)
	for id: StringName in NEEDS:
		var seen := _reach(web, func(m: HubNode) -> bool: return m.upgrade.id != NEEDS[id])
		var early := seen.filter(func(n: HubNode) -> bool: return n.upgrade.id == id).map(func(n: HubNode) -> StringName: return n.name)
		t.check(early.is_empty(), "no %s node can be reached without a %s node first (%s can)" % [id, NEEDS[id], early])
	# The phase presets (Phases, so the Admin panel's) are the bot's purchases, in order: each is a copy on a node on
	# offer or owned and not maxed once the ones before it are owned (so they hang together from the seed), and the
	# levels cleared at each phase pay for the keys spent by then. A path's copies up to a cut were bought with that
	# cut's level unlocked (its clear round's after the unlock).
	for strategy: String in Phases.table:
		for order: String in Phases.table[strategy]:
			var bad := _buy_path(web, Phases.table[strategy][order])
			t.check(not bad, "the phase preset %s, keys %s, can be bought in its order through the web (not at %s)" % [strategy, order, bad])
	# Show all: on a fresh save every node shows, none locked.
	Progress.reset()
	HubWeb.reveal = true
	t.check(nodes.all(func(n: HubNode) -> bool: return web.state(n) != HubNode.State.LOCKED), "the admin's Show all leaves no node locked")
	HubWeb.reveal = false
	# The panel's count per upgrade owns that many copies on its node and leaves the rest alone, ranks in step.
	var admin := Admin.new()
	t.add_child(admin)
	admin._apply(Admin.presets["Level 3.1"])
	var multiball := Progress.upgrade(&"multiball")
	var before := Progress.copies().filter(func(n: StringName) -> bool: return n != &"Multiball")
	admin._set_rank(2, multiball)
	var others := func() -> Array: return Progress.copies().filter(func(n: StringName) -> bool: return n != &"Multiball")
	t.check(Progress.rank(multiball) == 2 and web.owns(web.get_node("Multiball")) and others.call() == before,
			"the admin's Multiball count of 2 owns two copies on its node and keeps the others")
	admin._set_rank(0, multiball)
	t.check(Progress.rank(multiball) == 0 and not web.owns(web.get_node("Multiball")) and others.call() == before, "and a count of 0 drops the node")
	# Each resource's buttons add to it and Zero takes it to 0, keys included (Progress.key_bonus).
	for r: String in Admin.ADD:
		var was := admin._amount(r)
		admin._add(r, Admin.ADD[r][0])
		var added: bool = admin._amount(r) == was + Admin.ADD[r][0]
		admin._add(r, -admin._amount(r))
		t.check(added and admin._amount(r) == 0, "the admin's %s buttons add %d and Zero zeroes it" % [r, Admin.ADD[r][0]])
	# The picker's presets are the phase table's for the strategy and key order picked, best value in today's order
	# by default.
	var strategies := Phases.table.keys()
	var cheapest := strategies.find("cheapest")
	var frag_first: String = Phases.table["cheapest"].keys().filter(func(o: String) -> bool: return o.begins_with("frag")).front()
	t.check(admin._strategy == strategies[0] and admin._keys == Phases.table[strategies[0]].keys()[0], "the admin's picker starts on best value in today's key order")
	admin._pick(cheapest, true)
	admin._pick(Phases.table["cheapest"].keys().find(frag_first), false)
	admin._apply(Admin.preset(3, 1, admin._strategy, admin._keys))
	var want := Phases.owned(3, 1, "cheapest", "frag")
	want.sort()
	var got := Progress.copies()
	got.sort()
	t.check(got == want and want != Phases.owned(3, 1) and Progress.unlocked == 3,
			"the admin's picker applies cheapest, Frag first, at Level 3.1 (%d copies, %d wanted)" % [got.size(), want.size()])
	admin.free()
	Progress.reset()
	web.free()


## A phase table path bought copy by copy through the web, each level unlocked up to its cuts: "" or the first
## copy not on offer, or the keys gone below 0.
func _buy_path(web: HubWeb, path: Dictionary) -> String:
	Progress.ranks.clear()
	var at := 0
	for c in path.cuts.size():
		Progress.unlocked = c + 1  # a key node is on offer only once a key has been paid
		for cut: Variant in path.cuts[c]:
			while cut != null and at < int(cut):
				var n := web.get_node_or_null(String(path.bought[at])) as HubNode
				if n == null or web.state(n) not in [HubNode.State.AVAILABLE, HubNode.State.OWNED] or Progress.maxed(n.upgrade):
					return "copy %d, %s" % [at + 1, path.bought[at]]
				Progress.ranks[n.upgrade.id] = Progress.rank(n.upgrade) + 1
				at += 1
		if Progress.keys() < 0:
			return "%d keys at level %d" % [Progress.keys(), c + 1]
	return ""


## The web's nodes reached from the seed through the nodes `open` lets through.
func _reach(web: HubWeb, open: Callable) -> Array[HubNode]:
	var seen: Array[HubNode] = [web.seed_node()]
	var i := 0
	while i < seen.size():
		for m in web.neighbours(seen[i]):
			if open.call(m) and not m in seen:
				seen.append(m)
		i += 1
	return seen


## docs/design/bricks.md, "The blasts die out": with every Explosion and Explosion Size copy owned, an explosive brick
## of each size going off sets off fewer than one other explosive brick on average on every level. By arithmetic from
## the upgrade files: its fragments, and theirs, land inside its blast and blast inside it (Round, FRAGMENT_GO), so its
## cascade reaches no brick its blast does not; then the most other level bricks that blast reaches on the level,
## times the chance each holds an explosive brick of that size.
func _blasts_die_out(t: Node) -> void:
	var explosion := Progress.upgrade(&"explosion")
	var grow := Progress.upgrade(&"explosion_size")
	var chance := explosion.amount * explosion.max_rank
	var reach := Progress.balance.explosion_reach + grow.amount * grow.max_rank
	for size: int in [2, 4]:
		t.check(Round.FRAGMENT_GO.y * size * 0.5 + Round.reach_of(reach, size >> 1) <= Round.reach_of(reach, size) + 1e-6,
				"a %d x %d explosive brick's fragments land and blast inside its blast" % [size, size])
	for n in range(1, Levels.count() + 1):
		var board := Levels.read(n).board
		board.level = 0  # uncut: the chance is a painted brick's, so count those
		var round := Round.new(board, Progress.balance, n)
		var level := func(b: Brick) -> bool: return b != round.boss
		for size: int in [1, 2, 4]:
			var most := 0
			for b: Brick in round.board.bricks.filter(level):
				most = maxi(most, round.board.bricks_in(Rect2(b.rect().get_center(), Vector2.ZERO).grow(Round.reach_of(reach, size))).filter(level).size() - 1)
			var odds := chance / (size * size)
			t.check(most * odds < 1.0, "on level %d a %d x %d explosive brick sets off fewer than one other at %.3f%%: %d x %.3f%% = %.2f"
					% [n, size, size, odds * 100, most, odds * 100, most * odds])


## The key rule (upgrades.md, "Keys"): a key node is one copy for keys and no coins, hanging off one gate, a coin
## node, so no level locks one. Which nodes are keyed, and the 1 key each level pays, are state.gd's (KEYS, _keys).
func _key_rule(t: Node) -> void:
	for u in Progress.upgrades().filter(func(u: Upgrade) -> bool: return u.keys > 0):
		t.check(u.max_rank == 1 and u.cost(0) == 0 and not u.in_gold(), "the key node %s is one copy, for keys and no coins" % u.id)
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	for n in web.nodes().filter(func(n: HubNode) -> bool: return n.keyed):
		var gate := n.get_node_or_null(n.links[0]) as HubNode if n.links.size() == 1 else null
		t.check(gate != null and gate.upgrade.keys == 0 and not gate.upgrade.in_gold(), "the key node %s hangs off one gate, a coin node" % n.name)
	web.free()


## With every upgrade owned, Progress.snapshot() hands a round each number it reads, moved off its base.
func _snapshot(t: Node) -> void:
	_own_everything()
	var stats := Progress.snapshot()
	for u in Progress.upgrades():
		t.check(signf(stats.base(u.stat) - Progress.balance.base(u.stat)) == signf(u.amount) and is_equal_approx(stats.base(u.stat), Progress.stat(u.stat)),
				"owning %s moves %s in the snapshot the way its amount says" % [u.id, u.stat])
	var round := Round.new(Levels.read(1).board, stats, 4)
	t.check(round.paddle.length == stats.paddle_size
			and is_equal_approx(round.speed_of(round.balls[0]), stats.ball_speed), "a round takes its paddle and ball speed from the snapshot")
	var plain: Array = round.board.bricks.filter(func(b: Brick) -> bool: return not b.boss and not b.core and b.hp == 1)
	round.hit_brick(plain[0], Round.Cause.BLAST, Vector2.RIGHT)
	t.check(round.combo.count == 1 and round.combo.window > Progress.balance.combo_window, "the snapshot turns combos on and widens the window")
	Progress.reset()


## Every level plays: its board builds a round that steps to an end on a fresh save, and again with every upgrade
## owned.
func _levels(t: Node) -> void:
	t.check(Levels.count() > 0, "there are levels")
	for n in range(1, Levels.count() + 1):
		var level := Levels.read(n)
		var fresh := Progress.snapshot()
		# The lane is 58 screen pixels at every size, but the paddle and the ball keep their size in units, so a
		# small level has no room for them: with the shipped numbers a level needs 12 rows.
		t.check(level.board.lane() - fresh.paddle_inset - fresh.paddle_thickness >= fresh.ball_size, "level %d is big enough for a ball to pass between the paddle and the grid" % n)
		var path := Round.launch_path(level.board, fresh)
		for b in level.board.bricks:
			if b.rect().intersects(path):
				t.check(false, "level %d has no brick where the ball rests or between it and the paddle (%s)" % [n, b.at])
		await _play(t, "level %d on a fresh save" % n, Round.new(level.board, fresh, n), false)

		_own_everything()
		await _play(t, "level %d with every upgrade" % n, Round.new(level.board, Progress.snapshot(), n), true)
		Progress.reset()
		Progress.save()


## Steps a round to its end with a paddle that follows the ball nearest to it, a little off centre, launching
## each ball that waits on the paddle, and checks
## that it ended, that the ball reached the bricks and that the coins are the formula's. With `sound`, Sfx is
## wired to it as the level screen will wire it, and must be heard.
func _play(t: Node, what: String, round: Round, sound: bool) -> void:
	var heard: Array[StringName] = []
	var listen := func(cue: StringName, _player: AudioStreamPlayer) -> void: heard.append(cue)
	if sound:
		# The whole round is stepped within a few milliseconds, and Sfx spaces a cue's voices in real time: wait
		# out what the round before queued, or this round's first sounds are dropped as part of that burst.
		await t.tree().create_timer(0.15).timeout
		Sfx.played.connect(listen)
		Sfx.connect_round(round)
	var touched := [0]
	round.brick_hit.connect(func(_cell: Brick, _hp: float, _cause: Round.Cause) -> void: touched[0] += 1)
	round.brick_broken.connect(func(_brick: Brick, _cause: Round.Cause, _dir: Vector2, _coins: int) -> void: touched[0] += 1)
	var steps := 0
	while not round.over and steps < 120 * 180:  # three minutes: the field reaches the line, or its pattern ends, well before
		var target := round.paddle.y
		var nearest := INF
		for ball in round.balls:
			if ball.pos.x < nearest:
				nearest = ball.pos.x
				target = ball.pos.y + round.paddle.length * 0.3
		round.launch()  # a ball on the paddle, if any: launched at once, as a player would
		round.step(1.0 / 120.0, target)
		steps += 1
	t.check(round.over, "%s: the round ends" % what)
	t.check(touched[0] > 0, "%s: the ball reaches a brick" % what)
	t.check(round.coins == Coins.total(round.tally, round.stats), "%s: the coins are the formula's" % what)
	if sound:
		await t.tree().create_timer(0.15).timeout  # the voices Sfx queued have started by now
		Sfx.played.disconnect(listen)
		t.check(Sfx.ROUND_START in heard and (Sfx.PADDLE_HIT in heard or Sfx.WALL_BOUNCE in heard) and (Sfx.BRICK_HIT in heard or Sfx.BRICK_BREAK in heard),
				"%s: Sfx plays the round: its start, a bounce and a brick (heard %s)" % [what, heard])
	print("   contracts: %s: %s after %.1f s, %d bricks broken, %d coins" % [what, Round.End.find_key(round.reason), steps / 120.0, round.tally.broken, round.coins])


## Every upgrade at its top rank, saved.
func _own_everything() -> void:
	for u in Progress.upgrades():
		Progress.ranks[u.id] = u.max_rank
	Progress.save()
