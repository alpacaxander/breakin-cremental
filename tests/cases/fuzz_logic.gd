extends RefCounted
## Round 1 attack on the rules (src/sim/): everything that counts, and every blast.
## The oracle is the docs (docs/design/*.md) and the contract headers, never the code. Hand-built boards and the
## shipped levels.
##
## Fixed seeds, so it gives the same result every run. To hunt with more random rounds:
##     FUZZ_N=500 FUZZ_SEED=7 tests/run.sh test fuzz_logic
## A random failure is reported once per rule, with the seed of the first round that broke it.

const TICK := 1.0 / 120.0
const SOLID := 1000000
const FAR := Vector2i(59, 0)
## data/balance.tres as it was when this was written, so tuning moves no check here.
const NUMBERS := {
	&"paddle_speed": 360.0, &"paddle_size": 96.0, &"ball_speed": 560.0, &"spare_ball": 0.0, &"combo_rank": 0.0,
	&"ball_size": 12.0, &"launch_gap": 48.0, &"min_angle_vertical": 20.0, &"min_angle_horizontal": 8.0, &"boost_cap": 3.0,
	&"paddle_thickness": 12.0, &"paddle_inset": 24.0, &"paddle_max_angle": 60.0,
	&"combo_window": 1.6, &"combo_window_per_rank": 0.5, &"combo_breaks_per_step": 4, &"combo_window_shrink": 0.9, &"combo_window_min": 0.5,
	&"coins_per_brick": 1.0, &"launch_sway": 2.0,
	&"multiball_gap": 0.15, &"explosion_chance": 0.0, &"explosion_reach": 64.0, &"explosion_damage": 0.5, &"lightning_damage": 0.5, &"frag_damage": 0.5,
	&"lightning_chance": 0.0, &"arc_jumps": 3.0, &"frag_charges": 0.0, &"frag_shards": 3.0,
	&"damage": 1.0, &"damage_percent": 0.0,
}

var t: Node
## Random failures: rule -> the first repro that broke it.
var _broken := {}
var _repro := ""
## How often the random rounds reached each thing they check, so they cannot go quiet unnoticed.
var _seen := {}


## A Round that records every hit_brick call, so each hit's signals can be checked against the call that made
## them. It changes nothing: every call goes straight to Round's own.
class Spy:
	extends Round
	var frames: Array[Dictionary] = []  # the calls running now, outermost first
	var boosts := {}  # ball id -> its boost when last seen, kept by the case's signals

	func hit_brick(cell: Vector2i, cause: Round.Cause, dir: Vector2, damage := 1.0, half := 1) -> void:
		var b := board.brick(cell)
		frames.append({"cell": cell, "cause": cause, "dir": dir, "pre": b.copy() if b else null})
		super(cell, cause, dir, damage, half)
		frames.pop_back()


func run(p_t: Node) -> void:
	t = p_t
	_blast_reach()
	_boosts()
	_combo()
	_ends()
	# Round 2.
	_r2_end_order()
	_r2_chain_pay()
	# Round 3.
	_r3_combo_window()
	var n := int(OS.get_environment("FUZZ_N")) if OS.get_environment("FUZZ_N") else 24
	var base := int(OS.get_environment("FUZZ_SEED")) if OS.get_environment("FUZZ_SEED") else 1
	for i in n:
		_fuzz_round(base * 100003 + i)
	for i in n / 2:
		_fuzz_tick_rate(base * 3001 + i)
	for rule: String in _broken:
		t.check(false, "%s  [first seen: %s]" % [rule, _broken[rule]])
	var want := ["CLEARED", "BALL_LOST", "tick", "volley"]
	var reached := want.filter(func(k: String) -> bool: return _seen.get(k, 0) > 0)
	t.check(reached.size() == want.size(), "the random rounds reach volleys and the ends but the line (_ends has it): missing %s" % [want.filter(func(k: String) -> bool: return not reached.has(k))])


# --- helpers ---------------------------------------------------------------------------------------------------

func _stats(stats := {}) -> Balance:
	var s := Balance.new()
	for stat: StringName in NUMBERS:
		s.set(stat, NUMBERS[stat])
	for stat: StringName in stats:
		s.put(stat, stats[stat])
	return s


func _sealed(board: Board, stats := {}) -> Balance:
	var s := _stats(stats)
	s.paddle_size = board.size().y
	return s


func _board(bricks := {}, rows := 16) -> Board:
	var b := Board.new(rows)
	for cell: Vector2i in bricks:
		b.bricks[cell] = Brick.new(bricks[cell])
	return b


func _run(round: Round, seconds: float, dt := TICK) -> void:
	for i in roundi(seconds / dt):
		round.step(dt, round.paddle.y)


## A random-run rule that broke. Reported once, at the end, with the first repro.
func _fail(ok: bool, rule: String, detail := "") -> void:
	if not ok and not _broken.has(rule):
		_broken[rule] = _repro + ("; " + detail if detail else "")


