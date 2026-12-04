extends RefCounted
## One mechanic's showcase for the store and the creators' B-roll (docs/demo-release.md, item 27): `level` with only
## BASE and `ranks` owned and `placed` on it, its opening ball launched at `sway`, then played by the balance bot's
## good player at the mouse (tests/shots/store.gd, play()). Each mechanic is a clip of its own that extends this one
## and sets its ranks and layout in _init(); run as it is, this is plain level 3. No hint shows (they would cover
## the action), and the menu never does.
##   tests/run.sh clip pierce                      records docs/business/media/raw/pierce.mp4
##   MEDIA=/tmp tests/run.sh clip pierce dry=1     plays it at once, unrecorded, and prints what happened when:
##                                                 for placing items in the balls' way. A free item that does not
##                                                 fit is dropped without a word, so it prints what was placed.

const Store := preload("res://tests/shots/store.gd")
const Bot := preload("res://tests/balance.gd")
## Owned in every showcase, so the bot keeps the ball and the combo runs.
const BASE := {&"paddle_speed": 2, &"paddle_size": 2, &"combo": 1, &"combo_window": 2, &"round_time": 1}
## Printed with dry=1, and while recording.
const WATCH := [&"pierced", &"ball_caught", &"released", &"ball_added", &"ball_lost", &"exploded", &"fired",
		&"shot_blasted", &"valve_bounced", &"valve_passed", &"hole_captured", &"hole_launched", &"caught", &"ended"]

var seconds := 7.0
var level := 3
var start := 7  # the round's seed
## Where the opening launch is in its sway, in seconds (stats.launch_sway, 3 s, is one sweep from straight on to
## 45 degrees down, back, to 45 up and back); -1 leaves it where the seed put it.
var sway := -1.0
var dry := 0
## Upgrade id -> ranks, on top of BASE.
var ranks := {}
## Progress.layouts entries (Layout.to_data()).
var placed := []

var _step := 0


func record(main: Main) -> void:
	Progress.coins = 0
	Progress.unlocked = Levels.count() + 1
	for id: StringName in BASE:
		Progress.ranks[id] = BASE[id]
	for id in ranks:
		Progress.ranks[StringName(id)] = ranks[id]
	for row in Hints.rows:
		Progress.hints[row.id] = 999
	Progress.layouts[level] = placed
	var screen := Main.show_level(level)
	screen.call("start", start)
	var round: Round = screen.get("round")
	print("placed %d of %d items" % [round.layout.items.size(), placed.size()])
	for sig: StringName in WATCH:
		round.connect(sig, func(a: Variant = null, _b: Variant = null, _c: Variant = null, _d: Variant = null) -> void:
			print("%5.2f %s %s" % [_step / 120.0, sig, a.pos.round() if a is Ball else a]))
	round.ball_bounced.connect(func(b: Ball, h: Hit) -> void:
		if h.surface == Hit.Surface.WALL and h.normal == Vector2.LEFT:
			print("%5.2f back wall %s%s" % [_step / 120.0, b.pos.round(), " rear paddle" if round.on_rear_paddle(b.pos.y) else ""]))
	if sway >= 0.0:
		round.sway = sway
	round.launch()
	if dry:
		var player = Bot.Player.new(Bot.SKILLS.good, 7)
		while _step < seconds * 120 and not round.over:
			if round.waiting and round.balls.size() == 1:
				round.launch()
			_tick(round)
			if _step % 30 == 0:
				print("%5.2f balls %s combo %d" % [_step / 120.0, round.balls.map(func(b: Ball) -> Vector2: return b.pos.round()), round.combo.count])
			round.step(1.0 / 120.0, player.target(round))
			_step += 1
		return
	Store.play(main, screen, round)
	while _step < seconds * 120:
		_tick(round)
		await main.get_tree().physics_frame
		_step += 1


## Each physics step before the round's own: a clip that does more than the bot does it here.
func _tick(_round: Round) -> void:
	pass
