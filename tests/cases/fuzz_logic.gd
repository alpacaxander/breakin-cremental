extends RefCounted
## Round 1 attack on the rules (src/sim/, src/kinds/): everything that counts, every blast and what it sets off.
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
	&"multiball_gap": 0.15, &"drop_speed": 250.0,
	&"explosion_damage": 1.0, &"splitter_spread": 0.0,
}
const PLACEABLES: Array[StringName] = [&"bumper", &"wall", &"block"]
## Kinds.bricks() order, which is the order they are rolled in, and the HP each has (upgrades.md: "A special brick has
## 1 HP, a tough brick 3").
const SPECIALS: Array[StringName] = [&"gold", &"knockback", &"splitter", &"tough"]
const SPECIAL_HP := {&"gold": 1, &"knockback": 1, &"splitter": 1, &"tough": 3}

var t: Node
## Random failures: rule -> the first repro that broke it.
var _broken := {}
var _repro := ""
## How often the random rounds reached each thing they check, so they cannot go quiet unnoticed.
var _seen := {}


## A Round that records every hit_brick and blast call as a tree, so each blast can be checked against the exact
## hits it made. It changes nothing: every call goes straight to Round's own.
class Spy:
	extends Round
	var frames: Array[Dictionary] = []  # the calls running now, outermost first
	var roots: Array[Dictionary] = []  # calls made from outside any other call, in the order they were made
	var boosts := {}  # ball id -> its boost when last seen, kept by the case's signals

	func _init(b: Board, l: Layout, s: Balance, sd: int) -> void:
		exploded.connect(_told)  # methods, not lambdas: a lambda here holds the Spy, which then never frees itself
		super(b, l, s, sd)

	func _told(pos: Vector2, reach: float, cells: Array[Vector2i]) -> void:
		if not frames.is_empty() and frames.back().type == "blast" and not frames.back().has("told"):
			frames.back().told = [pos, reach, cells.duplicate()]

	func _push(rec: Dictionary) -> void:
		if frames.is_empty():
			roots.append(rec)
		else:
			frames.back().children.append(rec)
		frames.append(rec)

	func hit_brick(cell: Vector2i, cause: Round.Cause, dir: Vector2, ball: Ball = null) -> void:
		var b := board.brick(cell)
		var rec := {"type": "hit", "cell": cell, "cause": cause, "dir": dir, "ball": ball, "pre": b.copy() if b else null, "children": []}
		_push(rec)
		super(cell, cause, dir, ball)
		frames.pop_back()

	func blast(cell: Vector2i, reach: float) -> void:
		var area := board.cell_rect(cell).grow(reach)
		var want: Array[Vector2i] = []
		for c: Vector2i in board.bricks:
			if not board.has_cell(c):
				continue  # never one off screen (Board.bricks_in)
			var r := board.cell_rect(c).intersection(area)
			if r.size.x > 0.0 and r.size.y > 0.0:
				want.append(c)
		want.sort()  # by column, then by row
		var rec := {"type": "blast", "cell": cell, "reach": reach, "area": area, "want": want, "children": []}
		_push(rec)
		super(cell, reach)
		frames.pop_back()


func run(p_t: Node) -> void:
	t = p_t
	t.wall()
	t.block()
	_blast_reach()
	_chains()
	_boosts()
	_specials()
	_fits()
	_combo()
	_ends()
	# Round 2.
	_r2_end_order()
	_r2_chain_pay()
	_r2_painted()
	_r2_fits_rest()
	# Round 3.
	_r3_combo_window()
	var n := int(OS.get_environment("FUZZ_N")) if OS.get_environment("FUZZ_N") else 24
	var base := int(OS.get_environment("FUZZ_SEED")) if OS.get_environment("FUZZ_SEED") else 1
	for i in n:
		_fuzz_round(base * 100003 + i)
	for i in n * 8:
		_fuzz_fits(base * 7919 + i)
	for i in n / 2:
		_fuzz_tick_rate(base * 3001 + i)
	for rule: String in _broken:
		t.check(false, "%s  [first seen: %s]" % [rule, _broken[rule]])
	var want := ["split", "booster", "CLEARED", "BALL_LOST", "tick", "volley"]
	var reached := want.filter(func(k: String) -> bool: return _seen.get(k, 0) > 0)
	t.check(reached.size() == want.size(), "the random rounds reach splits, Boosters, volleys, and the ends but the line (_ends has it): missing %s" % [want.filter(func(k: String) -> bool: return not reached.has(k))])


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


func _item(kind: StringName, at: Variant, rot := 0.0) -> Layout.Item:
	var item := Layout.Item.new()
	item.kind = Kinds.of(kind)
	if at is Vector2i:
		item.cell = at
	else:
		item.pos = at
	item.rot = rot
	return item


func _layout(items: Array) -> Layout:
	var layout := Layout.new()
	for item: Layout.Item in items:
		layout.add(item)
	return layout


func _run(round: Round, seconds: float, dt := TICK) -> void:
	for i in roundi(seconds / dt):
		round.step(dt, round.paddle.y)


## A random-run rule that broke. Reported once, at the end, with the first repro.
func _fail(ok: bool, rule: String, detail := "") -> void:
	if not ok and not _broken.has(rule):
		_broken[rule] = _repro + ("; " + detail if detail else "")


func _angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(absf(dir.y), absf(dir.x)))


## The docs' minimum angles for a throw (physics.md): legal directions are kept; others are turned to the nearest
## legal angle on the same side. Returns true if `got` is what a throw along `away` should give.
func _thrown_ok(away: Vector2, got: Vector2, stats: Balance) -> bool:
	var a := _angle(away)
	var lo := stats.min_angle_horizontal
	var hi := 90.0 - stats.min_angle_vertical
	if a > lo + 0.01 and a < hi - 0.01:
		return got.is_equal_approx(away.normalized())
	var g := _angle(got)
	if g < lo - 0.01 or g > hi + 0.01 or absf(g - clampf(a, lo, hi)) > 0.01:
		return false
	return (away.x == 0.0 or signf(got.x) == signf(away.x)) and (away.y == 0.0 or signf(got.y) == signf(away.y))


# --- explosions: reach at every rank, on every side, at the board's edges ---------------------------------------

func _blast_reach() -> void:
	for rows: int in [14, 16, 18]:
		var cols := Board.new(rows).cols
		var bricks := {}
		for column in cols:
			for row in rows / 2:
				bricks[Vector2i(column, row)] = SOLID
		var round := Round.new(_board(bricks, rows), null, _stats(), 1)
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
					var on_hit := func(c: Vector2i, _hp: int, cause: Round.Cause) -> void:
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


# --- chains: what a blast breaks goes off later -----------------------------------------------------------------

