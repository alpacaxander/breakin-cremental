extends RefCounted
## The effects (src/level/fx/fx.gd), as far as they can be checked without eyes: what clear() leaves, that the
## round is let go, the freeze and its cap, the Zap's bolt and the catch, the caps in the worst burst (a Zap and
## three Blasts in one step) and what that burst costs, the layers, what reduce flashing drops, the bloom against the combo, how pop-ups join and stay unzoomed, and that a
## watched round plays exactly like one nobody watches. How they look is tests/shots/fx.gd.
##
## Every upgrade is owned, so combos are on and the round has its special bricks. Fx's own clock is driven by
## hand (fx._process(seconds)) wherever a check needs an exact time.

const PLAY := 1
## The script time one frame may cost at the worst burst, in microseconds.
const BUDGET := 4000

var t: Node
var main: Main
var level: Control
var fx: Fx
var round: Round


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	Progress.unlocked = Levels.count()
	for u in Progress.upgrades():
		Progress.ranks[u.id] = u.max_rank
	# No tough bricks: a hit that breaks nothing pays without a pop-up, and the checks add up what pop-ups carry.
	Progress.ranks[&"tough_brick"] = 0
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await _seam_and_clear()
	await _freeze()
	await _bloom()
	await _combo_marks()
	await _chain()
	await _fire()
	await _milestones()
	await _pop_ups()
	await _calm()
	await _abilities()
	await _bursts()
	await _same_round()
	await _cost()
	main.free()


## Level `number` in Play, with seed 7.
func _play(number: int) -> void:
	Main.show_hub()
	level = Main.show_level(number)
	level.start(7)
	fx = level.fx
	round = level.round
	round.launch()
	await t.tree().process_frame


## Puts the round's combo at `count`, with a window that outlasts the case, and tells whoever listens.
func _combo(of: Round, count: int) -> void:
	of.combo.count = count
	@warning_ignore("integer_division")
	of.combo.multiplier = 1 + count / of.stats.combo_breaks_per_step
	of.combo.window = 60.0
	of.combo.time_left = 60.0
	of.combo_changed.emit(count, of.combo.multiplier)


## How many effects of every kind are on screen.
func _count(of: Fx) -> int:
	return of.squares() + of._shapes.size() + of._marks.size() + of._pools.size() + of._pops.size() + of._paths.size() + of._asked.size() + of._chain.size()


func _seam_and_clear() -> void:
	await _play(1)
	t.check(fx.get_child_count() == 7, "Fx has seven layers and no node per effect")
	for layer: Node2D in fx.get_children():
		t.check(layer.z_index >= 1 and layer.z_index <= 99, "%s is at z 1 to 99 (it is at %d)" % [layer.name, layer.z_index])
	t.check(fx.z_index == 0, "Fx itself stays at z 0")

	_combo(round, 20)
	round.blast(Vector2i(46, 4), 64.0)
	round.add_time(2.0)
	t.check(fx.frozen and fx._strength > 0.0 and fx.heat > 0.0, "a blast freezes and shakes, and the combo heats up")
	for i in 3:
		await t.tree().physics_frame
	await t.tree().process_frame
	t.check(fx.squares() > 0 and not fx._shapes.is_empty() and not fx._pools.is_empty() and not fx._paths.is_empty(),
			"a blast leaves squares, shockwaves and a light pool, and the ball has a trail")
	t.check(fx._pops.all(func(p: Fx.Pop) -> bool: return p.coins == 0) and fx._pops.any(func(p: Fx.Pop) -> bool: return p.text == "+2s"),  # the blast may break an hourglass too
			"in a combo the time pops up and the coins do not: they come in the HUD's cash-out (%d pop-ups)" % fx._pops.size())
	t.check(main._bloom > 0.0, "and the bloom is up")
	t.check(fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.BLAST_OUTER) and fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.RING_BOOST),
			"the inner shockwave is lit and the outer one is an unlit echo of it")
	var dim := Fx._lit(Palette.ABILITY, 0.4)
	t.check(is_equal_approx(dim.a, 0.4) and is_equal_approx(dim.r, Palette.ABILITY.r) and Fx._lit(Palette.ABILITY, 2.0).a == 1.0 and Fx._lit(Palette.ABILITY, 2.0).r < Fx._lit(Palette.ABILITY, 8.0).r,
			"a fade lowers a lit colour's brightness first and its alpha only under a strength of 1")
	t.check(fx._paths.size() == round.balls.size() and fx._paths[round.balls[0].id].size() <= Fx.TRAIL_SAMPLES, "every ball has a path for its trail, of TRAIL_SAMPLES at most")

	var heard := round.brick_broken.get_connections().size()
	fx.clear()
	t.check(_count(fx) == 0 and fx.get_child_count() == 7, "clear() leaves no effect (%d left)" % _count(fx))
	t.check(fx.shake == Vector2.ZERO and not fx.frozen and fx.heat == 0.0, "clear() leaves no shake, no freeze and no heat")
	t.check(main._bloom == 0.0 and is_equal_approx(main.env.glow_intensity, Main.GLOW), "clear() puts the bloom back to rest")
	t.check(round.brick_broken.get_connections().size() == heard - 1, "clear() stops listening to the round")
	round.blast(Vector2i(32, 5), 64.0)
	await t.tree().process_frame
	t.check(_count(fx) == 0 and not fx.frozen, "a cleared Fx shows nothing of a round it no longer watches")

	# A round nobody else holds is freed the moment Fx lets go of it.
	var lone := Round.new(Levels.read(1).board, null, Progress.snapshot(), 7)
	var held: WeakRef = weakref(lone)
	fx.watch(lone)
	lone.blast(Vector2i(38, 3), 64.0)
	lone.step(1.0 / 120.0, 0.0)
	fx._process(1.0 / 60.0)
	lone = null
	t.check(held.get_ref() != null, "Fx reads the round it watches")
	fx.clear()
	t.check(held.get_ref() == null, "clear() lets go of the round: it is freed")


