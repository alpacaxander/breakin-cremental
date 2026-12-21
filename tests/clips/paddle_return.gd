extends RefCounted
## A verb (docs/business/demo-release.md, item 27): the paddle chasing the mouse and angling the return off its edge. Play
## on level 1 with fresh stats (the paddle at its slowest, so the chase shows). The hand launches low and stays
## put while the ball is away; once the ball is on its way back past `late` of the arena, the hand jumps to where it
## will arrive, set off by `edge` of the paddle's half length (the other end each time), so the paddle races there
## and the ball leaves off its end at a steep angle.

const Hand := preload("res://tests/clips/hand.gd")
const Bot := preload("res://tests/balance.gd")

var seconds := 6.0
var size := Vector2i(1920, 1080)
var level := 1
var start := 3  # the round's seed
var launch := 340.0  # the hand's height at the launch, in units
var late := 0.45  # the chase starts once the returning ball is this far across the arena (0 the paddle, 1 the back wall)
var edge := 0.75  # how far off the paddle's centre the ball meets it, as a share of its half length
var hand := 1800.0  # the hand's speed, frame px/s: quicker than the paddle, so the paddle chases it
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	var screen := Main.show_level(level)
	screen.call("start", start)
	var round: Round = screen.get("round")
	var zoom := round.board.zoom()
	var x := 260.0  # the hand's x, in the frame: left in the arena, clear of the play
	Hand.pointer(main, Vector2(x, 360), pointer)
	await Hand.glide(main, Vector2(x, LevelArena.ORIGIN.y + launch * zoom), 0.6)
	await Hand.wait(main, 0.4)
	await Hand.click(main)
	var side := 1.0
	var back := false
	while not round.over:
		var to := Hand.at.y
		var ball: Ball = round.balls[0] if round.balls else null
		if ball and ball.dir.x < 0.0 and ball.pos.x < late * round.board.size().x:
			if not back:  # a new return: the other end of the paddle this time
				side = -side
			back = true
			var y := Bot.Player.arrival(ball.pos, ball.dir, round).x + side * edge * round.paddle.length * 0.5
			to = LevelArena.ORIGIN.y + y * zoom
		elif ball and ball.dir.x > 0.0:
			back = false
		await Hand.glide(main, Vector2(x, move_toward(Hand.at.y, to, hand / 60.0)), 0.0)
	await Hand.wait(main, 1.0)
