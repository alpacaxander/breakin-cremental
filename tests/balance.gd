extends Node
## The balance bot: plays the real rules headless with a paddle that stands in for a person, to measure what a
## round pays and how far it gets at a level and a set of upgrades. A tuner changes numbers under data/ and runs
## this to see what moved.
##
##   tests/run.sh bot                       every level on a fresh save, a sample each (_sample)
##   tests/run.sh bot sample level=1 ranks=max seeds=200 workers=8
##   tests/run.sh bot sample level=3 phase=2      the copies owned at the start of a phase of the phase table
##                                          (src/debug/phases.gd, the Admin presets) in place of ranks
##   tests/run.sh bot trace level=1 seed=3  one round, printing every bounce, hit and loss
##   tests/run.sh bot check                 is the bot itself sane: the player's lost balls, same seed same line,
##                                          the damage by source, and the sampler's workers against one process
##
## Keys (all optional):
##   level    a level number, or all (the default). 0 is a test board: no bricks but one that cannot break, at the
##            back (_board)
##   ranks    fresh, max, or a list such as max,combo:0 or paddle_speed:2,crit:1 (applied left to right)
##   phase    1 to 3: the phase table's copies at that phase of the level, in place of ranks
##   seeds    rounds a sample plays (default 20), on seeds base + 1 to base + seeds
##   base     added to every seed (default 0), to measure on other seeds
##   workers  Godot processes a sample's seeds are split over, each writing its own JSON (default: the CPU count);
##            1 plays them in this one. The results do not depend on it
##   out      the JSON's name, tests/out/bot/<out>.json, and its workers' folder (default: the mode), so several
##            runs can go at once
##
## A SAMPLE is `seeds` rounds of one level with one set of upgrades, each from the level's start. Per round: the
## coins and gold paid, the distance reached (the share of the way the boss had come to the loss line at the
## furthest), whether the boss was damaged and killed, the round's length, the damage by source (Tally.damage:
## the ball, a crit's extra, Explosion, Lightning, Frag, Burn), the paddle's HP left (a share of its full length),
## the balls lost and how many of those nobody could have saved (_play). The summary gives each as min, quartiles,
## max and mean, and the shares of rounds that damaged and killed the boss.
##
## Every number is seeded: the same arguments give the same results. A table is printed and the full results
## are written as JSON to tests/out/bot/<out>.json: {samples: [{level, ranks, seeds, summary, rounds}], args,
## seconds}. The save is tests/out/bot/save.json (Progress.use), never the player's, and nothing writes it.
##
## THE PLAYER. One player who plays well but moves the paddle at PADDLE of its upgraded speed, so drops come from a
## shrunk paddle, fast balls and several balls at once. A person watches the ball, sees a bounce a moment late,
## guesses where the ball will come back to the paddle's side, and puts the paddle there, not exactly. So the bot
## sees each ball as it was REACTION seconds ago, traces its straight line off the walls (not off bricks: nobody
## foresees those) to the paddle's face, and aims the paddle's centre there plus an error drawn from a normal curve
## of width AIM units, drawn again every time it sees that ball turn. It follows the ball that will arrive first.
## It also steers (STEER): it catches the ball off centre so it leaves toward the middle of the bricks left.
## Without that a ball caught dead centre always leaves at the minimum angle below level, and on level 3 it
## walks down the wall's face until it comes back too steep to reach, even for the perfect player.
## A level can mark cells a skilled player goes for (LevelData.aims: the aim tile, painted in the level scene),
## such as the tunnel mouth of the old level 3 (none is marked now). Each time the bot plans a catch, it aims
## at the easiest of them instead of steering, with the chance FOCUS, if one can be reached: in a straight
## line or off the top or bottom wall once, from the paddle's middle 80%. That is the player knowing the level.
## # ponytail: the player's numbers are hand-set. Fit them to recordings of real players once there are any.