func _freeze() -> void:
	await _play(1)
	round.blast(Vector2i(38, 3), 64.0)
	t.check(fx.frozen, "an explosion freezes the game")
	var left := round.time_left
	await t.tree().create_timer(0.3).timeout
	t.check(not fx.frozen and round.time_left < left, "the freeze ends by itself, well inside the second the level case waits")

	await _play(1)
	round.blast(Vector2i(38, 3), 64.0)
	fx._process(Fx.BLAST_FREEZE * 0.5)
	t.check(fx.frozen, "a freeze lasts BLAST_FREEZE")
	fx._process(Fx.BLAST_FREEZE)
	t.check(not fx.frozen, "and no longer")
	round.blast(Vector2i(38, 5), 64.0)
	fx._process(Fx.FREEZE_GAP * 0.5)
	round.blast(Vector2i(38, 1), 64.0)
	t.check(not fx.frozen, "a second and a third big hit inside FREEZE_GAP do not freeze again")
	fx._process(Fx.FREEZE_GAP)
	round.blast(Vector2i(46, 5), 64.0)
	t.check(fx.frozen, "after FREEZE_GAP the next one does")
	fx.frozen = false
	fx._hold = 0.0
	fx.frozen = true
	fx._process(1.0)
	t.check(fx.frozen, "a freeze somebody else holds is left alone")
	round.blast(Vector2i(32, 2), 64.0)
	fx._process(1.0)
	t.check(fx.frozen, "also when a freeze of Fx's own ends while it is held")
	fx.frozen = false


func _bloom() -> void:
	t.check(Fx.heat_of(0) == 0.0 and Fx.heat_of(1) == 0.0 and Fx.heat_of(Fx.COMBO_TOP) == 1.0 and Fx.heat_of(Fx.COMBO_TOP * 3) == 1.0,
			"heat is 0 with no combo and 1 from COMBO_TOP on")
	var before := 0.0
	for count in range(2, Fx.COMBO_TOP + 1):
		t.check(Fx.heat_of(count) > before, "heat climbs with every break up to COMBO_TOP (at %d)" % count)
		before = Fx.heat_of(count)

	await _play(2)
	var plain: Array[Vector2i] = []
	for cell: Vector2i in round.board.bricks:
		if round.board.brick(cell).kind == &"":
			plain.append(cell)
	plain.sort()
	_combo(round, 11)
	round.hit_brick(plain[0], Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0)
	var at_12: float = main._bloom
	t.check(is_equal_approx(fx.heat, Fx.heat_of(12)) and is_equal_approx(at_12, Fx.heat_of(12) * Fx.HEAT_BLOOM), "at a combo of 12 the bloom is heat_of(12) of what the heat may reach (it is %.2f)" % at_12)
	t.check(main.env.glow_intensity > Main.GLOW, "and the picture glows more than at rest")
	_combo(round, Fx.COMBO_TOP - 1)
	round.hit_brick(plain[1], Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0)
	t.check(is_equal_approx(main._bloom, Fx.HEAT_BLOOM) and main._bloom > at_12, "at COMBO_TOP the bloom is as high as the heat takes it")
	round.blast(plain[2], 64.0)
	fx._process(0.0)
	t.check(main._bloom > Fx.HEAT_BLOOM, "and a blast still flashes on top of that (%.2f)" % main._bloom)
	fx._process(1.0)

	# The combo runs out: the round says so, and the bloom comes down over half a second, not at once.
	round.combo.time_left = 1.0 / 240.0
	round.combo.held = 0.0  # the blast may have broken an hourglass brick, which holds the window
	for i in 3:
		await t.tree().physics_frame
	t.check(round.combo.count == 0 and fx.heat == 0.0, "the heat is gone when the combo ends")
	fx._kick = 0.0
	fx._glow = 1.0
	fx._process(0.1)
	t.check(main._bloom < Fx.HEAT_BLOOM and main._bloom > Fx.HEAT_BLOOM * 0.5, "the bloom comes down smoothly (%.2f a tenth of a second on)" % main._bloom)
	fx._process(1.0)
	t.check(main._bloom == 0.0, "and is back at rest within the second")

	# The round ends in the middle of a combo.
	_combo(round, 30)
	fx._process(1.0)
	round.time_left = 0.0
	for i in 3:
		await t.tree().physics_frame
	t.check(round.over and fx.heat == 0.0, "the heat is gone when the round ends, so the Summary opens over a calm picture")
	t.check(round.reason == Round.End.TIME and fx._shapes.size() >= round.balls.size() and fx.squares() > 0, "time running out leaves a ring and squares at every ball")


