extends RefCounted
## The level screen in each state that matters: Play early, mid-combo, with tough bricks
## hit, the boss part-way down (on levels 3 and 1) and late on with the back wall on its back, with a drop falling and powers queued behind the paddle and then one fired, a Valve standing, on the zoomed level 3
## and paused, and the Summary for each of the three ends and with several combos, and level 1 after it has moved four times (Board.moves)
## and level 3 bringing in copies of its checkerboard (Board.repeat). Compare them with docs/art.md ("Level screen") and the level mockup.
##
## The mouse is pushed straight into Main's View, so a position here is a position in the 1280 x 720 frame
## whether the CRT curves the picture or not.

## Frames the Summary waits, past its own delay, for a combo running at the round's end to cash out (level.gd).
const CASH_WAIT := roundi((LevelHud.CASH_END - LevelSummary.DELAY) * 60.0)
## And for a boss's kill to drop its lump sum (LevelHud.boss_end; a maxed save gets no keys).
const KILL_WAIT := roundi((LevelHud.LUMP_LAND + LevelHud.DROP_BEAT - LevelSummary.DELAY) * 60.0)


func shots() -> Array[Dictionary]:
	return [
		{"name": "play_maxed_3", "save": "maxed", "setup": _play.bind(3, 150, 0)},
		{"name": "play_fresh", "setup": _play.bind(1, 45, 0)},
		{"name": "play_fresh_crt_off", "crt": false, "setup": _play.bind(1, 45, 0)},
		{"name": "play_mid_2", "save": "mid", "setup": _play.bind(2, 150, 9)},
		{"name": "play_mid_2_crt_off", "save": "mid", "crt": false, "setup": _play.bind(2, 150, 9)},
		{"name": "play_maxed_1", "save": "maxed", "crt": false, "setup": _play.bind(1, 200, 0)},
		{"name": "play_moved_1", "save": "maxed", "crt": false, "setup": _moved},
		{"name": "play_moving_1", "save": "maxed", "crt": false, "setup": _moved.bind(8.8), "settle": 0, "frames": 6, "every": 3},
		{"name": "play_maxed_3", "save": "maxed", "setup": _play.bind(3, 240, 0)},
		{"name": "play_moved_3", "save": "maxed", "crt": false, "setup": _moved.bind(17.0, 3)},
		{"name": "play_moving_3", "save": "maxed", "crt": false, "setup": _moved.bind(8.6, 3), "settle": 0, "frames": 6, "every": 3},
		{"name": "play_paused", "save": "mid", "setup": _paused},
		{"name": "play_line_near", "crt": false, "setup": _moved.bind(INF, 1, 16.0)},
		{"name": "play_guide", "save": "maxed", "setup": _guide},
		{"name": "play_paddle_top", "crt": false, "setup": _paddle_top},
		{"name": "play_tough", "save": "maxed", "crt": false, "setup": _tough},
		{"name": "play_boss", "save": "maxed", "crt": false, "setup": _boss.bind(3)},
		{"name": "play_boss_l1", "save": "maxed", "crt": false, "setup": _boss.bind(1)},
		{"name": "play_boss_wall", "crt": false, "setup": _boss_wall, "settle": 12},
		{"name": "play_charged", "save": "maxed", "crt": false, "setup": _charged.bind(false)},
		{"name": "play_charged_crt", "save": "maxed", "setup": _charged.bind(false)},
		{"name": "play_charge_fired", "save": "maxed", "crt": false, "setup": _charged.bind(true), "settle": 0, "frames": 3, "every": 6},
		{"name": "play_valve", "save": "maxed", "setup": _valve},
		{"name": "play_strip", "save": "mid", "crt": false, "setup": _play.bind(2, 60, 0), "settle": 0, "frames": 4, "every": 2},
		{"name": "summary_cleared", "save": "maxed", "setup": _end.bind(Round.End.CLEARED), "settle": 110 + KILL_WAIT},
		{"name": "summary_cleared_crt_off", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.CLEARED), "settle": 110 + KILL_WAIT},
		{"name": "summary_line", "save": "mid", "crt": false, "setup": _end.bind(Round.End.LINE), "settle": 110 + CASH_WAIT},
		{"name": "summary_ball_lost", "crt": false, "setup": _end.bind(Round.End.BALL_LOST), "settle": 110},
		{"name": "summary_combos", "save": "maxed", "crt": false, "setup": _combos, "settle": 140},
		{"name": "summary_counting", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.CLEARED), "settle": 38 + KILL_WAIT, "frames": 4, "every": 8},
		# The round's end on a running combo: its cash-out flies to the coins before the Summary opens (G2).
		{"name": "summary_cash_out", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.LINE), "settle": 0, "frames": 4, "every": 15},
	]


## Starts level `number` and lets a paddle that follows the ball play it for `frames` physics ticks. Then, to
## show a combo, breaks `breaks` bricks at once.
func _play(main: Main, number: int, frames: int, breaks: int) -> Control:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	for i in frames:
		if round.over:
			break
		var ball := round.balls[0]
		for other in round.balls:
			if other.dir.x < 0.0 and (ball.dir.x >= 0.0 or other.pos.x < ball.pos.x):
				ball = other
		_mouse(main, LevelArena.ORIGIN + ball.pos * round.board.zoom())
		await main.get_tree().physics_frame
	var cells := round.board.bricks.keys()
	for i in mini(breaks, cells.size()):
		round.hit_brick(cells[i], Round.Cause.BLAST, Vector2.RIGHT)
	return level


## Level 1 in Play with its three tough bricks hit 0, 1 and 2 times: their holes at 3, 2 and 1 HP.
func _tough(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	var tough := round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"tough")
	for i in tough.size():
		for j in i:
			round.hit_brick(tough[i], Round.Cause.BLAST, Vector2.RIGHT)


