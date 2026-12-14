extends RefCounted
## The Steam screenshots (docs/demo-release.md, item 27) at 1920 x 1080, from real play as tests/shots/store.gd takes
## them (the bot's good player at the mouse, bloom and CRT on): the cash-out mid-flight, a busy round on each level,
## level 1 fresh beside level 1 maxed at the same moment, the web late in the game, one
## node's detail in it, the Summary after a big round and the end screen. Most are strips; pick the best frame by eye
## and copy it to docs/business/media/screenshots/. No shot shows the main menu, whose title is a placeholder.

const Store := preload("res://tests/shots/store.gd")
const HD := Vector2i(1920, 1080)
## Frames the Summary waits, past its own delay, for a combo running at the round's end to cash out (as level.gd).
const CASH_WAIT := roundi((LevelHud.CASH_END - LevelSummary.DELAY) * 60.0)
var _store: RefCounted = Store.new()  # kept, so the setups bound to it stay alive


func shots() -> Array[Dictionary]:
	return [
		{"name": "cash_out", "save": "maxed", "size": HD, "setup": _store._cash_out.bind(150, 2400), "settle": 24, "frames": 8, "every": 6},
		{"name": "cash_flight", "save": "maxed", "size": HD, "setup": _store._cash_out.bind(150, 2400), "settle": 50, "frames": 10, "every": 2},
		{"name": "l1_maxed", "save": "maxed", "size": HD, "setup": _store._play.bind(1, 300), "settle": 0, "frames": 8, "every": 10},
		{"name": "l1_fresh", "size": HD, "setup": _store._play.bind(1, 300), "settle": 0, "frames": 8, "every": 10},
		{"name": "l2_busy", "save": "maxed", "size": HD, "setup": _store._play.bind(2, 480), "settle": 0, "frames": 8, "every": 10},
		{"name": "l3_busy", "save": "maxed", "size": HD, "setup": _store._play.bind(3, 360), "settle": 0, "frames": 8, "every": 10},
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


## Level 3 maxed, played to its end by the bot; the settle lands on the Summary.
func _summary(main: Main) -> void:
	var round: Round = await _store._play(main, 3, 0)
	while not round.over:
		await main.get_tree().physics_frame