const STEP := 1.0 / 120.0
## The self-check's boards stand still, so the field never reaches the line: their rounds stop after this many
## seconds, so the lost rate's bound still holds.
const CHECK_TIME := 20.0
const OUT := "res://tests/out/bot"
## The source names a round's damage is reported under, in this order (Round.SOURCES, and the crit's extra).
const SOURCES := ["ball", "crit", "explosion", "lightning", "frag", "burn"]

var _args := {"mode": "sample", "level": "all", "ranks": "fresh", "seeds": "20", "base": "0"}
var _boards := {}  # level -> Board, read once
var _aims := {}  # level -> its LevelData.aims as cell centres, for Player


## Stands in for a person at the mouse. See THE PLAYER at the top.
class Player:
	const REACTION := 0.12  ## Seconds late it sees a ball
	const AIM := 8.0  ## The width of its aim's error, in units
	const STEER := 0.8  ## How far toward the bricks' middle it sends the ball, 0 to 1
	const FOCUS := 0.8  ## The chance it aims at a level's aim cell instead of steering
	const PADDLE := 0.8  ## Its paddle's speed, a share of the upgraded paddle speed (the bot's stats, _stats)
	var reaction_steps := roundi(REACTION / STEP)
	var aims: Array[Vector2] = []  # the level's aim cells' centres, in units
	var rng := RandomNumberGenerator.new()
	var _seen: Array = []  # what each step showed: [[id, pos, dir, speed], ...], oldest first
	var _plan := {}  # that id -> [the dir it was last seen with, how far off its arrival the paddle goes]

	func _init(p_seed: int, p_aims: Array[Vector2] = []) -> void:
		aims = p_aims
		rng.seed = p_seed

	## Where the paddle's centre should go this step.
	func target(round: Round) -> float:
		var now := []
		for ball in round.balls:
			if ball == round.waiting:  # the ball held on the paddle: nothing to chase
				continue
			now.append([ball.id, ball.pos, ball.dir, round.speed_of(ball)])
		_seen.append(now)
		if _seen.size() > reaction_steps + 1:
			_seen.pop_front()
		var soonest := INF
		var aim_at := round.paddle.y
		for seen: Array in _seen[0]:
			var arrival := Player.arrival(seen[1], seen[2], round)
			if arrival.y / seen[3] >= soonest:
				continue
			soonest = arrival.y / seen[3]
			var plan: Array = _plan.get(seen[0], [Vector2.ZERO, 0.0])
			if plan[0] != seen[2]:
				# no draw without aims
				var off := _aim(round, arrival.x) if aims and rng.randf() < FOCUS else NAN
				plan = [seen[2], (_steer(round, arrival.x) if is_nan(off) else off) + rng.randfn(0.0, AIM)]
				_plan[seen[0]] = plan
			aim_at = arrival.x + plan[1]
		return aim_at

	## How far from the ball's arrival to put the paddle's centre so that the ball leaves for the easiest aim
	## cell: the shallowest line to one, straight or off the top or bottom wall once, that leaves from the
	## paddle's middle 80%. NAN if none can be reached.
	# ponytail: aims never switch off, and the line ignores bricks in the way. Give an aim a condition
	# (while bricks stand behind it, say) or trace the line if a level's aims start to cost the bot.
	func _aim(round: Round, arrival_y: float) -> float:
		var best := NAN
		var h := round.board.size().y
		for a in aims:
			for y: float in [a.y, -a.y, 2.0 * h - a.y]:
				var angle := rad_to_deg(atan2(y - arrival_y, a.x - round.paddle.x))
				var where := angle / round.stats.paddle_max_angle
				if absf(where) <= 0.8 and (is_nan(best) or absf(where) < absf(best)):
					best = where
		return NAN if is_nan(best) else -best * round.paddle.length * 0.5

	## How far from the ball's arrival to put the paddle's centre so that the ball leaves toward the middle of
	## the level bricks still standing, times STEER. Never more than 0.8 of the way to the paddle's end.
	func _steer(round: Round, arrival_y: float) -> float:
		var sum := Vector2.ZERO
		var n := 0.0
		for b in round.board.bricks:  # each by its area, so the boss weighs what its brick cells would
			var w := b.rect().get_area() / Board.BRICK.x / Board.BRICK.y
			sum += b.rect().get_center() * w
			n += w
		var to := sum / n if n else round.board.size() * 0.5
		var angle := rad_to_deg(atan2(to.y - arrival_y, to.x - round.paddle.x))
		var where := clampf(angle / round.stats.paddle_max_angle, -0.8, 0.8)
		return -where * round.paddle.length * 0.5 * STEER

	## Where a ball at `pos` going along `dir` meets the paddle's face, bouncing off the walls only:
	## Vector2(y there, distance to get there).
	static func arrival(pos: Vector2, dir: Vector2, round: Round) -> Vector2:
		var h := round.stats.ball_size * 0.5
		var size := round.board.size()
		var face := round.paddle.x + h
		var gone := 0.0
		for i in 16:
			var tx := INF
			if dir.x < 0.0:
				tx = (face - pos.x) / dir.x
			elif dir.x > 0.0:
				tx = (size.x - h - pos.x) / dir.x
			var ty := INF
			if dir.y < 0.0:
				ty = (h - pos.y) / dir.y
			elif dir.y > 0.0:
				ty = (size.y - h - pos.y) / dir.y
			var t := maxf(minf(tx, ty), 0.0)
			pos += dir * t
			gone += t
			if tx <= ty:
				if dir.x < 0.0:
					break
				dir.x = -dir.x
			else:
				dir.y = -dir.y
		return Vector2(pos.y, gone)


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if "=" in arg:
			_args[arg.get_slice("=", 0)] = arg.get_slice("=", 1)
		else:
			_args.mode = arg
	_args.get_or_add("workers", str(OS.get_processor_count()))
	_args.get_or_add("out", _args.mode)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	Progress.use(OUT.path_join("save.json"))
	var started := Time.get_ticks_msec()
	var result: Dictionary
	match _args.mode:
		"sample":
			result = {"samples": _levels().map(func(level: int) -> Dictionary: return _sample(level, int(_args.seeds)))}
		"worker":  # one share of a sample's seeds (_sample): its rounds, to `file`
			var f := FileAccess.open(_args.file, FileAccess.WRITE)
			f.store_string(JSON.stringify(_rounds(int(_args.level), int(_args.from), int(_args.to))))
			f.close()
			get_tree().quit()
			return
		"check":
			result = _check()
		"trace":
			var level := int(_args.level)
			result = _play(level, _stats(level), int(_args.get("seed", "1")), true)
		_:
			push_error("unknown mode %s: sample, check or trace" % _args.mode)
			get_tree().quit(1)
			return
	result.args = _args
	result.seconds = (Time.get_ticks_msec() - started) / 1000.0
	var path := OUT.path_join("%s.json" % _args.out)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(result, "\t"))
	f.close()
	print("\n%.1f s. Full results in %s" % [result.seconds, ProjectSettings.globalize_path(path)])
	get_tree().quit(1 if result.get("failed") else 0)


