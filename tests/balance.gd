extends Node
## The balance bot: plays the real rules headless with a paddle that stands in for a person, to measure what a
## round pays and how far it gets at a level and a set of upgrades. A tuner changes numbers under data/ and runs
## this to see what moved.
##
##   tests/run.sh bot                       every level on a fresh save, a sample each (_sample)
##   tests/run.sh bot sample level=1 ranks=max seeds=200 workers=8
##   tests/run.sh bot sample level=3 phase=2      the copies owned at the start of a phase of the phase table
##                                          (src/debug/phases.gd, the Admin presets), ranks on top
##   tests/run.sh bot paths                 every strategy's upgrade path from a fresh save (THE PATHS, below)
##   tests/run.sh bot paths strategy=value rounds=60 seeds=15   the paths whose names hold "value"
##   tests/run.sh bot procs                 a path for each proc's personality (PROCS), compared side by side on coins a
##                                          round, the rounds to each phase and clear per level, and each proc's share
##                                          of the damage (_compare); then bot page from=procs to=<a page>
##   tests/run.sh bot presets               every strategy's path in every key order, and each proc's in its own, cut
##                                          at its phase changes into the phase table, src/debug/phases.json (THE
##                                          PRESETS): run it after a balance pass
##   tests/run.sh bot sweep level=stairs rows=32 density=40 speed=60   end-of-round coins against upgrades (THE SWEEP)
##   tests/run.sh bot factor                every pattern swept at FACTOR_AXES' setting, each sweep's upgrade factor
##                                          and its noise worked out and drawn into FACTOR_PAGE (THE FACTOR);
##                                          level=stairs for one pattern, rows=20,40,64 (and density=, speed=) to move
##                                          one setting at a time
##   tests/run.sh bot page                  the paths' JSON and the web into the gallery's report page (_page)
##   tests/run.sh bot trace level=1 seed=3  one round, printing every bounce, hit and loss
##   tests/run.sh bot check                 is the bot itself sane: the player's lost balls, same seed same line,
##                                          the damage by source, the sampler's workers against one process, and
##                                          a short path
##
## Keys (all optional):
##   level    a level number, all (the default), or the name of a pattern scene, such as stairs, at its own numbers
##            (Levels.read_named, played as the level after the last). 0 is a test board: no bricks but one that cannot break, at the
##            back (_board)
##   rows, density, speed   the level built at these rows, density (percent) and speed (seconds from the back wall
##            to the loss line) instead of its own (Levels.read, THE GENERATOR); Arena Size and Brick Density apply on top
##   hp       a level number: every pattern played with its brick and boss HP and its number (so its pay a brick),
##            whatever its own (sweep: HELD by default)
##   steps    sweep: the upgrade sets it plays (default 11)
##   ranks    fresh, max, or a list such as max,combo:0 or paddle_speed:2,crit:1 (applied left to right)
##   phase    1 to 3: the phase table's copies at that phase of the level (Phases), on the path of the strategy
##            whose name holds `strategy` (default best value) in the first key order that begins with `keys` (key
##            ids, as chain_lightning,arena_size; default KEY_ORDER); ranks then applies on top
##   seeds    rounds a sample plays (default 20; a path's, 11), on seeds base + 1 to base + seeds
##   base     added to every seed (default 0), to measure on other seeds
##   workers  Godot processes a sample's seeds are split over, each writing its own JSON (default: the CPU count);
##            1 plays them in this one. The results do not depend on it
##   out      the JSON's name, tests/out/bot/<out>.json, and its workers' folder (default: the mode), so several
##            runs can go at once
##   strategy paths and presets: only those whose names hold this (default: all); sample: see phase; sweep: its ORDER
##   rounds   paths: the most rounds a path plays (default 150)
##   from     page: the paths' JSON, tests/out/bot/<from>.json (default paths)
##   to       page: the page written (default PAGE); a new round's page starts as a copy of PAGE
##
## A SAMPLE is `seeds` rounds of one level with one set of upgrades, each from the level's start. Per round: the
## coins and gold paid, the distance reached (the share of the way the boss had come to the loss line at the
## furthest), the share of the boss's HP taken (all of it on a kill) and whether it was killed, the round's
## length, the damage by source (Tally.damage: the ball, a crit's extra, Explosion, Lightning, Frag, Burn), the
## paddle's HP left (a share of its full length),
## the bricks broken, the best combo, how it ended, the balls lost and how many of those nobody could have saved
## (_play). The summary gives each number as min, quartiles, max and mean, the shares of rounds that took REACHED
## of the boss's HP and that killed it, and the count of each end.
##
## Every number is seeded: the same arguments give the same results. A table is printed and the full results
## are written as JSON to tests/out/bot/<out>.json: {samples: [{level, upgrades, seeds, summary, rounds}], args,
## seconds}. The save is tests/out/bot/save.json (Progress.use), never the player's, and nothing writes it.
##
## THE PATHS chain samples into what a player's run of the game would be (docs/design.md, "Progression"). Each
## path starts from a fresh save. Each round it samples every level it has unlocked and not seen overtaken, and
## the last one overtaken to fall back on (Path.sampled), with its upgrades, on `seeds` seeds (the same for every path and round, so each level and set of upgrades is played
## once and every path that reaches it shares its rounds, kept on disk for the next run, _paths), and takes each
## level's median round, the middle one by coins, and its mean pay. It plays the level whose rounds pay more coins on
## average, or the top level if its median round clears it, and banks that level's mean coins and gold, what a player
## replaying it earns a round (297: a late round is all or nothing, so a median flips with one copy); a median
## round that clears unlocks the next level, whose keys count as
## Progress.keys does. Then it spends by its strategy, through the real web (HubWeb.on_offer, buyable):
##   - key nodes first, in the path's order (KEY_ORDER): the next one as soon as the keys cover it, never one out of
##     turn; its later copies are coin copies like any other;
##   - then in each wallet (coins, gold) apart, again and again, the copy the strategy wants, if it can pay;
##     if it can't, it saves for it. Its BAND is what it holds plus SAVE rounds of its highest pay so far.
##     Every strategy first wants its keys' gates: while it holds a key, the first copy of the node on the web's
##     way from the seed to its next key node (the web is a tree), if in the band (198). Then:
##     cheapest: the cheapest copy on offer.
##     best value: the copy that adds the most mean coins a round per coin it costs, measured: each round it also
##     samples, on the level it played last, one more copy of each of the PROBES cheapest it could pay for
##     after a round like the last, on the same seeds; with none that adds anything, the cheapest.
##     save up, <category> first and <proc> first: in the band, the top score, a copy's value (coins a round
##     per coin, taken as 1 / its cost: every copy assumed worth the same) times BIAS if it is of its kind;
##     with nothing in the band, the cheapest. So it buys its kind unless a copy of another costs under 1 /
##     BIAS as much. Its kind: save up, a node not yet owned (the next unlock of the web); <category> first,
##     a copy of that category (damage and procs first: of either); <proc> first (bot procs, PROCS), a copy of
##     that proc's upgrades (those whose icon draws its glyph, UpgradeIcon.ICON) or the first of a node on the
##     web's way from the seed to them (its gates, once its unlock is in reach: a key in hand, or Burn's price
##     in the band). A proc's keys: its own key node first, then those of no proc (Splitter), then the other
##     procs' in KEY_ORDER.
## A level's phases come from its median rounds, played or not: phase 1 from its first round after the unlock,
## phase 2 from the first that takes REACHED of the boss's HP (a kill takes all of it), phase 3 from the first
## that kills it, to the round level N + 1 overtakes it: its median round pays more than the median of N's
## clearing rounds. N is not sampled after. A path stops once the last level is cleared and every level before it
## overtaken, or after `rounds`.
## THE SWEEP (`bot sweep`, for 219) plays a pattern at `steps` sets of upgrades, from fresh to the last, each a sample
## of `seeds` rounds, and gives each set's end-of-round coins: median, quartiles, min and max. Its ORDER is the copies
## the phase table's path (Phases.path, best value unless `strategy` and `keys` say) bought,
## from a fresh save to after the last clear, without Arena Size and Brick Density (UNSWEPT: they would change the
## rows and density being swept). Set k owns the first k / (steps - 1) of it. Every pattern takes level HELD's HP and
## number (`hp`), so with the same order its results compare with any other's. A new or changed pattern sweeps as it
## is (`level=<name>` for one not in the list). The JSON: {sweeps: [{level, hp, rows, density, speed, steps: [{copies,
## coins_spent, gold_spent (what the set's copies cost, each at its rank), ranks, coins (each round's), summary}]}]}.
## THE FACTOR (`bot factor`, 219, 299): how much upgrades count on a pattern at a setting of rows, density and speed.
## Each pattern (every scene in levels/ that is not a place, or just `level`) is swept at the middle of each of
## FACTOR_AXES, and at each other value of one axis with the other two in the middle. A sweep's factor is the slope of
## ln(median coins) against ln(coins spent) over its sets with both above 0, up to the set with the highest median
## (past it the boss dies sooner and the round is cut short): 1.2 means that 10% more spent on upgrades brings about
## 12% more score. With fewer than 3 such sets it is null. Its noise is the factor's standard deviation over
## BOOTSTRAP refits, each on every set's rounds drawn again with replacement. The sweeps, each with its factor, noise,
## the fit's r2 and intercept, go to tests/out/bot/factor.json and into FACTOR_PAGE's data script, which draws them.
## THE PRESETS (`bot presets`) play every strategy in every key order, and cut each path at its phase changes into
## Phases.FILE (_presets): the phase table the Admin panel and `phase=` read.
## Per path the JSON holds each round (the level played, its coins, gold, distance, damage by source and bricks,
## what was bought, the wallets after and each level sampled), the phases (level -> the rounds phase 1, 2 and 3
## start and it is overtaken, null until then), at each phase change the nodes owned, on offer and affordable
## (after that round's pay, before spending), and the flags (_flags). {paths, bands, args, seconds}; a summary
## prints.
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
## The report page (ticket 138), in the ball build gallery: its data is the body of its data script (_page).
const PAGE := "res://plan/mockups-ball/r/138-1-bot-report.html"
const PAGE_DATA := ['<script id="data" type="application/json">', "</script>"]
## A round's numbers that the summary gives as quartiles (A SAMPLE); "boss" is the share of its HP taken.
const NUMBERS := ["coins", "gold", "distance", "boss", "time", "paddle", "bricks", "best_combo"]
## The share of the boss's HP a level's median round must take for its phase 2 to start (design.md, "Progression").
const REACHED := 0.25
## Level 1's band of rounds for each phase (design.md, "The pace"); each level after shrinks it by SHRINK, to
## level 10, rounded and never below 1, which gives design.md's table.
const BAND := [[10, 20], [5, 10], [4, 8]]
const SHRINK := 0.77
## 229's pacing table, the 10-level target: level -> rounds of phase 1, 2 and 3, and copies bought a round. The
## report (_page) shows it beside the paths; the flags keep to BAND.
const TABLE := {1: [15, 7, 6, 2], 2: [12, 6, 5, 2.4], 3: [9, 4, 4, 2.9], 4: [7, 3, 3, 3.5], 5: [5, 3, 2, 4], 6: [4, 2, 2, 5],
		7: [3, 2, 1, 6], 8: [2.5, 1, 1, 7], 9: [2, 1, 1, 8.5], 10: [1.5, 1, 1, 10]}