## The combo's fire and its mark: the heat ramp, the mark on hits that hold, the doublings and what a full list
## drops, the step flare, and the calm shake of breaks.
func _combo_marks() -> void:
	var stops := Palette.HEAT
	t.check(Palette.fire(0.0) == Palette.COINS and Palette.fire(-1.0) == Palette.COINS and Palette.fire(1.0).is_equal_approx(stops[3]) and Palette.fire(3.0).is_equal_approx(stops[3]),
			"the fire is gold with no heat and red from the top")
	t.check(Palette.fire(1.0 / 3.0).is_equal_approx(stops[1]) and Palette.fire(2.0 / 3.0).is_equal_approx(stops[2]), "amber at a third, orange at two thirds")
	var half := Palette.fire(0.5)
	t.check(half.g < stops[1].g and half.g > stops[2].g, "and blended between the stops")
	var top := Palette.fire_text(1.0)
	t.check(Palette.fire_text(0.0) == Palette.COINS and Palette.fire_text(Palette.HEAT_TEXT_LAG) == Palette.COINS and Palette.fire_text(0.5) == Palette.fire(0.5 - Palette.HEAT_TEXT_LAG),
			"the numbers' fire is gold until the lag, then runs that far behind the fire")
	t.check(top.is_equal_approx(Palette.fire(Palette.HEAT_TEXT)) and top.g < stops[1].g and top.g > stops[2].g, "and stops between amber and orange")
	var cooler := range(1, 101).filter(func(i: int) -> bool: return Palette.fire_text(i / 100.0).g > Palette.fire_text((i - 1) / 100.0).g)
	t.check(cooler.is_empty(), "and never cools as the heat rises %s" % [cooler])

	await _play(2)
	var plain: Array[Vector2i] = []
	for cell: Vector2i in round.board.bricks:
		if round.board.brick(cell).kind == &"":
			plain.append(cell)
	plain.sort()
	var rings := func() -> Array[Fx.Shape]: return fx._marks.filter(func(s: Fx.Shape) -> bool: return s.width > 0.0)
	# Fix 1: a hit that holds has the mark, smaller; with no combo yet there is none.
	round.board.brick(plain[0]).hp = 3
	round.hit_brick(plain[0], Round.Cause.BALL, Vector2.RIGHT)
	t.check(round.combo.count == 1 and rings.call().is_empty(), "the hit that starts a combo has no mark")
	_combo(round, 29)
	round.hit_brick(plain[0], Round.Cause.BALL, Vector2.RIGHT)
	var heat := Fx.heat_of(30)
	var ring: Fx.Shape = rings.call()[0] if rings.call().size() == 1 else null
	t.check(ring != null and ring.colour == Palette.fire(heat) and is_equal_approx(ring.to.x, lerpf(Fx.HOT_RING.x, Fx.HOT_RING.y, heat) * Fx.HOT_HOLD)
			and is_equal_approx(ring.width, lerpf(Fx.HOT_WIDTH.x, Fx.HOT_WIDTH.y, heat) * Fx.HOT_HOLD) and ring.life == Fx.HOT_TIME,
			"a hit that holds rings in the combo's fire, at %.1f of a break's size and line" % Fx.HOT_HOLD)
	fx._marks.clear()
	round.hit_brick(plain[1], Round.Cause.BALL, Vector2.RIGHT)
	ring = rings.call()[0] if rings.call().size() == 1 else null
	t.check(ring != null and ring.colour == Palette.fire(Fx.heat_of(31)) and is_equal_approx(ring.to.x, lerpf(Fx.HOT_RING.x, Fx.HOT_RING.y, Fx.heat_of(31))),
			"a break rings at the full size")

	# Fix 2: a ring more for each doubling, each DOUBLING_GAP further out and a little longer.
	t.check([39, 40, 79, 80, 159, 160, 320, 640].map(Fx.doublings) == [0, 1, 1, 2, 2, 3, 4, 5], "the count doubles from 40 at 40, 80, 160, 320 and 640")
	_combo(round, 639)
	fx._marks.clear()
	round.hit_brick(plain[2], Round.Cause.BALL, Vector2.RIGHT)
	var all: Array[Fx.Shape] = rings.call()
	var ok := all.size() == 6
	for i in range(1, all.size()):
		ok = ok and is_equal_approx(all[i].to.x, all[0].to.x + Fx.DOUBLING_GAP * i) and all[i].width == Fx.DOUBLING_WIDTH \
				and is_equal_approx(all[i].life, Fx.HOT_TIME + Fx.DOUBLING_TIME * i) and all[i].colour.is_equal_approx(Palette.fire(1.0))
	t.check(ok, "a break at 640 rings once and five times more, each further out, in red (%d rings)" % all.size())
	# A burst fills the list: the newest marks stay, the oldest go.
	for i in range(3, 13):
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	var last := round.board.cell_rect(plain[12]).get_center()
	t.check(fx._marks.size() == Fx.SHAPES and fx._marks[-1].at == last and fx._marks.filter(func(s: Fx.Shape) -> bool: return s.at == last).size() == 7,
			"a burst at 640 fills the %d marks and keeps the newest: the last brick's flash, ring and doublings" % Fx.SHAPES)

	# Fix 3: a multiplier step flares a plus, and no special ring; the flash stays.
	fx._process(1.0)
	fx._kick = 0.0
	var shapes := fx._shapes.size()
	var step := round.stats.combo_breaks_per_step
	_combo(round, step * 9 - 1)
	round.hit_brick(plain[13], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._stepped and fx._multiplier == 10, "the hit steps the multiplier to 10")
	fx._process(0.0)
	var flare := fx._shapes.slice(shapes)
	var at := round.board.cell_rect(plain[13]).get_center()
	t.check(flare.size() == 3 and flare.all(func(s: Fx.Shape) -> bool: return s.width == 0.0 and s.at.is_equal_approx(at) and s.colour == Palette.fire(Fx.heat_of(step * 9))),
			"a step flares three filled shapes of fire at the brick (%d)" % flare.size())
	t.check(flare.size() == 3 and flare[0].to == Vector2(Fx.FLARE_ARM.y * 2.0, Fx.FLARE_WIDTH.y) and is_equal_approx(flare[1].to.y, flare[0].to.x * Fx.FLARE_TALL) and flare[2].to == Vector2.ZERO,
			"a row's arm, a column's arm %.1f of it, and a square shrinking to nothing" % Fx.FLARE_TALL)
	t.check(not fx._shapes.any(func(s: Fx.Shape) -> bool: return s.to.x == Fx.SPECIAL_RING) and fx._kick > 0.0, "no special ring, and the flash stays")

	# Fix 5: at full heat a break adds BREAK_SHAKE, no more, and breaks stop at BREAK_SHAKE_TOP; a blast does not.
	_combo(round, Fx.COMBO_TOP)
	fx._strength = 0.0
	round.hit_brick(plain[14], Round.Cause.BALL, Vector2.RIGHT)
	t.check(is_equal_approx(fx._strength, Fx.BREAK_SHAKE), "a break's shake does not grow with the heat (%.2f)" % fx._strength)
	for i in range(15, 30):
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	t.check(is_equal_approx(fx._strength, Fx.BREAK_SHAKE_TOP), "breaks alone stop at %.1f (%.2f)" % [Fx.BREAK_SHAKE_TOP, fx._strength])
	round.blast(plain[40], 64.0)
	t.check(fx._strength > Fx.BREAK_SHAKE_TOP + Fx.BLAST_SHAKE, "a blast still shakes past it, heat and all (%.2f)" % fx._strength)