func _levels() -> Array:
	return range(1, Levels.count() + 1) if _args.level == "all" else [int(_args.level)]


## A level's board, read once. Level 0 is the test board: a level-1-sized grid whose one brick, at the back
## wall in the middle, cannot be broken in a round, so a round there ends only by time or by a lost ball.
func _board(level: int) -> Board:
	if not _boards.has(level):
		if level <= 0:
			var b := Board.new()
			b.put(Brick.new(100000), Board.square(Vector2i(b.cols - 1, b.rows / 4)))
			_boards[level] = b
			_aims[level] = [] as Array[Vector2]
		else:
			var data := Levels.read(level)
			_boards[level] = data.board
			var aims: Array[Vector2] = []
			for cell in data.aims:
				aims.append((Vector2(cell) + Vector2(0.5, 0.5)) * Board.BRICK)
			_aims[level] = aims
	return _boards[level]


## The stats a round of `level` is played with: the ranks argument's (or the phase table's at `phase`), the
## paddle's speed at the player's share of it (Player.PADDLE). Sets Progress.ranks; does not save.
func _stats(level: int) -> Balance:
	Progress.reset()
	if _args.has("phase"):
		Progress.unlocked = level
		HubWeb.own_named(Phases.owned(level, int(_args.phase)))
	for part in _args.ranks.split(",", false) if not _args.has("phase") else []:
		if part == "max":
			for u in Progress.upgrades():
				Progress.ranks[u.id] = u.max_rank
		elif part != "fresh":
			var u := Progress.upgrade(StringName(part.get_slice(":", 0)))
			if u == null:
				push_error("no upgrade %s" % part)
				continue
			Progress.ranks[u.id] = clampi(int(part.get_slice(":", 1)), 0, u.max_rank)
	var stats := Progress.snapshot()
	stats.paddle_speed *= Player.PADDLE
	return stats