## How far into level N + 1's phase 1 it should overtake level N, as a share of that phase (about halfway).
const OVERTAKE := [0.25, 0.75]
## The most copies the best-value path measures a round in each wallet (THE PATHS).
const PROBES := 5
## A path's band, in rounds of its highest pay so far: the most it saves for a copy beyond what it holds (THE PATHS).
const SAVE := 3
## How much more a copy of its kind scores than another, for save up, <category> first and <proc> first (THE PATHS).
const BIAS := 5.0
## THE SWEEP: the level whose HP and number every pattern takes, and the upgrades left out of its ORDER.
const HELD := 2
const UNSWEPT: Array[StringName] = [&"arena_size", &"brick_density"]
## THE FACTOR: each axis's values (the middle one held while another moves; 299 measures every pattern at one
## setting, 33% being the lowest density every pattern lays), the refits its noise comes from, and the report page.
const FACTOR_AXES := {"rows": [40], "density": [33], "speed": [60]}
const BOOTSTRAP := 200
const FACTOR_PAGE := "res://plan/mockups-ball/r/299-1-upgrade-factor.html"
## The key nodes in 230's key order, one a level's first clear (upgrades.md, "Keys"): every path takes its keys in
## it, but a proc personality, which takes its own first (_procs). ponytail: one order, as 230's web gates the keys
## roughly in it; a key order of their own per path (once every order, 24 of 4 keys) is 9! paths at 9 keys.
const KEY_ORDER: Array[StringName] = [&"chain_lightning", &"arena_size", &"splitter_chance", &"damage_2", &"explosion",
		&"damage_3", &"shove", &"brick_density", &"paddle_size_2"]
## The procs' personalities (bot procs): a name -> its glyph (UpgradeIcon.ICON, so its upgrades) and its damage
## source (Tally.damage).
const PROCS := {"explosion": [&"blast", "explosion"], "chain lightning": [&"zap", "lightning"],
		"frag": [&"frag", "frag"], "burn": [&"burn", "burn"]}

var _sources: Array = Round.SOURCES.values() + Round.EXTRAS  # what a round's damage is tallied under (Tally.damage)
var _args := {"mode": "sample", "level": "all", "ranks": "fresh", "base": "0"}
var _boards := {}  # level -> Board, read once
var _aims := {}  # level -> its LevelData.aims as cell centres, for Player
var _rounds := {}  # the paths' rounds: "level ranks seed" -> its round (_play), each played once (_run)
var _up := {}  # upgrade id -> the id of the node it hangs off on the way from the seed, &"" for the seed (_tree)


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

	## target(), but the paddle keeps still until the opening volley is out, as each of its balls leaves from where
	## the first did (Round.launch): a clip's volley leaves the paddle. The balance bot chases at once (target()).
	func steady(round: Round) -> float:
		var aim := target(round)  # every step all the same: it remembers what each step showed
		var out := round.clock >= int(round.stats.multiball) * round.stats.multiball_gap
		return aim if out and not round.held else round.paddle.y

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