## Level `n` in Play with its boss pulled into view at the back wall, 60% of its HP gone: its square hole.
func _boss(main: Main, n: int) -> void:
	var level := await _play(main, n, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	var cells := board.bricks.keys().filter(func(c: Vector2i) -> bool: return board.brick(c) == round.boss)
	var shift := Vector2i(board.cols - board.boss_size().x - (cells.map(func(c: Vector2i) -> int: return c.x).min() as int), 0)
	for c: Vector2i in cells:
		board.bricks.erase(c)
	for c: Vector2i in cells:
		board.bricks[c + shift] = round.boss
	round.boss.hp = roundi(round.boss.max_hp * 0.4) + 1
	round.hit_brick(cells[0] + shift, Round.Cause.BLAST, Vector2.RIGHT)


## Level 2 late on: the front cleared and the field stepped until the back wall rides 5 columns in on the boss's
## back (Round.back_wall), the top and bottom walls ending at it, behind the 4-column moat.
func _boss_wall(main: Main) -> void:
	var level := await _play(main, 2, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	while round.back_wall() > (board.cols - 5) * Board.BRICK.x:
		for c: Vector2i in board.bricks.keys():
			if c.x < 16 and board.brick(c) != round.boss:
				board.bricks.erase(c)
		if not round.call("_shift", 0, 1):
			break


## Level 1 in Play, the first ball out: a drop falling toward the paddle and three powers queued behind it, the
## next lit. `fire` clicks, so the frames show the first one's ball leaving with the lemon rim.
func _charged(main: Main, fire: bool) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.launch()
	for i in 40:
		await main.get_tree().physics_frame
	round.queue.assign([&"blast", &"zap", &"zap"])
	round.drop(Vector2i(34, 5), &"zap")
	await main.get_tree().physics_frame
	await main.get_tree().physics_frame
	if fire:
		_mouse(main, LevelArena.ORIGIN + Vector2(0.0, round.paddle.y) * round.board.zoom(), true)


## Level 1 in Play with a Valve fired 2 s ago: its wall on the loss line, its face a third shrunk.
func _valve(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.launch()
	round.queue.assign([&"valve", &"zap"])
	for i in 20:
		await main.get_tree().physics_frame
	round.launch()
	for i in 120:
		await main.get_tree().physics_frame


## Level 2 in Play, paused: the pause panel over the arena, Resume selected.
func _paused(main: Main) -> void:
	var level := await _play(main, 2, 150, 9)
	level.call("pause", true)


## Plays level 1 for a moment and ends the round the given way.
func _end(main: Main, how: Round.End) -> void:
	var level := await _play(main, 1, 30, 0)
	var round: Round = level.get("round")
	match how:
		Round.End.CLEARED:
			for cell: Vector2i in round.board.bricks.keys():
				for i in round.board.brick(cell).hp if round.board.brick(cell) else 0:
					round.hit_brick(cell, Round.Cause.BLAST, Vector2.RIGHT)
		Round.End.LINE:
			var cells := round.board.bricks.keys()
			for i in 7:
				for j in 3:
					round.hit_brick(cells[i], Round.Cause.BLAST, Vector2.RIGHT)
			round._end(Round.End.LINE)
		Round.End.BALL_LOST:
			round.balls[0].put(Vector2(-20, 40), Vector2.LEFT)


## Level 2 ended at the line after seven combos, so the Summary lists the biggest as combo rows and folds the rest
## into "more combos".
func _combos(main: Main) -> void:
	var level := await _play(main, 2, 30, 0)
	var round: Round = level.get("round")
	var cells := round.board.bricks.keys()
	var next := 0
	for size in [6, 11, 7, 9, 6, 8, 12]:
		for i in size:
			while round.board.brick(cells[next]):
				round.hit_brick(cells[next], Round.Cause.BLAST, Vector2.RIGHT)
			next += 1
		round.combo.tick(100.0)  # the window runs out
	round._end(Round.End.LINE)


func _mouse(main: Main, at: Vector2, press := false) -> void:
	var event: InputEventMouse = InputEventMouseButton.new() if press else InputEventMouseMotion.new()
	if press:
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
	event.position = at
	event.global_position = at
	main.view.push_input(event, true)


## Level 1 in Play with the ball still on the paddle: the Guide's line (the maxed save owns Guide Bounces too)
## from the ball, aimed steeply up, off the walls.
func _guide(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.sway = 1.2


## Level 1 in Play with the ball still on the paddle and the paddle at the top wall: its centre stops on the wall,
## the half past it is cut off at the wall, and the ball waits just clear of the wall.
func _paddle_top(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.move_paddle(10.0, -INF)
	level.get_node("Arena").call("remember")  # the drawing lags a step: bring it to the wall too


## Level 1 after 12.5 s of play: the level has moved four times (Board.moves) and its back column has come into
## view. With `until` 8.8, a strip
## from the glow before the third step (due at 9 s, bringing column 50 into view) through its slide and landing.
## On level 3: at 17 s the copies its repeat made have come in behind the checkerboard; with 8.6,
## a strip of the step at 8.8 s that brings the first copied column of squares into view. With `gap`, it stops once
## the field is that near the loss line (Round.line_gap), so the line glows.
func _moved(_main: Main, until := 12.5, number := 1, gap := -INF) -> void:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	while round.clock < until and round.line_gap() > gap and not round.over:
		var ball := round.balls[0]  # the paddle chases the ball nearest the open side that is heading there
		for other in round.balls:
			if other.dir.x < 0.0 and (ball.dir.x >= 0.0 or other.pos.x < ball.pos.x):
				ball = other
		round.step(1.0 / 120.0, ball.pos.y)
