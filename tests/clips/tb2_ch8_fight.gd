extends "res://tests/clips/tb2_ch8_giant.gd"
## Trailer chapter 8a's boss fight, made busier (plan/189): tb2_ch8_giant's take, the same seed and opening, with
## knobs for what happens once the boss is in (its front `inside` of the way across the grid). By default it is
## tb2_ch8_giant. The versions are clips of their own that set these: tb2_ch8_swarm, _rage, _close, _allin.
## `balls`: that many more balls fired from the paddle's face at the boss, one every `every` s, fanned up to `fan`
## degrees either side, in a scrambled order (Round.MAX_BALLS in all at most). `gap`: the boss throws every `gap` s
## while it lives (0: as the game has it, every 20 s and on a ball's hit at most every 5 s).
## `calm`: back to real time once the boss's front is this share of the way across, before it is in (0: as it
## comes in; at 4x the bot loses the ball on a longer walk in).

var balls := 0
var every := 0.08
var fan := 35.0
var gap := 0.0
var calm := 0.0


func _stage_round(round: Round) -> void:
	super._stage_round(round)
	var boss := round.boss
	var fired := [0]
	var next := [0.0]
	var since := [INF]
	var real := boss.max_hp / BIG
	# tb2_ch8_giant's floor only holds the HP up, and one hit takes off a millionth, so from a high `hold` the hole
	# would not grow: each hit on the boss also takes it down to the floor, so the hole tears open hit by hit.
	round.brick_hit.connect(func(brick: Brick, _hp_left: float, _cause: Round.Cause) -> void:
		if brick == boss and since[0] < INF and boss.max_hp > real:
			var floor := hold * clampf(1.0 - (round.clock - since[0]) / linger, 0.0, 1.0)
			boss.hp = minf(boss.hp, maxf(floor, 1e-3) * boss.max_hp))
	(Engine.get_main_loop() as SceneTree).physics_frame.connect(func() -> void:
		if calm > 0.0 and not round.over and boss.at.x <= calm * round.board.cols:
			Engine.time_scale = 1.0
		if round.over or boss.hp <= 0 or boss.at.x > round.board.cols + near:
			return
		if since[0] == INF:
			since[0] = round.clock
		if gap > 0.0:
			round._throw_at = minf(round._throw_at, round.clock + gap)
		if fired[0] < balls and round.clock >= next[0] and round.balls.size() < Round.MAX_BALLS:
			var n: int = fired[0]
			var turn := fan * (2.0 * ((n * 3) % balls) / maxf(balls - 1, 1) - 1.0)
			var half := round.stats.ball_size * 0.5
			var pos := Vector2(round.paddle.x + half, clampf(round.paddle.y, half, round.board.size().y - half))
			var ball: Ball = round._spawn(pos, Vector2.RIGHT.rotated(deg_to_rad(turn)))
			ball.frag_charges = int(round.stats.frag_charges)
			round.ball_added.emit(ball)
			fired[0] += 1
			next[0] = round.clock + every)