## The rounds of `level` on seeds `from` to `to`, in this process.
func _rounds(level: int, from: int, to: int) -> Array:
	var stats := _stats(level)
	var out := []
	for seed in range(from, to + 1):
		out.append(_play(level, stats, seed))
	return out


## Plays one round to its end. Returns its line for the JSON (A SAMPLE, at the top).
## With `trace`, prints every bounce, hit and loss with the time, the ball and the paddle.
func _play(level: int, stats: Balance, seed: int, trace := false) -> Dictionary:
	var round := Round.new(_board(level), stats, seed)
	round.hold()  # off the centred paddle at a random point of the sway
	var player := Player.new(hash(seed), _aims[level])
	var steps := [0]  # an Array, so the lambdas see it change
	var paddle := round.paddle  # the lambdas hold this, not the round, which would then hold itself and leak
	if trace:
		var say := func(what: String, ball: Ball) -> void:
			print("%6.2f %-22s %s" % [steps[0] * STEP, what, "ball %s dir %s paddle %.0f" % [ball.pos.round(), ball.dir.snappedf(0.01), paddle.y] if ball else ""])
		round.ball_bounced.connect(func(b: Ball, h: Hit) -> void: say.call(Hit.Surface.find_key(h.surface), b))
		round.brick_hit.connect(func(c: Brick, hp: float, _c: Round.Cause) -> void: say.call("hit %s, %d left" % [c.at, hp], null))
		round.brick_broken.connect(func(b: Brick, _c: Round.Cause, _d: Vector2, _n: int) -> void: say.call("broke %s" % b.at, null))
		round.ball_lost.connect(func(b: Ball) -> void: say.call("LOST", b))
	# A lost ball is hopeless if, from the ball's last turn, the paddle at the player's speed could not have got to
	# where it left: nobody could have saved it, however quick. Many of those mean the rules, not the player, lose balls.
	var turned := {}  # ball id -> [its line's start, the step it turned on, the paddle's y then]
	var lost := [0, 0]  # balls lost, hopeless ones
	round.ball_lost.connect(func(b: Ball) -> void:
		var t: Array = turned[b.id]
		var reach: float = stats.paddle_speed * (steps[0] + 1 - t[1]) * STEP + (paddle.length + b.size) * 0.5
		lost[0] += 1
		lost[1] += int(absf(b.pos.y - t[2]) > reach))
	# The distance: how far the boss came toward the loss line, at the furthest (a Shove pushes it back).
	var from := round.boss.rect().position.x if round.boss else 0.0
	var way := from - Round.loss_line(round.board, stats)
	var came := 0.0
	var stop := CHECK_TIME if level <= 0 else INF
	while not round.over and steps[0] * STEP < stop:
		round.launch()  # the ball held on the paddle: the game's launch, at once
		for ball in round.balls:
			if turned.get(ball.id, [null])[0] != ball.from:
				turned[ball.id] = [ball.from, steps[0], round.paddle.y]
		var target := player.target(round)
		if trace and steps[0] % 12 == 0:
			print("%6.2f   paddle %.0f, going to %.0f" % [steps[0] * STEP, round.paddle.y, target])
		round.step(STEP, target)
		steps[0] += 1
		if round.boss:
			came = maxf(came, from - round.boss.rect().position.x)
	var damage := {}
	for source: StringName in round.tally.damage:  # String keys, as the workers' JSON gives them back
		damage[String(source)] = round.tally.damage[source]
	return {"seed": seed, "coins": round.coins, "gold": round.tally.gold, "distance": minf(came / way, 1.0) if way > 0.0 else 0.0,
			"boss_damaged": round.boss != null and round.boss.hp < round.boss.max_hp, "killed": round.tally.cleared,
			"time": steps[0] * STEP, "damage": damage, "paddle": paddle.length / stats.paddle_size,
			"end": String(Round.End.find_key(round.reason)).to_lower() if round.over else "stopped",
			"bricks": round.tally.broken, "best_combo": round.tally.best_combo, "lost": lost[0], "hopeless": lost[1]}