## One upgrade path (THE PATHS, at the top): its strategy, its save and what it has recorded.
class Path:
	var name: String
	var strategy: String  ## its name without the key order
	var pick: String  ## cheapest, value, save, category or proc
	var categories: Array  ## for category: the Upgrade.Category values it buys first
	var ids := []  ## for proc: the ids of its proc's upgrades, any copy of which it buys first
	var gates := []  ## for proc: the ids of the nodes on the way to them, whose first copy it buys first
	var keys: Array  ## the key upgrades' ids, in the order it takes them
	var ranks: Dictionary[StringName, int] = {}
	var coins := 0
	var gold := 0
	var unlocked := 1
	var level := 1  ## the level it played last
	var pay := [0, 0]  ## what the last round paid: coins, gold
	var best := [0, 0]  ## the most a round has paid, coins and gold apart: its band (THE PATHS)
	var probes := {}  ## best value: upgrade id -> the coins a round one more copy adds, this round
	var phases := {1: [1, null, null, null]}  ## level -> the rounds its phase 1, 2 and 3 start and it is overtaken
	var rounds := []
	var changes := []

	func _init(p_name: String, p_pick: String, p_keys: Array, p_categories := []) -> void:
		name = p_name
		strategy = p_name
		pick = p_pick
		keys = p_keys
		categories = p_categories

	## Its ranks as _stats reads them, with one more copy of `plus` if given.
	func ranks_arg(plus: StringName = &"") -> String:
		var parts := ranks.keys().map(func(id: StringName) -> String: return "%s:%d" % [id, ranks[id]])
		parts.sort()  # the same ranks give the same string, in whatever order bought (_run shares rounds by it)
		if plus:
			parts.append("%s:%d" % [plus, ranks.get(plus, 0) + 1])
		return ",".join(parts)

	## The levels unlocked, not past the last, not overtaken.
	func live() -> Array:
		return phases.keys().filter(func(l: int) -> bool: return phases[l][3] == null)

	## The levels it samples each round: the live ones, and the last one overtaken, to fall back on when the round
	## after the overtake pays less than it would (a phase 1 where the field swamps the paddle, 296).
	func sampled() -> Array:
		var gone := phases.keys().filter(func(l: int) -> bool: return phases[l][3] != null)
		return live() + ([gone.max()] if gone else [])

	## Done once the last level is cleared and every level before it overtaken.
	func done() -> bool:
		return unlocked > Levels.count() and live().size() <= 1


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
			result = {"samples": _levels().map(func(level: int) -> Dictionary: return _sample(level, int(_args.get("seeds", "20")), _args.ranks))}
		"paths":
			result = _paths(_strategies())
		"sweep":
			result = {"sweeps": _levels().map(func(level: int) -> Dictionary: return _sweep(level, int(_args.get("steps", "11")), int(_args.get("seeds", "20"))))}
		"factor":
			result = _factor(int(_args.get("steps", "11")), int(_args.get("seeds", "30")))
		"procs":
			result = _paths(_procs())
			_compare(result.paths)
		"presets":
			result = _paths(_strategies() + _procs())
			_presets(result.paths)
		"worker":  # one share of a batch (_batch): the rounds of the units in `jobs`, to `file`
			var f := FileAccess.open(_args.file, FileAccess.WRITE)
			f.store_string(JSON.stringify(_units(JSON.parse_string(FileAccess.get_file_as_string(_args.jobs)))))
			f.close()
			get_tree().quit()
			return
		"page":
			_page()
			get_tree().quit()
			return
		"check":
			result = _check()
		"trace":
			var level: int = _levels()[0]
			result = _play(level, _stats(level, _args.ranks), int(_args.get("seed", "1")), true)
		_:
			push_error("unknown mode %s: sample, sweep, factor, paths, procs, presets, page, check or trace" % _args.mode)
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
	if _args.level == "all":
		return range(1, Levels.count() + 1)
	return [int(_args.level) if _args.level.is_valid_int() else Levels.count() + 1]  # a name: a pattern not in the list (Levels.read_named)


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
			var rows := int(_args.get("rows", "0"))
			var density := float(_args.get("density", "0"))
			var speed := float(_args.get("speed", "0"))
			var data := Levels.read(level, rows, density, speed) if level <= Levels.count() else Levels.read_named(_args.level, rows, density, speed)
			if _args.has("hp"):  # every pattern at one level's HP and pay a brick (THE SWEEP)
				var held := Levels.read(int(_args.hp)).board
				data.board.front_hp = held.front_hp
				data.board.back_hp = held.back_hp
				data.board.boss_hp = held.boss_hp
				data.board.level = held.level
			_boards[level] = data.board
			var aims: Array[Vector2] = []
			for cell in data.aims:
				aims.append((Vector2(cell) + Vector2(0.5, 0.5)) * Board.BRICK)
			_aims[level] = aims
	return _boards[level]


## The stats a round of `level` is played with: `ranks`, read as the ranks argument is (or the phase table's at the
## `phase` argument, then `ranks` on top), the paddle's speed at the player's share of it (Player.PADDLE). Sets Progress.ranks; does not save.
func _stats(level: int, ranks: String) -> Balance:
	Progress.reset()
	if _args.has("phase"):
		Progress.unlocked = level
		HubWeb.own_named(Phases.owned(level, int(_args.phase), _args.get("strategy", ""), _args.get("keys", "")))
	for part in ranks.split(",", false):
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


## Plays each unit, [level, ranks, seed] (ranks as _stats reads them), in this process: their rounds, in order.
func _units(units: Array) -> Array:
	var out := []
	var key := ""
	var stats: Balance
	for u: Array in units:
		var k := "%d %s" % [u[0], u[1]]
		if k != key:  # a batch's units come in runs of the same upgrades
			key = k
			stats = _stats(int(u[0]), u[1])
		out.append(_play(int(u[0]), stats, int(u[2])))
	return out


## The rounds of `units` (_units), split over `workers` Godot processes: worker k plays every unit whose index is k
## modulo the count, so long rounds spread, as a `worker` run writing tests/out/bot/<out>/<k>.json. Joined back in
## the units' order, so the result does not depend on the count.
func _batch(units: Array) -> Array:
	var workers := clampi(int(_args.workers), 1, units.size())
	if workers <= 1:
		return _units(units)
	var dir := ProjectSettings.globalize_path(OUT.path_join(_args.out))
	DirAccess.make_dir_recursive_absolute(dir)
	var files := []
	var pids := []
	for k in workers:
		files.append(dir.path_join("%d.json" % k))
		DirAccess.remove_absolute(files[k])
		var jobs := FileAccess.open(dir.path_join("%d-jobs.json" % k), FileAccess.WRITE)
		jobs.store_string(JSON.stringify(range(k, units.size(), workers).map(func(i: int) -> Array: return units[i])))
		jobs.close()
		var args := ["--headless", "--quiet", "--path", ProjectSettings.globalize_path("res://"), "res://tests/balance.tscn", "--"]
		for key: String in _args:
			if key not in ["mode", "workers", "out"]:
				args.append("%s=%s" % [key, _args[key]])
		args.append_array(["worker", "jobs=" + dir.path_join("%d-jobs.json" % k), "file=" + files[k]])
		pids.append(OS.create_process(OS.get_executable_path(), args))
	while pids.any(func(pid: int) -> bool: return OS.is_process_running(pid)):
		OS.delay_msec(20)
	var shares := []
	for file: String in files:
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
		if not got is Array:
			push_error("the bot's worker wrote nothing to %s" % file)
			got = []
		shares.append(got)
	var out := []
	for i in units.size():
		var share: Array = shares[i % workers]
		if i / workers < share.size():
			out.append(share[i / workers])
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
		round.brick_broken.connect(func(b: Brick, _c: Round.Cause, _d: Vector2, paid: int) -> void: say.call("broke %s +%d" % [b.at, paid], null))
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
	return {"seed": seed, "coins": round.coins, "gold": round.tally.gold, "distance": minf(came / way, 1.0) if way > 0.0 else 0.0,
			"boss": 1.0 if round.tally.cleared else 1.0 - float(round.boss.hp) / round.boss.max_hp if round.boss else 0.0,
			"killed": round.tally.cleared,
			"time": steps[0] * STEP, "damage": round.tally.damage, "boss_damage": round.tally.boss_damage, "paddle": paddle.length / stats.paddle_size,
			"end": String(Round.End.find_key(round.reason)).to_lower() if round.over else "stopped",
			"bricks": round.tally.broken, "best_combo": round.tally.best_combo, "lost": lost[0], "hopeless": lost[1]}


## A SAMPLE (at the top): `seeds` rounds of `level`, split over `workers` Godot processes (_batch). Prints the
## summary and returns {level, upgrades, seeds, summary, rounds}.
func _sample(level: int, seeds: int, ranks: String) -> Dictionary:
	var first := int(_args.base) + 1
	var rounds := _batch(range(first, first + seeds).map(func(s: int) -> Array: return [level, ranks, s]))
	var upgrades: String = ("phase %s, " % _args.phase if _args.has("phase") else "") + ranks
	var summary := _summary(rounds)
	print("\nlevel %d, %s, %d seeds from %d, %d workers" % [level, upgrades, seeds, first, clampi(int(_args.workers), 1, seeds)])
	var row := func(label: String, cells: Array) -> void: print("%-16s %s" % [label, " ".join(cells.map(func(c) -> String:
			return "%-8s" % (c if c is String else _num(c))))])
	row.call("", summary.coins.keys())
	for key: String in NUMBERS:
		row.call(key, summary[key].values())
	for source in summary.damage:
		row.call("damage %s" % source, summary.damage[source].values())
	print("boss reached %s, killed %s; ends %s; %d balls lost, %d hopeless" % [_pct(summary.reached),
			_pct(summary.killed), summary.ends, summary.lost, summary.hopeless])
	return {"level": level, "upgrades": upgrades, "seeds": seeds, "summary": summary, "rounds": rounds}