func _angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(absf(dir.y), absf(dir.x)))


# --- explosions: reach at every rank, on every side, at the board's edges ---------------------------------------

func _blast_reach() -> void:
	for rows: int in [14, 16, 18]:
		var cols := Board.new(rows).cols
		var bricks := {}
		for column in cols:
			for row in rows / 2:
				bricks[Vector2i(column, row)] = SOLID
		var round := Round.new(_board(bricks, rows), _stats(), 1)
		for size: float in [1.0, 2.0, 3.0]:
			var reach := size * 64.0
			# Round.blast: a reach of 1, 2 or 3 squares (4 columns, or 1 brick height, each) out from the cell's edges in
			# every direction covers 26, 84 or 174 brick cells around the cell, and the cell's own brick if it stands.
			var cols_out := int(reach / 16.0)
			var rows_out := ceili(reach / 64.0)
			var around: int = {1.0: 26, 2.0: 84, 3.0: 174}[size]
			var wrong := 0
			var counted := 0
			var cells_seen := 0
			for column in cols:
				for row in rows / 2:
					var hits: Array[Vector2i] = []
					var on_hit := func(c: Vector2i, _hp: float, cause: Round.Cause) -> void:
						if cause == Round.Cause.BLAST:
							hits.append(c)
					round.brick_hit.connect(on_hit)
					round.blast(Vector2i(column, row), reach)
					round.brick_hit.disconnect(on_hit)
					var want: Array[Vector2i] = []
					for x in range(column - cols_out, column + cols_out + 1):
						for y in range(row - rows_out, row + rows_out + 1):
							if x >= 0 and x < cols and y >= 0 and y < rows / 2:
								want.append(Vector2i(x, y))
					cells_seen += 1
					if hits != want:
						wrong += 1
					if want.size() == (cols_out * 2 + 1) * (rows_out * 2 + 1):  # not clipped by an edge
						counted += 1
						if hits.size() != around + 1:
							wrong += 1
			t.check(wrong == 0 and counted > 0, "on %d rows at a reach of %.0f squares every blast hits %d columns and %d brick rows to each side (%d cells around its own), clipped at the board's edges, each brick once, its own brick too (%d of %d cells wrong)" % [rows, size, cols_out, rows_out, around, wrong, cells_seen])


# --- boosts ----------------------------------------------------------------------------------------------------

func _boosts() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board)
	# A ball keeps its boost through the paddle: Boss Rush's lasts the round.
	var round := Round.new(board, stats, 1)
	var ball := round.balls[0]
	round.set_boost(ball, 2.0)
	_run(round, 0.2)
	t.check(ball.boost == 2.0 and ball.dir.x > 0.0, "a boosted ball keeps its speed when it touches the paddle (physics.md)")


# --- combos ----------------------------------------------------------------------------------------------------