## How far toward `colour` (unlit) a thing drawn at `alpha` over the backdrop shows on screen, on the red channel:
## 2D blends in linear light, so this is not `alpha` (see Fx's FADES).
static func shows(colour: Color, alpha: float) -> float:
	var back := Palette.BASE.srgb_to_linear()
	var seen := back.lerp(colour.srgb_to_linear(), alpha).linear_to_srgb()
	return (seen.r - Palette.BASE.r) / (colour.r - Palette.BASE.r)


## Item C: the chain line joins the combo's ball hits in order, each link fades over CHAIN_TIME, it keeps
## CHAIN_POINTS at most, and it ends with the combo and with the round.
func _chain() -> void:
	await _play(3)  # 82 plain bricks at least
	var plain: Array[Vector2i] = []
	for cell: Vector2i in round.board.bricks:
		if round.board.brick(cell).kind == &"":
			plain.append(cell)
	plain.sort()
	var centre := func(i: int) -> Vector2: return round.board.cell_rect(plain[i]).get_center()
	for i in 4:
		round.board.brick(plain[i]).hp = 3
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._chain == PackedVector2Array([centre.call(0), centre.call(1), centre.call(2), centre.call(3)]),
			"the combo's first four hits are the chain's points, in order, at their bricks")
	round.zap(plain[-1])  # far from the bricks hit below
	round.blast(plain[-1], 64.0)
	t.check(fx._chain.size() == 4, "a blast's or a Zap's bricks add no point: they are a burst, not the path")
	fx._process(Fx.CHAIN_TIME * 0.5)
	round.hit_brick(plain[4], Round.Cause.BALL, Vector2.RIGHT)
	fx._process(Fx.CHAIN_TIME * 0.6)
	t.check(fx._chain.size() == 1 and fx._chain[0] == centre.call(4), "a link fades out over %.1f s after its hit" % Fx.CHAIN_TIME)
	# As the mockup's link: a straight line on screen from its unlit colour (1.0) to nothing at CHAIN_TIME.
	var fire := Palette.fire(fx.heat)
	var line: Array[String] = []
	var straight := true
	for i in 6:
		var age := 0.2 * i
		var seen := shows(fire, Fx.chain_alpha(age))
		line.append("%.2f" % seen)
		straight = straight and absf(seen - (1.0 - age / Fx.CHAIN_TIME)) < 0.04
	t.check(straight, "a link fades on screen in a straight line from 1 to 0 at %.1f s: %s every 0.2 s" % [Fx.CHAIN_TIME, ", ".join(line)])
	for i in range(5, 5 + Fx.CHAIN_POINTS + 10):
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._chain.size() == Fx.CHAIN_POINTS and fx._chain[-1] == centre.call(4 + Fx.CHAIN_POINTS + 10),
			"a long burst keeps the newest %d points" % Fx.CHAIN_POINTS)
	round.combo_changed.emit(0, 1)
	t.check(fx._chain.is_empty(), "the chain ends with the combo")
	round.hit_brick(plain[80], Round.Cause.BALL, Vector2.RIGHT)
	_combo(round, 30)
	round.hit_brick(plain[81], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._chain.size() == 2, "and a new combo starts a new one (%d points)" % fx._chain.size())
	fx._on_ended(Round.End.TIME)
	t.check(fx._chain.is_empty(), "the round's end ends it too")