## redesign.md, "Chains": a special brick goes off however it broke, and one a blast broke goes off CHAIN_DELAY
## later. A blast over every kind of brick: it goes off once and hits each brick it reaches once, the knockback
## bricks and Splitters it breaks are lit and nothing has gone off yet, then each Splitter lets a ball out once as
## its fuse goes off.
func _chains() -> void:
	var bricks := {FAR: SOLID}
	for x in range(26, 35):
		for y in range(2, 6):
			bricks[Vector2i(x, y)] = 1
	var board := _board(bricks)
	var kinds: Array[StringName] = [&"splitter", &"gold", &"knockback", &""]
	for c: Vector2i in bricks:
		board.bricks[c].kind = kinds[(c.x + c.y) % kinds.size()]  # every kind in every row and column; FAR stays plain
	var spy := Spy.new(board, null, _stats(), 1)
	spy.balls[0].put(Vector2(580, 350), Vector2(0.6, 0.8))  # on no brick
	var told := [0, 0]
	spy.exploded.connect(func(_p: Vector2, _r: float, _c: Array[Vector2i]) -> void: told[0] += 1)
	spy.ball_added.connect(func(_b: Ball) -> void: told[1] += 1)
	_repro = "a blast over every kind of brick (_chains)"
	spy.hit_brick(Vector2i(30, 3), Round.Cause.BALL, Vector2.RIGHT)  # a gold brick
	spy.blast(Vector2i(30, 3), 128.0)
	_check_tree(spy)
	var splits: int = spy.tally.broken.get(&"splitter", 0)
	var lit: bool = spy.fuses.size() == splits + int(spy.tally.broken.get(&"knockback", 0)) and told[1] == 0
	_run(spy, Round.CHAIN_DELAY + TICK)
	t.check(lit and spy.fuses.is_empty() and told == [1, splits] and splits > 1,
			"a blast over Splitters, gold and knockback bricks goes off once: the Splitters and knockback bricks it breaks are lit, and each Splitter lets a ball out once CHAIN_DELAY later (%s)" % [told])


## Checks a Spy's call tree against the docs: what each blast hits, and that nothing a hit sets off hits a brick at
## once (Round, CHAINS: what a blast breaks goes off later).
func _check_tree(spy: Spy) -> void:
	var stack := spy.roots.duplicate()
	while not stack.is_empty():
		var rec: Dictionary = stack.pop_back()
		stack.append_array(rec.children)
		match rec.type:
			"blast":
				_check_blast(spy, rec)
			_:
				_fail(rec.children.is_empty(), "a hit sets off nothing that hits a brick at once: what a blast breaks goes off later (Round, CHAINS)")


func _check_blast(spy: Spy, rec: Dictionary) -> void:
	_seen.blast = _seen.get("blast", 0) + 1
	var hit_cells: Array[Vector2i] = []
	var ok := true
	for child: Dictionary in rec.children:
		ok = ok and child.type == "hit" and child.cause == Round.Cause.BLAST
		hit_cells.append(child.cell)
	var want: Array[Vector2i] = []
	for c: Vector2i in rec.want:
		for i in int(spy.stats.explosion_damage):
			want.append(c)
	_fail(ok and hit_cells == want, "a blast hits every brick whose cell overlaps the blast's rectangle, the hit brick too if it stands, explosion_damage times each, by column then row, and nothing else (upgrades.md, Round.blast)")
	var told: Array = rec.get("told", [])
	_fail(told.size() == 3 and told[0] == spy.board.cell_rect(rec.cell).get_center() and told[1] == rec.reach and told[2] == rec.want,
			"exploded carries the brick's centre, the reach and every brick cell about to be hit (Round.exploded)")


# --- boosts ----------------------------------------------------------------------------------------------------

func _boosts() -> void:
	var board := _board({FAR: SOLID})
	var stats := _sealed(board)
	# A ball that touches the paddle loses its boost.
	var round := Round.new(board, null, stats, 1)
	var ball := round.balls[0]
	round.set_boost(ball, 2.0)
	_run(round, 0.2)
	t.check(ball.boost == 1.0 and ball.dir.x > 0.0, "a boosted ball drops back to base speed when it touches the paddle (physics.md)")
	# ...but keeps what a Booster gave it.
	round = Round.new(board, null, stats, 1)
	ball = round.balls[0]
	Kinds.of(&"booster").on_ball_hit(round, ball, null)
	var given := ball.boost
	round.set_boost(ball, 2.0)
	_run(round, 0.2)
	t.check(given > 1.0 and ball.boost == given and ball.dir.x > 0.0, "the paddle leaves a Booster's boost (%s -> %s)" % [given, ball.boost])


# --- special bricks --------------------------------------------------------------------------------------------

func _specials() -> void:
	var level := Levels.read(1)
	t.check(level != null and level.board.bricks.size() == 36, "level 1 reads as 36 bricks")
	if level == null:
		return
	var board := level.board
	var counts := {}
	for ranks: Array in [[1, 0, 0, 0], [3, 3, 2, 1], [0, 2, 1, 3], [10, 10, 10, 10], [20, 0, 1, 0], [0, 21, 0, 9]]:
		var ranked := {&"block_count": 2}
		for k in SPECIALS.size():
			ranked[StringName(String(SPECIALS[k]) + "_count")] = ranks[k]
		var stats := _stats(ranked)
		var layout := _layout([_item(&"block", Vector2i(34, 2)), _item(&"block", Vector2i(50, 5))])
		var seen := {}
		for sd in 40:
			var round := Round.new(board, layout if sd % 2 else null, stats, sd)
			counts = {}
			for k in SPECIALS:
				counts[k] = 0
			var bad := false
			for c: Vector2i in round.board.bricks:
				var b := round.board.brick(c)
				if b.placed:
					bad = bad or b.kind != &"block"
				elif b.kind != &"" and b != round.boss:
					counts[b.kind] += 1
					bad = bad or b.hp != SPECIAL_HP[b.kind] or (board.brick(c) != null and board.brick(c).kind != &"")
			for k: StringName in round.ahead.values():
				counts[k] += 1
			var want := {}  # level 1 holds more standard bricks, phase 2 included, than any of these ranks add up to
			for k in SPECIALS.size():
				want[SPECIALS[k]] = ranks[k]
			t.check(not bad and counts == want, "counts %s replace exactly that many standard bricks of each kind across the whole level, each with its kind's HP, never a placed brick (seed %d): got %s" % [ranks, sd, counts])
			var picks := []
			for c: Vector2i in round.board.bricks:
				if round.board.brick(c).kind != &"" and not round.board.brick(c).placed:
					picks.append([c, round.board.brick(c).kind])
			picks.sort()
			seen[str(picks) + str(round.ahead)] = true
			var again := Round.new(board, null if sd % 2 else layout, stats, sd)
			var picks2 := []
			for c: Vector2i in again.board.bricks:
				if again.board.brick(c).kind != &"" and not again.board.brick(c).placed:
					picks2.append([c, again.board.brick(c).kind])
			picks2.sort()
			t.check(picks == picks2 and round.ahead == again.ahead, "the same seed gives the same special bricks, with or without a layout (Round, Building 2)")
		if ranks.max() > 0 and ranks.reduce(func(a: int, b: int) -> int: return a + b) < board.bricks.size():
			t.check(seen.size() > 15,"different seeds give different special bricks (ranks %s: %d different rolls in 40 seeds)" % [ranks, seen.size()])