## A sample's summary (A SAMPLE, at the top): each number as _quartiles, the damage per source that any round dealt,
## the shares of rounds that took REACHED of the boss's HP and that killed it, the count of each end, the balls
## lost and hopeless.
func _summary(rounds: Array) -> Dictionary:
	var out := {"damage": {}, "ends": {}, "lost": 0, "hopeless": 0}
	for key: String in NUMBERS:
		out[key] = _quartiles(rounds.map(func(r: Dictionary) -> float: return r[key]))
	for source in _sources:
		if rounds.any(func(r: Dictionary) -> bool: return r.damage.has(source)):
			out.damage[source] = _quartiles(rounds.map(func(r: Dictionary) -> float: return r.damage.get(source, 0.0)))
	out.reached = rounds.filter(func(r: Dictionary) -> bool: return r.boss >= REACHED).size() / float(rounds.size())
	out.killed = rounds.filter(func(r: Dictionary) -> bool: return r.killed).size() / float(rounds.size())
	for r: Dictionary in rounds:
		out.ends[r.end] = out.ends.get(r.end, 0) + 1
		out.lost += r.lost
		out.hopeless += r.hopeless
	return out


## THE SWEEP (at the top): `level` at `steps` sets of upgrades rising along ORDER, `seeds` rounds each, all in one batch
## over the workers. Prints a line a set and returns {level, hp, rows, density, speed, steps}.
func _sweep(level: int, steps: int, seeds: int) -> Dictionary:
	_args.get_or_add("hp", str(HELD))
	var ids := Progress.web_nodes()
	var order: Array = Phases.path(_args.get("strategy", ""), _args.get("keys", "")).bought.filter(func(n: String) -> bool:
			return ids[StringName(n)] not in UNSWEPT)
	var first := int(_args.base) + 1
	var sets := []
	var units := []
	for i in steps:
		var copies := roundi(i * order.size() / float(maxi(steps - 1, 1)))
		HubWeb.own_named(order.slice(0, copies))
		var spent := [0, 0]
		var parts := []
		for id: StringName in Progress.ranks:
			var u := Progress.upgrade(id)
			for r in Progress.ranks[id]:
				spent[int(u.in_gold)] += u.cost(r)
			parts.append("%s:%d" % [id, Progress.ranks[id]])
		var ranks := ",".join(parts) if parts else "fresh"
		sets.append({"copies": copies, "coins_spent": spent[0], "gold_spent": spent[1], "ranks": ranks})
		units.append_array(range(first, first + seeds).map(func(s: int) -> Array: return [level, ranks, s]))
	var got := _batch(units)
	var name: Variant = level if level <= Levels.count() else _args.level  # a name: a pattern not in the list
	print("\nsweep of level %s at level %s's HP, rows %s, density %s, speed %s: %d seeds a set from %d" % [name,
			_args.hp, _args.get("rows", "own"), _args.get("density", "own"), _args.get("speed", "own"), seeds, first])
	print("%-7s %-9s %-7s %-8s %-8s %-8s %-8s %-8s %s" % ["copies", "spent", "gold", "min", "p25", "median", "p75", "max", "killed"])
	for i in steps:
		var rounds := got.slice(i * seeds, (i + 1) * seeds)
		var set: Dictionary = sets[i]
		set.coins = rounds.map(func(r: Dictionary) -> int: return r.coins)
		set.summary = _summary(rounds)
		var c: Dictionary = set.summary.coins
		print("%-7d %-9d %-7d %-8s %-8s %-8s %-8s %-8s %s" % [set.copies, set.coins_spent, set.gold_spent, _num(c.min), _num(c.p25),
				_num(c.median), _num(c.p75), _num(c.max), _pct(set.summary.killed)])
	return {"level": name, "hp": int(_args.hp), "rows": int(_args.get("rows", "0")),
			"density": float(_args.get("density", "0")), "speed": float(_args.get("speed", "0")), "steps": sets}


## THE FACTOR (at the top): every pattern swept at every setting, each sweep with its factor; writes FACTOR_PAGE.
func _factor(steps: int, seeds: int) -> Dictionary:
	var names := [_args.level]
	if _args.level == "all":
		names.clear()
		for file in DirAccess.get_files_at(Levels.DIR):
			if file.ends_with(".tscn"):
				var layer: TileMapLayer = load(Levels.DIR.path_join(file)).instantiate()
				if not layer.pattern:  # a place plays a pattern another scene holds
					names.append(file.get_basename())
				layer.free()
	var axes := {}
	for axis: String in FACTOR_AXES:
		axes[axis] = Array(_args[axis].split(",")).map(func(v: String) -> int: return int(v)) if _args.has(axis) else FACTOR_AXES[axis]
	var middle := {}
	for axis: String in axes:
		middle[axis] = axes[axis][axes[axis].size() / 2]
	var settings := [middle]
	for axis: String in axes:
		for v: int in axes[axis]:
			if v != middle[axis]:
				var s: Dictionary = middle.duplicate()
				s[axis] = v
				settings.append(s)
	var sweeps := []
	for name: String in names:
		for s: Dictionary in settings:
			_args.level = name
			for axis: String in s:
				_args[axis] = str(s[axis])
			_boards.clear()
			_aims.clear()
			var sweep := _sweep(_levels()[0], steps, seeds)
			sweep.level = name
			sweep.title = (Levels.read(int(name)) if name.is_valid_int() else Levels.read_named(name)).title
			sweep.merge(_fit(sweep.steps))
			print("factor %s" % ("%.2f ± %.2f (r2 %.2f)" % [sweep.factor, sweep.noise, sweep.r2] if sweep.factor != null else "none"))
			sweeps.append(sweep)
	print("\n%-12s %s" % ["pattern", " ".join(settings.map(func(s: Dictionary) -> String: return "%11s" % ("%d/%d/%d" % [s.rows, s.density, s.speed])))])
	for name: String in names:
		var mine := sweeps.filter(func(w: Dictionary) -> bool: return w.level == name)
		print("%-12s %s" % [mine[0].title, " ".join(mine.map(func(w: Dictionary) -> String:
				return "%11s" % ("%.2f±%.2f" % [w.factor, w.noise] if w.factor != null else "-")))])
	var data := {"sweeps": sweeps, "axes": axes, "middle": middle, "steps": steps, "seeds": seeds, "hp": int(_args.hp)}
	var page := data.duplicate()  # the page gets each set's spend and score quartiles, not every round
	page.sweeps = sweeps.map(func(w: Dictionary) -> Dictionary:
			var out := w.duplicate()
			out.steps = w.steps.map(func(s: Dictionary) -> Dictionary:
					var c: Dictionary = s.summary.coins
					return {"copies": s.copies, "spent": s.coins_spent, "p25": c.p25, "median": c.median, "p75": c.p75,
							"killed": s.summary.killed})
			return out)
	var html := FileAccess.get_file_as_string(FACTOR_PAGE)
	var a := html.find(PAGE_DATA[0]) + PAGE_DATA[0].length()
	html = html.substr(0, a) + JSON.stringify(page) + html.substr(html.find(PAGE_DATA[1], a))
	FileAccess.open(FACTOR_PAGE, FileAccess.WRITE).store_string(html)
	print("report: %s" % ProjectSettings.globalize_path(FACTOR_PAGE))
	return data


## A sweep's factor and its noise (THE FACTOR).
func _fit(sets: Array) -> Dictionary:
	var spent := sets.map(func(s: Dictionary) -> int: return s.coins_spent)
	var out := _line(spent, sets.map(func(s: Dictionary) -> float: return s.summary.coins.median))
	out.noise = null
	if out.factor == null:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var got := []
	for _b in BOOTSTRAP:
		var medians := sets.map(func(s: Dictionary) -> float:
				return _quartiles(s.coins.map(func(_c: int) -> float: return s.coins[rng.randi() % s.coins.size()])).median)
		var f: Variant = _line(spent, medians).factor
		if f != null:
			got.append(f)
	var m: float = got.reduce(func(sum: float, f: float) -> float: return sum + f, 0.0) / got.size()
	out.noise = sqrt(got.reduce(func(sum: float, f: float) -> float: return sum + (f - m) ** 2, 0.0) / got.size())
	return out