func _combo() -> void:
	var bricks := {FAR: SOLID}
	for column in range(0, 60):
		bricks[Vector2i(column, 6)] = 1
	var board := _board(bricks)
	for rank: float in [0.0, 1.0, 2.0, 3.0]:
		var stats := _sealed(board, {&"combo_rank": rank})
		stats.ball_speed = 1.0  # the ball stays out of this
		var round := Round.new(board, stats, 1)
		var events := []
		round.combo_changed.connect(func(n: int, m: int) -> void: events.append([n, m]))
		var paid := []
		round.brick_broken.connect(func(_c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append(n))
		var ok := true
		var base_window := 1.6 + 0.5 * (rank - 1.0)
		for i in 30:
			round.hit_brick(Vector2i(i, 6), Round.Cause.BALL, Vector2.RIGHT)
			if rank == 0.0:
				continue
			var count := i + 1
			@warning_ignore("integer_division")
			var mult := 1 + count / 4
			@warning_ignore("integer_division")
			var was := 1 + (count - 1) / 4
			var window := maxf(0.5, base_window * pow(0.9, mult - 1))
			# every brick in the combo is paid at its multiplier, so this break pays itself and the rise on the rest
			ok = ok and round.combo.count == count and round.combo.multiplier == mult and is_equal_approx(round.combo.window, window) and paid[i] == count * mult - (count - 1) * was and events.back() == [count, mult]
		if rank == 0.0:
			t.check(events.is_empty() and round.coins == 30 and round.combo.count == 0, "at Combo rank 0 combos are off: no combo, every brick pays 1")
			continue
		t.check(ok, "at Combo rank %d the multiplier steps every 4 breaks and the window is %.1f s shrinking by 0.9 per step (balance.tres)" % [rank, base_window])
		# The window: the combo lives until exactly `window` seconds pass with no break.
		var window := round.combo.window
		events.clear()
		var steps := 0
		while round.combo.count > 0 and steps < 10000:
			round.step(0.001, round.paddle.y)
			steps += 1
		t.check(events == [[0, 1]] and absi(steps - roundi(window / 0.001)) <= 1, "at Combo rank %d the combo resets once, %.3f s after the last break (took %d ms)" % [rank, window, steps])


# --- how a round ends ------------------------------------------------------------------------------------------

func _ends() -> void:
	# Each way, emitted once, and nothing after it.
	var ways := {}
	# LINE: a moving boss one step short of the loss line (x 48 here: the paddle's face is at -22), the ball out of its way.
	var board := _board({FAR: SOLID})
	var near := _board({FAR: SOLID})
	near.length = 3
	near.boss_hp = 10
	var move := LevelMove.new()
	move.first = 0.1
	near.moves = [move]
	var stats := _sealed(near)
	stats.ball_speed = 0.0
	ways[Round.End.LINE] = Round.new(near, stats, 1)
	ways[Round.End.LINE].balls[0].put(Vector2(-20.0, 16.0), Vector2.LEFT)
	# BALL_LOST
	stats = _stats()
	ways[Round.End.BALL_LOST] = Round.new(board, stats, 1)
	ways[Round.End.BALL_LOST].balls[0].put(Vector2(-40, 100), Vector2(-0.8, 0.6))
	# CLEARED: by a blast.
	var b2 := _board({Vector2i(20, 3): 1, Vector2i(21, 3): 1, Vector2i(22, 3): 1})
	ways[Round.End.CLEARED] = Round.new(b2, _sealed(b2), 1)
	ways[Round.End.CLEARED].hit_brick(Vector2i(20, 3), Round.Cause.BALL, Vector2.RIGHT)
	ways[Round.End.CLEARED].blast(Vector2i(20, 3), 64.0)
	for why: Round.End in ways:
		var round: Round = ways[why]
		var log := []
		for sig: Signal in [round.brick_hit, round.brick_broken, round.ball_bounced, round.ball_added, round.ball_lost, round.exploded,
				round.combo_changed, round.ended]:
			sig.connect(func(a: Variant = null, _b: Variant = null, _c: Variant = null, _d: Variant = null, _e: Variant = null) -> void: log.append([sig.get_name(), a]))
		for i in 200:
			round.step(1.0 / 60.0, round.paddle.y)
		var ends := log.filter(func(e: Array) -> bool: return e[0] == "ended")
		t.check(ends.size() == 1 and ends[0][1] == why and round.reason == why and log.back()[0] == "ended", "the round ends once, by %s, and `ended` is the last thing it says" % Round.End.keys()[why])
	# Spare Ball: losing the last ball holds a new one on the paddle, once per copy; the next loss ends the round.
	var spare := Round.new(board, _stats({&"spare_ball": 1.0}), 1)
	for life in 2:
		spare.balls[0].put(Vector2(-40, 100), Vector2(-0.8, 0.6))
		for i in 30:
			spare.step(1.0 / 60.0, spare.paddle.y)
		if life == 0:
			t.check(not spare.over and spare.held and spare.balls.size() == 1 and spare.waiting == spare.balls[0], "with a Spare Ball, losing the last ball holds a new one on the paddle")
			spare.launch()
	t.check(spare.over and spare.reason == Round.End.BALL_LOST, "with its one Spare Ball used, losing the last ball ends the round")
	# Round ONE STEP 5: "A board with no level bricks is cleared on its first step".
	var bare := _board()
	var round := Round.new(bare, _stats(), 1)
	round.step(1.0 / 60.0, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.coins == 0, "a board with no level bricks is cleared on its first step")
	t.check(ways[Round.End.CLEARED].coins == 3, "the last level brick broken by a blast clears the round")


# --- random rounds ---------------------------------------------------------------------------------------------

func _random_board(rng: RandomNumberGenerator) -> Board:
	var level := rng.randi_range(0, 5)
	if level >= 1 and level <= 3:
		var real := Levels.read(level).board
		# ponytail: no boss. The model below keeps HP per cell, and the boss shares one across its cells; rules.gd
		# checks the boss. Teach the model a brick of several cells if the boss ever needs fuzzing.
		real.boss_hp = 0
		return real
	var rows: int = [14, 16, 18, 20][rng.randi_range(0, 3)]
	var board := Board.new(rows)
	var density := rng.randf_range(0.05, 0.7)
	var x0 := rng.randi_range(0, board.cols - 1)
	var x1 := rng.randi_range(x0, board.cols - 1)
	for x in range(x0, x1 + 1):
		for y in rows / 2:
			if rng.randf() < density:
				board.bricks[Vector2i(x, y)] = Brick.new(rng.randi_range(1, 4))
	return board


func _random_stats(rng: RandomNumberGenerator) -> Balance:
	var s := _stats({&"combo_rank": rng.randi_range(0, 3),
			&"multiball": rng.randi_range(0, 2), &"multiball_gap": [0.05, 0.15, 0.4][rng.randi_range(0, 2)]})
	s.ball_speed = 560.0 * rng.randf_range(1.0, 1.75)
	s.paddle_speed = 360.0 * rng.randf_range(1.0, 2.0)
	s.paddle_size = 96.0 * rng.randf_range(1.0, 1.45)
	return s


## One step's input: [paddle target, launch].
func _act(round: Round, act: Array, dt: float) -> void:
	if act[1]:
		round.launch()
	round.step(dt, act[0])


func _fuzz_round(sd: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var board := _random_board(rng)
	var stats := _random_stats(rng)
	var dt: float = [1.0 / 60.0, 1.0 / 120.0, 1.0 / 240.0][rng.randi_range(0, 2)]
	var hold := rng.randf() < 0.5  # as the level screen does; else the ball at rest of the rules tests
	_repro = "random round %d" % sd
	var inputs := _r2_inputs(board, stats)
	var spy := Spy.new(board, stats, sd)
	if hold:
		spy.hold()
	_r2_watch(spy)

	# What the round should hold, kept from its signals.
	var hp := {}
	for c: Vector2i in spy.board.bricks:
		hp[c] = spy.board.brick(c).hp
	var m := {"left": hp.size(), "base": 0, "run": 0, "done": 0, "was": 1, "broken": 0, "coins": 0, "count": 0, "mult": 1, "best": 0, "last": "",
			"balls": {0: true}, "next": 1, "ended": 0, "after": 0, "new": [],
			"volley": 0, "from": Vector2.ZERO, "way": Vector2.ZERO, "launched": 0.0, "came": 0, "moved": false}
	var cap := stats.boost_cap
	var lane := spy.board.lane()

	# A moving level (Round, MOVING LEVELS): what moved is kept under its new cell, and a copy its repeating pattern
	# made is a new level brick.
	spy.shifted.connect(func(cells: Array[Vector2i], columns: int) -> void:
		m.moved = m.moved or columns > 0
		var back := Vector2i(columns, 0)
		var old_hp := hp.duplicate()
		for c in cells:
			hp.erase(c + back)
		for c in cells:
			_fail(old_hp.has(c + back), "shifted names only bricks that were there, one step on")
			hp[c] = old_hp.get(c + back, spy.board.brick(c).hp)
		for c: Vector2i in spy.board.bricks:
			if not hp.has(c):
				_fail(not spy.board.has_cell(c), "a moving level's new copy is off screen (Round, MOVING LEVELS)")
				hp[c] = spy.board.brick(c).hp
				m.left += 1)

	# Level bricks past the loss line break, paying nothing, and the paddle shrinks (Round, THE LOSS LINE).
	spy.crossed.connect(func(cells: Array[Vector2i]) -> void:
		for c in cells:
			_fail(hp.has(c) and not spy.board.bricks.has(c) and spy.board.cell_rect(c).position.x < Round.loss_line(spy.board, stats), "a crossing names level bricks past the line, already off the board")
			hp.erase(c)
			m.left -= 1
		_fail(spy.paddle.length >= minf(Round.PADDLE_FLOOR, stats.paddle_size), "a crossing never shrinks the paddle past a brick's length")
		m.last = "crossed")

	spy.brick_hit.connect(func(c: Vector2i, hp_left: float, cause: Round.Cause) -> void:
		if m.ended:
			m.after += 1
		var rec: Dictionary = spy.frames.back()
		_fail(hp.has(c) and hp[c] - 1 == hp_left and hp_left > 0 and spy.board.brick(c).hp == hp_left, "a hit takes exactly 1 HP and brick_hit says what is left")
		_fail(rec.cell == c and rec.cause == cause, "brick_hit carries the cell and cause of the hit")
		hp[c] = hp_left
		_fail((m.last == "combo") == (stats.combo_rank >= 1.0), "with combos on, a hit that leaves a brick standing comes just after combo_changed")
		m.base += 1
		if m.count > 0:
			m.run += 1
		var total := floori(stats.coins_per_brick * (m.base + m.done + m.run * (m.mult - 1)))
		_fail(spy.coins == total, "a hit that leaves a brick standing scores 1, paid again by a running combo; `coins` has it when brick_hit is heard")
		m.coins = total
		m.last = "hit")
	spy.combo_changed.connect(func(n: int, mult: int) -> void:
		if m.ended:
			m.after += 1
		_fail(stats.combo_rank >= 1.0, "combo_changed is not emitted while combos are off")
		if n == 0:
			_fail(mult == 1 and m.count > 0, "a reset is combo_changed(0, 1), only when a combo was running")
			m.done += m.run * (m.mult - 1)
			m.run = 0
		else:
			@warning_ignore("integer_division")
			var want := 1 + n / stats.combo_breaks_per_step
			_fail(n == m.count + 1 and mult == want, "a hit on a level brick or a break adds 1 to the combo; the multiplier is 1 + count / 4 (balance.tres)")
			m.best = maxi(m.best, n)
		m.count = n
		m.was = m.mult
		m.mult = mult
		m.last = "combo" if n > 0 else "reset")
	spy.brick_broken.connect(func(c: Vector2i, brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void:
		if m.ended:
			m.after += 1
		var rec: Dictionary = spy.frames.back()
		_fail(hp.get(c, 0) == 1 and brick.hp == 0 and spy.board.brick(c) == null, "a brick breaks on its last HP and is off the board when brick_broken is heard")
		_fail(rec.pre != null and brick.group == rec.pre.group, "brick_broken's brick is the one that was hit")
		_fail(rec.cell == c and rec.cause == cause, "brick_broken carries the cell and cause of the hit")
		_fail(stats.combo_rank < 1.0 or m.last == "combo", "with combos on, combo_changed comes just before brick_broken")
		hp.erase(c)
		var mult: int = m.mult if stats.combo_rank >= 1.0 else 1
		if stats.combo_rank >= 1.0:
			var window := maxf(stats.combo_window_min, (stats.combo_window + stats.combo_window_per_rank * (stats.combo_rank - 1.0)) * pow(stats.combo_window_shrink, mult - 1))
			_fail(is_equal_approx(spy.combo.window, window) and spy.combo.time_left == spy.combo.window, "each break restarts the window at its length for the multiplier and rank")
		m.left -= 1
		m.broken += 1
		m.base += 1
		if stats.combo_rank >= 1.0:
			m.run += 1
		var total := floori(stats.coins_per_brick * (m.base + m.done + m.run * (mult - 1)))
		_fail(coins == total - m.coins and spy.coins == total, "each brick pays 1, and a combo pays its bricks again times its multiplier - 1; `coins` is the running total (overview.md)")
		m.coins = total
		_fail(absf(dir.length() - 1.0) < 1e-4, "brick_broken's dir is a unit vector")
		if cause == Round.Cause.BALL:
			_fail(dir == rec.dir, "a brick a ball breaks is thrown along the ball's direction of travel")
			# hit_brick does not say which ball: one of them is on the brick's face, and has bounced off it.
			var r := spy.board.cell_rect(c)
			var bounced := false
			var on := false
			for ball: Ball in spy.balls:
				var b := ball.rect()
				if ball == spy.waiting or not b.grow(0.05).intersects(r) or b.grow(-0.05).intersects(r):
					continue
				on = true
				var faces := []
				if absf(b.end.x - r.position.x) < 0.05: faces.append(Vector2.LEFT)
				if absf(b.position.x - r.end.x) < 0.05: faces.append(Vector2.RIGHT)
				if absf(b.end.y - r.position.y) < 0.05: faces.append(Vector2.UP)
				if absf(b.position.y - r.end.y) < 0.05: faces.append(Vector2.DOWN)
				bounced = bounced or faces.any(func(n: Vector2) -> bool: return rec.dir.dot(n) < 0.0 and ball.dir.dot(n) > 0.0)
			_fail(on, "when a ball breaks a brick a ball in play is on the brick's face", "brick %s" % [c])
			_fail(bounced, "when a ball breaks a brick it has already bounced: its new dir leaves the face it hit (Round.brick_broken)", "dir %s, brick %s" % [rec.dir, c])
		m.last = "broken")
	spy.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Vector2i]) -> void:
		_fail(false, "nothing in a random round explodes"))
	spy.ball_added.connect(func(ball: Ball) -> void:
		if m.ended:
			m.after += 1
		# The opening volley (physics.md): the k-th ball multiball_gap * k s after the launch, from the launch point.
		_fail(m.volley > 0 and ball.pos == m.from and ball.dir == m.way, "a ball is added only by the opening volley, from the launch point the launch's way")
		m.volley -= 1
		m.came += 1
		var gone: float = spy.clock + dt - m.launched
		_fail(ball.boost == 1.0 and gone > m.came * stats.multiball_gap - 1e-5 and gone - dt < m.came * stats.multiball_gap + 1e-5,
				"Multiball: the opening volley's balls leave the launch point the launch's way, multiball_gap s apart (upgrades.md)", "ball %d of the volley at %.4f s" % [m.came, gone])
		_seen.volley = _seen.get("volley", 0) + 1
		_fail(ball.id == m.next and spy.balls.has(ball) and ball.boost >= 1.0 and ball.boost <= cap, "ball_added gives the next ball, already in `balls`")
		m.balls[ball.id] = true
		m.next += 1
		spy.boosts[ball.id] = ball.boost
		m.new.append([ball, ball.pos])
		m.last = "added")
	spy.ball_lost.connect(func(ball: Ball) -> void:
		if m.ended:
			m.after += 1
		_fail(m.balls.has(ball.id) and not spy.balls.has(ball) and ball.pos.x <= -lane - ball.size * 0.5 + 0.01, "ball_lost gives a ball that is out of `balls`, wholly past the open side")
		m.balls.erase(ball.id)
		m.last = "lost")
	spy.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void:
		if m.ended:
			m.after += 1
		_fail(hit.surface != Hit.Surface.BRICK and spy.balls.has(ball) and ball != spy.waiting, "ball_bounced is never for a brick, nor for a ball waiting on the paddle")
		var was: float = spy.boosts.get(ball.id, 1.0)
		var want := 1.0 if hit.surface == Hit.Surface.PADDLE else was
		_fail(is_equal_approx(ball.boost, want), "the paddle takes away the boost; no other bounce here changes it (physics.md)",
				"ball %d off %s: boost %s -> %s" % [ball.id, Hit.Surface.keys()[hit.surface], was, ball.boost])
		spy.boosts[ball.id] = ball.boost
		m.last = "bounced")
	spy.ended.connect(func(why: Round.End) -> void:
		m.ended += 1
		_seen[Round.End.keys()[why]] = _seen.get(Round.End.keys()[why], 0) + 1
		m.last = "ended")

	var log := []
	spy.brick_broken.connect(func(c: Vector2i, _b: Brick, cause: Round.Cause, _d: Vector2, _n: int) -> void: log.append([c, cause]))
	var acts := []
	var steps := 0
	while not spy.over and steps < 40.0 / dt:  # long enough for a level's field to reach the line
		var target := spy.paddle.y if rng.randf() < 0.9 else rng.randf_range(-100, 700)
		var best := INF
		for ball in spy.balls:
			if ball != spy.waiting and ball.dir.x < 0.0 and ball.pos.x < best:
				best = ball.pos.x
				target = ball.pos.y + rng.randf_range(-40, 40)
		var act := [target, spy.held and rng.randf() < 0.1]
		acts.append(act)
		m.new = []
		m.moved = false
		var was_y := spy.paddle.y
		var was_held := spy.held
		var fired := spy.waiting
		var from := fired.pos if fired else Vector2.ZERO
		var way := spy.launch_dir()
		var clock := spy.clock
		_act(spy, act, dt)
		steps += 1
		if act[1] and was_held:
			_fail(fired != spy.waiting, "the round's first ball leaves the paddle (Round.launch)")
			m.volley = int(stats.multiball)
			m.from = from
			m.way = way
			m.launched = clock
		var paddle_y := clampf(move_toward(was_y, target, stats.paddle_speed * dt), 0.0, spy.board.size().y)
		_fail(is_equal_approx(spy.paddle.y, paddle_y), "the paddle moves toward its target at paddle speed (Round.step 1)")
		for pair: Array in m.new:
			_fail(pair[0].pos == pair[1], "a ball made during a step starts moving on the next one (Round.step 2)")
		for ball in spy.balls:
			_fail(ball.boost >= 1.0 and ball.boost <= cap and absf(ball.dir.length() - 1.0) < 1e-4, "every ball's boost is between 1 and the cap and its dir is a unit vector")
		_fail(spy.balls.size() == m.balls.size(), "`balls` holds every ball added and not lost")
		var playing: bool = not spy.balls.is_empty() or m.volley > 0
		_fail(not m.moved or spy.line_gap() >= 0.0, "after a step of the field no level brick stands past the loss line: a crossing breaks it")
		if spy.over:  # no boss here, so never LINE
			var why := Round.End.CLEARED if m.left == 0 else Round.End.BALL_LOST
			_fail(m.ended == 1 and m.last == "ended" and spy.reason == why,
					"the round ends once, cleared before ball lost, and `ended` is the last signal; a ball waiting or a volley ball to come is not a lost ball (upgrades.md)")
		else:
			_fail(m.left > 0 and playing, "the round goes on while level bricks and a ball in play, on the paddle or still to come are left")
		_fail(spy.board.bricks.size() == m.left, "the level bricks left are the ones not yet broken")
	# Nothing after the end (a round still going at the cap has none).
	var at := spy.balls.map(func(b: Ball) -> Vector2: return b.pos)
	for i in 20 if spy.over else 0:
		spy.step(dt, spy.paddle.y + 100)
	_fail(m.after == 0 and m.ended <= 1 and spy.balls.map(func(b: Ball) -> Vector2: return b.pos) == at, "after the end nothing moves and nothing is emitted")
	# The tally against our count.
	_fail(spy.tally.broken == m.broken, "the tally counts the bricks broken")
	_fail(spy.tally.best_combo == m.best, "the tally keeps the best combo")
	_fail(spy.coins == Coins.total(spy.tally, stats) and spy.coins == m.coins, "`coins` is what the tally pays")
	# Round INPUTS: "the same four inputs and the same paddle targets always give the same round".
	var again := Round.new(board, stats, sd)
	if hold:
		again.hold()
	var log2 := []
	again.brick_broken.connect(func(c: Vector2i, _b: Brick, cause: Round.Cause, _d: Vector2, _n: int) -> void: log2.append([c, cause]))
	for act: Array in acts:
		_act(again, act, dt)
	_fail(log2 == log and again.coins == spy.coins and again.reason == spy.reason and again.over == spy.over and again.clock == spy.clock,
			"the same board, stats, seed and inputs give the same round (Round INPUTS)")
	# Round 2: the inputs are not changed by playing, and the order the board lists its bricks in is not an input.
	_fail(_r2_inputs(board, stats) == inputs, "a round changes neither the board nor the stats it was built from (Round INPUTS: 'The round copies it; the caller's board is not changed')")
	var listed := board.copy()
	listed.bricks.clear()
	var keys := board.bricks.keys()
	keys.reverse()
	for c: Vector2i in keys:
		listed.bricks[c] = board.bricks[c].copy()
	var third := Round.new(listed, stats, sd)
	if hold:
		third.hold()
	var log3 := []
	third.brick_broken.connect(func(c: Vector2i, _b: Brick, cause: Round.Cause, _d: Vector2, _n: int) -> void: log3.append([c, cause]))
	for act: Array in acts:
		_act(third, act, dt)
	_fail(log3 == log and third.coins == spy.coins and third.reason == spy.reason, "the same bricks listed in another order give the same round (Round INPUTS)")
	# The lambdas above read `spy` and hang on spy's own signals, so the round holds itself. Let go, or every
	# random round is still there when the test run exits (Godot then reports thousands of leaked objects).
	for sig: Dictionary in spy.get_signal_list():
		for c: Dictionary in spy.get_signal_connection_list(sig.name):
			spy.disconnect(sig.name, c.callable)


