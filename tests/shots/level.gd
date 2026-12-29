extends RefCounted
## The level screen in each state that matters: Play early, mid-combo, with 3 HP bricks
## hit, boosters, the boss part-way down (on levels 3 and 1), late on with the back wall on its back and throwing on each level, on the zoomed level 3
## and paused, with two Vaults, and the Summary for each of the three ends, with several combos and with a Vault opened, and level 1 after its field has come on in waves for a while (Board.advance)
## and level 3 bringing in copies of its checkerboard (Board.repeat) and at each copy of Arena Size, and each level at each
## rank of Brick Density. Compare them with docs/art.md ("Level screen") and the level mockup.
##
## The mouse is pushed straight into Main's View, so a position here is a position in the 1280 x 720 frame
## whether the CRT curves the picture or not.

## Frames the Summary waits, past its own delay, for a combo running at the round's end to cash out (level.gd).
const CASH_WAIT := roundi((LevelHud.CASH_END - LevelSummary.DELAY) * 60.0)
## And for a boss's kill to explode (LevelHud.boss_end; a maxed save gets no keys).
const KILL_WAIT := roundi((Fx.KILL_END - LevelSummary.DELAY) * 60.0)


func shots() -> Array[Dictionary]:
	return [
		{"name": "play_maxed_3", "save": "maxed", "setup": _play.bind(3, 150, 0)},
		{"name": "play_fresh", "setup": _play.bind(1, 45, 0)},
		{"name": "play_fresh_crt_off", "crt": false, "setup": _play.bind(1, 45, 0)},
		{"name": "play_mid_2", "save": "mid", "setup": _play.bind(2, 150, 9)},
		{"name": "play_mid_2_crt_off", "save": "mid", "crt": false, "setup": _play.bind(2, 150, 9)},
		{"name": "play_maxed_1", "save": "maxed", "crt": false, "setup": _play.bind(1, 200, 0)},
		{"name": "play_moved_1", "save": "maxed", "crt": false, "setup": _moved},
		{"name": "play_moving_1", "save": "maxed", "crt": false, "setup": _moved.bind(8.8), "settle": 0, "frames": 8, "every": 4},
		{"name": "play_maxed_3", "save": "maxed", "setup": _play.bind(3, 240, 0)},
		{"name": "play_moved_3", "save": "maxed", "crt": false, "setup": _moved.bind(18.0, 3)},
		{"name": "play_moving_3", "save": "maxed", "crt": false, "setup": _moved.bind(7.0, 3), "settle": 0, "frames": 8, "every": 4},
		{"name": "play_arena_3_1", "crt": false, "setup": _arena.bind(1)},
		{"name": "play_arena_3_2", "crt": false, "setup": _arena.bind(2)},
		{"name": "play_arena_3_3", "crt": false, "setup": _arena.bind(3)},
		{"name": "play_density_1_0", "crt": false, "setup": _density.bind(1, 0)},
		{"name": "play_density_1_1", "crt": false, "setup": _density.bind(1, 1)},
		{"name": "play_density_1_2", "crt": false, "setup": _density.bind(1, 2)},
		{"name": "play_density_2_0", "crt": false, "setup": _density.bind(2, 0)},
		{"name": "play_density_2_1", "crt": false, "setup": _density.bind(2, 1)},
		{"name": "play_density_2_2", "crt": false, "setup": _density.bind(2, 2)},
		{"name": "play_density_3_0", "crt": false, "setup": _density.bind(3, 0)},
		{"name": "play_density_3_1", "crt": false, "setup": _density.bind(3, 1)},
		{"name": "play_density_3_2", "crt": false, "setup": _density.bind(3, 2)},
		{"name": "play_paused", "save": "mid", "setup": _paused},
		{"name": "play_line_near", "crt": false, "setup": _moved.bind(INF, 1, 16.0)},
		{"name": "play_paddle_top", "crt": false, "setup": _paddle_top},
		{"name": "play_holes", "save": "maxed", "crt": false, "setup": _holes},
		{"name": "play_boosters", "crt": false, "setup": _boosters},
		{"name": "play_boosters_one_way", "crt": false, "setup": _boosters.bind(true)},
		{"name": "play_vault", "save": "maxed", "crt": false, "setup": _vault},
		{"name": "play_explosives", "crt": false, "setup": _explosives},
		{"name": "play_explosives_go", "crt": false, "setup": _explosives.bind(true), "settle": 0, "frames": 6, "every": 12},
		{"name": "play_boss", "save": "maxed", "crt": false, "setup": _boss.bind(3)},
		{"name": "play_boss_l1", "save": "maxed", "crt": false, "setup": _boss.bind(1)},
		{"name": "play_boss_wall", "crt": false, "setup": _boss_wall, "settle": 12},
		{"name": "play_throw_1", "crt": false, "setup": _throw.bind(1), "settle": 0, "frames": 6, "every": 3},
		{"name": "play_throw_2", "crt": false, "setup": _throw.bind(2), "settle": 0, "frames": 6, "every": 3},
		{"name": "play_throw_3", "crt": false, "setup": _throw.bind(3), "settle": 0, "frames": 6, "every": 3},
		{"name": "play_strip", "save": "mid", "crt": false, "setup": _play.bind(2, 60, 0), "settle": 0, "frames": 4, "every": 2},
		{"name": "summary_cleared", "save": "maxed", "setup": _end.bind(Round.End.CLEARED), "settle": 110 + KILL_WAIT},
		{"name": "summary_cleared_crt_off", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.CLEARED), "settle": 110 + KILL_WAIT},
		{"name": "summary_line", "save": "mid", "crt": false, "setup": _end.bind(Round.End.LINE), "settle": 110 + CASH_WAIT},
		{"name": "summary_ball_lost", "crt": false, "setup": _end.bind(Round.End.BALL_LOST), "settle": 110},
		{"name": "summary_combos", "save": "maxed", "crt": false, "setup": _combos, "settle": 140},
		{"name": "summary_vault", "save": "maxed", "crt": false, "setup": _vault.bind(true), "settle": 110 + KILL_WAIT},
		{"name": "summary_counting", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.CLEARED), "settle": 38 + KILL_WAIT, "frames": 4, "every": 8},
		# The round's end on a running combo: its cash-out flies to the coins before the Summary opens.
		{"name": "summary_cash_out", "save": "maxed", "crt": false, "setup": _end.bind(Round.End.LINE), "settle": 0, "frames": 4, "every": 15},
		# Levels 4 to 10 early on, for their backdrops beside their versions' still.png (plan/mockups-ball/r/<ticket>/).
		{"name": "play_backdrop_4", "crt": false, "setup": _play.bind(4, 45, 0)},
		{"name": "play_backdrop_5", "crt": false, "setup": _play.bind(5, 45, 0)},
		{"name": "play_backdrop_6", "crt": false, "setup": _play.bind(6, 45, 0)},
		{"name": "play_backdrop_7", "crt": false, "setup": _play.bind(7, 45, 0)},
		{"name": "play_backdrop_8", "crt": false, "setup": _play.bind(8, 45, 0)},
		{"name": "play_backdrop_9", "crt": false, "setup": _play.bind(9, 45, 0)},
		{"name": "play_backdrop_10", "crt": false, "setup": _play.bind(10, 45, 0)},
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
	var cells := round.board.bricks.duplicate()
	for i in mini(breaks, cells.size()):
		round.hit_brick(cells[i], Round.Cause.BLAST, Vector2.RIGHT)
	return level