## The least-squares slope of ln(median) on ln(spent) over the sets with both above 0, up to the highest median,
## with r2 and intercept; null with fewer than 3 such sets.
func _line(spent: Array, medians: Array) -> Dictionary:
	var top := 0
	for i in medians.size():
		if medians[i] > medians[top]:
			top = i
	var pts := range(top + 1).filter(func(i: int) -> bool: return spent[i] > 0 and medians[i] > 0) \
			.map(func(i: int) -> Vector2: return Vector2(log(spent[i]), log(medians[i])))
	if pts.size() < 3:
		return {"factor": null, "r2": null, "intercept": null, "fit": pts.size()}
	var m: Vector2 = pts.reduce(func(sum: Vector2, p: Vector2) -> Vector2: return sum + p, Vector2.ZERO) / pts.size()
	var sxx := 0.0
	var sxy := 0.0
	var syy := 0.0
	for p: Vector2 in pts:
		sxx += (p.x - m.x) ** 2
		sxy += (p.x - m.x) * (p.y - m.y)
		syy += (p.y - m.y) ** 2
	var slope := sxy / sxx
	return {"factor": slope, "r2": sxy * sxy / (sxx * syy) if syy > 0.0 else 1.0, "intercept": m.y - slope * m.x,
			"fit": pts.size()}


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
## - A cheapest-first path's first 3 rounds play level 1, phase 1 from round 1, and buy on round 1; the same path
##   again plays no new round and comes out the same.
## - Each proc personality wants its own upgrades, has gates, and takes its own key node first if it has one.
## - Every path, fresh with a key in hand and just the price of the way, unlocks its first key node through its gates.
## - A sweep holds every pattern at HELD's HP and number, and its last set, the whole ORDER, pays more than a fresh one.
func _check() -> Dictionary:
	const LOST := 0.1
	var out := {}
	var failed := []
	var verdict := func(name: String, ok: bool, line: String) -> void:
		print(line + ("" if ok else "  FAIL"))
		if not ok:
			failed.append(name)
	var stats := _stats(0, "fresh")
	var lost := 0
	for i in 40:
		lost += int(_play(0, stats, i + 1).end == "ball_lost")
	out.lost_rate = lost / 40.0
	verdict.call("player", out.lost_rate <= LOST, "\none ball lost in %s of rounds, at most %s wanted" % [_pct(out.lost_rate), _pct(LOST)])
	stats = _stats(2, "max")
	stats.explosion_chance = 0.2  # explosive bricks are rare (5%), so the damage check does not wait on the rolls for one
	var a := _play(2, stats, 7)
	var b := _play(2, stats, 7)
	out.same_seed_same_line = a == b
	verdict.call("seed", a == b, "same seed, same line: %s" % ("yes" if a == b else "NO"))
	var missing := _sources.filter(func(s: StringName) -> bool: return a.damage.get(s, 0.0) <= 0.0)
	for seed in range(8, 11):  # a quick boss kill can leave a source out of one round: up to 3 more seeds
		if missing.is_empty():
			break
		var r := _play(2, stats, seed)
		missing = missing.filter(func(s: StringName) -> bool: return r.damage.get(s, 0.0) <= 0.0)
	verdict.call("damage", missing.is_empty(), "damage by source, every upgrade owned: %s%s" % [a.damage,
			", none from %s" % ", ".join(missing) if missing else ""])
	_args.workers = "2"
	var json := func(v: Variant) -> String: return JSON.stringify(JSON.parse_string(JSON.stringify(v)))
	out.workers_match = json.call(_sample(1, 4, "fresh").rounds) == json.call(_units(range(1, 5).map(func(s: int) -> Array: return [1, "fresh", s])))
	verdict.call("sampler", out.workers_match, "2 workers, the rounds of one process: %s" % ("yes" if out.workers_match else "NO"))
	var path := Path.new("check", "cheapest", [])
	_run([path], 3, 3)
	var ok: bool = path.rounds.size() == 3 and path.rounds.all(func(r: Dictionary) -> bool: return r.level == 1) \
			and path.phases[1][0] == 1 and not path.rounds[0].bought.is_empty()
	verdict.call("path", ok, "a 3-round path: %s" % ", ".join(path.rounds.map(func(r: Dictionary) -> String:
			return "L%d %d coins, bought %s" % [r.level, r.coins, r.bought])))
	var played := _rounds.size()
	var again := Path.new("check", "cheapest", [])
	_run([again], 3, 3)
	out.reused = _rounds.size() == played and json.call(again.rounds) == json.call(path.rounds)
	verdict.call("reuse", out.reused, "the same path again plays %d new rounds, the same path: %s" % [_rounds.size() - played,
			"yes" if out.reused else "NO"])
	var procs := _procs()
	out.procs = procs.all(func(p: Path) -> bool: return (p.ids.size() >= 3 and not p.gates.is_empty()
			and (p.keys.front() in p.ids or not p.keys.any(func(id: StringName) -> bool: return id in p.ids))
			and p.keys.size() == _key_ids().size()))
	verdict.call("procs", out.procs, "the procs' personalities: %s" % "; ".join(procs.map(func(p: Path) -> String:
			return "%s wants %s, gates %s, keys %s" % [p.name, p.ids, p.gates, p.keys])))
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var stuck := []  # each path, fresh with a key in hand and just the price of its way to its first key node
	for p: Path in _strategies() + procs:
		_use(p)
		Progress.unlocked = 2
		for id: StringName in _way(p.keys.front()) + [p.keys.front()]:
			var u := Progress.upgrade(id)
			if u.in_gold:
				Progress.gold += Progress.cost(u)
			else:
				Progress.coins += Progress.cost(u)
		if p.keys.front() not in _spend(p, web):
			stuck.append(p.name)
	web.free()
	out.gates = stuck.is_empty()
	verdict.call("gates", out.gates, "a key in hand, every path unlocks its first key node: %s" % ("yes" if out.gates else "NO: %s" % ", ".join(stuck)))
	_args.hp = str(HELD)
	_boards.clear()
	var held := Levels.read(HELD).board
	var hp := func(b: Board) -> Array: return [b.front_hp, b.back_hp, b.boss_hp, b.level]
	var sweep := _sweep(1, 2, 2)
	out.sweep = range(1, Levels.count() + 1).all(func(l: int) -> bool: return hp.call(_board(l)) == hp.call(held)) \
			and sweep.steps[0].ranks == "fresh" and sweep.steps[1].summary.coins.median > sweep.steps[0].summary.coins.median
	verdict.call("sweep", out.sweep, "a sweep at level %d's HP: %s" % [HELD, "yes" if out.sweep else "NO"])
	out.failed = failed
	if failed:
		push_error("the bot's check failed: %s" % ", ".join(failed))
	return out


## THE PATHS (at the top): the `paths` whose names hold `strategy`, played side by side, and their summary.
func _paths(paths: Array) -> Dictionary:
	paths = paths.filter(func(p: Path) -> bool: return not _args.has("strategy") or _args.strategy in p.name)
	var cache := ProjectSettings.globalize_path(OUT.path_join("cache"))
	var file := cache.path_join("%s.bin" % _fingerprint())
	DirAccess.make_dir_recursive_absolute(cache)
	if FileAccess.file_exists(file):
		_rounds = FileAccess.open(file, FileAccess.READ).get_var()
	_run(paths, int(_args.get("rounds", "150")), int(_args.get("seeds", "11")))
	for old in DirAccess.get_files_at(cache):  # one made from other files is stale
		DirAccess.remove_absolute(cache.path_join(old))
	FileAccess.open(file, FileAccess.WRITE).store_var(_rounds)
	var out := []
	for p: Path in paths:
		var flags := _flags(p)
		var copies: int = p.rounds.reduce(func(sum: int, r: Dictionary) -> int: return sum + r.bought.size(), 0)
		print("\n%s: %d rounds, %d copies bought, %d flags" % [p.name, p.rounds.size(), copies, flags.size()])
		for level: int in p.phases:
			var b: Array = p.phases[level]
			print("  level %d: phases from rounds %s; %s" % [level, ", ".join(b.map(func(r: Variant) -> String: return "-" if r == null else str(r))),
					", ".join(range(3).map(func(k: int) -> String: return "%d to %d" % _band(level, k)))])
		for f: Dictionary in flags:
			print("  ! round %d: %s" % [f.round, f.text])
		out.append({"name": p.name, "strategy": p.strategy, "keys": p.keys, "rounds": p.rounds, "phases": p.phases, "changes": p.changes, "flags": flags})
	var bands := {}
	for level in range(1, Levels.count() + 1):
		bands[level] = range(3).map(func(k: int) -> Array: return _band(level, k))
	return {"paths": out, "bands": bands, "table": TABLE}


