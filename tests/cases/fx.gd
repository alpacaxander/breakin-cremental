extends RefCounted
## The effects (src/level/fx/fx.gd), as far as they can be checked without eyes: what clear() leaves, that the
## round is let go, the freeze and its cap, the caps in the worst burst (four blasts in one step) and what that
## burst costs, the layers, what reduce flashing drops, the bloom against the combo, how pop-ups join and stay unzoomed, the boss's shove and kill, the preset picker's switches (src/debug/looks.gd), how far the ideas that move a picture stray, and that a
## watched round plays exactly like one nobody watches. How they look is tests/shots/fx.gd.
##
## Every upgrade is owned, so combos are on. Fx's own clock is driven by
## hand (fx._process(seconds)) wherever a check needs an exact time.

## The script time one frame may cost at the worst burst, in microseconds.
const BUDGET := 4000
## The game's six beats, Fx.looks' ids on in today's look.
const BEATS: Array[String] = ["warn", "landShake", "landSquares", "arrive", "hitFlash", "breakFx"]
## Each pattern's look, the owner's pick of its presets (436): 069's or its own, by name.
const PICKS := {columns = "Drill", march = "Left, right", checkerboard = "Built at the back", scatter = "Ripple",
		stairs = "Escalator", jostle = "Ripple", teeth = "Snap", invaders = "Plain sight", locks = "Bulkhead", blocks = "Freight"}

const Middle := preload("res://tests/cases/middle.gd")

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
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await _seam_and_clear()
	await _freeze()
	await _arcs()
	await _shards()
	await _bloom()
	await _combo_marks()
	await _fire()
	await _milestones()
	await _pop_ups()
	await _calm()
	await _boss()
	await _heavy()
	await _looks()
	await _brick_shapes()
	_pictures()
	await _bursts()
	await _same_round()
	await _cost()
	main.free()


## Level `number` in Play, with seed 7, its level bricks made 1 HP whatever their column's (Round, BRICK HP), so a
## hit breaks one.
func _play(number: int) -> void:
	Main.show_hub()
	level = Main.show_level(number)
	level.start(7)
	fx = level.fx
	round = level.round
	(load("res://tests/shots/fx.gd") as GDScript).soften(round)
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
	return of.squares() + of._shapes.size() + of._marks.size() + of._pools.size() + of._pops.size() + of._paths.size() + of._asked.size() \
			+ of._ways.size() + of._lingers.size() + of._stuck.size() + of._crosses.size() + of._windups.size() + of._rails.size()


func _seam_and_clear() -> void:
	await _play(1)
	t.check(fx.get_child_count() == 9, "Fx has nine layers and no node per effect")
	for layer: Node2D in fx.get_children():
		t.check(layer.z_index >= 1 and layer.z_index <= 99, "%s is at z 1 to 99 (it is at %d)" % [layer.name, layer.z_index])
	t.check(fx.z_index == 0, "Fx itself stays at z 0")

	_combo(round, 20)
	round.blast(Vector2i(46, 4), 64.0)
	t.check(not fx.frozen and fx._strength > 0.0 and fx.heat > 0.0, "a blast shakes and does not freeze, and the combo heats up")
	_crit(_soft(round))  # so there is a freeze for clear() to end
	for i in 3:
		await t.tree().physics_frame
	await t.tree().process_frame
	t.check(fx.squares() > 0 and not fx._shapes.is_empty() and not fx._pools.is_empty() and not fx._paths.is_empty(),
			"a blast leaves squares, shockwaves and a light pool, and the ball has a trail")
	t.check(fx._pops.is_empty(),
			"in a combo the coins do not pop up: they come in the HUD's cash-out (%d pop-ups)" % fx._pops.size())
	t.check(main._bloom > 0.0, "and the bloom is up")
	t.check(fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.BLAST_OUTER) and fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.RING_BOOST),
			"the inner shockwave is lit and the outer one is an unlit echo of it")
	var dim := Fx._lit(Palette.COINS, 0.4)
	t.check(is_equal_approx(dim.a, 0.4) and is_equal_approx(dim.r, Palette.COINS.r) and Fx._lit(Palette.COINS, 2.0).a == 1.0 and Fx._lit(Palette.COINS, 2.0).r < Fx._lit(Palette.COINS, 8.0).r,
			"a fade lowers a lit colour's brightness first and its alpha only under a strength of 1")
	t.check(fx._paths.size() == round.balls.size() and fx._paths[round.balls[0].id].size() <= Fx.TRAIL_SAMPLES, "every ball has a path for its trail, of TRAIL_SAMPLES at most")

	var heard := round.brick_broken.get_connections().size()
	fx.clear()
	t.check(_count(fx) == 0 and fx.get_child_count() == 9, "clear() leaves no effect (%d left)" % _count(fx))
	t.check(fx.shake == Vector2.ZERO and not fx.frozen and fx.heat == 0.0, "clear() leaves no shake, no freeze and no heat")
	t.check(main._bloom == 0.0 and is_equal_approx(main.env.glow_intensity, Main.GLOW), "clear() puts the bloom back to rest")
	t.check(round.brick_broken.get_connections().size() == heard - 1, "clear() stops listening to the round")
	round.blast(Vector2i(32, 5), 64.0)
	await t.tree().process_frame
	t.check(_count(fx) == 0 and not fx.frozen, "a cleared Fx shows nothing of a round it no longer watches")

	# A round nobody else holds is freed the moment Fx lets go of it.
	var lone := Round.new(Levels.read(1).board, Progress.snapshot(), 7)
	var held: WeakRef = weakref(lone)
	fx.watch(lone)
	lone.blast(Vector2i(38, 3), 64.0)
	lone.step(1.0 / 120.0, 0.0)
	fx._process(1.0 / 60.0)
	lone = null
	t.check(held.get_ref() != null, "Fx reads the round it watches")
	fx.clear()
	t.check(held.get_ref() == null, "clear() lets go of the round: it is freed")


