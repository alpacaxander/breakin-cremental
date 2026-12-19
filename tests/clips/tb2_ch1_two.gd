extends "res://tests/clips/tb2_ch1_rung.gd"
## Trailer 169, cut 1a.2 (plan/182): level 1 late, as tb2_ch1_l1 (every copy of its three phases, so Multiball's two
## balls), plus `fast` Ball Speed copies, one round to its Summary from 0 coins. It also prints when both balls
## rally between two walls at once, to pick the in-point where two fast balls bounce between two columns.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch1_two

var fast := 6  # Ball Speed copies on top of the phase's (none), so 800 units/s


func _init() -> void:
	seconds = 150.0
	loop = 0
	start = 11  # a seed where both balls rally between two walls from 8 s (a sweep of 10 seeds at 4 and 6 copies)
	quiet_breaks = true


func record(main: Main) -> void:
	var names: Array = Phases.owned(1, 3)
	for i in fast:
		names.append(&"BallSpeed")
	Hand.own(names)
	phase = 0  # owned above; the base leaves the copies alone at 0
	await super.record(main)


func _log(round: Round) -> void:
	super._log(round)
	# A ball turning between right and left away from the paddle has met a brick's side (or the back wall); three
	# turns in 1.5 s is a rally between two walls.
	var turns := {}  # ball id -> [dir.x's sign, the turns' seconds]
	(Engine.get_main_loop() as SceneTree).physics_frame.connect(func() -> void:
		var rallying := []  # each rallying ball's turns
		for ball in round.balls:
			var t: Array = turns.get(ball.id, [signf(ball.dir.x), []])
			if signf(ball.dir.x) != t[0] and ball.pos.x > round.paddle.x + 100.0:
				t[1].append(_t())
			t[0] = signf(ball.dir.x)
			t[1] = t[1].filter(func(s: float) -> bool: return _t() - s < 1.5)
			turns[ball.id] = t
			if t[1].size() >= 3:
				rallying.append(t[1].size())
		if rallying.size() >= 2 and Engine.get_physics_frames() % 15 == 0:
			print("%6.2f both rally, turns %s" % [_t(), rallying]))