## THE PAGE: the paths' JSON, with the web's nodes (cell, colours) and links, written into PAGE's data block, to
## `to`. The page draws it all in the browser.
func _page() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT.path_join("%s.json" % _args.get("from", "paths"))))
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	data.web = {"nodes": web.nodes().map(func(n: HubNode) -> Dictionary: return {"id": n.upgrade.id, "title": n.upgrade.title,
			"cell": [n.cell.x, n.cell.y], "max": n.upgrade.max_rank, "keyed": n.keyed,
			"lit": Palette.of(n.upgrade.meaning()).to_html(false)}),
			"links": web.links().map(func(l: Array) -> Array: return [l[0].upgrade.id, l[1].upgrade.id])}
	web.free()
	var html := FileAccess.get_file_as_string(PAGE)
	var a := html.find(PAGE_DATA[0]) + PAGE_DATA[0].length()
	html = html.substr(0, a) + JSON.stringify(data) + html.substr(html.find(PAGE_DATA[1], a))
	var to: String = _args.get("to", PAGE)
	FileAccess.open(to, FileAccess.WRITE).store_string(html)
	print("%.0f kB to %s" % [html.length() / 1000.0, ProjectSettings.globalize_path(to)])


## The strategies (THE PATHS): best value, save up, damage and procs first (193), each other category first, and
## cheapest first, each taking the keys in KEY_ORDER.
func _strategies() -> Array:
	var ids := _key_ids()
	var both := [Upgrade.Category.DAMAGE, Upgrade.Category.PROCS]
	var kinds := [["best value", "value", []], ["save up", "save", []], ["damage and procs first", "category", both]]
	for c in Upgrade.Category.size():
		if c not in both:
			kinds.append(["%s first" % Upgrade.Category.keys()[c].to_lower(), "category", [c]])
	kinds.append(["cheapest", "cheapest", []])
	return kinds.map(func(k: Array) -> Path: return Path.new(k[0], k[1], ids, k[2]))


## The key upgrades' ids on the web, in KEY_ORDER.
func _key_ids() -> Array:
	return KEY_ORDER.filter(func(id: StringName) -> bool: return _tree().has(id))


## The web as a tree from the seed (_up): upgrade id -> the id of the node it hangs off, &"" for the seed.
func _tree() -> Dictionary:
	if _up.is_empty():
		var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
		_up[web.seed_node().upgrade.id] = &""
		var queue := [web.seed_node()]
		while queue:
			var n: HubNode = queue.pop_front()
			for m in web.neighbours(n):
				if not _up.has(m.upgrade.id):
					_up[m.upgrade.id] = n.upgrade.id
					queue.append(m)
		web.free()
	return _up


## The ids of the nodes on the web's way from the seed to `id`, nearest first, not `id` itself.
func _way(id: StringName) -> Array:
	var out := []
	var at: StringName = _tree()[id]
	while at != &"":
		out.append(at)
		at = _up[at]
	return out


## A "<proc> first" path for each of PROCS (THE PATHS): its proc's upgrades, its gates (the nodes on the web's way
## from the seed to them) and its key order.
func _procs() -> Array:
	var glyph := func(id: StringName) -> StringName: return UpgradeIcon.ICON.get(id, [&""])[0]
	var procs: Array = PROCS.values().map(func(v: Array) -> StringName: return v[0])
	var out := []
	for name: String in PROCS:
		var mine: Array = _tree().keys().filter(func(id: StringName) -> bool: return glyph.call(id) == PROCS[name][0])
		var gates := []
		for id: StringName in mine:
			for at: StringName in _way(id):
				if at in mine:
					break
				if at not in gates:
					gates.append(at)
		var keys := _key_ids()
		var own := keys.filter(func(id: StringName) -> bool: return glyph.call(id) == PROCS[name][0])
		var p := Path.new("%s first" % name, "proc", own + keys.filter(func(id: StringName) -> bool: return glyph.call(id) not in procs)
				+ keys.filter(func(id: StringName) -> bool: return glyph.call(id) in procs and id not in own))
		var unlock: StringName = mine.filter(func(id: StringName) -> bool: return _up[id] not in mine).front()
		mine.erase(unlock)
		p.ids = [unlock] + mine  # its unlock first
		p.gates = gates
		out.append(p)
	return out


## The proc personalities side by side (bot procs): for each, per level the rounds its phases start (phase 3 is
## the clear), the coins a round it played there (mean) and each proc's share of the damage in those rounds.
func _compare(paths: Array) -> void:
	print("\nTHE PROCS: per level, the rounds phases 1 / 2 / 3 start (3: the clear), coins a round played there, damage")
	for p: Dictionary in paths:
		var copies: int = p.rounds.reduce(func(sum: int, r: Dictionary) -> int: return sum + r.bought.size(), 0)
		var last: Variant = p.phases.get(Levels.count(), [null, null, null])[2]
		print("%s: %s, %d copies, keys %s" % [p.name, "last clear round %d" % last if last != null else "no last clear in %d rounds" % p.rounds.size(),
				copies, " > ".join(p.keys.map(func(id: Variant) -> String: return String(id)))])
		for level: int in p.phases:
			var played: Array = p.rounds.filter(func(r: Dictionary) -> bool: return r.level == level)
			var coins: float = played.reduce(func(sum: float, r: Dictionary) -> float: return sum + r.coins, 0.0) / maxi(played.size(), 1)
			var damage := {}
			for r: Dictionary in played:
				for source in r.damage:
					damage[String(source)] = damage.get(String(source), 0.0) + r.damage[source]
			var total: float = maxf(damage.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0), 1.0)
			var boss := {}
			for r: Dictionary in played:
				for source in r.get("boss_damage", {}):
					boss[String(source)] = boss.get(String(source), 0.0) + r.boss_damage[source]
			var on_boss: float = maxf(boss.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0), 1.0)
			print("  level %d: %s; %s coins a round over %d rounds; %s; of the boss's: %s" % [level,
					" / ".join(p.phases[level].slice(0, 3).map(func(r: Variant) -> String: return "x" if r == null else str(r))),
					_num(coins), played.size(), ", ".join(PROCS.values().map(func(v: Array) -> String:
							return "%s %s" % [v[1], _pct(damage.get(v[1], 0.0) / total)])),
					", ".join(PROCS.values().map(func(v: Array) -> String: return "%s %s" % [v[1], _pct(boss.get(v[1], 0.0) / on_boss)]))])


## THE PRESETS (Phases): from each path, the node names it bought in order and, for each level's three phases and
## then after the last clear, how many of them it owned as that started (before that round's buys; after the last
## clear's), null where it never got there. Written to Phases.FILE, strategy -> key order -> {bought, cuts}.
func _presets(paths: Array) -> void:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var names := {}
	for n in web.nodes():
		names[n.upgrade.id] = String(n.name)
	web.free()
	var table := {}
	for p: Dictionary in paths:
		var bought := []
		var before := [0]  # before[r]: the copies bought by the end of round r
		for r: Dictionary in p.rounds:
			bought.append_array(r.bought.map(func(id: StringName) -> String: return names[id]))
			before.append(bought.size())
		var cuts := []
		for level in range(1, Levels.count() + 1):
			cuts.append(p.phases.get(level, [null, null, null]).slice(0, 3).map(func(r: Variant) -> Variant: return null if r == null else before[r - 1]))
		var last: Variant = p.phases.get(Levels.count(), [null, null, null])[2]  # phase 3 starts on the clearing round
		cuts.append([null if last == null else before[last]])
		table.get_or_add(p.strategy, {})[",".join(p.keys.map(func(id: StringName) -> String: return id))] = {"bought": bought, "cuts": cuts}
	FileAccess.open(Phases.FILE, FileAccess.WRITE).store_string(JSON.stringify(table, "", false))
	print("presets of %d paths to %s" % [paths.size(), ProjectSettings.globalize_path(Phases.FILE)])