## A SAMPLE (at the top): `seeds` rounds of `level`, split over `workers` Godot processes, each a `worker` run
## writing its share's rounds to tests/out/bot/<out>/L<level>-<k>.json, then joined in seed order. Prints the
## summary and returns {level, upgrades, seeds, summary, rounds}.
func _sample(level: int, seeds: int) -> Dictionary:
	var first := int(_args.base) + 1
	var workers := clampi(int(_args.workers), 1, seeds)
	var rounds := []
	if workers == 1:
		rounds = _rounds(level, first, first + seeds - 1)
	else:
		var dir := ProjectSettings.globalize_path(OUT.path_join(_args.out))
		DirAccess.make_dir_recursive_absolute(dir)
		var files := []
		var pids := []
		for k in workers:
			files.append(dir.path_join("L%d-%d.json" % [level, k]))
			DirAccess.remove_absolute(files[k])
			var args := ["--headless", "--quiet", "--path", ProjectSettings.globalize_path("res://"), "res://tests/balance.tscn", "--"]
			for key: String in _args:
				if key not in ["mode", "workers", "out"]:
					args.append("%s=%s" % [key, _args[key]])
			args.append_array(["worker", "level=%d" % level, "from=%d" % (first + seeds * k / workers),
					"to=%d" % (first + seeds * (k + 1) / workers - 1), "file=" + files[k]])
			pids.append(OS.create_process(OS.get_executable_path(), args))
		while pids.any(func(pid: int) -> bool: return OS.is_process_running(pid)):
			OS.delay_msec(20)
		for file: String in files:
			var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
			if got is Array:
				rounds.append_array(got)
			else:
				push_error("the bot's worker wrote nothing to %s" % file)
	var upgrades: String = "phase %s" % _args.phase if _args.has("phase") else _args.ranks
	var summary := _summary(rounds)
	print("\nlevel %d, %s, %d seeds from %d, %d workers" % [level, upgrades, seeds, first, workers])
	print("%-16s %-8s %-8s %-8s %-8s %-8s %s" % ["", "min", "p25", "median", "p75", "max", "mean"])
	var rows := ["coins", "gold", "distance", "time", "paddle", "bricks", "best_combo"]
	rows.append_array(summary.damage.keys().map(func(s: String) -> String: return "damage " + s))
	for row: String in rows:
		var q: Dictionary = summary.damage[row.trim_prefix("damage ")] if row.begins_with("damage ") else summary[row]
		print("%-16s %s" % [row, " ".join(["min", "p25", "median", "p75", "max", "mean"].map(func(k: String) -> String:
				return "%-8s" % _num(q[k])))])
	print("boss damaged %s, killed %s; ends %s; %d balls lost, %d hopeless" % [_pct(summary.boss_damaged),
			_pct(summary.killed), summary.ends, summary.lost, summary.hopeless])
	return {"level": level, "upgrades": upgrades, "seeds": seeds, "summary": summary, "rounds": rounds}