## A crit, as a ball's hit on `brick` gives one. It freezes the game; an explosion no longer does.
func _crit(brick: Brick) -> void:
	round.crit.emit(round.balls[0], brick)
	round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)


func _freeze() -> void:
	await _play(1)
	round.blast(Vector2i(38, 3), 64.0)
	t.check(not fx.frozen, "an explosion does not freeze the game")
	_crit(_soft(round))
	t.check(fx.frozen, "a crit does")
	var left := round.clock
	await t.tree().create_timer(0.3).timeout
	t.check(not fx.frozen and round.clock > left, "the freeze ends by itself, well inside the second the level case waits")

	await _play(1)
	_crit(_soft(round))
	fx._process(Fx.CRIT_FREEZE * 0.5)
	t.check(fx.frozen, "a freeze lasts CRIT_FREEZE")
	fx._process(Fx.CRIT_FREEZE)
	t.check(not fx.frozen, "and no longer")
	_crit(_soft(round))
	fx._process(Fx.FREEZE_GAP * 0.5)
	_crit(_soft(round))
	t.check(not fx.frozen, "a second and a third big hit inside FREEZE_GAP do not freeze again")
	fx._process(Fx.FREEZE_GAP)
	_crit(_soft(round))
	t.check(fx.frozen, "after FREEZE_GAP the next one does")
	fx.frozen = false
	fx._hold = 0.0
	fx.frozen = true
	fx._process(1.0)
	t.check(fx.frozen, "a freeze somebody else holds is left alone")
	_crit(_soft(round))
	fx._process(1.0)
	t.check(fx.frozen, "also when a freeze of Fx's own ends while it is held")
	fx.frozen = false


## Chain Lightning (073 round 3's pick): a bolt a jump with a node at each end of the first, a shake under the procs'
## cap and no freeze; it re-jags while it flickers and is gone after ARC_LIFE.
func _arcs() -> void:
	await _play(1)
	var marks := fx._marks.size()
	round.arced.emit(Vector2(400, 100), Vector2(528, 100), true)
	var bolt: Fx.Bolt = fx._bolts[0]
	var line := bolt.runs[0]
	t.check(fx._bolts.size() == 1 and line.size() == Fx.ARC_KINKS + 1 and line[0] == Vector2(400, 100) and line[-1] == Vector2(528, 100)
			and fx._marks.size() == marks + 2 and not fx.frozen and fx._strength > 0.0 and fx._strength <= Fx.PROC_SHAKE_TOP,
			"a jump draws a bolt from end to end, the first a node at each, and shakes under the procs' cap (%.2f)" % fx._strength)
	fx._process(Fx.ARC_FLICKER * 1.5)
	t.check(bolt.runs[0] != line, "the bolt re-jags while it flickers")
	fx._process(Fx.ARC_LIFE)
	t.check(fx._bolts.is_empty(), "and is gone after ARC_LIFE")


## Frag (225's D): a spent charge winds up the ball, and its throw rings, lights and shakes; where a shard lands it sticks, a ring and a cross
## burst, SHARD_CHIPS blue squares fly and the screen shakes, and a brick that held swells and flashes its edge; one
## that broke has only the break's picture past that. No freeze.
func _shards() -> void:
	await _play(1)
	var ball: Ball = round.balls[0]
	round.frag_spent.emit(ball)  # a hit spent one: its corner marks close on the ball till the throw
	var wound := fx._windups.has(ball.id)
	var shapes := fx._shapes.size()
	var pools := fx._pools.size()
	fx._strength = 0.0
	round.frag_thrown.emit(ball)
	t.check(wound and not fx._windups.has(ball.id) and fx._shapes.size() == shapes + 2 and fx._pools.size() == pools + 1
			and fx._strength > 0.0 and not fx.frozen,
			"a spent charge winds up the ball, and its throw ends that and sets off a muzzle ring and echo, a pool and a shake")
	var brick: Brick = _plain(round)[0]
	brick.hp = 5.0
	var marks := fx._marks.size()
	var live := fx._live
	shapes = fx._shapes.size()
	var shake := fx._strength
	var at := brick.rect().position + Vector2(0, 20)
	round.shard_hit.emit(brick, at, Vector2.RIGHT)
	t.check(fx._marks.size() == marks + 2 and fx._live == live + Fx.SHARD_CHIPS and fx._shapes.size() == shapes + 1
			and fx._crosses.size() == 1 and fx._stuck.size() == 1 and fx._strength > shake and not fx.frozen,
			"a shard's hit on a brick that holds sticks, rings, crosses, throws its blue squares, shakes, and swells and edges the brick")
	round.board.take(brick)
	round.shard_hit.emit(brick, at, Vector2.RIGHT)
	t.check(fx._marks.size() == marks + 2 and fx._live == live + Fx.SHARD_CHIPS * 2 and fx._stuck.size() == 2,
			"and on one that broke, no swell and no edge")