## A hash of every file a round is played from: the rules, the numbers, the levels, the player and the project, so
## the paths' rounds kept on disk under it are never reused once any of them changes.
func _fingerprint() -> String:
	var files := ["res://tests/balance.gd", "res://project.godot"]
	var dirs := ["res://src", "res://data", "res://levels"]
	while dirs:
		var dir: String = dirs.pop_back()
		files.append_array(Array(DirAccess.get_files_at(dir)).map(func(f: String) -> String: return dir.path_join(f)))
		dirs.append_array(Array(DirAccess.get_directories_at(dir)).map(func(d: String) -> String: return dir.path_join(d)))
	files.erase(Phases.FILE)  # written from the paths, plays no round
	files.sort()
	var built := str([_args.get("rows"), _args.get("density"), _args.get("speed"), _args.get("hp")])  # the levels as the generator builds them
	return (built + "".join(files.map(func(f: String) -> String: return f + FileAccess.get_md5(f)))).md5_text()


## Plays `paths` side by side, a round at a time, until each is done or `cap` rounds: each round's samples, every
## path's levels and probes, on the same seeds every round, and those not yet in _rounds go in one batch over the
## workers, so each level and set of upgrades is played once and every path that reaches it shares its rounds.
# ponytail: each round's batch boots its workers afresh. Keep them running between rounds (a jobs file a round) if
# the boots come to cost more than the rounds.
func _run(paths: Array, cap: int, seeds: int) -> void:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var started := Time.get_ticks_msec()
	var first := int(_args.base) + 1
	for round in range(1, cap + 1):
		var live := paths.filter(func(p: Path) -> bool: return not p.done())
		if live.is_empty():
			break
		var units := []
		var jobs := []  # [path, level, the upgrade one more copy of which it measures or &"", its rounds' keys]
		var add := func(p: Path, level: int, plus: StringName) -> void:
			var keys := []
			var ranks := p.ranks_arg(plus)
			for s in range(first, first + seeds):
				var unit := [level, ranks, s]
				keys.append("%d %s %d" % unit)
				if not _rounds.has(keys[-1]):
					_rounds[keys[-1]] = null  # queued, so played once
					units.append(unit)
			jobs.append([p, level, plus, keys])
		for p: Path in live:
			for level: int in p.sampled():
				add.call(p, level, &"")
			for id: StringName in _probe_ids(p, web):
				add.call(p, p.level, id)
		var got := _batch(units)
		for i in units.size():
			_rounds["%d %s %d" % units[i]] = got[i]
		var levels := {}  # path -> level -> its rounds
		var probes := {}  # path -> upgrade id -> the rounds with one more copy
		for p: Path in live:
			levels[p] = {}
			probes[p] = {}
		for job: Array in jobs:
			var rounds: Array = job[3].map(func(k: String) -> Dictionary: return _rounds[k])
			if job[2]:
				probes[job[0]][job[2]] = rounds
			else:
				levels[job[0]][job[1]] = rounds
		for p: Path in live:
			_step(p, round, levels[p], probes[p], web)
		print("round %d: %s (%d rounds played, %.0f s)" % [round, ", ".join(live.map(func(p: Path) -> String:
				return "L%d %d" % [p.level, p.coins])), units.size(), (Time.get_ticks_msec() - started) / 1000.0])
	web.free()


## One round of a path (THE PATHS), from its samples: `levels` (level -> its rounds) and `probes` (upgrade id ->
## the rounds with one more copy).
func _step(p: Path, round: int, levels: Dictionary, probes: Dictionary, web: HubWeb) -> void:
	var med := {}
	var mean := {}  # level -> [coins, gold]: a sample's mean pay
	for l: int in levels:
		med[l] = _median(levels[l])
		mean[l] = _mean(levels[l])
		var b: Array = p.phases[l]
		if b[1] == null and med[l].boss >= REACHED:  # a kill takes all of it
			b[1] = round
		if b[2] == null and med[l].killed:
			b[2] = round
	p.probes = {}
	if med.has(p.level):
		for id: StringName in probes:
			p.probes[id] = _mean(probes[id])[0] - mean[p.level][0]
	var top: int = med.keys().max()
	var level: int = top if top == p.unlocked and med[top].killed else med.keys().reduce(func(a: int, b: int) -> int:
			return b if mean[b][0] >= mean[a][0] else a)
	for l: int in med:
		if p.phases[l][3] == null and med.has(l + 1) and med[l + 1].coins > _clear(levels[l]):
			p.phases[l][3] = round
	var r: Dictionary = med[level]
	p.level = level
	p.pay = mean[level]
	p.coins += p.pay[0]
	p.gold += p.pay[1]
	p.best = [maxi(p.best[0], p.pay[0]), maxi(p.best[1], p.pay[1])]
	if r.killed and level == p.unlocked:
		p.unlocked += 1
		if p.unlocked <= Levels.count():
			p.phases[p.unlocked] = [round + 1, null, null, null]
	_use(p)
	for l: int in p.phases:
		for k in 4:
			if p.phases[l][k] == round:
				p.changes.append(_web_now(web).merged({"round": round, "level": l, "what": ["phase 1", "phase 2", "phase 3", "overtaken"][k]}))
	var bought := _spend(p, web)
	var sampled := {}
	for l: int in med:
		sampled[l] = {"coins": med[l].coins, "distance": med[l].distance, "boss": med[l].boss, "killed": med[l].killed}
	p.rounds.append({"round": round, "level": level, "coins": p.pay[0], "gold": p.pay[1], "distance": r.distance,
			"boss": r.boss, "killed": r.killed, "time": r.time, "bricks": r.bricks, "damage": r.damage, "boss_damage": r.boss_damage, "bought": bought,
			"held": {"coins": p.coins, "gold": p.gold, "keys": Progress.keys()}, "levels": sampled})


## A sample's median round: the middle one by coins (the lower of the two middle ones).
func _median(rounds: Array) -> Dictionary:
	var sorted := rounds.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.coins < b.coins)
	return sorted[(sorted.size() - 1) / 2]


## A sample's mean pay: [coins, gold], each rounded down.
func _mean(rounds: Array) -> Array:
	var sum := [0.0, 0.0]
	for r: Dictionary in rounds:
		sum[0] += r.coins
		sum[1] += r.gold
	return [int(sum[0] / rounds.size()), int(sum[1] / rounds.size())]


## What one clear of the level pays: the median coins of its sample's clearing rounds (of all, if none cleared).
func _clear(rounds: Array) -> float:
	var won := rounds.filter(func(r: Dictionary) -> bool: return r.killed)
	return _median(won if won else rounds).coins


## The path's save into Progress, for the web to read.
func _use(p: Path) -> void:
	Progress.reset()
	Progress.ranks = p.ranks.duplicate()
	Progress.coins = p.coins
	Progress.gold = p.gold
	Progress.unlocked = p.unlocked


## The web as Progress has it: the nodes owned (id -> rank), on offer and affordable, and the wallets.
func _web_now(web: HubWeb) -> Dictionary:
	var ids := func(keep: Callable) -> Array: return web.nodes().filter(keep).map(func(n: HubNode) -> StringName: return n.upgrade.id)
	return {"owned": Progress.ranks.duplicate(), "on_offer": ids.call(web.on_offer), "affordable": ids.call(web.buyable),
			"coins": Progress.coins, "gold": Progress.gold, "keys": Progress.keys()}


## The nodes on offer in one wallet (gold or coins) whose next copy costs no key.
func _offer(web: HubWeb, in_gold: bool) -> Array:
	return web.nodes().filter(func(n: HubNode) -> bool: return (web.on_offer(n) and n.upgrade.in_gold == in_gold
			and n.upgrade.key_cost(Progress.rank(n.upgrade)) == 0))