# --- Layout.fits ------------------------------------------------------------------------------------------------

func _fits() -> void:
	var board := _board({Vector2i(30, 3): 1, Vector2i(31, 3): 2, Vector2i(0, 0): 1, Vector2i(63, 7): 1})
	var stats := _stats({&"bumper_count": 3, &"wall_count": 2, &"block_count": 2})
	var empty := Layout.new()
	var rest := Round.ball_start(board, stats)
	var cases := [
		# [layout, item, should fit, why]
		[empty, _item(&"bumper", Vector2(300, 100)), true, "a Bumper in open grid"],
		[empty, _item(&"bumper", Vector2(488, 224)), false, "a Bumper on a brick"],
		[empty, _item(&"bumper", Vector2(8, 32)), false, "a Bumper on a brick at the grid's corner"],
		[empty, _item(&"bumper", Vector2(-30, 256)), false, "a Bumper in the paddle lane"],
		[empty, _item(&"wall", Vector2(4, 300)), false, "a wall reaching into the paddle lane"],
		[empty, _item(&"wall", Vector2(5, 400)), true, "a wall touching the lane's edge"],
		[empty, _item(&"bumper", rest), false, "a Bumper on the ball at rest"],
		[empty, _item(&"wall", Vector2(5, 300)), false, "a wall between the ball at rest and the paddle"],
		[empty, _item(&"block", Vector2i(0, 3)), false, "a placed block between the ball at rest and the paddle"],
		[empty, _item(&"wall", rest + Vector2(10, 0)), false, "a wall over the ball at rest"],
		[empty, _item(&"wall", Vector2(1100, 300)), false, "a wall off the board"],
		[empty, _item(&"wall", Vector2(500, -10)), false, "a wall over the top wall"],
		[empty, _item(&"wall", Vector2(500, 515)), false, "a wall over the bottom wall"],
		[empty, _item(&"wall", Vector2(1020, 300)), false, "a wall through the back wall"],
		[empty, _item(&"wall", Vector2(500, 40)), false, "a wall through the top wall"],
		[empty, _item(&"wall", Vector2(500, 40), 90.0), true, "a wall turned flat near the top wall"],
		[_layout([_item(&"bumper", Vector2(300, 100))]), _item(&"bumper", Vector2(300, 100)), false, "two Bumpers on one spot"],
		[_layout([_item(&"wall", Vector2(300, 100))]), _item(&"bumper", Vector2(300, 100)), false, "a Bumper on a wall"],
		[_layout([_item(&"wall", Vector2(300, 100))]), _item(&"wall", Vector2(300, 100), 90.0), false, "two walls crossed"],
		[_layout([_item(&"bumper", Vector2(300, 100)), _item(&"bumper", Vector2(400, 100)), _item(&"bumper", Vector2(500, 100))]), _item(&"bumper", Vector2(700, 100)), false, "a fourth Bumper over a count of 3"],
		[empty, _item(&"block", Vector2i(10, 2)), true, "a placed block on an empty cell"],
		[empty, _item(&"block", Vector2i(30, 3)), false, "a placed block on a brick"],
		[empty, _item(&"block", Vector2i(64, 0)), false, "a placed block off the back of the board"],
		[empty, _item(&"block", Vector2i(10, 8)), false, "a placed block off the bottom of the board"],
		[empty, _item(&"block", Vector2i(-1, 3)), false, "a placed block in the paddle lane"],
		[empty, _item(&"block", Vector2i(2, 4)), false, "a placed block on the ball at rest"],
		[_layout([_item(&"block", Vector2i(10, 2))]), _item(&"block", Vector2i(10, 2)), false, "two placed blocks on one cell"],
		[_layout([_item(&"block", Vector2i(10, 2))]), _item(&"bumper", Vector2(168, 160)), false, "a Bumper on a placed block"],
		[_layout([_item(&"bumper", Vector2(168, 160))]), _item(&"block", Vector2i(10, 2)), false, "a placed block under a Bumper"],
		[_layout([_item(&"block", Vector2i(10, 2)), _item(&"block", Vector2i(11, 2))]), _item(&"block", Vector2i(12, 2)), false, "a third placed block over a count of 2"],
	]
	var wrong := []
	for c: Array in cases:
		if (c[0] as Layout).fits(c[1], board, stats) != c[2]:
			wrong.append(c[3])
	t.check(wrong.is_empty(), "Layout.fits refuses every illegal item and takes every legal one (Layout.fits, placeables.md): wrong on %s" % [wrong])
	# Loading a saved layout (placeables.md: "Any saved item that no longer fits is dropped"; Layout.fitted).
	var saved := _layout([_item(&"block", Vector2i(30, 3)), _item(&"block", Vector2i(10, 2)), _item(&"bumper", Vector2(300, 100)),
			_item(&"bumper", Vector2(400, 100)), _item(&"bumper", Vector2(500, 100)), _item(&"block", Vector2i(11, 2))])
	var kept := saved.fitted(board, _stats({&"bumper_count": 2, &"block_count": 1}))
	t.check(kept.to_data() == _layout([saved.items[1], saved.items[2], saved.items[3]]).to_data(),
			"loading keeps, in order, the first items of each kind that fit, up to its count, and drops one on a brick")
	# A count of 0 takes nothing.
	t.check(PLACEABLES.all(func(k: StringName) -> bool: return not empty.fits(_item(k, Vector2i(10, 2) if k == &"block" else Vector2(300, 100)), board, _stats())),
			"nothing fits at a count of 0")


# --- combos ----------------------------------------------------------------------------------------------------