func _bloom() -> void:
	t.check(Fx.heat_of(0) == 0.0 and Fx.heat_of(1) == 0.0 and Fx.heat_of(Fx.COMBO_TOP) == 1.0 and Fx.heat_of(Fx.COMBO_TOP * 3) == 1.0,
			"heat is 0 with no combo and 1 from COMBO_TOP on")
	var before := 0.0
	for count in range(2, Fx.COMBO_TOP + 1):
		t.check(Fx.heat_of(count) > before, "heat climbs with every break up to COMBO_TOP (at %d)" % count)
		before = Fx.heat_of(count)

	await _play(2)
	var plain := _plain(round)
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
	_crit(plain[2])
	fx._process(0.0)
	t.check(main._bloom > Fx.HEAT_BLOOM, "and a crit still flashes on top of that (%.2f)" % main._bloom)
	fx._process(1.0)

	# The combo runs out: the round says so, and the bloom comes down over half a second, not at once.
	round.combo.time_left = 1.0 / 240.0
	for i in 3:
		await t.tree().physics_frame
	t.check(round.combo.count == 0 and fx.heat == 0.0, "the heat is gone when the combo ends")
	fx._kick = 0.0
	fx._glow = 1.0
	fx._process(0.1)
	t.check(main._bloom < Fx.HEAT_BLOOM and main._bloom > Fx.HEAT_BLOOM * 0.5, "the bloom comes down smoothly (%.2f a tenth of a second on)" % main._bloom)
	fx._process(1.0)
	t.check(main._bloom == 0.0, "and is back at rest within the second")

	# Bricks cross the loss line: their squares and a ring at the paddle.
	fx.clear()
	fx.watch(round)
	var crossed: Array[Brick] = [Brick.new()]
	crossed[0].at = Board.square(Vector2i(2, 3))
	round.crossed.emit(crossed)
	fx._process(0.0)
	t.check(fx._shapes.size() == 1 and fx.squares() > 0, "bricks crossing the loss line leave squares and a ring at the paddle")

	# The round ends in the middle of a combo.
	_combo(round, 30)
	fx._process(1.0)
	round._end(Round.End.LINE)
	for i in 3:
		await t.tree().physics_frame
	t.check(round.over and fx.heat == 0.0, "the heat is gone when the round ends, so the Summary opens over a calm picture")
	t.check(round.reason == Round.End.LINE and fx._shapes.size() >= round.balls.size() and fx.squares() > 0, "the boss crossing the loss line leaves a ring and squares at every ball")


## The combo's fire and its mark: the heat ramp, the mark on hits that hold, the doublings and what a full list
## drops, the step flare, and the calm shake of breaks.
func _combo_marks() -> void:
	var stops := Palette.HEAT
	t.check(Palette.fire(0.0) == Palette.COINS and Palette.fire(-1.0) == Palette.COINS and Palette.fire(1.0).is_equal_approx(stops[2]) and Palette.fire(3.0).is_equal_approx(stops[2]),
			"the fire is amber with no heat and red from the top")
	t.check(Palette.fire(0.5).is_equal_approx(stops[1]), "orange halfway")
	var quarter := Palette.fire(0.25)
	t.check(quarter.g < stops[0].g and quarter.g > stops[1].g, "and blended between the stops")
	var top := Palette.fire_text(1.0)
	t.check(Palette.fire_text(0.0) == Palette.COINS and Palette.fire_text(Palette.HEAT_TEXT_LAG) == Palette.COINS and Palette.fire_text(0.3) == Palette.fire(0.3 - Palette.HEAT_TEXT_LAG),
			"the numbers' fire is amber until the lag, then runs that far behind the fire")
	t.check(top.is_equal_approx(Palette.fire(Palette.HEAT_TEXT)) and top.g < stops[0].g and top.g > stops[1].g, "and stops between amber and orange")
	var cooler := range(1, 101).filter(func(i: int) -> bool: return Palette.fire_text(i / 100.0).g > Palette.fire_text((i - 1) / 100.0).g)
	t.check(cooler.is_empty(), "and never cools as the heat rises %s" % [cooler])

	await _play(2)
	var plain := _plain(round)
	var rings := func() -> Array[Fx.Shape]: return fx._marks.filter(func(s: Fx.Shape) -> bool: return s.width > 0.0)
	# A hit that holds has the mark, smaller; with no combo yet there is none.
	plain[0].hp = 3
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

	# A ring more for each doubling, each DOUBLING_GAP further out and a little longer.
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
	var last := plain[12].rect().get_center()
	t.check(fx._marks.size() == Fx.SHAPES and fx._marks[-1].at == last and fx._marks.filter(func(s: Fx.Shape) -> bool: return s.at == last).size() == 7,
			"a burst at 640 fills the %d marks and keeps the newest: the last brick's flash, ring and doublings" % Fx.SHAPES)

	# A multiplier step flares a plus, and no special ring; the flash stays.
	fx._process(1.0)
	fx._kick = 0.0
	var shapes := fx._shapes.size()
	var step := round.stats.combo_breaks_per_step
	_combo(round, step * 9 - 1)
	round.hit_brick(plain[13], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._stepped and fx._multiplier == 10, "the hit steps the multiplier to 10")
	fx._process(0.0)
	var flare := fx._shapes.slice(shapes)
	var at := plain[13].rect().get_center()
	t.check(flare.size() == 3 and flare.all(func(s: Fx.Shape) -> bool: return s.width == 0.0 and s.at.is_equal_approx(at) and s.colour == Palette.fire(Fx.heat_of(step * 9))),
			"a step flares three filled shapes of fire at the brick (%d)" % flare.size())
	t.check(flare.size() == 3 and flare[0].to == Vector2(Fx.FLARE_ARM.y * 2.0, Fx.FLARE_WIDTH.y) and is_equal_approx(flare[1].to.y, flare[0].to.x * Fx.FLARE_TALL) and flare[2].to == Vector2.ZERO,
			"a row's arm, a column's arm %.1f of it, and a square shrinking to nothing" % Fx.FLARE_TALL)
	t.check(not fx._shapes.any(func(s: Fx.Shape) -> bool: return s.to.x == Fx.SPECIAL_RING) and fx._kick > 0.0, "no special ring, and the flash stays")

	# At full heat a break adds BREAK_SHAKE, no more, and breaks stop at BREAK_SHAKE_TOP; a blast goes past it,
	# heat and all, but procs alone stop at PROC_SHAKE_TOP; a crit goes past that.
	_combo(round, Fx.COMBO_TOP)
	fx._strength = 0.0
	round.hit_brick(plain[14], Round.Cause.BALL, Vector2.RIGHT)
	t.check(is_equal_approx(fx._strength, Fx.BREAK_SHAKE), "a break's shake does not grow with the heat (%.2f)" % fx._strength)
	for i in range(15, 30):
		round.hit_brick(plain[i], Round.Cause.BALL, Vector2.RIGHT)
	t.check(is_equal_approx(fx._strength, Fx.BREAK_SHAKE_TOP), "breaks alone stop at %.1f (%.2f)" % [Fx.BREAK_SHAKE_TOP, fx._strength])
	round.blast(_cell(plain[40]), 64.0)
	var one := fx._strength
	for i in 4:
		round.blast(_cell(plain[41 + i]), 64.0)
	t.check(one > Fx.BREAK_SHAKE_TOP and is_equal_approx(fx._strength, Fx.PROC_SHAKE_TOP),
			"a blast shakes past it, and blasts alone stop at %.1f (%.2f, then %.2f)" % [Fx.PROC_SHAKE_TOP, one, fx._strength])
	_crit(_soft(round))
	t.check(fx._strength > Fx.PROC_SHAKE_TOP, "a crit still shakes past that (%.2f)" % fx._strength)