## The ids the best-value path measures this round: in each wallet, the PROBES cheapest copies on offer that it
## could pay for after a round like the last.
func _probe_ids(p: Path, web: HubWeb) -> Array:
	if p.pick != "value":
		return []
	_use(p)
	var out := []
	for in_gold: bool in [false, true]:
		var budget: int = (p.gold if in_gold else p.coins) + p.pay[int(in_gold)]
		var offer := _offer(web, in_gold).filter(func(n: HubNode) -> bool: return Progress.cost(n.upgrade) <= budget)
		offer.sort_custom(func(a: HubNode, b: HubNode) -> bool: return Progress.cost(a.upgrade) < Progress.cost(b.upgrade))
		out.append_array(offer.slice(0, PROBES).map(func(n: HubNode) -> StringName: return n.upgrade.id))
	return out


## Spends the path's save (in Progress, from _use) by its strategy (THE PATHS) and keeps the result. Returns the
## ids bought, one per copy.
func _spend(p: Path, web: HubWeb) -> Array:
	var bought := []
	var more := true
	while more:
		more = false
		var key := _next_key(p)
		if key:
			var n: HubNode = web.nodes().filter(func(m: HubNode) -> bool: return m.upgrade == key).front()
			if web.buyable(n):
				_own(key)
				bought.append(key.id)
				more = true
		for in_gold: bool in [false, true]:
			var want := _want(p, _offer(web, in_gold), in_gold)
			if want and web.buyable(want):
				_own(want.upgrade)
				bought.append(want.upgrade.id)
				p.probes.erase(want.upgrade.id)  # its next copy was not measured
				more = true
	p.ranks = Progress.ranks.duplicate()
	p.coins = Progress.coins
	p.gold = Progress.gold
	return bought


## The path's next key node, in its order, not yet owned; null once it owns them all.
func _next_key(p: Path) -> Upgrade:
	for id: StringName in p.keys:
		if Progress.rank(Progress.upgrade(id)) == 0:
			return Progress.upgrade(id)
	return null


## The node the path goes for among `offer`, the nodes on offer in one wallet (gold or coins), by its strategy (THE
## PATHS); null if none.
func _want(p: Path, offer: Array, in_gold: bool) -> HubNode:
	var cost := func(n: HubNode) -> float: return maxf(Progress.cost(n.upgrade), 1.0)
	var budget: int = (Progress.gold if in_gold else Progress.coins) + SAVE * p.best[int(in_gold)]
	var band := offer.filter(func(n: HubNode) -> bool: return Progress.cost(n.upgrade) <= budget)
	var key := _next_key(p)
	if key and Progress.keys() > 0:  # its keys' gates first
		var way := _way(key.id)
		for n: HubNode in band:
			if n.upgrade.id in way and Progress.rank(n.upgrade) == 0:
				return n
	var kind: Callable  # save up, <category> first, <proc> first: is a copy of its kind
	match p.pick:
		"save":
			kind = func(n: HubNode) -> bool: return Progress.rank(n.upgrade) == 0
		"category":
			kind = func(n: HubNode) -> bool: return n.upgrade.category in p.categories
		"proc":  # its gates only once its unlock is in reach: a key in hand, or (Burn) its price
			var unlock := Progress.upgrade(p.ids.front())
			var gates: bool = Progress.keys() > 0 if unlock.keys > 0 else Progress.cost(unlock) <= budget
			kind = func(n: HubNode) -> bool: return (n.upgrade.id in p.ids
					or gates and n.upgrade.id in p.gates and Progress.rank(n.upgrade) == 0)
		"value":
			var best: HubNode = null
			var top := 0.0
			for n: HubNode in offer:
				var value: float = p.probes.get(n.upgrade.id, 0.0) / cost.call(n)
				if value > top and Progress.can_buy(n.upgrade):
					best = n
					top = value
			if best:
				return best
	# ponytail: a copy's value is taken as 1 / its cost, unmeasured. Probe the band as best value does (PROBES) if
	# the bias should weigh real worth; that samples a few more sets of upgrades a round for every path.
	if band.is_empty():  # nothing in the band: the cheapest
		kind = Callable()
		band = offer
	var score := func(n: HubNode) -> float: return (BIAS if kind.is_valid() and kind.call(n) else 1.0) / cost.call(n)
	return null if band.is_empty() else band.reduce(func(a: HubNode, b: HubNode) -> HubNode:
			return b if score.call(b) > score.call(a) else a)


## Buys the next copy of `u` in Progress, as Progress.buy does, without saving.
func _own(u: Upgrade) -> void:
	if u.in_gold:
		Progress.gold -= Progress.cost(u)
	else:
		Progress.coins -= Progress.cost(u)
	Progress.ranks[u.id] = Progress.rank(u) + 1


## The rounds a phase (k: 0 to 2 for phase 1 to 3) of `level` should last: BAND shrunk by SHRINK a level.
func _band(level: int, k: int) -> Array:
	var shrink := pow(SHRINK, mini(level, 10) - 1)
	return [maxi(1, roundi(BAND[k][0] * shrink)), maxi(1, roundi(BAND[k][1] * shrink))]


## A path's flags, each {kind, round, level, text}, round where it shows:
## - phase: a phase longer than its band (_band), or one that ended shorter; phase 3 of the last level has no end;
## - overtake: level N + 1 overtook N outside OVERTAKE of its phase 1, or not by the end of it;
## - idle: more than 2 rounds in a row that bought nothing;
## - ceiling: an upgrade of more than one copy maxed before the last level is unlocked;
## - round 1: level 1's first round, fresh, broke fewer than one wall's bricks or more than two (a wall is 2
##   columns of bricks, so as many bricks as the board has rows; design.md, "Progression").
func _flags(p: Path) -> Array:
	var out := []
	var flag := func(kind: String, round: int, level: int, text: String) -> void:
		out.append({"kind": kind, "round": round, "level": level, "text": text})
	var end := p.rounds.size() + 1  # a phase still running has lasted to here
	for level: int in p.phases:
		var b: Array = p.phases[level]
		for k in 3:
			if b[k] == null or k == 2 and level == Levels.count():
				continue
			var band := _band(level, k)
			var length: int = (end if b[k + 1] == null else b[k + 1]) - b[k]
			if length > band[1] or b[k + 1] != null and length < band[0]:
				flag.call("phase", b[k], level, "level %d phase %d %s %d rounds, %d to %d wanted" % [level, k + 1,
						"lasted" if b[k + 1] != null else "still on after", length, band[0], band[1]])
		var next: Array = p.phases.get(level + 1, [])
		if next and next[1] != null:
			var at: int = end if b[3] == null else b[3]
			var share := float(at - next[0]) / maxi(next[1] - next[0], 1)
			if b[3] == null or share < OVERTAKE[0] or share > OVERTAKE[1]:
				flag.call("overtake", at, level, "level %d overtook %d %s" % [level + 1, level,
						"not by the end of its phase 1" if b[3] == null else "%d%% into its phase 1" % roundi(share * 100)])
	var idle := 0
	for i in p.rounds.size() + 1:  # past the last, to close a run still going
		if i < p.rounds.size() and p.rounds[i].bought.is_empty():
			idle += 1
			continue
		if idle > 2:
			flag.call("idle", i - idle + 1, p.rounds[i - idle].level, "nothing bought for %d rounds" % idle)
		idle = 0
	var copies := {}
	var last: Variant = p.phases.get(Levels.count(), [null])[0]
	for r: Dictionary in p.rounds:
		for id: StringName in r.bought:
			copies[id] = copies.get(id, 0) + 1
			var u := Progress.upgrade(id)
			if u.max_rank > 1 and copies[id] == u.max_rank and (last == null or r.round < last):
				flag.call("ceiling", r.round, r.level, "%s maxed (%d copies) before level %d" % [id, u.max_rank, Levels.count()])
	if p.rounds and p.rounds[0].level == 1:
		var wall := _board(1).rows
		var bricks: int = p.rounds[0].bricks
		if bricks < wall or bricks > 2 * wall:
			flag.call("round 1", 1, 1, "round 1 broke %d bricks, %d to %d wanted (1 to 2 walls)" % [bricks, wall, 2 * wall])
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.round < b.round)
	return out