func _combo() -> void:
	var bricks := {FAR: SOLID}
	for column in range(0, 60):
		bricks[Vector2i(column, 6)] = 1
	var board := _board(bricks)
	for rank: float in [0.0, 1.0, 2.0, 3.0]:
		var stats := _sealed(board, {&"combo_rank": rank})
		stats.ball_speed = 1.0  # the ball stays out of this
		var round := Round.new(board, null, stats, 1)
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
	# LINE: a moving brick one step short of the loss line (x 42 here: the paddle's face is at -22).
	var board := _board({FAR: SOLID})
	var near := _board({FAR: SOLID, Vector2i(3, 7): 1})
	near.brick(Vector2i(3, 7)).group = 0
	var move := LevelMove.new()
	move.first = 0.1
	near.moves = [move]
	var stats := _sealed(near)
	ways[Round.End.LINE] = Round.new(near, null, stats, 1)
	# BALL_LOST
	stats = _stats()
	ways[Round.End.BALL_LOST] = Round.new(board, null, stats, 1)
	ways[Round.End.BALL_LOST].balls[0].put(Vector2(-40, 100), Vector2(-0.8, 0.6))
	# CLEARED: by a blast, with a knockback and a placed brick left standing.
	var b2 := _board({Vector2i(20, 3): 1, Vector2i(21, 3): 1, Vector2i(22, 3): 1})
	b2.bricks[Vector2i(22, 3)].kind = &"knockback"
	ways[Round.End.CLEARED] = Round.new(b2, _layout([_item(&"block", Vector2i(50, 3))]), _sealed(b2, {&"block_count": 1}), 1)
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
	var spare := Round.new(board, null, _stats({&"spare_ball": 1.0}), 1)
	for life in 2:
		spare.balls[0].put(Vector2(-40, 100), Vector2(-0.8, 0.6))
		for i in 30:
			spare.step(1.0 / 60.0, spare.paddle.y)
		if life == 0:
			t.check(not spare.over and spare.held and spare.balls.size() == 1 and spare.waiting == spare.balls[0], "with a Spare Ball, losing the last ball holds a new one on the paddle")
			spare.launch()
	t.check(spare.over and spare.reason == Round.End.BALL_LOST, "with its one Spare Ball used, losing the last ball ends the round")
	# Round ONE STEP 5: "A board with no level bricks is cleared on its first step", placed bricks or not.
	var bare := _board()
	var round := Round.new(bare, _layout([_item(&"block", Vector2i(30, 3))]), _stats({&"block_count": 1}), 1)
	round.step(1.0 / 60.0, round.paddle.y)
	t.check(round.over and round.reason == Round.End.CLEARED and round.coins == 0, "a board with no level bricks is cleared on its first step, with a placed brick on it")
	t.check(ways[Round.End.CLEARED].coins == 3 and ways[Round.End.CLEARED].board.brick(Vector2i(50, 3)) != null, "the last level brick broken by a blast clears the round, with a placed brick still up")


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


func _random_item(rng: RandomNumberGenerator, board: Board, layout: Layout) -> Layout.Item:
	var kind: StringName = PLACEABLES[rng.randi_range(0, PLACEABLES.size() - 1)]
	var item := Layout.Item.new()
	item.kind = Kinds.of(kind)
	match item.kind.placement:
		PlaceableKind.Placement.FREE:
			var size := board.size()
			var pick := rng.randi_range(0, 3)
			if pick == 0 and not board.bricks.is_empty():  # next to a brick
				var c: Vector2i = board.bricks.keys()[rng.randi_range(0, board.bricks.size() - 1)]
				item.pos = board.cell_rect(c).get_center() + Vector2(rng.randf_range(-40, 40), rng.randf_range(-60, 60))
			elif pick == 1:  # near an edge of the grid
				item.pos = Vector2(rng.randf_range(-10, 40) if rng.randf() < 0.5 else size.x - rng.randf_range(-10, 40), rng.randf_range(-10, size.y + 10))
			elif pick == 2 and not layout.items.is_empty():  # near another item
				var other := layout.items[rng.randi_range(0, layout.items.size() - 1)]
				item.pos = (other.pos if other.kind.placement == PlaceableKind.Placement.FREE else board.cell_rect(other.cell).get_center()) + Vector2(rng.randf_range(-50, 50), rng.randf_range(-70, 70))
			else:
				item.pos = Vector2(rng.randf_range(-20, size.x + 20), rng.randf_range(-20, size.y + 20))
			if item.kind.rotatable:
				item.rot = [0.0, 15.0, 45.0, 90.0, rng.randf_range(-180, 180)][rng.randi_range(0, 4)]
		PlaceableKind.Placement.BRICK:
			if rng.randf() < 0.5 and not board.bricks.is_empty():
				var c: Vector2i = board.bricks.keys()[rng.randi_range(0, board.bricks.size() - 1)]
				item.cell = c + Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
			else:
				item.cell = Vector2i(rng.randi_range(-1, board.cols), rng.randi_range(-1, board.rows / 2))
	return item