## How far toward `colour` (unlit) a thing drawn at `alpha` over the backdrop shows on screen, on the red channel:
## 2D blends in linear light, so this is not `alpha` (see Fx's FADES).
static func shows(colour: Color, alpha: float) -> float:
	var back := Palette.BASE.srgb_to_linear()
	var seen := back.lerp(colour.srgb_to_linear(), alpha).linear_to_srgb()
	return (seen.r - Palette.BASE.r) / (colour.r - Palette.BASE.r)


## The combo's fire (fire.gd), on level 3: out under HOT, its bottom row alone as it lights, past half the field at the
## top, and what a step of it costs there; a ball's break sends up a flame only while it burns; the round's end and clear()
## put it out.
func _fire() -> void:
	await _play(3)  # the biggest field, for the cost
	seed(3)  # the fire cools at random (a lit cell climbed past row 3 at HOT in about 2% of unseeded runs); with its
	# flicker on its own steps, not the wall clock, the seed fixes every step
	var fire := fx._fire
	var steps := func(n: int) -> void:
		for i in n:
			fire.process(1.0 / ComboFire.STEP, fx.heat)

	_combo(round, ComboFire.FROM - 1)
	steps.call(40)
	t.check(not fire.burning and fire.ground.empty and fire.embers.is_empty(), "under HOT there is no fire")
	round.hit_brick(_soft(round), Round.Cause.BALL, Vector2.RIGHT)
	t.check(fire.flames.empty, "and a ball's break sends up no flame")

	_combo(round, ComboFire.FROM)
	steps.call(40)
	t.check(fire.burning and not fire.ground.empty and _burns_above(fire.ground) <= 3, "at HOT it lights with its bottom rows alone (%d)" % _burns_above(fire.ground))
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

	round._end(Round.End.LINE)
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
func _soft(of: Round) -> Brick:
	for brick in of.board.bricks:
		if not brick.boss and brick.hp == 1:
			return brick
	return null


## The round's level bricks, front to back.
static func _plain(of: Round) -> Array[Brick]:
	var plain := of.board.bricks.filter(func(b: Brick) -> bool: return not b.boss)
	plain.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	return plain


