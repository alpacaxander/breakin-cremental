extends RefCounted
## A verb (docs/demo-release.md, item 27): picking an ability and firing it. The save owns the whole phase table
## (src/debug/phases.gd) and Blast too, so both abilities are on hand and the round rolls Power Bricks. The hand
## launches and plays as the balance bot's good player would (tests/balance.gd) until a caught drop puts a charge
## on the paddle; then it turns the pick with E (the arena's "CLICK TO FIRE" line names it, the one hint left on)
## and clicks to fire it.

const Hand := preload("res://tests/clips/hand.gd")
const Bot := preload("res://tests/balance.gd")

var seconds := 10.0
var size := Vector2i(1920, 1080)
var level := 2
var start := 6  # the round's seed: a charge comes about 5 s in
var band := 3  # the phase table owned through this level's last stage, and both abilities
var turns := 1  # E presses before the fire
var aim := 15.0  # degrees off level the charge may leave at
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet([&"fire"])
	Progress.unlocked = 3
	Hand.own(Phases.owned(band, 3) + [&"Zap", &"Blast"])
	var screen := Main.show_level(level)
	screen.call("start", start)
	var round: Round = screen.get("round")
	var zoom := round.board.zoom()
	var player = Bot.Player.new(Bot.SKILLS.good, start)
	var x := 260.0  # the hand's x, in the frame: left in the arena, clear of the play
	Hand.pointer(main, Vector2(x, LevelArena.ORIGIN.y + round.paddle.y * zoom), pointer)
	await Hand.wait(main, 0.3)
	await Hand.click(main)
	while not round.waiting and not round.over:
		await Hand.glide(main, Vector2(x, LevelArena.ORIGIN.y + player.target(round) * zoom), 0.0)
	if round.over:
		print("no charge before the round ended: try another start")
		return
	print("charge at frame ", Engine.get_frames_drawn(), ", ability ", round.ability)
	await Hand.wait(main, 0.5)
	for i in turns:
		await Hand.key(main, KEY_E)
		await Hand.wait(main, 0.6)
	for i in 120:  # as a player times the sway: fire once the aim is near level, into the bricks (2 s at most)
		if absf(round.launch_dir().angle()) < deg_to_rad(aim):
			break
		await main.get_tree().physics_frame
	print("firing ", round.ability)
	await Hand.click(main)
	await Hand.wait(main, 2.0)
