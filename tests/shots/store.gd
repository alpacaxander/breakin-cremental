extends RefCounted
## The store page's pictures (docs/demo-release.md, item 17), from real play with the bloom and the CRT: a big
## combo's cash-out mid-flight, a busy late round on level 3, Setup with items placed, the web well filled in, and
## level 1 early. The rounds are played by the balance bot's good player (tests/balance.gd, Player) through the
## mouse, as a person would. Most are strips; pick the best frame by eye and copy it to docs/business/media/.
## tests/clips/ records clips with the same player (play(), below; see tests/clips.gd).

const Bot := preload("res://tests/balance.gd")
## Level 3 (1280 x 640 units, bricks from x 640): three Splitters and every free-form item, clear of the bricks and
## the launch path.
const PLACED_3 := [
	{"kind": "splitter", "col": 37, "row": 2},
	{"kind": "splitter", "col": 37, "row": 9},
	{"kind": "splitter", "col": 37, "row": 16},
	{"kind": "cannon", "x": 300.0, "y": 100.0, "rot": 0.0},
	{"kind": "valve", "x": 400.0, "y": 420.0, "rot": 0.0},
	{"kind": "valve", "x": 520.0, "y": 560.0, "rot": 90.0},
	{"kind": "black_hole", "x": 200.0, "y": 500.0, "rot": 0.0},
	{"kind": "black_hole", "x": 500.0, "y": 240.0, "rot": 0.0},
	{"kind": "black_hole", "x": 300.0, "y": 260.0, "rot": 0.0},
	{"kind": "booster", "x": 450.0, "y": 100.0, "rot": 90.0},
	{"kind": "booster", "x": 560.0, "y": 380.0, "rot": 45.0},
]


func shots() -> Array[Dictionary]:
	return [
		{"name": "cash_out", "save": "maxed", "setup": _cash_out.bind(150, 2400), "settle": 24, "frames": 8, "every": 6},
		{"name": "l3_busy", "save": "maxed", "setup": _play.bind(3, PLACED_3, 360), "settle": 0, "frames": 8, "every": 10},
		{"name": "setup_l3", "save": "maxed", "setup": _setup.bind(3, PLACED_3), "settle": 30},
		{"name": "web", "setup": _web.bind("Level 3.3", 0.75), "settle": 30},
		{"name": "l1_early", "setup": _play.bind(1, [], 240), "settle": 0, "frames": 10, "every": 30},
	]


func _setup(_main: Main, number: int, placed: Array) -> Control:
	Progress.layouts[number] = placed
	return Main.show_level(number)


## Level `number` in Play with seed 7, the bot at the mouse, after `ticks` physics steps.
func _play(main: Main, number: int, placed: Array, ticks: int) -> Round:
	var level := _setup(main, number, placed)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	play(main, level, round)
	for i in ticks:
		await main.get_tree().physics_frame
	return round


## Plays level 3 until its combo reaches `count` (or `ticks` steps pass), then ends it as its window running out
## would (Round.step), so the shot's settle lands in the cash-out's flight. The play goes on behind it.
func _cash_out(main: Main, count: int, ticks: int) -> void:
	var round := await _play(main, 3, PLACED_3, 240)
	for i in ticks:
		if round.combo.count >= count:
			break
		await main.get_tree().physics_frame
	round.combo.held = 0.0
	if round.combo.tick(99.0):
		round.combo_changed.emit(0, 1)


## The upgrade screen with the Admin preset `preset`'s nodes owned (src/debug/admin.gd, Phases), zoomed by `zoom`
## about its middle.
func _web(main: Main, preset: String, zoom: float) -> void:
	var p: Dictionary = Admin.presets[preset]
	Progress.unlocked = p.unlocked
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	web.own(p.owned)
	web.free()
	Progress.coins = 4321
	Main.show_hub()
	var shown: HubWeb = main.screen.get_child(0).get_node("Hub/Web")
	shown.zoom_at(shown.size / 2, zoom)


## The bot's good player at the mouse until the round ends or the level goes: a charge on the paddle goes once no
## other ball is in play, as the bot fires it.
static func play(main: Main, level: Control, round: Round) -> void:
	var player = Bot.Player.new(Bot.SKILLS.good, 7)
	while is_instance_valid(level) and level.get("round") == round and not round.over:
		if round.waiting and round.balls.size() == 1:
			round.launch()
		var event := InputEventMouseMotion.new()
		event.position = LevelArena.ORIGIN + Vector2(round.paddle.x, player.target(round)) * round.board.zoom()
		event.global_position = event.position
		main.view.push_input(event, true)
		await main.get_tree().physics_frame
