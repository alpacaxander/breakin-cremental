extends RefCounted
## Trailer 169, chapters 1 and 2 (plan/170): one round of a level at one point of the game, played by the balance
## bot's player at the mouse (tests/shots/store.gd play()) from the launch to its end (or `longest` s of play),
## the cash-out and the Summary's count-up; then, with `loop` on, the loop once more by hand: the pointer comes up
## where the mouse was, clicks UPGRADES, buys `buys` copies of the `buy` node, clicks PLAY and the dialog's PLAY,
## and launches the next round, which the bot plays for `again` s with the pointer gone again.
## The save is the phase table's copies at the level's `phase` (src/debug/phases.gd, as the Admin presets have
## them; 0 is a fresh save, 4 every node the keys reach) with `coins` in hand.
## It prints each break's pay, each cash-out and every step of the loop with the clip's second, to pick in-points.
## This file is level 1 on a fresh save, the first loop of all; tb2_ch1_l1, tb2_ch1_l3 and tb2_ch2_loop extend it.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch1_rung

const Hand := preload("res://tests/clips/hand.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 60.0  # a ceiling: the clip ends when record() does
var size := Vector2i(1920, 1080)
var level := 1
var phase := 0
var coins := 0
var start := 7  # the round's seed; the next round's comes from it too
var rest := 0.4  # s the ball sits on the paddle before the launch
var longest := 200.0  # s of play at most
var after := 3.0  # s held after the Summary's count-up, without the loop
var loop := 1
var buy := "Damage"  # the node bought
var buys := 2
var again := 3.0  # s of the next round
var music := 0.0  # the trailer's bed carries the music; the game's sound stays
var quiet_breaks := false  # print the cash-outs only, for rounds that break hundreds of bricks
var ranks := {}  # upgrade id -> rank, set on top of the phase's copies (tb2_ch1_l3d: Brick Density maxed)

var _f0 := 0


func record(main: Main) -> void:
	seed(start)
	Hand.quiet()
	Settings.music_volume = music
	Progress.unlocked = level
	if phase >= 4:
		Progress.unlocked = Levels.count() + 1
		HubWeb.own_first(Progress.upgrades().size(), true)
	elif phase > 0:
		Hand.own(Phases.owned(level, phase))
	for id: StringName in ranks:
		print("rank %s: %d -> %d" % [id, Progress.ranks.get(id, 0), ranks[id]])
		Progress.ranks[id] = ranks[id]
	Progress.coins = coins
	var screen := Main.show_level(level)
	screen.call("start", start)
	var round: Round = screen.get("round")
	_f0 = Engine.get_process_frames()
	_log(round)
	await Hand.wait(main, rest)
	round.launch()
	print("%6.2f launch" % _t())
	Store.play(main, screen, round)
	var steps := 0
	while not round.over and steps < longest * Engine.physics_ticks_per_second:
		await main.get_tree().physics_frame
		steps += 1
	print("%6.2f %s, round coins %d, best combo %d" % [_t(), "over: %s" % Round.End.keys()[round.reason] if round.over else "cut", round.coins, round.tally.best_combo])
	if not round.over:
		return
	var summary: Control = screen.get_node("Summary")
	var first: Button = null
	while not (first and first.is_visible_in_tree()):
		await main.get_tree().process_frame
		first = summary.find_child("Upgrades", true, false)
	print("%6.2f the Summary shows" % _t())
	# Its rows, a row's wait, then the count-up (LevelSummary).
	await Hand.wait(main, LevelSummary.ROW * (summary.find_children("*", "GridContainer", true, false).reduce(func(n: int, g: Node) -> int: return n + g.get_child_count() / 4, 0) + 1) + LevelSummary.COUNT)
	print("%6.2f its count-up is done, %d coins" % [_t(), Progress.coins])
	if not loop:
		await Hand.wait(main, after)
		return
	await Hand.wait(main, 0.6)
	# The pointer comes up where the bot's mouse left it, by the paddle.
	Hand.pointer(main, Vector2(LevelArena.ORIGIN.x + round.paddle.x * round.board.zoom(), screen.get("_mouse_y")))
	await Hand.wait(main, 0.3)
	await _press(main, first, 0.6)
	print("%6.2f upgrades" % _t())
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var web: HubWeb = hub.get_node("Web")
	var node: HubNode = web.nodes().filter(func(n: HubNode) -> bool: return n.name == buy)[0]
	await Hand.wait(main, 0.5)
	await Hand.glide(main, node.get_global_rect().get_center(), 0.7)
	for i in buys:
		await Hand.wait(main, 0.25)
		var had := Progress.coins
		await Hand.click(main)
		print("%6.2f bought %s: %d coins, %d left" % [_t(), buy, had - Progress.coins, Progress.coins])
	await Hand.wait(main, 0.4)
	await _press(main, hub.get_node("Bar/PlayLevel"), 0.6)
	print("%6.2f play" % _t())
	await Hand.wait(main, 0.35)
	await _press(main, hub.get_node("Levels").find_child("Go", true, false), 0.5)
	print("%6.2f go" % _t())
	var next: Control = main.screen.get_child(0).get("_level")
	var r2: Round = next.get("round")
	await Hand.wait(main, 0.3)
	# Toward the paddle, then the click that launches.
	await Hand.glide(main, Vector2(LevelArena.ORIGIN.x + r2.paddle.x * r2.board.zoom() + 260, Hand.at.y - 40), 0.5)
	await Hand.wait(main, 0.15)
	await Hand.click(main)
	print("%6.2f launched again: %s" % [_t(), not r2.waiting])
	Hand._pointer.queue_free()  # gone with the launch, as in play
	Store.play(main, next, r2)
	await Hand.wait(main, again)


## Glides to `control`'s centre over `glide` s and clicks it.
func _press(main: Main, control: Control, glide: float) -> void:
	await Hand.glide(main, control.get_global_rect().get_center(), glide)
	await Hand.wait(main, 0.12)
	await Hand.click(main)


func _t() -> float:
	return (Engine.get_process_frames() - _f0) / 60.0


func _log(round: Round) -> void:
	var paid := [0]  # round.coins at the last cash-out
	round.shifted.connect(func(bricks: Array[Brick], columns: int) -> void:
		print("%6.2f shifted %d bodies %d columns" % [_t(), bricks.size(), columns]))
	if not quiet_breaks:
		round.brick_broken.connect(func(_b: Brick, _c: int, _d: Vector2, c: int) -> void:
			print("%6.2f break +%d, round coins %d" % [_t(), c, round.coins]))
	round.combo_changed.connect(func(count: int, multiplier: int) -> void:
		if count == 0:
			print("%6.2f combo ends: round coins %d (+%d since the last)" % [_t(), round.coins, round.coins - paid[0]])
			paid[0] = round.coins
		elif multiplier > 1 and count % 25 == 0:
			print("%6.2f combo %d x%d" % [_t(), count, multiplier]))