## Level 3 at the start of a round with `copies` of Arena Size (Board.grow): its checkerboard goes on whole down.
func _arena(main: Main, copies: int) -> void:
	Progress.ranks[&"arena_size"] = copies
	await _play(main, 3, 0, 0)


## Level `number` at `rank` of Brick Density (Board.densify), the field pushed on at once until its front is 4 columns
## from the loss line, so the packed pattern fills the arena.
func _density(main: Main, number: int, rank: int) -> void:
	Progress.ranks[&"brick_density"] = rank
	var level := await _play(main, number, 0, 0)
	var round: Round = level.get("round")
	while round.line_gap() > 4 * Board.SQUARE and round._push(1):
		pass


## Level 1 in Play with three of its bricks made 3 HP and hit 0, 1 and 2 times: their holes at 3, 2 and 1 HP.
func _holes(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	var cells := round.board.bricks.filter(func(b: Brick) -> bool: return round.board.in_view(b) and not b.boss)
	cells.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	for i in 3:
		var brick: Brick = cells[i * 4]
		brick.hp = 3
		brick.max_hp = 3
		for j in i:
			round.hit_brick(cells[i * 4], Round.Cause.BLAST, Vector2.RIGHT)


## Level 1 in Play with boosters (Round, BOOSTERS): four charges each, whole, one pass taken and two, and a ball
## going through the whole one. Two-way, they are 156's T Bare; with `one_way`, 155's Valve P with its face, the
## third 1 s into its cooldown.
func _boosters(main: Main, one_way := false) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.stats.booster_one_way = 1.0 if one_way else 0.0
	var cells := round.board.bricks.filter(func(b: Brick) -> bool: return round.board.in_view(b) and not b.boss and b.shape[0].size == Vector2i(1, 4))  # a booster is a painted brick's 1 x 4
	cells.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	for i in 3:
		var brick: Brick = cells[i * cells.size() / 3]
		brick.booster = true
		brick.hp = 4.0
		brick.max_hp = 4.0
		for j in i:
			round.hit_brick(brick, Round.Cause.BLAST, Vector2.RIGHT)
		if one_way and i == 2:
			brick.open_until = round.clock + Round.booster_cooldown(1.0) - 1.0
	round.launch()
	var whole: Rect2 = cells[0].rect()
	round.balls[0].put(whole.get_center() + Vector2(4, 0), Vector2(1, 0.2).normalized())


## Level `n` in Play with its boss pulled into view at the back wall, 60% of its HP gone: its square hole.
func _boss(main: Main, n: int) -> void:
	var level := await _play(main, n, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	var shift := Vector2i(board.cols - board.boss_size().x - round.boss.at.x, 0)
	board.take(round.boss)
	board.put(round.boss, round.boss.at + shift)
	round.hit_brick(round.boss, Round.Cause.BLAST, Vector2.RIGHT, round.boss.hp - roundi(round.boss.max_hp * 0.4) - 1)  # through the rules, so Fx sees the HP it had
	round.hit_brick(round.boss, Round.Cause.BLAST, Vector2.RIGHT)


## Level 2 late on: the front cleared and the field stepped until the back wall rides 5 columns in on the boss's
## back (Round.back_wall), the top and bottom walls ending at it, behind the 4-column moat.
func _boss_wall(main: Main) -> void:
	var level := await _play(main, 2, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	while round.back_wall() > (board.cols - 5) * Board.BRICK.x:
		for b in board.bricks.duplicate():
			if b.at.x < 16 and b != round.boss:
				board.take(b)
		if not round.call("_push", 1):
			break


## Level `n` with its front cleared and the boss well in view, throwing (Round, THE BOSS): its bricks fly in from its
## face to land in front of the moat, in the level's own pattern.
func _throw(main: Main, n: int) -> void:
	var level := await _play(main, n, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	while round.boss_rect().position.x > board.size().x * 0.6:
		for b in board.bricks.duplicate():
			if b != round.boss:
				board.take(b)
		if not round.call("_push", 1):
			break
	round.launch()  # a held round's clock stands still, and the flight with it
	round.call("_throw_bricks")


## Level 2 in Play, paused: the pause panel over the arena, Resume selected.
func _paused(main: Main) -> void:
	var level := await _play(main, 2, 150, 9)
	level.call("pause", true)


## Plays level 1 for a moment and ends the round the given way; or ends `level`'s round, if given.
func _end(main: Main, how: Round.End, level: Control = null) -> void:
	if level == null:
		level = await _play(main, 1, 30, 0)
	var round: Round = level.get("round")
	match how:
		Round.End.CLEARED:
			for b in round.board.bricks.duplicate():
				while round.board.holds(b) and not round.over:
					round.hit_brick(b, Round.Cause.BLAST, Vector2.RIGHT)
		Round.End.LINE:
			var cells := round.board.bricks.duplicate()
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
	var cells := round.board.bricks.duplicate()
	var next := 0
	for size in [6, 11, 7, 9, 6, 8, 12]:
		for i in size:
			while round.board.holds(cells[next]):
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


## Level 1 in Play with the ball still on the paddle and the paddle at the top wall: its centre stops on the wall,
## the half past it is cut off at the wall, and the ball waits just clear of the wall.
func _paddle_top(main: Main) -> void:
	var level := await _play(main, 1, 0, 0)
	var round: Round = level.get("round")
	round.move_paddle(10.0, -INF)
	level.get_node("Arena").call("remember")  # the drawing lags a step: bring it to the wall too


## Level 1 after 12.5 s of play: six cycles of its lanes have stepped, 2 columns each (Board.advance). With `until`
## 8.8, a strip from the glow before the fifth cycle (due at 9 s) through its lanes stepping front to back, 0.05 s
## apart, each sliding and landing. On level 3: at 18 s, three cycles in, the copies its repeat made have come in
## behind the checkerboard; with 7.0, a strip of the second cycle's rear columns of squares stepping into the holes of
## the ones in front, the pairs back to front from 7.2 s. With `gap`, it stops once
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


## Level 3 in Play with an explosive brick of each size (Round, PROCS AND CHAINS), 1 x 1, 2 x 2 and 4 x 4, each at
## the top of the frontmost brick row of plain bricks it fits, a row of its own; the rest of those bricks' squares
## are filled again (Round._rest). With `fly`, the 4 x 4 set off: a strip of its blast, its fragments flying out
## and theirs.
func _explosives(main: Main, fly := false) -> void:
	var level := await _play(main, 3, 0, 0)
	var round: Round = level.get("round")
	var board := round.board
	var squares := board.squares.keys()
	squares.sort()
	var rows := []
	var big := Vector2i.ZERO
	for size: int in [1, 2, 4]:
		for s: Vector2i in squares:
			var bodies := Brick.new(1.0, Vector2i(size, size)).squares(s).map(func(q: Vector2i) -> Brick: return board.squares.get(q))
			if s.y % 4 or s.y in rows or not bodies.all(func(b: Brick) -> bool:
					return b and board.in_view(b) and not (b.explosive or b.splitter or b.shove or b.booster or b.core)):
				continue
			var free := Round._free(bodies)
			var out: Array[Brick] = []
			(round.call("_body", free, s, Vector2i(size, size), out) as Brick).explosive = true
			round.call("_rest", free, out)
			rows.append(s.y)
			big = Vector2i(s.x, s.y >> 2)
			break
	if fly:
		round.launch()
		round.blast(big, 1.0, 1.0e9)


## Level 2 in Play with two Vaults (Round, VAULTS) in its groups, one whole and one with its core broken, so the gold
## counter left of the keys has 1. With `end`, level 1 cleared with a Vault opened: the Summary's Vaults row.
func _vault(main: Main, end := false) -> void:
	var level := await _play(main, 1 if end else 2, 30 if end else 0, 0)
	var round: Round = level.get("round")
	if end:
		_vault_at(round, Vector2i(30, 9))
		await _end(main, Round.End.CLEARED, level)
		return
	_vault_at(round, Vector2i(23, 1))
	_vault_at(round, Vector2i(38, 9))
	round.hit_brick(round.board.squares[Vector2i(38, 9)], Round.Cause.BLAST, Vector2.RIGHT)  # its core


## A Vault with its core at the square `core`, if it fits (Round._vault), in the bricks there.
static func _vault_at(round: Round, core: Vector2i) -> void:
	var hosts := []
	for i in 9:
		var b: Brick = round.board.squares.get(core + Vector2i(i % 3 - 1, i / 3 - 1))
		if b:
			hosts.append(b)
	var free := Round._free(hosts)
	var out: Array[Brick] = []
	round.call("_vault", core, free, out)
	round.call("_rest", free, out)