func _random_stats(rng: RandomNumberGenerator) -> Balance:
	var s := _stats({&"combo_rank": rng.randi_range(0, 3),
			&"gold_count": rng.randi_range(0, 3), &"knockback_count": rng.randi_range(0, 3), &"tough_count": rng.randi_range(0, 3), &"splitter_count": rng.randi_range(0, 3), &"booster_count": rng.randi_range(0, 3),
			&"multiball": rng.randi_range(0, 2), &"multiball_gap": [0.05, 0.15, 0.4][rng.randi_range(0, 2)],
			&"explosion_damage": rng.randi_range(1, 2)})
	for k in PLACEABLES:
		s.put(Balance.count_stat(k), rng.randi_range(0, 3))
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
	var layout := Layout.new()
	for i in 40:
		var item := _random_item(rng, board, layout)
		if layout.fits(item, board, stats):
			layout.add(item)
	var dt: float = [1.0 / 60.0, 1.0 / 120.0, 1.0 / 240.0][rng.randi_range(0, 2)]
	var hold := rng.randf() < 0.5  # as the level screen does; else the ball at rest of the rules tests
	_repro = "random round %d" % sd
	var inputs := _r2_inputs(board, layout, stats)
	var spy := Spy.new(board, layout, stats, sd)
	_fail(spy.layout.to_data() == layout.fitted(board, stats).to_data(), "a round is built from the fitted layout")
	if hold:
		spy.hold()
	_r2_watch(spy)

	# What the round should hold, kept from its signals.
	var hp := {}
	var placed := {}
	var left := 0
	for c: Vector2i in spy.board.bricks:
		hp[c] = spy.board.brick(c).hp
		placed[c] = spy.board.brick(c).placed
		if not placed[c]:
			left += 1
	var rolled := {}
	for c: Vector2i in spy.board.bricks:
		var k := spy.board.brick(c).kind
		if not placed[c] and k != &"":
			rolled[k] = rolled.get(k, 0) + 1
	var painted := {}  # a level's painted special bricks are there on top of the rolled ones (levels.md)
	for c: Vector2i in board.bricks:
		if board.brick(c).kind != &"":
			painted[board.brick(c).kind] = painted.get(board.brick(c).kind, 0) + 1
	for k: StringName in spy.ahead.values():
		rolled[k] = rolled.get(k, 0) + 1
	var plain_left := spy.board.bricks.values().any(func(b: Brick) -> bool: return b.kind == &"" and not b.placed)
	for k: StringName in SPECIALS:
		var got: int = rolled.get(k, 0) - painted.get(k, 0)
		var want := (Kinds.of(k) as BrickKind).count(stats)  # the kind's own rule
		_fail(got == want or (got < want and not plain_left), "a count of N replaces N standard bricks across the whole level, or as many as are left (Round, BUILDING 2)")
	var m := {"left": left, "base": 0, "run": 0, "done": 0, "was": 1, "broken": {}, "placed": 0, "coins": 0, "count": 0, "mult": 1, "best": 0, "last": "",
			"balls": {0: true}, "next": 1, "ended": 0, "after": 0, "expect": "", "new": [], "fused": 0,
			"volley": 0, "from": Vector2.ZERO, "way": Vector2.ZERO, "launched": 0.0, "came": 0}
	var cap := stats.boost_cap
	var lane := spy.board.lane()

	# A moving level (Round, MOVING LEVELS): what moved is kept under its new cell, and a copy its repeating pattern
	# made is a new level brick.
	spy.shifted.connect(func(cells: Array[Vector2i], _items: Array[Layout.Item], columns: int) -> void:
		var back := Vector2i(columns, 0)
		var old_hp := hp.duplicate()
		var old_placed := placed.duplicate()
		for c in cells:
			hp.erase(c + back)
			placed.erase(c + back)
		for c in cells:
			_fail(old_hp.has(c + back), "shifted names only bricks that were there, one step on")
			hp[c] = old_hp.get(c + back, spy.board.brick(c).hp)
			placed[c] = old_placed.get(c + back, spy.board.brick(c).placed)
		for c: Vector2i in spy.board.bricks:
			if not hp.has(c):
				var copy := spy.board.brick(c)
				var picked: StringName = spy.ahead.get(c + Vector2i(spy.moved[copy.group], 0), &"")
				_fail(not copy.placed and copy.kind == picked and not spy.board.has_cell(c), "a moving level's new copy is a level brick off screen, standard unless the build picked it (Round, BUILDING 2)")
				hp[c] = spy.board.brick(c).hp
				placed[c] = false
				m.left += 1)

	# A ball through a Booster brick (Round, GATE BRICKS): its boost has gone up by the Booster's, before the hit lands.
	var through := func(rec: Dictionary) -> void:
		var ball: Ball = rec.ball
		if rec.pre == null or rec.pre.kind != &"booster" or ball == null or ball is Shot:
			return
		var was: float = spy.boosts.get(ball.id, 1.0)
		_fail(is_equal_approx(ball.boost, minf(was + float(Kinds.of(&"booster").get("boost")) + stats.booster_speed, cap)),
				"a ball through a Booster gains its file's boost plus Booster Speed, up to 3x (redesign.md)", "ball %d: boost %s -> %s" % [ball.id, was, ball.boost])
		spy.boosts[ball.id] = ball.boost
		_seen.booster = _seen.get("booster", 0) + 1

	spy.brick_hit.connect(func(c: Vector2i, hp_left: int, cause: Round.Cause) -> void:
		if m.ended:
			m.after += 1
		var rec: Dictionary = spy.frames.back()
		through.call(rec)
		_fail(hp.has(c) and hp[c] - 1 == hp_left and hp_left > 0 and spy.board.brick(c).hp == hp_left, "a hit takes exactly 1 HP and brick_hit says what is left")
		_fail(rec.cell == c and rec.cause == cause, "brick_hit carries the cell and cause of the hit")
		_fail(rec.ball == null or rec.ball != spy.waiting, "a ball waiting on the paddle touches nothing (Round.waiting)")
		hp[c] = hp_left
		_fail((m.last == "combo") == (stats.combo_rank >= 1.0 and not placed[c]),
				"with combos on, a hit that leaves a level brick standing comes just after combo_changed; a placed brick's or a block's grows nothing")
		if not placed[c]:
			m.base += 1
			if m.count > 0:
				m.run += 1
		var total := floori(stats.coins_per_brick * (m.base + m.done + m.run * (m.mult - 1)))
		_fail(spy.coins == total, "a hit that leaves a level brick standing scores 1, paid again by a running combo, a placed brick's nothing; `coins` has it when brick_hit is heard")
		m.coins = total
		m.expect = "added" if spy.board.brick(c).kind == &"splitter" and cause == Round.Cause.BALL else ""  # it splits the ball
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
		var pre: Brick = rec.pre
		through.call(rec)
		_fail(hp.get(c, 0) == 1 and brick.hp == 0 and spy.board.brick(c) == null, "a brick breaks on its last HP and is off the board when brick_broken is heard")
		_fail(pre != null and brick.kind == pre.kind and brick.placed == pre.placed and brick.placed == placed.get(c, false), "brick_broken's brick has the kind and placed flag it had")
		_fail(rec.cell == c and rec.cause == cause, "brick_broken carries the cell and cause of the hit")
		_fail(rec.ball == null or rec.ball != spy.waiting, "a ball waiting on the paddle touches nothing (Round.waiting)")
		_fail(stats.combo_rank < 1.0 or m.last == "combo", "with combos on, combo_changed comes just before brick_broken")
		hp.erase(c)
		var mult: int = m.mult if stats.combo_rank >= 1.0 else 1
		if stats.combo_rank >= 1.0:
			var window := maxf(stats.combo_window_min, (stats.combo_window + stats.combo_window_per_rank * (stats.combo_rank - 1.0)) * pow(stats.combo_window_shrink, mult - 1))
			_fail(is_equal_approx(spy.combo.window, window) and spy.combo.time_left == spy.combo.window, "each break restarts the window at its length for the multiplier and rank")
		if placed[c]:
			m.placed += 1
		else:
			m.left -= 1
			m.broken[brick.kind] = m.broken.get(brick.kind, 0) + 1
			var w := 20 if brick.kind == &"gold" else 1
			m.base += w
			if stats.combo_rank >= 1.0:
				m.run += w
		var total := floori(stats.coins_per_brick * (m.base + m.done + m.run * (mult - 1)))
		_fail(coins == total - m.coins and spy.coins == total, "each brick pays 1, a gold brick 20, a placed brick nothing, and a combo pays its bricks again times its multiplier - 1; `coins` is the running total (overview.md)")
		_fail(not placed[c] or coins == 0 or (stats.combo_rank >= 1.0 and m.was < mult), "a placed brick pays nothing (placeables.md), unless it raises the combo's multiplier")
		m.coins = total
		_fail(absf(dir.length() - 1.0) < 1e-4, "brick_broken's dir is a unit vector")
		match cause:
			Round.Cause.BALL:
				_fail(dir == rec.dir, "a brick a ball breaks is thrown along the ball's direction of travel")
				var ball: Ball = rec.ball
				_fail(ball != null and ball.rect().grow(0.05).intersects(spy.board.cell_rect(c)) and not ball.rect().grow(-0.05).intersects(spy.board.cell_rect(c)),
						"when a ball breaks a brick the ball is on the brick's face")
				if ball and not Kinds.gate(brick.kind):  # a ball goes through a Booster, so it has not bounced
					var b := ball.rect()
					var r := spy.board.cell_rect(c)
					var faces := []
					if absf(b.end.x - r.position.x) < 0.05: faces.append(Vector2.LEFT)
					if absf(b.position.x - r.end.x) < 0.05: faces.append(Vector2.RIGHT)
					if absf(b.end.y - r.position.y) < 0.05: faces.append(Vector2.UP)
					if absf(b.position.y - r.end.y) < 0.05: faces.append(Vector2.DOWN)
					_fail(faces.any(func(n: Vector2) -> bool: return rec.dir.dot(n) < 0.0 and ball.dir.dot(n) > 0.0),
							"when a ball breaks a brick it has already bounced: its new dir leaves the face it hit (Round.brick_broken)",
							"ball at %s dir %s -> %s, brick %s" % [ball.pos, rec.dir, ball.dir, c])
			Round.Cause.BLAST:
				var parent: Dictionary = spy.frames[-2]
				var away: Vector2 = spy.board.cell_rect(c).get_center() - (parent.area as Rect2).get_center()
				_fail(parent.type == "blast" and dir.is_equal_approx(away.normalized() if away else Vector2.RIGHT), "a brick a blast breaks is thrown away from the blast's centre")
		var splits := brick.kind == &"splitter"
		m.expect = "added" if splits and cause == Round.Cause.BALL else ""
		if splits and cause != Round.Cause.BALL:
			m.fused += 1  # it lets a ball out as its fuse goes off (Round, CHAINS)
		m.last = "broken")
	spy.exploded.connect(func(_p: Vector2, _r: float, cells: Array[Vector2i]) -> void:
		if m.ended:
			m.after += 1
		_fail(cells.all(func(c: Vector2i) -> bool: return spy.board.brick(c) != null), "every brick in exploded's cells is still on the board")
		m.last = "exploded")
	spy.ball_added.connect(func(ball: Ball) -> void:
		if m.ended:
			m.after += 1
		if m.volley > 0 and ball.pos == m.from and ball.dir == m.way:
			# The opening volley (physics.md): the k-th ball multiball_gap * k s after the launch, from the launch point.
			m.volley -= 1
			m.came += 1
			var gone: float = spy.clock + dt - m.launched
			_fail(ball.boost == 1.0 and gone > m.came * stats.multiball_gap - 1e-5 and gone - dt < m.came * stats.multiball_gap + 1e-5,
					"Multiball: the opening volley's balls leave the launch point the launch's way, multiball_gap s apart (upgrades.md)", "ball %d of the volley at %.4f s" % [m.came, gone])
			_seen.volley = _seen.get("volley", 0) + 1
		else:
			var at_once: bool = (m.last == "broken" or m.last == "hit") and m.expect == "added"
			_fail(at_once or m.fused > 0, "a ball is added only when a ball hits a Splitter, as a Splitter's fuse goes off (redesign.md) or by the opening volley")
			if not at_once:
				m.fused -= 1
			m.expect = ""
			_seen.split = _seen.get("split", 0) + 1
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
		var want := ball.kept if hit.surface == Hit.Surface.PADDLE else was
		_fail(is_equal_approx(ball.boost, want), "the paddle takes away only the Rear Paddle's boost; no bounce changes it (physics.md)",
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
		var act := [target, spy.can_launch() and rng.randf() < (0.1 if spy.held else 0.03)]
		acts.append(act)
		m.new = []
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
		_fail((spy.waiting != null) == spy.held, "only the held ball waits on the paddle (Round.waiting)", "waiting %s" % [spy.waiting])
		var paddle_y := clampf(move_toward(was_y, target, stats.paddle_speed * dt), 0.0, spy.board.size().y)
		_fail(is_equal_approx(spy.paddle.y, paddle_y), "the paddle moves toward its target at paddle speed (Round.step 1)")
		for pair: Array in m.new:
			_fail(pair[0].pos == pair[1], "a ball made during a step starts moving on the next one (Round.step 2)")
		for ball in spy.balls:
			_fail(ball.boost >= 1.0 and ball.boost <= cap and absf(ball.dir.length() - 1.0) < 1e-4, "every ball's boost is between 1 and the cap and its dir is a unit vector")
		_fail(spy.balls.size() == m.balls.size(), "`balls` holds every ball added and not lost")
		var playing: bool = not spy.balls.is_empty() or not spy.fuses.is_empty() or m.volley > 0
		var crossed := not spy.board.moves.is_empty() and spy.line_gap() < 0.0  # a level that stands still never crosses
		if spy.over:
			var why := Round.End.CLEARED if m.left == 0 else Round.End.LINE if crossed else Round.End.BALL_LOST
			_fail(m.ended == 1 and m.last == "ended" and spy.reason == why,
					"the round ends once, cleared before the line before ball lost, and `ended` is the last signal; a ball waiting, a fuse burning or a volley ball to come is not a lost ball (upgrades.md)")
		else:
			_fail(m.left > 0 and playing and not crossed, "the round goes on while level bricks, none past the loss line, and a ball in play, on the paddle, still to come or a fuse are left")
		_fail(spy.board.remaining() == m.left, "the level bricks left are the ones not yet broken")
	_check_tree(spy)
	# Nothing after the end (a round still going at the cap has none).
	var at := spy.balls.map(func(b: Ball) -> Vector2: return b.pos)
	for i in 20 if spy.over else 0:
		spy.step(dt, spy.paddle.y + 100)
	_fail(m.after == 0 and m.ended <= 1 and spy.balls.map(func(b: Ball) -> Vector2: return b.pos) == at, "after the end nothing moves and nothing is emitted")
	# The tally against our count.
	_fail(spy.tally.broken == m.broken and spy.tally.placed_broken == m.placed, "the tally counts the bricks broken by kind, and placed bricks apart")
	_fail(spy.tally.best_combo == m.best, "the tally keeps the best combo")
	_fail(spy.coins == Coins.total(spy.tally, stats) and spy.coins == m.coins, "`coins` is what the tally pays")
	# Round INPUTS: "the same four inputs and the same paddle targets always give the same round".
	var again := Round.new(board, layout, stats, sd)
	if hold:
		again.hold()
	var log2 := []
	again.brick_broken.connect(func(c: Vector2i, _b: Brick, cause: Round.Cause, _d: Vector2, _n: int) -> void: log2.append([c, cause]))
	for act: Array in acts:
		_act(again, act, dt)
	_fail(log2 == log and again.coins == spy.coins and again.reason == spy.reason and again.over == spy.over and again.clock == spy.clock,
			"the same board, layout, stats, seed and inputs give the same round (Round INPUTS)")
	# Round 2: the inputs are not changed by playing, and the order the board lists its bricks in is not an input.
	_fail(_r2_inputs(board, layout, stats) == inputs, "a round changes neither the board, the layout nor the stats it was built from (Round INPUTS: 'The round copies it; the caller's board is not changed')")
	var listed := Board.new(board.rows)
	listed.moves = board.moves
	listed.repeat = board.repeat
	listed.length = board.length
	var keys := board.bricks.keys()
	keys.reverse()
	for c: Vector2i in keys:
		listed.bricks[c] = board.bricks[c].copy()
	var third := Round.new(listed, layout, stats, sd)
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
	stats.put(&"block_count", 0)
	stats.put(&"splitter_count", 0)
	stats.paddle_size = board.size().y
	var layout := Layout.new()
	for i in 30:
		var item := _random_item(rng, board, layout)
		if layout.fits(item, board, stats):
			layout.add(item)
	var runs := []
	for dt: float in [1.0 / 60.0, 1.0 / 120.0, 1.0 / 240.0]:
		var round := Round.new(board, layout, stats, sd)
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


# --- random layouts against Layout.fits ------------------------------------------------------------------------

## The area two convex polygons share, 0 if none.
func _shared(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var area := 0.0
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(a, b):
		var s := 0.0
		for i in poly.size():
			s += poly[i].cross(poly[(i + 1) % poly.size()])
		area += absf(s) * 0.5
	return area


## 1 if they clearly overlap, 0 if they are clearly apart, -1 if it is too close to tell.
func _overlaps(a: PackedVector2Array, b: PackedVector2Array) -> int:
	# Geometry2D clips on a fixed-point grid, so slivers under about a unit wide come out as nothing: those are
	# left to the hand-built cases in _fits().
	if _shared(a, b) > 2.0:
		return 1
	var grown := Geometry2D.offset_polygon(a, 0.5)
	for g: PackedVector2Array in grown:
		if _shared(g, b) > 0.0:
			return -1
	return 0


func _fuzz_fits(sd: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	_repro = "random layout %d" % sd
	var board := _random_board(rng)
	var stats := _random_stats(rng)
	var layout := Layout.new()
	for i in 12:
		var item := _random_item(rng, board, layout)
		if layout.fits(item, board, stats):
			layout.add(item)
	# The launch path: the ball at rest and its way straight left to the paddle's face.
	var rest := Round.ball_start(board, stats)
	var half := Vector2.ONE * stats.ball_size * 0.5
	var face := Round.paddle_face(board, stats)
	var ball := Collide.box(Rect2(face, rest.y - half.y, rest.x + half.x - face, half.y * 2.0))
	for i in 20:
		var item := _random_item(rng, board, layout)
		var expect := 1  # 1 fits, 0 does not, -1 too close to tell
		if layout.count(item.kind.id) >= stats.count(item.kind.id):
			expect = 0
		else:
			var shape: PackedVector2Array
			if item.kind.placement == PlaceableKind.Placement.BRICK:
				if not board.has_cell(item.cell) or board.brick(item.cell) != null or layout.items.any(func(o: Layout.Item) -> bool: return o.kind.placement == PlaceableKind.Placement.BRICK and o.cell == item.cell):
					expect = 0
				shape = Collide.box(board.cell_rect(item.cell))
			else:
				shape = item.outline()
				var grid := board.grid()
				for p in shape:
					if not grid.grow(-0.05).has_point(p):
						expect = 0 if not grid.grow(0.05).has_point(p) else mini(expect, -1) if expect != 0 else 0
				for c: Vector2i in board.bricks:
					var o := _overlaps(shape, Collide.box(board.cell_rect(c)))
					expect = 0 if o == 1 or expect == 0 else (-1 if o == -1 else expect)
			var others: Array[PackedVector2Array] = [ball]
			for o: Layout.Item in layout.items:
				if o.kind.placement == PlaceableKind.Placement.FREE:
					others.append(o.outline())
				elif o.kind.placement == PlaceableKind.Placement.BRICK:
					others.append(Collide.box(board.cell_rect(o.cell)))
			for other in others:
				var o := _overlaps(shape, other)
				expect = 0 if o == 1 or expect == 0 else (-1 if o == -1 else expect)
		if expect == -1:
			continue
		var got := layout.fits(item, board, stats)
		_fail(got == (expect == 1), "Layout.fits takes an item exactly when it is inside the grid, over no brick, item or the launch path, and under its count (%s %s)" % [item.kind.id, "fits" if expect == 1 else "does not fit"],
				"%s at %s rot %s cell %s on %d rows; layout %s" % [item.kind.id, item.pos, item.rot, item.cell, board.rows, layout.to_data()])
		if got and rng.randf() < 0.3:
			layout.add(item)


# --- round 2 ---------------------------------------------------------------------------------------------------
# What round 1 left alone: the timer fix at many step rates, which end wins when two come in one step, what a
# hit and a blast pay at each step of the combo, special bricks the level painted itself, items against the ball at rest on every level size,
# every ball_bounced payload, and that a round leaves its inputs alone.

## Everything a round is built from, as plain data, to see that playing it changes none of it.
func _r2_inputs(board: Board, layout: Layout, stats: Balance) -> Array:
	var cells := []
	for c: Vector2i in board.bricks:
		var b := board.brick(c)
		cells.append([c, b.hp, b.kind, b.placed])
	cells.sort()
	var numbers := {}
	for stat: StringName in NUMBERS:
		numbers[stat] = stats.get(stat)
	return [board.rows, cells, layout.to_data(), numbers, stats.extra.duplicate()]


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
			_fail(ball.dir.x > 0.0 and _angle(ball.dir) <= spy.stats.paddle_max_angle + 0.01 and ball.boost == ball.kept,
					"off the paddle a ball goes back toward the board, at most paddle_max_angle off level, back to its Booster boost (Round ONE BOUNCE)", "dir %s boost %s" % [ball.dir, ball.boost])
		elif hit.surface == Hit.Surface.ITEM:
			_fail(ball.dir.dot(hit.normal) > 0.0, "after an item bounce the ball leaves the item (Round.ball_bounced)", "%s normal %s, dir %s" % [hit.item.kind.id, hit.normal, ball.dir])
	)


## Round ONE STEP 6: "The round ends if every level brick is broken (CLEARED), else if the line was crossed in 5
## (LINE), else if no ball is left (BALL_LOST)", when two of them come in the same step (the line and a lost ball: rules.gd).
func _r2_end_order() -> void:
	# A ball breaks the last brick on its top face and goes on out of the open side, in one step.
	var round := Round.new(_board({Vector2i(1, 2): 1}), null, _stats(), 1)
	round.balls[0].put(Vector2(30, 110), Vector2(-0.6, 0.8))
	var log := []
	round.ended.connect(func(why: Round.End) -> void: log.append(why))
	round.step(0.5, round.paddle.y)
	t.check(round.board.bricks.is_empty() and round.balls.is_empty(), "the end-order round breaks the last brick and loses its ball in one step")
	t.check(log == [Round.End.CLEARED] and round.reason == Round.End.CLEARED, "the last brick broken and the last ball lost in one step: the round is CLEARED (Round ONE STEP 6): %s" % [log])


## A hit that breaks a brick, then a blast at its cell that breaks nine more: every brick in the combo is paid
## at the multiplier it has reached (Round ONE BRICK HIT, overview.md "Coins"), so a break that raises it pays the
## rise on the earlier ones too; gold is worth 20, the placed block nothing, though it still counts in the combo.
func _r2_chain_pay() -> void:
	var bricks := {FAR: SOLID, Vector2i(20, 4): 1, Vector2i(20, 3): 1}
	for x in range(17, 25):
		if x != 20:
			bricks[Vector2i(x, 4)] = 1
	var board := _board(bricks)
	board.bricks[Vector2i(20, 3)].kind = &"gold"
	for rank: int in [1, 0]:
		var round := Round.new(board, _layout([_item(&"block", Vector2i(20, 5))]), _sealed(board, {&"combo_rank": float(rank), &"block_count": 1}), 1)
		var paid := []
		round.brick_broken.connect(func(c: Vector2i, _b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: paid.append([c, n]))
		round.hit_brick(Vector2i(20, 4), Round.Cause.BALL, Vector2.RIGHT)
		round.blast(Vector2i(20, 4), 64.0)
		var order := [Vector2i(20, 4), Vector2i(17, 4), Vector2i(18, 4), Vector2i(19, 4), Vector2i(20, 3), Vector2i(20, 5), Vector2i(21, 4), Vector2i(22, 4), Vector2i(23, 4), Vector2i(24, 4)]
		var coins := [1, 1, 1, 5, 40, 0, 2, 28, 3, 3] if rank else [1, 1, 1, 1, 20, 0, 1, 1, 1, 1]
		var want := []
		for i in order.size():
			want.append([order[i], coins[i]])
		t.check(paid == want, "combo rank %d: a hit and a blast's nine breaks pay %s, in blast order (overview.md 'Coins'): %s" % [rank, coins, paid])
		var total := 84 if rank else 28
		t.check(round.coins == total and Coins.total(round.tally, round.stats) == total and round.tally.placed_broken == 1 and round.tally.broken == {&"": 8, &"gold": 1},
				"combo rank %d: the hit and the blast pay %d and the tally holds 8 standard, 1 gold and 1 placed brick: %d %s" % [rank, total, round.coins, round.tally.broken])
		if rank:
			t.check(round.combo.count == 10 and round.combo.multiplier == 3 and round.tally.best_combo == 10 and is_equal_approx(round.combo.window, 1.6 * 0.81),
					"the hit and the blast leave a combo of 10 at x3 with a window of 1.296 s: %d x%d %s" % [round.combo.count, round.combo.multiplier, round.combo.window])
		t.check(round.balls.size() == 1, "a placed block a blast breaks adds no ball")


## Special bricks the level painted itself are kept, and rank N still replaces N of the standard ones
## (levels.md: "Every brick is a standard brick unless the level says otherwise"; upgrades.md).
func _r2_painted() -> void:
	var bricks := {}
	for y in 6:
		bricks[Vector2i(40, y)] = 2
		bricks[Vector2i(44, y)] = 2
	var board := _board(bricks)
	for y in 3:
		board.bricks[Vector2i(44, y)].kind = &"gold"
		board.bricks[Vector2i(44, y)].hp = 1
	var wrong := []
	for ranks: Array in [[1, 2, 0, 0], [0, 0, 3, 1], [20, 1, 0, 0], [2, 2, 2, 2]]:
		for sd in 10:
			var stats := {}
			for i in SPECIALS.size():
				stats[Balance.count_stat(SPECIALS[i])] = ranks[i]
			var round := Round.new(board, null, _stats(stats), sd)
			var got := {&"": 0}
			for k in SPECIALS:
				got[k] = 0
			for c: Vector2i in round.board.bricks:
				got[round.board.brick(c).kind] += 1
			var left := 9
			var want := got.duplicate()
			for i in SPECIALS.size():
				var n := mini(ranks[i], left)
				want[SPECIALS[i]] = n + (3 if SPECIALS[i] == &"gold" else 0)
				left -= n
			want[&""] = left
			var kept := range(3).all(func(y: int) -> bool: return round.board.brick(Vector2i(44, y)).kind == &"gold")
			if got != want or not kept:
				wrong.append("ranks %s seed %d: %s" % [ranks, sd, got])
	t.check(wrong.is_empty(), "bricks the level made special are kept, and rank N replaces N of the standard ones: %s" % [wrong.slice(0, 3)])


## Layout.fits keeps items off the launch path on every level size: the ball at rest and its way straight left to
## the paddle (Round.launch_path). An item may touch the right side of the ball ("Overlap means sharing area:
## touching does not count") but must stay Layout.CLEAR from the path above and below, where a touch that is a
## hair too deep would take the launch's first bounce.
func _r2_fits_rest() -> void:
	var wrong := []
	for rows: int in [14, 16, 18, 20]:
		var board := _board({}, rows)
		var stats := _stats({&"wall_count": 1, &"block_count": 1})
		var rest := Round.ball_start(board, stats)
		var empty := Layout.new()
		var right := rest.x + 6.0 + 5.0  # an upright wall's centre with its left face on the ball's right edge
		for c: Array in [[right, true], [right - 0.1, false]]:
			if empty.fits(_item(&"wall", Vector2(c[0], rest.y)), board, stats) != c[1]:
				wrong.append("%d rows: wall at x %.2f" % [rows, c[0]])
		var below := rest.y + 6.0 + 5.0  # a flat wall's centre with its top face on the ball's bottom edge
		for c: Array in [[below + 0.1, true], [below, false]]:
			if empty.fits(_item(&"wall", Vector2(maxf(rest.x, 57.0), c[0]), 90.0), board, stats) != c[1]:
				wrong.append("%d rows: flat wall at y %.2f" % [rows, c[0]])
		var face := Round.paddle_face(board, stats)
		var ball := Rect2(face, rest.y - 6.0, rest.x + 6.0 - face, 12.0)
		for x in 4:
			for y in range(rows / 4 - 2, rows / 4 + 2):
				var cell := Vector2i(x, y)
				var r := board.cell_rect(cell).intersection(ball)
				var want := not (r.size.x > 0.0 and r.size.y > 0.0)
				if empty.fits(_item(&"block", cell), board, stats) != want:
					wrong.append("%d rows: block at %s" % [rows, cell])
	t.check(wrong.is_empty(), "on 14, 16, 18 and 20 rows an item may touch the right side of the ball at rest, but not the launch path from above or below, nor overlap it (Layout.fits): wrong on %s" % [wrong])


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
		var round := Round.new(board, null, stats, 1)
		round.hit_brick(Vector2i(30, 3), Round.Cause.BALL, Vector2.RIGHT)
		var window := round.combo.window
		var steps := 0
		while round.combo.count > 0 and steps < 10000:
			round.step(1.0 / c[1], round.paddle.y)
			steps += 1
		t.check(steps == c[2], "at Combo rank %d and %d steps a second, a %.1f s combo window resets after %d steps, not %d (combo.gd: time_left is the seconds left to break the next brick; round.gd ONE STEP 3)" % [c[0], c[1], window, c[2], steps])
