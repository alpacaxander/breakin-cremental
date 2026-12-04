extends RefCounted
## The Steam screenshots (docs/demo-release.md, item 27) at 1920 x 1080, from real play as tests/shots/store.gd takes
## them (the bot's good player at the mouse, bloom and CRT on): the cash-out mid-flight, a busy round on each level,
## level 1 fresh beside level 1 maxed at the same moment, Setup with items placed, the web late in the game, one
## node's detail in it, the Summary after a big round and the end screen. Most are strips; pick the best frame by eye
## and copy it to docs/business/media/screenshots/. No shot shows the main menu, whose title is a placeholder.

const Store := preload("res://tests/shots/store.gd")
const HD := Vector2i(1920, 1080)
## Frames the Summary waits, past its own delay, for a combo running at the round's end to cash out (as level.gd).
const CASH_WAIT := roundi((LevelHud.CASH_END - LevelSummary.DELAY) * 60.0)
## A Splitter's "row" is a brick row (two grid rows), as Layout keeps cells.
## Level 1 (768 x 384 units, columns of bricks at columns 34, 42 and 50): four Splitters between the columns and
## every free-form item in front of them.
const PLACED_1 := [
	{"kind": "splitter", "col": 38, "row": 0},
	{"kind": "splitter", "col": 38, "row": 3},
	{"kind": "splitter", "col": 46, "row": 1},
	{"kind": "splitter", "col": 46, "row": 4},
	{"kind": "cannon", "x": 200.0, "y": 70.0, "rot": 0.0},
	{"kind": "valve", "x": 300.0, "y": 300.0, "rot": 0.0},
	{"kind": "valve", "x": 440.0, "y": 110.0, "rot": 90.0},
	{"kind": "black_hole", "x": 160.0, "y": 300.0, "rot": 0.0},
	{"kind": "black_hole", "x": 420.0, "y": 220.0, "rot": 0.0},
	{"kind": "black_hole", "x": 260.0, "y": 170.0, "rot": 0.0},
	{"kind": "booster", "x": 340.0, "y": 60.0, "rot": 90.0},
	{"kind": "booster", "x": 480.0, "y": 320.0, "rot": 45.0},
]
## Level 2 (1152 x 576 units, pairs from column 24 on every other brick row): four Splitters in the empty brick
## rows and every free-form item in front of the pairs.
const PLACED_2 := [
	{"kind": "splitter", "col": 30, "row": 1},
	{"kind": "splitter", "col": 34, "row": 3},
	{"kind": "splitter", "col": 38, "row": 5},
	{"kind": "splitter", "col": 42, "row": 7},
	{"kind": "cannon", "x": 200.0, "y": 80.0, "rot": 0.0},
	{"kind": "valve", "x": 260.0, "y": 420.0, "rot": 0.0},
	{"kind": "valve", "x": 330.0, "y": 200.0, "rot": 90.0},
	{"kind": "black_hole", "x": 140.0, "y": 460.0, "rot": 0.0},
	{"kind": "black_hole", "x": 320.0, "y": 320.0, "rot": 0.0},
	{"kind": "black_hole", "x": 200.0, "y": 250.0, "rot": 0.0},
	{"kind": "booster", "x": 320.0, "y": 80.0, "rot": 90.0},
	{"kind": "booster", "x": 330.0, "y": 520.0, "rot": 45.0},
]

var _store: RefCounted = Store.new()  # kept, so the setups bound to it stay alive


func shots() -> Array[Dictionary]:
	return [
		{"name": "cash_out", "save": "maxed", "size": HD, "setup": _store._cash_out.bind(150, 2400), "settle": 24, "frames": 8, "every": 6},
		{"name": "cash_flight", "save": "maxed", "size": HD, "setup": _store._cash_out.bind(150, 2400), "settle": 50, "frames": 10, "every": 2},
		{"name": "l1_maxed", "save": "maxed", "size": HD, "setup": _store._play.bind(1, PLACED_1, 300), "settle": 0, "frames": 8, "every": 10},
		{"name": "l1_fresh", "size": HD, "setup": _store._play.bind(1, [], 300), "settle": 0, "frames": 8, "every": 10},
		{"name": "l2_busy", "save": "maxed", "size": HD, "setup": _store._play.bind(2, PLACED_2, 480), "settle": 0, "frames": 8, "every": 10},
		{"name": "l3_busy", "save": "maxed", "size": HD, "setup": _store._play.bind(3, Store.PLACED_3, 360), "settle": 0, "frames": 8, "every": 10},
		{"name": "setup_l3", "save": "maxed", "size": HD, "setup": _store._setup.bind(3, Store.PLACED_3), "settle": 30},
		{"name": "setup_l2", "save": "maxed", "size": HD, "setup": _store._setup.bind(2, PLACED_2), "settle": 30},
		{"name": "web_late", "size": HD, "setup": _store._web.bind("Level 3.3", 0.6), "settle": 30},
		{"name": "web_detail", "size": HD, "setup": _detail.bind("Level 3.2", &"BlackHole3"), "settle": 30},
		{"name": "summary", "save": "maxed", "size": HD, "setup": _summary, "settle": 110 + CASH_WAIT, "frames": 3, "every": 30},
		{"name": "end", "save": "maxed", "size": HD, "setup": func(_main: Main) -> void: Main.show_end()},
	]


## The web with the preset's nodes owned and `node` (open to buy, for coins) selected, its detail panel showing,
## with the pointer over it.
func _detail(main: Main, preset: String, node: StringName) -> void:
	_store._web(main, preset, 1.0)
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var n: Control = hub.get_node("Web").get_node(String(node))
	hub.select(n)
	var event := InputEventMouseMotion.new()
	event.position = n.get_global_rect().get_center()
	event.global_position = event.position
	main.view.push_input(event, true)


## Level 3 maxed with every item placed, played to its end by the bot; the settle lands on the Summary.
func _summary(main: Main) -> void:
	var round: Round = await _store._play(main, 3, Store.PLACED_3, 0)
	while not round.over:
		await main.get_tree().physics_frame