## The combo's fire (fire.gd), on level 3: out under BLAZING, its bottom row alone as it lights, past half the field at the
## top, and what a step of it costs there; a ball's break sends up a flame only while it burns; the round's end and clear()
## put it out.
func _fire() -> void:
	await _play(3)  # the biggest field, for the cost
	var fire := fx._fire
	var steps := func(n: int) -> void:
		for i in n:
			fire.process(1.0 / ComboFire.STEP, fx.heat)

	_combo(round, ComboFire.FROM - 1)
	steps.call(40)
	t.check(not fire.burning and fire.ground.empty and fire.embers.is_empty(), "under BLAZING there is no fire")
	round.hit_brick(_soft(round), Round.Cause.BALL, Vector2.RIGHT)
	t.check(fire.flames.empty, "and a ball's break sends up no flame")

	_combo(round, ComboFire.FROM)
	steps.call(40)
	t.check(fire.burning and not fire.ground.empty and _burns_above(fire.ground) <= 3, "at BLAZING it lights with its bottom rows alone (%d)" % _burns_above(fire.ground))
	t.check(ComboFire.height(Fx.heat_of(ComboFire.FROM)) == 0.0 and ComboFire.height(1.0) == 1.0, "and grows to the field's height at the top")
	round.hit_brick(_soft(round), Round.Cause.BALL, Vector2.RIGHT)
	t.check(not fire.flames.empty, "a ball's break sends up a flame while it burns")

	_combo(round, Fx.COMBO_TOP)
	steps.call(fire.ground.rows * 2)
	@warning_ignore("integer_division")
	t.check(_burns_above(fire.ground) > fire.ground.rows / 2, "at COMBO_TOP it burns past half the field's height (%d of %d rows)" % [_burns_above(fire.ground), fire.ground.rows])
	t.check(not fire.embers.is_empty(), "and sparks fly off it")
	var fastest := 1 << 60
	for i in 5:
		var from := Time.get_ticks_usec()
		steps.call(1)
		fastest = mini(fastest, Time.get_ticks_usec() - from)
	print("fx: a step of the combo fire at full height on level 3 (%d x %d cells) costs %.2f ms" % [fire.ground.cols, fire.ground.rows, fastest / 1000.0])
	t.check(fastest < BUDGET * 3 / 4, "and a step of it leaves a quarter of the frame budget for the worst burst (_cost: under 1 ms)")

	round._end(Round.End.TIME)
	steps.call(fire.ground.rows * 2 + int(ComboFire.FLAME_STEPS) * 2)
	t.check(not fire.burning and fire.ground.empty and fire.flames.empty, "the round's end puts it out")
	_combo(round, Fx.COMBO_TOP)  # Fx still hears the ended round: lit again, to be put out
	steps.call(40)
	t.check(not fire.ground.empty, "(lit again)")
	fx.clear()
	t.check(fire.ground.empty and fire.flames.empty and fire.embers.is_empty(), "clear() puts it out at once")


## How many rows over the bottom one the highest burning cell of `grid` is.
func _burns_above(grid: ComboFire.Grid) -> int:
	for y in grid.rows:
		if grid.hi[y] >= grid.lo[y]:
			return grid.rows - 1 - y
	return -1


## A 1 HP standard brick still on the board.
func _soft(of: Round) -> Vector2i:
	for cell: Vector2i in of.board.bricks:
		var brick := of.board.brick(cell)
		if brick.kind == &"" and brick.hp == 1:
			return cell
	return Vector2i(-1, -1)


## Item F: at 10, 25, 50, 100, 150 and every 100 after it, the arena marks the combo: a freeze, the bloom kicked
## to the top, a shake of at least MILESTONE_SHAKE, the count stamped, the arena flashed and a shockwave. Reduce
## flashing drops the kick and the flash.
func _milestones() -> void:
	var marked: Array[int] = []
	for count in 1000:
		if Fx.milestone(count):
			marked.append(count)
	t.check(marked == [10, 25, 50, 100, 150, 250, 350, 450, 550, 650, 750, 850, 950], "the milestones are 10, 25, 50, 100, 150 and every 100 after: %s" % [marked])
	t.check(not Fx.milestone(200), "and 200 is not one")

	for calm: bool in [false, true]:
		Settings.reduce_flashing = calm
		await _play(1)
		var cell: Vector2i = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"")[0]
		round.board.brick(cell).hp = 3
		_combo(round, 8)
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		fx._process(1.0 / 60.0)
		t.check(fx._stamp == null and not fx.frozen, "%s: x9 is no milestone" % ["calm" if calm else "wild"])
		var shapes := fx._shapes.size()
		round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
		fx._process(1.0 / 60.0)
		t.check(fx._stamp != null and fx._stamp.text == "10" and fx._stamp.colour == Palette.fire_text(fx.heat), "%s: x10 stamps its count in the fire's text colour" % ["calm" if calm else "wild"])
		t.check(fx.frozen and is_equal_approx(fx._hold, Fx.MILESTONE_FREEZE), "%s: and freezes the game for %.2f s" % ["calm" if calm else "wild", Fx.MILESTONE_FREEZE])
		t.check(fx._strength >= Fx.MILESTONE_SHAKE, "%s: and shakes it at %.1f at least (%.2f)" % ["calm" if calm else "wild", Fx.MILESTONE_SHAKE, fx._strength])
		var flash := fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.MILESTONE_FLASH and s.to == fx._field.size)
		var ring := fx._shapes.any(func(s: Fx.Shape) -> bool: return s.to == Vector2.ONE * Fx.MILESTONE_RING.y)
		if calm:
			t.check(fx._kick == 0.0 and not flash and ring and fx._shapes.size() == shapes + 1 + 3, "calm: no bloom kick and no flash, the shockwave stays (beside the three shapes of the step to x3 a milestone also is)")
		else:
			t.check(fx._kick == Fx.MILESTONE_KICK and flash and ring and fx._shapes.size() == shapes + 2 + 3, "wild: the bloom kicked to the top, the arena flashed and a shockwave (beside the step's three shapes)")
		if not calm:
			# The mockup's stamp on screen, every 0.1 s from 0.02 s after the hit: it lands full and recedes.
			var mock := [1.0, 0.96, 0.68, 0.50, 0.39, 0.32, 0.27, 0.21, 0.15, 0.10, 0.03]
			var seen: Array[String] = []
			var near := true
			for i in mock.size():
				var share := shows(fx._stamp.colour, Fx.stamp_alpha(0.02 + 0.1 * i))
				seen.append("%.2f" % share)
				near = near and absf(share - mock[i]) <= 0.065
			t.check(near, "the stamp shows within 0.065 of the mockup's strength from 0.02 to 1.02 s after the hit: %s" % ", ".join(seen))
		fx._process(Fx.STAMP_TIME)
		t.check(fx._stamp == null and not fx.frozen, "%s: the stamp is gone after %.0f s" % ["calm" if calm else "wild", Fx.STAMP_TIME])
	Settings.reduce_flashing = false

	await _play(1)
	var brick: Vector2i = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.brick(c).kind == &"")[0]
	round.board.brick(brick).hp = 3
	_combo(round, 199)
	fx._process(1.0)
	round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	t.check(fx._stamp == null, "x200 stamps nothing")
	_combo(round, 249)
	round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	t.check(fx._stamp != null and fx._stamp.text == "250", "x250 does")
	fx.clear()
	t.check(fx._stamp == null and fx._milestone == 0, "clear() takes the stamp away")