func _fuzz_tick_rate(sd: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	_repro = "tick rate %d" % sd
	var board := _random_board(rng)
	var stats := _random_stats(rng)
	stats.paddle_size = board.size().y
	var runs := []
	for dt: float in [1.0 / 60.0, 1.0 / 120.0, 1.0 / 240.0]:
		var round := Round.new(board, stats, sd)
		var log := []
		round.brick_broken.connect(func(c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, _n: int) -> void: log.append(c))
		for i in roundi(6.0 / dt):
			round.step(dt, round.paddle.y)
		runs.append(log)
	# A break in the last moments may fall either side of the end, so compare what all three have.
	var n: int = mini(runs[0].size(), mini(runs[1].size(), runs[2].size()))
	var same: bool = runs[0].slice(0, n) == runs[1].slice(0, n) and runs[1].slice(0, n) == runs[2].slice(0, n)
	var where := 0
	while where < n and runs[0][where] == runs[1][where] and runs[1][where] == runs[2][where]:
		where += 1
	_fail(same and absi(runs[0].size() - runs[2].size()) <= 2, "one ball and a paddle that stays put break the same bricks in the same order at 60, 120 and 240 steps a second (Round TICK RATE)",
			"%d rows, %d bricks; breaks %d/%d/%d, first difference at break %d" % [board.rows, board.bricks.size(), runs[0].size(), runs[1].size(), runs[2].size(), where])
	_seen.tick = _seen.get("tick", 0) + n


# --- round 2 ---------------------------------------------------------------------------------------------------
# What round 1 left alone: which end wins when two come in one step, what a hit and a blast pay at each step of
# the combo, every ball_bounced payload, and that a round leaves its inputs alone.

## Everything a round is built from, as plain data, to see that playing it changes none of it.
func _r2_inputs(board: Board, stats: Balance) -> Array:
	var cells := []
	for c: Vector2i in board.bricks:
		var b := board.brick(c)
		cells.append([c, b.hp, b.group])
	cells.sort()
	var numbers := {}
	for stat: StringName in NUMBERS:
		numbers[stat] = stats.get(stat)
	return [board.rows, cells, numbers]


## Every ball_bounced against Hit's and Round.ball_bounced's words: where the ball is, which way the surface
## faces, and that the ball leaves it.
func _r2_watch(spy: Round) -> void:
	var h := spy.stats.ball_size * 0.5
	var size := spy.board.size()
	spy.ball_bounced.connect(func(ball: Ball, hit: Hit) -> void:
		_fail(ball.pos == hit.point and hit.travel >= 0.0 and absf(hit.normal.length() - 1.0) < 1e-5, "ball_bounced: the ball is at hit.point, hit.travel is not negative, hit.normal is a unit vector (Hit)",
				"off %s at %s, ball at %s, travel %s" % [Hit.Surface.keys()[hit.surface], hit.point, ball.pos, hit.travel])
		if hit.surface == Hit.Surface.WALL:
			var on := (hit.normal == Vector2.DOWN and is_equal_approx(hit.point.y, h)) or (hit.normal == Vector2.UP and is_equal_approx(hit.point.y, size.y - h)) \
					or (hit.normal == Vector2.LEFT and is_equal_approx(hit.point.x, size.x - h))
			_fail(on, "a WALL hit's normal is DOWN, UP or LEFT, for the wall the ball is touching (Hit.Surface.WALL)", "normal %s, point %s" % [hit.normal, hit.point])
			_fail(ball.dir.dot(hit.normal) > 0.0, "after a wall bounce the ball leaves the wall (Round.ball_bounced: ball.dir is the new direction)", "normal %s, dir %s" % [hit.normal, ball.dir])
		elif hit.surface == Hit.Surface.PADDLE:
			_fail(ball.dir.x > 0.0 and _angle(ball.dir) <= spy.stats.paddle_max_angle + 0.01 and ball.boost == 1.0,
					"off the paddle a ball goes back toward the board, at most paddle_max_angle off level, at base speed (Round ONE BOUNCE)", "dir %s boost %s" % [ball.dir, ball.boost])
	)


## Round ONE STEP 6: "The round ends if every level brick is broken (CLEARED), else if the line was crossed in 5
## (LINE), else if no ball is left (BALL_LOST)", when two of them come in the same step (the line and a lost ball: rules.gd).
func _r2_end_order() -> void:
	# A ball breaks the last brick on its top face and goes on out of the open side, in one step.
	var round := Round.new(_board({Vector2i(1, 2): 1}), _stats(), 1)
	round.balls[0].put(Vector2(30, 110), Vector2(-0.6, 0.8))
	var log := []
	round.ended.connect(func(why: Round.End) -> void: log.append(why))
	round.step(0.5, round.paddle.y)
	t.check(round.board.bricks.is_empty() and round.balls.is_empty(), "the end-order round breaks the last brick and loses its ball in one step")
	t.check(log == [Round.End.CLEARED] and round.reason == Round.End.CLEARED, "the last brick broken and the last ball lost in one step: the round is CLEARED (Round ONE STEP 6): %s" % [log])


## A hit that breaks a brick, then a blast at its cell that breaks eight more: every brick in the combo is paid
## at the multiplier it has reached (Round ONE BRICK HIT, overview.md "Coins"), so a break that raises it pays the
## rise on the earlier ones too.
func _r2_chain_pay() -> void:
	var bricks := {FAR: SOLID, Vector2i(20, 4): 1, Vector2i(20, 3): 1}
	for x in range(17, 25):
		if x != 20:
			bricks[Vector2i(x, 4)] = 1
	var board := _board(bricks)
	for rank: int in [1, 0]:
		var round := Round.new(board, _sealed(board, {&"combo_rank": float(rank)}), 1)
		var paid := []
		round.brick_broken.connect(func(c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append([c, n]))
		round.hit_brick(Vector2i(20, 4), Round.Cause.BALL, Vector2.RIGHT)
		round.blast(Vector2i(20, 4), 64.0)
		var order := [Vector2i(20, 4), Vector2i(17, 4), Vector2i(18, 4), Vector2i(19, 4), Vector2i(20, 3), Vector2i(21, 4), Vector2i(22, 4), Vector2i(23, 4), Vector2i(24, 4)]
		var coins := [1, 1, 1, 5, 2, 2, 2, 10, 3] if rank else [1, 1, 1, 1, 1, 1, 1, 1, 1]
		var want := []
		for i in order.size():
			want.append([order[i], coins[i]])
		t.check(paid == want, "combo rank %d: a hit and a blast's eight breaks pay %s, in blast order (overview.md 'Coins'): %s" % [rank, coins, paid])
		var total := 27 if rank else 9
		t.check(round.coins == total and Coins.total(round.tally, round.stats) == total and round.tally.broken == 9,
				"combo rank %d: the hit and the blast pay %d and the tally holds 9 bricks: %d %s" % [rank, total, round.coins, round.tally.broken])
		if rank:
			t.check(round.combo.count == 9 and round.combo.multiplier == 3 and round.tally.best_combo == 9 and is_equal_approx(round.combo.window, 1.6 * 0.81),
					"the hit and the blast leave a combo of 9 at x3 with a window of 1.296 s: %d x%d %s" % [round.combo.count, round.combo.multiplier, round.combo.window])


# --- round 3 ---------------------------------------------------------------------------------------------------

# The combo window, at a tick rate where it is a whole number of steps: 1.6 s at 60/s is 96 steps, so the combo
# is gone after the 96th step, not the 97th. Combo.tick counts time_left down by 1/60 and tests `> 0.0` with no
# slop, so float error leaves a hair over 0 and the combo lives one step longer. The round's timer had the same
# off-by-one-step and is fixed with Round.TIME_SLOP (round.gd ONE STEP 4); the combo window is not.
func _r3_combo_window() -> void:
	var board := _board({FAR: SOLID, Vector2i(30, 3): 1})
	for c: Array in [[1.0, 60, 96], [1.0, 120, 192], [2.0, 120, 252]]:
		var stats := _sealed(board, {&"combo_rank": c[0]})
		stats.ball_speed = 1.0  # the ball stays out of this
		var round := Round.new(board, stats, 1)
		round.hit_brick(Vector2i(30, 3), Round.Cause.BALL, Vector2.RIGHT)
		var window := round.combo.window
		var steps := 0
		while round.combo.count > 0 and steps < 10000:
			round.step(1.0 / c[1], round.paddle.y)
			steps += 1
		t.check(steps == c[2], "at Combo rank %d and %d steps a second, a %.1f s combo window resets after %d steps, not %d (combo.gd: time_left is the seconds left to break the next brick; round.gd ONE STEP 3)" % [c[0], c[1], window, c[2], steps])