## The brick cell a brick's top square is in.
static func _cell(b: Brick) -> Vector2i:
	return Vector2i(b.at.x, b.at.y >> 2)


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
		var brick: Brick = _plain(round)[0]
		brick.hp = 3
		_combo(round, 8)
		round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
		fx._process(1.0 / 60.0)
		t.check(fx._stamp == null and not fx.frozen, "%s: x9 is no milestone" % ["calm" if calm else "wild"])
		var shapes := fx._shapes.size()
		var stepped := 3 if 10 % round.stats.combo_breaks_per_step == 0 else 0  # hit 10 is also a step to a new multiplier
		round.hit_brick(brick, Round.Cause.BALL, Vector2.RIGHT)
		fx._process(1.0 / 60.0)
		t.check(fx._stamp != null and fx._stamp.text == "10" and fx._stamp.colour == Palette.fire_text(fx.heat), "%s: x10 stamps its count in the fire's text colour" % ["calm" if calm else "wild"])
		t.check(fx.frozen and is_equal_approx(fx._hold, Fx.MILESTONE_FREEZE), "%s: and freezes the game for %.2f s" % ["calm" if calm else "wild", Fx.MILESTONE_FREEZE])
		t.check(fx._strength >= Fx.MILESTONE_SHAKE, "%s: and shakes it at %.1f at least (%.2f)" % ["calm" if calm else "wild", Fx.MILESTONE_SHAKE, fx._strength])
		var flash := fx._shapes.any(func(s: Fx.Shape) -> bool: return s.boost == Fx.MILESTONE_FLASH and s.to == fx._field.size)
		var ring := fx._shapes.any(func(s: Fx.Shape) -> bool: return s.to == Vector2.ONE * Fx.MILESTONE_RING.y)
		if calm:
			t.check(fx._kick == 0.0 and not flash and ring and fx._shapes.size() == shapes + 1 + stepped, "calm: no bloom kick and no flash, the shockwave stays (beside the three shapes of a step to a new multiplier, if the milestone is one)")
		else:
			t.check(fx._kick == Fx.MILESTONE_KICK and flash and ring and fx._shapes.size() == shapes + 2 + stepped, "wild: the bloom kicked to the top, the arena flashed and a shockwave (beside a step's three shapes, if any)")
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
	var brick: Brick = _plain(round)[0]
	brick.hp = 3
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
## Coin pop-ups show only outside a combo, so these checks play with combos off.
func _pop_ups() -> void:
	await _play(1)
	round.stats.combo_rank = 0.0
	var broke := [0]  # what the breaks paid: a brick the blast only dents pops nothing
	round.brick_broken.connect(func(_b: Brick, _cause: Round.Cause, _d: Vector2, n: int) -> void: broke[0] += n)
	round.blast(Vector2i(46, 4), 64.0)
	var coined := fx._pops.filter(func(p: Fx.Pop) -> bool: return p.coins > 0)
	t.check(coined.size() == 1 and broke[0] > 0 and coined[0].coins == broke[0] and coined[0].text == "+%d" % broke[0],
			"one pop-up carries everything a frame's breaks paid (%s for %d)" % [coined[0].text if coined else "none", broke[0]])

	await _play(3)
	round.stats.combo_rank = 0.0
	var plain := _plain(round)
	var cells := plain.map(_cell)
	var first: Vector2i = cells.filter(func(c: Vector2i) -> bool: return [1, 2, 3].all(func(x: int) -> bool: return c + Vector2i(x, 0) in cells) and c.y > 1)[0]
	round.hit_brick(round.board.brick(first), Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	round.hit_brick(round.board.brick(first + Vector2i.RIGHT), Round.Cause.BALL, Vector2.RIGHT)
	fx._process(1.0 / 60.0)
	t.check(fx._pops.size() == 1 and fx._pops[0].coins == round.coins, "coins from the brick next door, a frame later, join the pop-up that is there (%d pop-ups)" % fx._pops.size())
	round.hit_brick(plain[-1], Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._pops.size() == 2, "a break far away starts its own")
	fx._process(Fx.POP_JOIN)
	round.hit_brick(round.board.brick(first + Vector2i(2, 0)), Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx._pops.size() == 3, "and so does one next door after POP_JOIN")

	await _play(3)
	round.stats.combo_rank = 0.0
	round.blast(Vector2i(24, 2), 64.0)
	t.check(not fx._pops.is_empty() and round.board.zoom() < 1.0 and fx._text.get_global_transform().get_scale().is_equal_approx(Vector2.ONE),
			"on a zoomed level a pop-up is still drawn one font pixel to one screen pixel")


func _calm() -> void:
	await _play(1)
	Settings.reduce_flashing = true
	round.stats.combo_rank = 0.0  # so the coins pop up
	round.blast(Vector2i(46, 4), 64.0)
	fx._process(1.0 / 60.0)
	t.check(fx._pools.is_empty(), "reduce flashing: no light pool")
	var tagged := round.board.bricks[0]
	tagged.hp = 2
	round.hit_brick(tagged, Round.Cause.BALL, Vector2.RIGHT)
	round.hit_brick(tagged, Round.Cause.BALL, Vector2.RIGHT)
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
	t.check(fx._pools.size() == 1, "and so is the pool, the moment the setting changes")
	var wild := _widest_shake()
	t.check(calm <= Fx.SHAKE * Fx.SHAKE_CALM and wild > Fx.SHAKE * Fx.SHAKE_CALM and wild <= Fx.SHAKE,
			"reduce flashing halves the shake (%.0f px against %.0f)" % [calm, wild])
	t.check(fx.shake == fx.shake.round(), "the shake is in whole pixels, so text stays sharp")


## A hit on the boss shoves it and springs it home; its kill ends the round with slow motion and no clear rings,
## then explodes.
func _boss() -> void:
	await _play(2)
	round.hit_brick(round.boss, Round.Cause.BALL, Vector2.RIGHT)
	t.check(fx.boss_hit == 0.0 and fx.boss_was == 0.0, "a hit on the boss starts its shove")
	fx._process(Fx.BOSS_RISE)
	var peak := fx.boss_knock()
	fx._process(Fx.BOSS_BACK)
	t.check(is_equal_approx(peak, Fx.BOSS_KNOCK) and fx.boss_knock() == 0.0, "it is knocked %.0f units back, then home" % Fx.BOSS_KNOCK)
	var violet := func(s: Fx.Shape) -> bool: return s.colour == Palette.brick(round.boss)
	round.boss.hp = 1
	round.hit_brick(round.boss, Round.Cause.BALL, Vector2.RIGHT)
	round.step(1.0 / 120.0, round.paddle.y)
	t.check(round.over and not fx._shapes.any(violet) and not fx._shapes.any(func(s: Fx.Shape) -> bool: return s.colour == Palette.PLAYER),
			"the kill ends the round with no rings yet, and never the clear's")
	var before := fx.boss_hit
	fx._process(0.1)
	t.check(is_equal_approx(fx.boss_hit - before, 0.1 * Fx.KILL_PACE), "its slow motion runs the effects at %.1f" % Fx.KILL_PACE)
	fx._process(Fx.KILL_SLOW)
	t.check(fx._shapes.filter(violet).size() == Fx.KILL_RINGS.size(), "then it explodes")


## A heavy level (LevelMove.heavy, Blocks) lands harder: a bigger shake, and its squares only off a block's front.
func _heavy() -> void:
	Main.show_hub()
	level = Main.show_level(10)
	level.start(7)
	fx = level.fx
	round = level.round
	round.held = false  # the clock runs with the ball kept on the paddle, so the blocks stand till their first landing (10.9 s at 32 rows)
	await t.tree().process_frame
	t.check(round.board.heavy(), "Blocks, level 10, is a heavy level")
	_land_next()
	var counts: Array = fx._asked.map(func(a: Array) -> float: return a[3])
	t.check(fx._strength >= Fx.HEAVY_SHAKE and counts.has(Fx.HEAVY_SPARKS) and counts.has(0.0) and not counts.has(Fx.SHIFT_SPARKS),
			"its blocks land with a shake of %.1f and %d squares off each front face only" % [Fx.HEAVY_SHAKE, Fx.HEAVY_SPARKS])


## Steps the round to its next landing and lands it (Fx._land) on no squares, swells or shake from before.
func _land_next() -> void:
	while fx._landing_at > round.clock and round.clock < 20.0:
		round.step(1.0 / 60.0, round.paddle.y)
	fx._asked.clear()
	fx._marks.clear()
	fx._strength = 0.0
	fx._land()


## The preset picker (src/debug/looks.gd): 069's seven and three for each level's pattern; each level opening on its
## look (436), the owner's pick, which F1 shows lit; and the game's six beats as switches that a preset sets and that
## turn their effect off. Ends on today's look.
func _looks() -> void:
	t.check(Looks.presets["069"].size() == 7, "the picker has 069's seven presets")
	for n in range(1, Levels.count() + 1):
		var pattern := Levels.read(n).title.to_lower()
		t.check(Looks.presets.get(pattern, []).size() == 3, "and three of level %d's own (%s)" % [n, pattern])
		Main.show_level(n)
		var pick: Dictionary = _preset(pattern, PICKS[pattern])
		t.check(Looks.matches(pick), "level %d (%s) opens on its look, %s" % [n, pattern, pick.name])
	var picker: Looks = (load("res://src/debug/looks.gd") as GDScript).new()
	t.add_child(picker)
	await _play(10)
	var f1 := InputEventKey.new()
	f1.physical_keycode = Looks.KEY
	f1.pressed = true
	picker._input(f1)
	var lit := picker._win.find_children("*", "Button", true, false).filter(
			func(b: Button) -> bool: return b is not CheckButton and b.button_pressed).map(func(b: Button) -> String: return b.text)
	t.check(picker._win.visible and picker._pattern == "blocks" and lit == ["Freight"],
			"F1 opens the picker on the presets of the level open, its look lit")
	while not _glows() and round.clock < 10.0:
		round.step(1.0 / 60.0, round.paddle.y)
	var glowed := _glows()
	var quiet: Dictionary = Looks.presets["069"][1]
	picker._pick(quiet)
	t.check(Looks.matches(quiet) and _on() == ["hitFlash", "breakFx"],
			"Quiet leaves only the hit flash and the break pop on, and is lit")
	t.check(glowed and not _glows(), "a brick about to step glows, and with the warning glow off it does not")
	_land_next()
	t.check(fx._asked.is_empty() and fx._strength == 0.0 and fx._marks.is_empty(), "a landing then has no shake, squares or swell")
	picker._flip(false, "breakFx")
	t.check(not Looks.matches(quiet), "a switch flipped by hand darkens the preset")
	var brick: Brick = _plain(round)[0]
	fx._on_brick_broken(brick, Round.Cause.BLAST, Vector2.RIGHT, 0)
	t.check(fx._asked.is_empty(), "with the break pop off a break throws no squares")
	Fx.use_look(Looks.presets["069"][0].on)
	t.check(_on() == BEATS, "Today puts the six beats back on, the ideas off")
	await t.tree().process_frame  # the panel builds, as after a pick
	picker.free()


## The preset named `name` among 069's and `pattern`'s own.
func _preset(pattern: String, name: String) -> Dictionary:
	return (Looks.presets["069"] + Looks.presets[pattern]).filter(func(p: Dictionary) -> bool: return p.name == name)[0]


## The switches on, in Fx.looks' order.
func _on() -> Array[String]:
	return Fx.looks.keys().filter(func(id: String) -> bool: return Fx.looks[id])


## The ideas that change a brick's shape (428), switches off in today's look, in the picture only. On Columns a brick
## sliding toward the paddle is drawn longer along its way and thinner, its front face kept, with a smear behind it,
## and squashed as it lands, then as it stands; a wall the boss lays is folded in its face, unfolds out of it once
## past halfway, and swells as it turns solid. On every level's own motion a sliding brick is drawn stretched and
## smeared, and one coming into view or laid unfolds.
func _brick_shapes() -> void:
	await _play(1)
	Fx.looks.stretch = true
	Fx.looks.smear = true
	var r := Middle.untouched(Levels.read(1).board, 0)
	fx.watch(r)
	var face := r.board.size().x
	var sliding := func(b: Brick) -> bool:
		return b != r.boss and not b.ghost and b.place(r.clock).end.x < face - 64.0 and fx._sliding(b) >= 0.0 and fx._sliding(b) < b.slid_for * 0.5
	while not r.board.bricks.any(sliding) and r.clock < 20.0:
		r.step(Brick.TICK, r.paddle.y)
	var b: Brick = r.board.bricks.filter(sliding)[0]
	var rect := b.place(r.clock)
	var drawn := fx.look(b, rect)
	var trail := fx.smear(b, drawn)
	t.check(drawn.size.x > rect.size.x and drawn.size.y < rect.size.y and drawn.position.x == rect.position.x
			and trail.position.x == drawn.end.x and trail.size.x > 0.0, "with stretch and smear, a sliding brick is drawn long and thin, its front kept, a smear behind it")
	while fx._landed(b) < 0.0:
		r.step(Brick.TICK, r.paddle.y)
	rect = b.place(r.clock)
	drawn = fx.look(b, rect)
	t.check(drawn.size.x < rect.size.x and drawn.size.y > rect.size.y and drawn.position.x == rect.position.x
			and not fx.smear(b, drawn).has_area(), "as it lands it squashes, and trails nothing")
	for i in ceili(Fx.SQUASH_TIME / Brick.TICK):
		r.step(Brick.TICK, r.paddle.y)
	t.check(fx.look(b, b.place(r.clock)) == b.place(r.clock), "then it is drawn as it stands")

	Fx.looks.stretch = false
	Fx.looks.smear = false
	Fx.looks.unfold = true
	var wall: Array[Brick] = []
	while wall.is_empty() and r.clock < 120.0:  # a wall laid in view, still in the boss's face
		r.step(Brick.TICK, r.paddle.y)
		var boss_at := r.boss.place(r.clock).position.x
		if boss_at < face:
			wall.assign(r.board.bricks.filter(func(w: Brick) -> bool: return w.ghost and w.place(r.clock).get_center().x >= boss_at))
	var folded := wall.all(func(w: Brick) -> bool: return not fx.look(w, w.place(r.clock)).has_area())
	var g := wall[0]
	while g.place(r.clock).get_center().x >= r.boss.place(r.clock).position.x:
		folded = folded and not fx.look(g, g.place(r.clock)).has_area()
		r.step(Brick.TICK, r.paddle.y)
	folded = folded and not fx.look(g, g.place(r.clock)).has_area()  # its centre just past the face: it starts to unfold
	r.step(Brick.TICK, r.paddle.y)
	rect = g.place(r.clock)
	var at := r.boss.place(r.clock).position.x
	drawn = fx.look(g, rect)
	t.check(folded and drawn.has_area() and is_equal_approx(drawn.end.x, at) and drawn.size.x < at - rect.position.x,
			"with unfold in, a laid ghost is folded in the boss's face, then grows out of it")
	for i in ceili(Fx.UNFOLD_TIME / Brick.TICK):
		r.step(Brick.TICK, r.paddle.y)
	t.check(fx.look(g, g.place(r.clock)) == g.place(r.clock), "and is drawn where it stands %.2f s later" % Fx.UNFOLD_TIME)
	while wall.any(func(w: Brick) -> bool: return w.ghost):
		r.step(Brick.TICK, r.paddle.y)
	fx._marks.clear()
	for w in wall:
		fx.look(w, w.place(r.clock))
	t.check(fx._marks.size() == wall.filter(r.board.in_view).size() and not fx._marks.is_empty(),
			"each brick of the wall swells as it turns solid (the arrival swell)")

	Fx.looks.stretch = true
	Fx.looks.smear = true
	for n in range(1, Levels.count() + 1):
		r = Middle.untouched(Levels.read(n).board, 0)
		fx.watch(r)
		var seen := {}
		# Teeth's laid teeth grow out of the walls (421) and Scatter's boss prints its ghosts in place (418): none comes past a face
		if r.board.advance.waves == LevelMove.Waves.TEETH or r.board.noise:
			seen.unfold = true
		while r.clock < 70.0 and seen.size() < 3:  # level 3's boss lays only its last pair, from ~61 s (417)
			r.step(Brick.TICK * 6, r.paddle.y)
			for x: Brick in r.board.bricks:
				if x == r.boss or x.loose():
					continue
				rect = x.place(r.clock)
				drawn = fx.look(x, rect)
				if drawn.has_area() and drawn.size != rect.size and not fx._unfolds.has(x):
					seen.stretch = true
				if fx.smear(x, drawn).has_area():
					seen.smear = true
			if not fx._unfolds.is_empty():
				seen.unfold = true
		t.check(seen.size() == 3, "on level %d a sliding brick is drawn stretched and smeared, and one unfolds into view (%s)" % [n, seen.keys()])
	Fx.use_look(Looks.presets["069"][0].on)


## Whether any brick on screen glows before its step (LevelArena._step_glow).
func _glows() -> bool:
	var arena := level.get_node("Arena") as LevelArena
	return round.board.bricks.any(func(b: Brick) -> bool: return arena._step_glow(b) > 0.0)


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
	var most := Fx.DEBRIS + 1.0 + 4 * Fx.BLAST_SPARKS * (1.0 + Fx.MORE_SPARKS)
	t.check(fx.squares() > 100 and fx.squares() <= most and most < Fx.PARTICLES, "the burst adds no more squares than a frame may, and fewer than there are (%d of %d)" % [fx.squares(), most])
	t.check(fx._marks.size() <= 4 * (2 + Fx.doublings(round.combo.count)), "a burst leaves no mark on each brick: only the four a ball broke flash and ring, with their doublings (%d)" % fx._marks.size())
	t.check(fx._shapes.size() >= 7 and fx._shapes.size() <= Fx.SHAPES, "its four blasts' shockwaves are all there (%d)" % fx._shapes.size())
	t.check(fx._pools.size() <= Fx.POOLS and fx._pops.size() <= Fx.POPS, "pools and pop-ups stay under their caps")

	var cells := round.board.bricks.map(_cell)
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
	var watched := Round.new(board, stats, 11)
	var bare := Round.new(board, stats, 11)
	watcher.watch(watched)
	for i in 1500:
		for one: Round in [watched, bare]:
			if not one.balls.is_empty():
				one.step(1.0 / 120.0, one.balls[0].pos.y)
		if i % 2 == 0:
			watcher._physics_process(1.0 / 120.0)
			watcher._process(1.0 / 60.0)
	var same := watched.coins == bare.coins and watched.clock == bare.clock and watched.board.bricks.size() == bare.board.bricks.size() and watched.balls.size() == bare.balls.size() and watched.over == bare.over
	for i in mini(watched.balls.size(), bare.balls.size()):
		same = same and watched.balls[i].pos == bare.balls[i].pos
	t.check(same and watched.tally.best_combo > 3, "a watched round plays exactly like one nobody watches (%d coins against %d)" % [watched.coins, bare.coins])
	watcher.free()


## The ideas that move a brick's picture (Fx.picture, 427), all on, for 10 s of every level, a round watched beside one
## nobody watches: the two play the same, and no brick in view is drawn further from where the rules have it than its
## own move (Brick.slid) and the ideas' own reach.
func _pictures() -> void:
	Main.show_hub()
	for id in Fx.PICTURE:
		Fx.looks[id] = true
	var reach := Fx.LEAN.x + Fx.OVERSHOOT.x + Fx.ELASTIC.x + Fx.SHIVER + Fx.BOB.x + Fx.RECOIL.x
	var stats := Progress.snapshot()
	for n in range(1, Levels.count() + 1):
		var watcher := Fx.new()
		t.add_child(watcher)
		var board := Levels.read(n).board
		var watched := Round.new(board, stats, 11)
		var bare := Round.new(board, stats, 11)
		watcher.watch(watched)
		var far := 0.0  # the furthest a picture strayed past its move
		for i in 600:
			for one: Round in [watched, bare]:
				if not one.balls.is_empty():
					one.step(1.0 / 60.0, one.balls[0].pos.y)
			watcher._physics_process(1.0 / 60.0)
			watcher._process(1.0 / 60.0)
			for b in watched.board.bricks:
				if b.place(watched.clock).position.x < watched.board.size().x:
					far = maxf(far, watcher.picture(b).length() - b.slid.length())
		var same := watched.clock == bare.clock and watched.coins == bare.coins and watched.board.bricks.size() == bare.board.bricks.size()
		for k in mini(watched.board.bricks.size(), bare.board.bricks.size()):
			same = same and watched.board.bricks[k].place(watched.clock) == bare.board.bricks[k].place(bare.clock)
		t.check(same and far <= reach, "on level %d every idea that moves a picture leaves the rules alone, and none draws a brick further than its move and %.0f units from where they have it (%.1f)" % [n, reach, far])
		watcher.free()
	Fx.use_look(Looks.presets["069"][0].on)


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
		var watched := Round.new(board, stats, 7)
		var alone := Round.new(board, stats, 7)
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
		t.check(spent[1] == 9 and squares > 100, "all nine layers drew the burst (%d did, %d squares)" % [spent[1], squares])
		drawing = mini(drawing, spent[0])

		spent[0] = 0
		spent[1] = 0
		from = Time.get_ticks_usec()
		watcher._process(1.0 / 60.0)
		var updating := Time.get_ticks_usec() - from
		await t.tree().process_frame
		await t.tree().process_frame
		t.check(spent[1] == 9, "and the frame after it")
		later = mini(later, updating + spent[0])
		watcher.free()
	var frame := maxi(handlers - bare, 0) + dealing + drawing
	print("fx: the worst burst costs %.2f ms of script in its frame (handlers %.2f, dealing it out %.2f, drawing %.2f) and %.2f ms the frame after; the round's own work in that step is %.2f ms"
			% [frame / 1000.0, maxi(handlers - bare, 0) / 1000.0, dealing / 1000.0, drawing / 1000.0, later / 1000.0, bare / 1000.0])
	t.check(frame < BUDGET and later < BUDGET, "the worst burst stays under %d ms of script a frame (%.2f, then %.2f)" % [BUDGET / 1000, frame / 1000.0, later / 1000.0])