## Coin pop-ups from bricks side by side join, and a pop-up is drawn in screen pixels on a zoomed level.
## Coin pop-ups show only outside a combo (G2), so these checks play with combos off.
func _pop_ups() -> void:
	await _play(1)
	round.stats.combo_rank = 0.0
	round.blast(Vector2i(46, 4), 64.0)
	var coined := fx._pops.filter(func(p: Fx.Pop) -> bool: return p.coins > 0)  # an hourglass in the blast pops its time apart
	t.check(coined.size() == 1 and coined[0].coins == round.coins and coined[0].text == "+%d" % round.coins,
			"one pop-up carries everything a frame paid (%s for %d)" % [coined[0].text if coined else "none", round.coins])

	await _play(3)
	round.stats.combo_rank = 0.0
	var plain: Array[Vector2i] = []
	for cell: Vector2i in round.board.bricks:
		if round.board.brick(cell).kind == &"":
			plain.append(cell)
	plain.sort()
	var first: Vector2i = plain.filter(func(c: Vector2i) -> bool: return c + Vector2i(3, 0) in plain and c.y > 1)[0]
	round.hit_brick(first, Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	round.hit_brick(first + Vector2i.RIGHT, Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	t.check(fx._pops.size() == 1 and fx._pops[0].coins == round.coins, "coins from the brick next door, a frame later, join the pop-up that is there (%d pop-ups)" % fx._pops.size())
	round.hit_brick(plain[-1], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._pops.size() == 2, "a break far away starts its own")
	fx._process(Fx.POP_JOIN)
	round.hit_brick(first + Vector2i(2, 0), Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._pops.size() == 3, "and so does one next door after POP_JOIN")

	await _play(3)
	round.stats.combo_rank = 0.0
	round.blast(Vector2i(40, 2), 64.0)
	t.check(not fx._pops.is_empty() and round.board.zoom() < 1.0 and fx._text.get_global_transform().get_scale().is_equal_approx(Vector2.ONE),
			"on a zoomed level a pop-up is still drawn one font pixel to one screen pixel")

	# A top-row brick's coins have no room above it and are pushed down, to where an hourglass's time goes.
	for number: int in [1, 3]:
		await _play(number)
		round.stats.combo_rank = 0.0
		var top: Vector2i = round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return c.y == 0)[0]
		round.board.brick(top).kind = &"hourglass"
		round.board.brick(top).hp = 1
		round.hit_brick(top, Round.Cause.BALL, Vector2.RIGHT)
		t.check(fx._pops.size() == 2 and fx._pops[1].at.y - fx._pops[0].at.y >= (Fx.POP_TALL + Fx.POP_RIM) * fx._px,
				"level %d: a top-row hourglass's time is a text height under its coins, not on them" % number)


func _calm() -> void:
	await _play(1)
	Settings.reduce_flashing = true
	round.stats.combo_rank = 0.0  # so the coins pop up (G2)
	round.blast(Vector2i(46, 4), 64.0)
	fx._process(1.0 / 60.0)
	t.check(fx._pools.is_empty() and fx._kick == 0.0, "reduce flashing: no light pool and no flash")
	var tagged := round.board.bricks.keys()[0] as Vector2i
	round.board.brick(tagged).hp = 2
	round.hit_brick(tagged, Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(tagged, Round.Cause.BALL, Vector2.RIGHT)
	round.zap(tagged)
	t.check(fx._shapes.any(func(s: Fx.Shape) -> bool: return s.width == 0.0 and s.boost == 1.0), "reduce flashing: the Zap's bolt is unlit")
	t.check(fx._marks.size() >= 2 and fx._marks.all(func(s: Fx.Shape) -> bool: return s.width > 0.0 or s.boost <= Palette.LIT), "reduce flashing: a hit brick's flash is no brighter than a brick")
	t.check(fx._shapes.size() >= 2 and fx.squares() > 0 and not fx._pops.is_empty(), "reduce flashing: shockwaves, squares and pop-ups stay")
	var shapes := fx._shapes.size()
	round.ball_lost.emit(round.balls[0])
	t.check(fx._shapes.size() == shapes + 1, "reduce flashing: a lost ball leaves its ring and no red bar down the screen")
	var calm := _widest_shake()  # its frames deal out what the breaks above left queued, so count again after
	Settings.reduce_flashing = false  # live: nothing is rebuilt
	shapes = fx._shapes.size()
	round.ball_lost.emit(round.balls[0])
	t.check(fx._shapes.size() == shapes + 2, "without it the bar is there")
	round.blast(Vector2i(38, 5), 64.0)
	fx._process(1.0 / 60.0)
	t.check(fx._pools.size() == 1 and fx._kick > 0.0, "and so are the pool and the flash, the moment the setting changes")
	var wild := _widest_shake()
	t.check(calm <= Fx.SHAKE * Fx.SHAKE_CALM and wild > Fx.SHAKE * Fx.SHAKE_CALM and wild <= Fx.SHAKE,
			"reduce flashing halves the shake (%.0f px against %.0f)" % [calm, wild])
	t.check(fx.shake == fx.shake.round(), "the shake is in whole pixels, so text stays sharp")


## A Zap's bolt covers its stretch of row and no more, and a caught drop is a small orange ring and squares with
## no freeze and no shake. A drop being made shows nothing: the arena draws the drop.
func _abilities() -> void:
	await _play(3)
	fx._process(1.0)
	var cell := Vector2i(47, 4)
	var left := cell.x
	var right := cell.x
	for c: Vector2i in round.board.bricks:
		if c.y == cell.y and absi(c.x - cell.x) <= int(round.stats.zap_range):
			left = mini(left, c.x)
			right = maxi(right, c.x)
	var before := fx._shapes.size()
	round.zap(cell)
	var bolts := fx._shapes.slice(before).filter(func(s: Fx.Shape) -> bool: return s.from.y == Fx.BOLT)  # a gold brick in the row rings too
	var bolt: Fx.Shape = bolts[0] if bolts.size() == 1 else null
	var span := round.board.cell_rect(Vector2i(left, cell.y)).merge(round.board.cell_rect(Vector2i(right, cell.y)))
	t.check(bolt != null and bolt.colour == Palette.ABILITY and bolt.from.y == Fx.BOLT and bolt.boost == Palette.LIT,
			"a Zap leaves one lit orange bolt")
	t.check(bolt != null and is_equal_approx(bolt.from.x, span.size.x) and is_equal_approx(bolt.at.x, span.get_center().x) and span.size.x < round.board.size().x,
			"along its stretch of row (columns %d to %d), not the whole board" % [left, right])
	t.check(fx.frozen and fx._strength > 0.0, "a Zap freezes and shakes")

	await _play(1)
	fx._process(1.0)
	var strength := fx._strength
	before = _count(fx)
	var d := round.drop(round.board.bricks.keys()[0])
	t.check(_count(fx) == before, "a drop being made adds no effect")
	d.pos = round.paddle.rect(round.board.size().y).get_center()
	round.step(1.0 / 120.0, round.paddle.y)
	t.check(round.drops.is_empty(), "the paddle caught the drop")
	t.check(fx._shapes.any(func(s: Fx.Shape) -> bool: return s.width > 0.0 and s.colour == Palette.ABILITY and s.at == d.pos), "a caught drop leaves an orange ring where it was caught")
	fx._process(1.0 / 60.0)
	t.check(fx.squares() > 0 and not fx.frozen and fx._strength <= strength, "and orange squares, with no freeze and no shake")


## The furthest the shake goes at full strength, over 60 frames.
func _widest_shake() -> float:
	var widest := 0.0
	for i in 60:
		fx._strength = 1.0
		fx._process(0.0)
		widest = maxf(widest, maxf(absf(fx.shake.x), absf(fx.shake.y)))
	return widest


## The worst burst on level 3 (tests/shots/fx.gd, `worst`), and then a blast every frame for a second.
func _bursts() -> void:
	await _play(3)
	_combo(round, Fx.COMBO_TOP)
	fx._process(1.0)
	var bricks := round.board.bricks.size()
	(load("res://tests/shots/fx.gd") as GDScript).worst(round)
	t.check(bricks - round.board.bricks.size() > 80, "the worst burst breaks more than 80 bricks in one step (%d)" % (bricks - round.board.bricks.size()))
	fx._process(1.0 / 60.0)
	# What one frame may add: DEBRIS shared by the breaks, and each blast's own squares.
	var most := Fx.DEBRIS + 1.0 + 3 * Fx.BLAST_SPARKS * (1.0 + Fx.MORE_SPARKS)
	t.check(fx.squares() > 100 and fx.squares() <= most and most < Fx.PARTICLES, "the burst adds no more squares than a frame may, and fewer than there are (%d of %d)" % [fx.squares(), most])
	t.check(fx._marks.size() <= 4 * (2 + Fx.doublings(round.combo.count)), "a burst leaves no mark on each brick: only the four a ball broke flash and ring, with their doublings (%d)" % fx._marks.size())
	t.check(fx._shapes.size() >= 7 and fx._shapes.size() <= Fx.SHAPES, "its three blasts' shockwaves and the bolt are all there (%d)" % fx._shapes.size())
	t.check(fx._pools.size() <= Fx.POOLS and fx._pops.size() <= Fx.POPS, "pools and pop-ups stay under their caps")

	var cells := round.board.bricks.keys()
	var seen := 0
	for i in 60:
		if cells.is_empty():
			break
		round.blast(cells.pop_at(cells.size() / 2), 128.0)
		fx._process(1.0 / 60.0)
		seen = maxi(seen, fx.squares())
		if fx.squares() > Fx.PARTICLES or fx._shapes.size() > Fx.SHAPES or fx._marks.size() > Fx.SHAPES or fx._pools.size() > Fx.POOLS or fx._pops.size() > Fx.POPS:
			t.check(false, "a blast every frame stays under every cap (frame %d: %d squares, %d shapes, %d marks)" % [i, fx.squares(), fx._shapes.size(), fx._marks.size()])
			break
	t.check(seen > Fx.PARTICLES / 2, "and that fills most of the squares there are (%d of %d)" % [seen, Fx.PARTICLES])
	fx._process(5.0)
	t.check(fx.squares() + fx._shapes.size() + fx._marks.size() + fx._pools.size() + fx._pops.size() == 0, "every effect ends by itself")


## Effects never change the round: the same round, watched and not, ends the same.
func _same_round() -> void:
	Main.show_hub()
	var watcher := Fx.new()
	t.add_child(watcher)
	var board := Levels.read(2).board
	var stats := Progress.snapshot()
	var watched := Round.new(board, null, stats, 11)
	var bare := Round.new(board, null, stats, 11)
	watcher.watch(watched)
	for i in 1500:
		for one: Round in [watched, bare]:
			if not one.balls.is_empty():
				one.step(1.0 / 120.0, one.balls[0].pos.y)
		if i % 2 == 0:
			watcher._physics_process(1.0 / 120.0)
			watcher._process(1.0 / 60.0)
	var same := watched.coins == bare.coins and watched.time_left == bare.time_left and watched.board.bricks.size() == bare.board.bricks.size() and watched.balls.size() == bare.balls.size() and watched.over == bare.over
	for i in mini(watched.balls.size(), bare.balls.size()):
		same = same and watched.balls[i].pos == bare.balls[i].pos
	t.check(same and watched.tally.best_combo > 3, "a watched round plays exactly like one nobody watches (%d coins against %d)" % [watched.coins, bare.coins])
	watcher.free()


## What the worst burst costs in script time: the signal handlers, dealing the burst out, and drawing it.
## The least of five runs, so that a busy machine does not fail the case.
func _cost() -> void:
	var worst := load("res://tests/shots/fx.gd") as GDScript
	var board := Levels.read(3).board
	var stats := Progress.snapshot()
	var bare := 1 << 60
	var handlers := 1 << 60
	var dealing := 1 << 60
	var drawing := 1 << 60
	var later := 1 << 60
	for run in 5:
		var watcher := Fx.new()
		t.add_child(watcher)
		watcher.set_process(false)  # its clock is ours, so one _process is one draw
		var spent := [0, 0]  # microseconds in the draws, and how many layers drew
		for layer: Node2D in watcher.get_children():
			var draws: Callable = layer.draw.get_connections()[-1].callable
			layer.draw.disconnect(draws)
			layer.draw.connect(func() -> void:
				var from := Time.get_ticks_usec()
				draws.call()
				spent[0] += Time.get_ticks_usec() - from
				spent[1] += 1)
		var watched := Round.new(board, null, stats, 7)
		var alone := Round.new(board, null, stats, 7)
		watcher.watch(watched)
		_combo(watched, Fx.COMBO_TOP)
		_combo(alone, Fx.COMBO_TOP)
		watched.step(1.0 / 120.0, 0.0)
		watcher._physics_process(1.0 / 120.0)
		watcher._physics_process(1.0 / 120.0)

		var from := 0
		for one: Round in [alone, watched] if run % 2 == 0 else [watched, alone]:  # turn about: the second is warm
			from = Time.get_ticks_usec()
			worst.worst(one)
			if one == alone:
				bare = mini(bare, Time.get_ticks_usec() - from)
			else:
				handlers = mini(handlers, Time.get_ticks_usec() - from)
		from = Time.get_ticks_usec()
		watcher._process(1.0 / 60.0)
		dealing = mini(dealing, Time.get_ticks_usec() - from)
		var squares := watcher.squares()
		await t.tree().process_frame
		await t.tree().process_frame
		t.check(spent[1] == 7 and squares > 100, "all seven layers drew the burst (%d did, %d squares)" % [spent[1], squares])
		drawing = mini(drawing, spent[0])

		spent[0] = 0
		spent[1] = 0
		from = Time.get_ticks_usec()
		watcher._process(1.0 / 60.0)
		var updating := Time.get_ticks_usec() - from
		await t.tree().process_frame
		await t.tree().process_frame
		t.check(spent[1] == 7, "and the frame after it")
		later = mini(later, updating + spent[0])
		watcher.free()
	var frame := maxi(handlers - bare, 0) + dealing + drawing
	print("fx: the worst burst costs %.2f ms of script in its frame (handlers %.2f, dealing it out %.2f, drawing %.2f) and %.2f ms the frame after; the round's own work in that step is %.2f ms"
			% [frame / 1000.0, maxi(handlers - bare, 0) / 1000.0, dealing / 1000.0, drawing / 1000.0, later / 1000.0, bare / 1000.0])
	t.check(frame < BUDGET and later < BUDGET, "the worst burst stays under %d ms of script a frame (%.2f, then %.2f)" % [BUDGET / 1000, frame / 1000.0, later / 1000.0])