## A sample's summary (A SAMPLE, at the top): each number as _quartiles, the damage per source that any round dealt,
## the shares of rounds that damaged and killed the boss, the count of each end, the balls lost and hopeless.
func _summary(rounds: Array) -> Dictionary:
	var out := {"damage": {}, "ends": {}, "lost": 0, "hopeless": 0}
	for key: String in ["coins", "gold", "distance", "time", "paddle", "bricks", "best_combo"]:
		out[key] = _quartiles(rounds.map(func(r: Dictionary) -> float: return r[key]))
	for source: String in SOURCES:
		if rounds.any(func(r: Dictionary) -> bool: return r.damage.has(source)):
			out.damage[source] = _quartiles(rounds.map(func(r: Dictionary) -> float: return r.damage.get(source, 0.0)))
	for key: String in ["boss_damaged", "killed"]:
		out[key] = rounds.filter(func(r: Dictionary) -> bool: return r[key]).size() / float(rounds.size())
	for r: Dictionary in rounds:
		out.ends[r.end] = out.ends.get(r.end, 0) + 1
		out.lost += r.lost
		out.hopeless += r.hopeless
	return out


## Min, quartiles (linear between neighbours), max and mean.
func _quartiles(values: Array) -> Dictionary:
	var v := values.duplicate()
	v.sort()
	var q := func(p: float) -> float:
		var at := p * (v.size() - 1)
		return lerpf(v[floori(at)], v[ceili(at)], at - floori(at))
	return {"min": v[0], "p25": q.call(0.25), "median": q.call(0.5), "p75": q.call(0.75), "max": v[-1],
			"mean": v.reduce(func(sum: float, x: float) -> float: return sum + x, 0.0) / v.size()}


func _num(v: float) -> String:
	return str(int(v)) if v == floorf(v) or absf(v) >= 100.0 else "%.2f" % v


func _pct(share: float) -> String:
	return "%d%%" % roundi(share * 100)


## Is the bot itself sane? Fails the run (exit 1) if not.
## - The player, on the test board (level 0), where only a lost ball ends a round early, almost never drops its one
##   ball: at most LOST of 40 rounds.
## - The same seed gives the same line, with every upgrade owned, and every source's damage shows in it.
## - A sample split over 2 workers gives the rounds this process plays on the same seeds.
func _check() -> Dictionary:
	const LOST := 0.1
	var out := {}
	var failed := []
	_args.ranks = "fresh"
	var stats := _stats(0)
	var lost := 0
	for i in 40:
		lost += int(_play(0, stats, i + 1).end == "ball_lost")
	out.lost_rate = lost / 40.0
	print("\none ball lost in %s of rounds, at most %s wanted%s" % [_pct(out.lost_rate), _pct(LOST), "" if out.lost_rate <= LOST else "  FAIL"])
	if out.lost_rate > LOST:
		failed.append("player")
	_args.ranks = "max"
	stats = _stats(2)
	var a := _play(2, stats, 7)
	var b := _play(2, stats, 7)
	out.same_seed_same_line = a == b
	print("same seed, same line: %s" % ("yes" if a == b else "NO  FAIL"))
	if a != b:
		failed.append("seed")
	var missing := SOURCES.filter(func(s: String) -> bool: return a.damage.get(s, 0.0) <= 0.0)
	print("damage by source, every upgrade owned: %s%s" % [a.damage, "  FAIL, none from %s" % ", ".join(missing) if missing else ""])
	if missing:
		failed.append("damage")
	_args.ranks = "fresh"
	_args.workers = "2"
	var json := func(v: Variant) -> String: return JSON.stringify(JSON.parse_string(JSON.stringify(v)))
	out.workers_match = json.call(_sample(1, 4).rounds) == json.call(_rounds(1, 1, 4))
	print("2 workers, the rounds of one process: %s" % ("yes" if out.workers_match else "NO  FAIL"))
	if not out.workers_match:
		failed.append("sampler")
	out.failed = failed
	if failed:
		push_error("the bot's check failed: %s" % ", ".join(failed))
	return out
