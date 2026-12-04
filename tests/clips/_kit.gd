extends RefCounted
## Not a clip (tests/clips.gd only runs the file it is named): what the clips in this folder share. A clip makes
## one, opens its level through it and plays its round with it:
##
##     var kit := Kit.new()
##     kit.open(main, 2, start)          # off the menu, the round started; before the first await
##     kit.skip(kit.find(...) - 240)     # optional: jump to two seconds before a moment found ahead
##     await kit.play(9999)
##
## THE ROUND IS STEPPED HERE, not by the level screen. Every physics tick the bot's good player (tests/balance.gd,
## Player, as tests/shots/store.gd uses it) gives its paddle target straight to Round.step, as the level screen
## does from the mouse (Level._physics_process), and waits out Fx's hit-stops as it does. That keeps a round the
## same from run to run: the mouse's round trip through the viewport is not bit-exact, and a round is chaotic.
## So a clip can play a twin of its round ahead (find), headless and at once, to learn when its moment comes,
## then skip the real round to just before it. A skip happens between two frames: before the first await it
## is never seen, after it, it is a cut.
# ponytail: the paddle follows the target with no mouse in between, so no cursor and no MOUSE_WAKES; push the
# mouse too (Store.play) if a clip ever needs the pointer itself.

const Bot := preload("res://tests/balance.gd")
const Store := preload("res://tests/shots/store.gd")
const STEP := 1.0 / 120.0

## Items for level 1 (Columns), clear of its bricks: Black Holes, Boosters and a Cannon.
const PLACED_1 := [
	{"kind": "black_hole", "x": 300.0, "y": 190.0, "rot": 0.0},
	{"kind": "booster", "x": 240.0, "y": 90.0, "rot": 90.0},
	{"kind": "booster", "x": 240.0, "y": 290.0, "rot": 90.0},
	{"kind": "cannon", "x": 120.0, "y": 60.0, "rot": 0.0},
	{"kind": "black_hole", "x": 380.0, "y": 80.0, "rot": 0.0},
	{"kind": "black_hole", "x": 380.0, "y": 300.0, "rot": 0.0},
]

## A full layout for level 2 (Pairs), as Store.PLACED_3 is for level 3: Black Holes and Boosters first, so a save
## that owns few items still gets them (Layout.fitted keeps the items in order while the counts allow).
const PLACED_2 := [
	{"kind": "black_hole", "x": 230.0, "y": 170.0, "rot": 0.0},
	{"kind": "booster", "x": 320.0, "y": 400.0, "rot": 90.0},
	{"kind": "splitter", "col": 30, "row": 1},
	{"kind": "splitter", "col": 34, "row": 5},
	{"kind": "splitter", "col": 30, "row": 7},
	{"kind": "splitter", "col": 34, "row": 3},
	{"kind": "black_hole", "x": 150.0, "y": 440.0, "rot": 0.0},
	{"kind": "black_hole", "x": 320.0, "y": 280.0, "rot": 0.0},
	{"kind": "booster", "x": 330.0, "y": 80.0, "rot": 45.0},
	{"kind": "cannon", "x": 120.0, "y": 70.0, "rot": 0.0},
	{"kind": "valve", "x": 240.0, "y": 520.0, "rot": 0.0},
	{"kind": "valve", "x": 90.0, "y": 200.0, "rot": 90.0},
]

var main: Main
var level: Control
var round: Round
var arena: LevelArena
var player = Bot.Player.new(Bot.SKILLS.good, 7)


## Every web node owned, coins to spare, every level open, and `placed` as level `number`'s layout.
static func maxed(number: int, placed: Array) -> void:
	Progress.coins = 99999
	Progress.unlocked = Levels.count() + 1
	HubWeb.own_first(1 << 16)
	Progress.layouts[number] = placed


## The nodes the Admin panel's preset `name` owns ("Level 2.1" to "Level 3.3", src/debug/admin.gd), with its
## levels open, and `placed` as level `number`'s layout. The coins are a plausible balance for the HUD's corner.
static func preset(name: String, number: int, placed: Array, coins := 1234) -> void:
	var p: Dictionary = Admin.presets[name]
	Progress.unlocked = p.unlocked
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	web.own(p.owned)
	web.free()
	Progress.coins = coins
	Progress.layouts[number] = placed


## Every hint marked as shown enough, so none covers the play.
static func quiet() -> void:
	for row: Dictionary in Hints.rows:
		Progress.hints[row.id] = 999


## One tick of play, as the level screen's with the bot at the mouse: a ball waiting alone on the paddle (the
## first, or a charge) is launched, as Store.play does.
static func tick(r: Round, p) -> void:
	if r.waiting and r.balls.size() == 1:
		r.launch()
	r.step(STEP, p.target(r))


## Level `number`'s screen with its round started on `start`, stepped from here on by skip() and play(). Call it
## before the first await: it leaves the menu.
func open(p_main: Main, number: int, start: int) -> void:
	main = p_main
	level = Main.show_level(number)
	level.set_physics_process(false)  # this steps the round; see the top
	arena = level.get_node("Arena")
	begin(start)


## Setup to Play on the level already open, as its Start button, with the seed `start` (-1 keeps Setup's).
func begin(start := -1) -> void:
	level.call("start", start)
	round = level.get("round")
	player = Bot.Player.new(Bot.SKILLS.good, 7)


## A twin of the round as begin() made it (the same board, layout, stats and seed, a new bot), played ahead up to
## `ticks` steps or its end, headless and at once. Returns the first step after which `when.call(twin)` holds,
## or -1. The twin is left in `twin` for a clip to read.
var twin: Round
func find(ticks: int, when: Callable) -> int:
	twin = Round.new(level.get("_data").board, level.get("_layout"), level.get("_stats"), level.get("_seed"))
	twin.hold()
	twin.target = round.target
	var p = Bot.Player.new(Bot.SKILLS.good, 7)
	for i in ticks:
		if twin.over:
			break
		tick(twin, p)
		if when.call(twin):
			return i + 1
	return -1


## Steps the round `ticks` times at once, between two frames. What that leaves on screen (Fx's effects) and in
## the speakers (the cues of everything it skipped) is cleared, so the next frame shows the round as it is.
func skip(ticks: int) -> void:
	for i in ticks:
		if round.over:
			break
		arena.remember()
		tick(round, player)
	level.fx.watch(round)  # clears the effects and listens again
	for p in Sfx.get_children():
		if p is AudioStreamPlayer and p.bus == Settings.BUS_SOUND:
			p.stop()


## Plays on, one tick a physics frame (none while Fx holds a hit-stop), for `frames` physics frames or until the
## round is over.
func play(frames: int) -> void:
	for i in frames:
		if round.over:
			return
		await main.get_tree().physics_frame
		arena.remember()
		if not level.fx.frozen and not level.get("paused"):
			tick(round, player)


## Waits `s` seconds.
func wait(s: float) -> void:
	await main.get_tree().create_timer(s).timeout
