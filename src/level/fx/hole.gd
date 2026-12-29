class_name HoleLook
extends RefCounted
## The Black hole's look (docs/art.md, "Black hole"): 264's old look for the entry, 278's inside-out square for the
## exit, and 281's Spaghetti for the balls they take and fire. Built only from the round's hole signals and the state
## it reads, as Fx is, on the round's clock, so a ball wound out lands on the exit's edge as the rules fire it.
##
## Fx owns one: watch() and clear() with its own, broken() from its brick_broken, process() every frame,
## draw_under() on a layer under the bricks (the pull's rings and the exit's) and draw() on one over them (the
## swallowed bricks, the hole, the held balls' strands, the trails they leave and each ball's streak). Its rings, squares and shakes are Fx's own. A free ball's
## stretch is drawn by LevelArena from stretch(). Sizes are in units, times in seconds.
##
## Spaghetti: a free ball inside the pull stretches along its way; a ball taken winds in along a square spiral to its
## track inside the hole, a bright streak behind it, then goes round as a white strand, evenly spaced with the rest
## (on two tracks past TRACKS); at the exit each in turn winds out to the edge at the bearing of its way and leaves.

const ORBIT := 4.0  ## Rad/s the held strands go round, the hole's spin
const SPIRAL := 0.55  ## A ball's wind-in,
const TURNS := 1.25  ## and the turns it adds over the orbit, fast at the edge, easing as it tightens
const TRACK_IN := 5.0  ## The strands' track, this far inside the hole's edge,
const TRACKS := 6  ## and past this many held, every other one on a track at half that
const STRAND := 14.0  ## A strand's tail at most, tapering back from a HEAD square
const HEAD := 3.0
const STREAK := 0.12  ## The last part of a wind's path is a bright streak this long in time, up to STREAK_WIDE wide,
const STREAK_WIDE := 3.5
const GHOST := 0.9  ## and the rest a 1-unit trail, GHOST_ALPHA at first, fading over this
const GHOST_ALPHA := 0.3
const STRETCH := 1.6  ## Nearing the hole: a ball's stretch is (how far into the pull, by square distance) to this,
const RELAX := 0.35  ## and one just fired settles square over this
const RINGS := 3  ## The pull's dim rings falling in, RING_GAP apart, each RING_FALL long
const RING_GAP := 0.5
const RING_FALL := 1.5
const RING_ALPHA := 0.5
const FRAME := 3.0  ## The entry's sky frame, brighter by HOLD_GLOW while it holds a ball
const HOLD_GLOW := 2.0
const CORE := 4.0  ## Its sky centre, blinking BLINK times a second in its LAST second
const BLINK := 6.0
const LAST := 1.0
const FLASH := 0.2  ## A take or a fire flashes the frame, fading over this
const OPEN := 0.2  ## The exit opens over this
const EXIT_RINGS := 96.0  ## Its dim rings rise out of it to this, each EXIT_RISE long
const EXIT_RISE := 0.9
const EXIT_EDGE := 2.0
const WAY := 64.0  ## The next ball's way, a dash in the Guide's look growing to this before it goes
const SWALLOW := 0.35  ## A brick the entry breaks turns, shrinks and falls in under the core over this
const STREAK_PIP := 4.0  ## A ball's streak: a square for each crit it needs but the last, PIP_GAP apart, PIP_ABOVE over it
const PIP_GAP := 7.0
const PIP_ABOVE := 15.0
## One-shots, Fx's: [from, to, width, life] each.
const OPENING := Vector4(24, 42, 3, 0.25)
const TAKE := Vector4(72, 0, 2, 0.15)  ## from this times the hole's size to the hole's side
const COLLAPSE := Vector4(1, 0, 3, 0.2)  ## from the hole's side to nothing
const BLAST := Vector4(1, 2, 2, 0.35)  ## from its side to twice the blast's reach, at Round.HOLE_BLAST_WAIT
const FIRE := Vector4(32, 50, 3, 0.25)
const EXIT_CLOSE := Vector4(32, 96, 1.5, 0.35)
const OPEN_SHAKE := 0.2
const BLAST_SHAKE := 0.25
const FIRE_SHAKE := 0.08
const FIRE_SPARKS := 8
const FIRE_THROW := Vector2(16, 60)
const FIRE_SIZE := Vector2(2, 4)
## The round's signals it hears, each by _on_<signal>; Fx hands it brick_broken (broken()).
const HEARD: Array[StringName] = [&"hole_opened", &"hole_took", &"hole_fired", &"hole_closed"]


## A held ball's place: its bearing from the hole's centre and its distance, on a square (_on).
class Strand:
	var a := 0.0
	var r := 0.0
	var r0 := 0.0  ## Where its wind-in started
	var taken := 0.0  ## The clock it was taken at
	var unwind := INF  ## The clock its wind-out started, at the exit; INF before
	var a0 := 0.0  ## Its bearing and distance then, and the turn to its way
	var rs := 0.0
	var turn := 0.0


## A brick the entry broke, falling in.
class Swallowed:
	var rect: Rect2
	var colour: Color
	var to: Vector2
	var at := 0.0  ## The clock it broke at


var _fx: Fx
var _round: Round
var _clock := 0.0  ## The round's, as process() last saw it
var _spin := 1.0  ## The way the hole turns: the exit turns the other way
var _flash := 0.0
var _strands: Dictionary[Ball, Strand] = {}
var _ghosts: Dictionary[Ball, PackedVector3Array] = {}  ## Each wind's path: x, y and the clock, oldest first
var _fired: Dictionary[Ball, float] = {}  ## The clock each ball was fired at, while it settles
var _swallowed: Array[Swallowed] = []


func _init(fx: Fx) -> void:
	_fx = fx


func watch(round: Round) -> void:
	_round = round
	_clock = round.clock
	for sig in HEARD:
		round.connect(sig, Callable(self, "_on_" + sig))


func clear() -> void:
	if _round:
		for sig in HEARD:
			_round.disconnect(sig, Callable(self, "_on_" + sig))
	_round = null
	_strands.clear()
	_ghosts.clear()
	_fired.clear()
	_swallowed.clear()


## How stretched `ball` is, 0 to 1: nearing the entry, or just fired from the exit. LevelArena draws it from this.
func stretch(ball: Ball) -> float:
	if _round == null:
		return 0.0
	var out := clampf(1.0 - (_clock - _fired.get(ball, -INF)) / RELAX, 0.0, 1.0)
	var h := _round.hole
	if h == null or h.exit:
		return out
	var d := _square(ball.pos - h.pos)
	return maxf(out, pow(clampf((h.pull() - d) / (h.pull() - h.half()), 0.0, 1.0), STRETCH))


func process() -> void:
	if _round == null:
		return
	var dt := _round.clock - _clock
	_clock = _round.clock
	_flash = maxf(_flash - dt / FLASH, 0.0)
	for ball: Ball in _fired.keys():
		if _clock - _fired[ball] >= RELAX:
			_fired.erase(ball)
	for ball: Ball in _ghosts.keys():
		var path := _ghosts[ball]
		while path.size() and _clock - path[0].z > GHOST:
			path.remove_at(0)
		if path.is_empty():
			_ghosts.erase(ball)
	while _swallowed and _clock - _swallowed[0].at > SWALLOW:
		_swallowed.pop_front()
	var h := _round.hole
	if h == null or not h.open or dt <= 0.0:
		return
	var n := h.held.size()
	if h.exit and n and _strands[h.held[0]].unwind == INF and _clock >= h.next - Round.EXIT_GAP:
		var s := _strands[h.held[0]]  # the next to go winds out to the edge at the bearing of its way
		s.unwind = _clock
		s.a0 = s.a
		s.rs = s.r
		s.turn = fposmod((h.held[0].dir.angle() - s.a) * _spin, TAU)
		if s.turn < PI:
			s.turn += TAU
	const RUSH := 3.0 * TURNS * TAU / SPIRAL
	for i in n:
		var ball := h.held[i]
		var s := _strands[ball]
		var track := _track(h, i, n)
		var winding := true
		if s.unwind < INF:
			var u := clampf((_clock - s.unwind) / Round.EXIT_GAP, 0.0, 1.0)
			s.r = s.rs + (h.half() + HEAD - s.rs) * u * u
			s.a = s.a0 + _spin * s.turn * (0.7 * u * u + 0.3 * u)
		elif _clock - s.taken < SPIRAL:
			var u := (_clock - s.taken) / SPIRAL
			s.r = s.r0 + (track - s.r0) * (1.0 - pow(1.0 - u, 3.0))
			s.a += _spin * dt * (ORBIT + RUSH * (1.0 - u) * (1.0 - u))
		else:
			winding = false
			s.r += (track - s.r) * minf(1.0, 5.0 * dt)
			var off := wrapf(_clock * ORBIT * _spin + i * TAU / n - s.a, -PI, PI)
			s.a += _spin * ORBIT * dt + off * minf(1.0, 2.5 * dt)
		if winding:
			var at := _on(h.pos, s.a, s.r)
			var path: PackedVector3Array = _ghosts.get(ball, PackedVector3Array())
			path.append(Vector3(at.x, at.y, _clock))
			_ghosts[ball] = path


func _on_hole_opened(h: Round.Hole) -> void:
	if h.exit:
		for ball in h.held:  # the strands bloom out of its centre
			_strands[ball].r = 0.0
		_fx._shape(_fx._shapes, h.pos, Vector2.ONE * TAKE.x, Vector2.ONE * 2.0 * h.half(), Palette.PLAYER, TAKE.z, OPEN)
		return
	_spin = 1.0 if randf() < 0.5 else -1.0
	_fx._shape(_fx._shapes, h.pos, Vector2.ONE * OPENING.x, Vector2.ONE * OPENING.y, Palette.PLAYER, OPENING.z, OPENING.w)
	_fx._shake(OPEN_SHAKE)


## A ball taken starts its wind-in just outside the edge: where it touched, ahead of the opener along its way, or at
## the bearing of the brick a Rebirth ball came from. Its approach lingers as the start of its trail.
func _on_hole_took(ball: Ball) -> void:
	var h := _round.hole
	var s := Strand.new()
	var off := ball.pos - h.pos
	var opener := _square(off) < 1.0
	s.a = ball.dir.angle() if opener else off.angle()
	s.r0 = maxf(0.0 if opener else _square(off), h.half() + HEAD)
	s.r = s.r0
	s.taken = _clock
	_strands[ball] = s
	var path := PackedVector3Array()
	var trail: PackedVector2Array = _fx._paths.get(ball.id, PackedVector2Array())
	for k in range(trail.size() - 1, -1, -1):
		path.append(Vector3(trail[k].x, trail[k].y, _clock - k / float(Engine.physics_ticks_per_second)))
	_ghosts[ball] = path
	_fx._paths.erase(ball.id)
	_flash = 1.0
	_fx._shape(_fx._shapes, h.pos, Vector2.ONE * TAKE.x * h.size, Vector2.ONE * 2.0 * h.half(), Palette.PLAYER, TAKE.z, TAKE.w)


func _on_hole_fired(ball: Ball) -> void:
	var h := _round.hole
	_strands.erase(ball)
	_fired[ball] = _clock
	_flash = 1.0
	_fx._shape(_fx._shapes, h.pos, Vector2.ONE * FIRE.x, Vector2.ONE * FIRE.y, Palette.PLAYER, FIRE.z, FIRE.w)
	for i in FIRE_SPARKS:
		_fx._square(Rect2(ball.pos, Vector2.ZERO), Palette.PLAYER, ball.dir, FIRE_THROW, FIRE_SIZE, 0.45)
	_fx._shake(FIRE_SHAKE)


func _on_hole_closed(h: Round.Hole) -> void:
	var side := Vector2.ONE * 2.0 * h.half()
	if h.exit:
		_fx._shape(_fx._shapes, h.pos, side, Vector2.ZERO, Palette.PLAYER, EXIT_EDGE, OPEN)
		_fx._shape(_fx._shapes, h.pos, Vector2.ONE * EXIT_CLOSE.x, Vector2.ONE * EXIT_CLOSE.y, Palette.PLAYER_DIM, EXIT_CLOSE.z, EXIT_CLOSE.w).boost = 1.0
		return
	_spin = -_spin
	_fx._shape(_fx._shapes, h.pos, side, Vector2.ZERO, Palette.PLAYER, COLLAPSE.z, COLLAPSE.w)
	_fx._shape(_fx._shapes, h.pos, side, Vector2.ONE * 2.0 * BLAST.y * h.reach(), Palette.PLAYER, BLAST.z, BLAST.w, Round.HOLE_BLAST_WAIT)
	_fx._shake(BLAST_SHAKE)


## A brick broke (Fx's brick_broken): one the entry's pulse broke falls in.
func broken(brick: Brick, cause: Round.Cause) -> void:
	if cause != Round.Cause.HOLE or _round.hole == null or _round.hole.exit or brick == _round.boss:
		return
	var s := Swallowed.new()
	s.rect = brick.place(_round.clock).grow(-1.0)
	s.colour = Palette.brick(brick)
	s.to = _round.hole.pos
	s.at = _clock
	_swallowed.append(s)


func draw_under(on: Node2D) -> void:
	var h := _round.hole if _round else null
	if h == null or not h.open:
		return
	var age := _clock - h.opened
	if h.exit:
		var opening := _opening(h)
		for j in RINGS:
			var u := fposmod(age + 0.3 * j, EXIT_RISE) / EXIT_RISE  # fposmod: it opens up to TIME_SLOP early
			var half := h.half() + (EXIT_RINGS - h.half()) * sqrt(u)
			_box(on, h.pos, half, 1.0, Color(Palette.PLAYER_DIM, 0.45 * (1.0 - u) * opening))
		return
	var reach := h.pull()
	for j in RINGS:  # three dim rings falling in from the pull's reach, as bright as the pull where they are
		var t := age - RING_GAP * j
		if t < 0.0:
			continue
		var u := fmod(t, RING_FALL) / RING_FALL
		var half := reach - (reach - h.half()) * u * u
		_box(on, h.pos, half, 1.0, Color(Palette.PLAYER_DIM, RING_ALPHA * (1.0 - half / reach)))


func draw(on: Node2D) -> void:
	if _round == null:
		return
	for s in _swallowed:
		var e := pow((_clock - s.at) / SWALLOW, 3.0)
		on.draw_set_transform(s.rect.get_center().lerp(s.to, e), _spin * 3.0 * e)
		var size := s.rect.size * (1.0 - e)
		on.draw_rect(Rect2(-size * 0.5, size), Fx._lit(s.colour, Palette.LIT * (1.0 - 0.3 * e)))
	on.draw_set_transform(Vector2.ZERO)
	var h := _round.hole
	if h and h.open:
		if h.exit:
			_draw_exit(on, h)
		else:
			_draw_entry(on, h)
		_draw_strands(on, h)
	for path: PackedVector3Array in _ghosts.values():
		for i in range(1, path.size()):
			if path[i].z - path[i - 1].z > 0.03:
				continue
			var age := _clock - path[i].z
			var width := 1.0 + STREAK_WIDE * (1.0 - age / STREAK) if age < STREAK else 1.0
			var alpha := 1.0 - 0.5 * age / STREAK if age < STREAK else GHOST_ALPHA * (1.0 - age / GHOST)
			on.draw_line(Vector2(path[i - 1].x, path[i - 1].y), Vector2(path[i].x, path[i].y), Color(Palette.BALL, alpha), width)
	if _round.stats.black_hole <= 0.0:
		return
	var pips := int(_round.stats.black_hole_streak) - 1
	for ball in _round.balls:  # a square for each crit of its streak but the last: sky for those it has
		var at := _fx._drawn_at(ball) + Vector2((-pips * 0.5 + 0.5) * PIP_GAP, -PIP_ABOVE)
		for k in pips:
			var lit := k < ball.streak
			on.draw_rect(Rect2(at + Vector2(k * PIP_GAP, 0.0) - Vector2.ONE * STREAK_PIP * 0.5, Vector2.ONE * STREAK_PIP),
					Palette.lit(Palette.PLAYER) if lit else Palette.PLAYER_DIM)


func _draw_entry(on: Node2D, h: Round.Hole) -> void:
	var half := h.half()
	on.draw_rect(h.rect(), Palette.BASE)
	var glow := Palette.LIT * ((HOLD_GLOW + _flash) if h.held else 1.0)
	_box(on, h.pos, half - FRAME * 0.5, FRAME, Palette.lit(Palette.PLAYER, glow))
	if h.ends - _clock > LAST or sin(_clock * BLINK * TAU) > 0.0:
		on.draw_rect(Rect2(h.pos, Vector2.ZERO).grow(CORE * 0.5), Palette.lit(Palette.PLAYER))


func _draw_exit(on: Node2D, h: Round.Hole) -> void:
	var half := h.half() * _opening(h)
	on.draw_rect(Rect2(h.pos, Vector2.ZERO).grow(half), Palette.PLAYER_DIM)
	_box(on, h.pos, half - EXIT_EDGE * 0.5, EXIT_EDGE, Palette.lit(Palette.PLAYER))
	if _flash > 0.0:
		_box(on, h.pos, half + 4.0 * (1.0 - _flash), EXIT_EDGE, Fx._lit(Palette.PLAYER, Palette.LIT * _flash))
	on.draw_rect(Rect2(h.pos, Vector2.ZERO).grow(CORE * 0.5), Palette.BASE)
	if h.held and _clock > h.next - Round.EXIT_GAP:
		var way := h.held[0].dir
		var u := clampf((_clock - h.next + Round.EXIT_GAP) / Round.EXIT_GAP, 0.0, 1.0)
		var edge := h.edge(way)
		on.draw_dashed_line(edge, edge + way * WAY * u, Color(Palette.PLAYER, LevelArena.GUIDE_ALPHA), LevelArena.GUIDE_WIDTH,
				LevelArena.GUIDE_DASH)  # the Guide's dash


## The held balls as white strands, a head and a tail back along the track, shorter the more share it.
func _draw_strands(on: Node2D, h: Round.Hole) -> void:
	var n := h.held.size()
	var share := ceili(n / 2.0) if n > TRACKS else n
	for ball in h.held:
		var s := _strands[ball]
		var at := _on(h.pos, s.a, s.r)
		var winding := s.unwind < INF or _clock - s.taken < SPIRAL
		if not winding:
			var span := minf(STRAND, 8.0 * s.r / share * 0.55) / maxf(s.r, 2.0)
			var from := at
			for j in range(1, 9):
				var to := _on(h.pos, s.a - _spin * span * j / 8.0, s.r)
				on.draw_line(from, to, Color(Palette.BALL, 1.0 - 0.8 * j / 8.0), 2.0 - j / 8.0)
				from = to
		var side := HEAD + (1.0 if winding else 0.0)
		on.draw_rect(Rect2(at, Vector2.ZERO).grow(side * 0.5), Palette.lit(Palette.BALL, Palette.LIT_BALL))


## How far the exit has opened, 0 to 1, easing out over OPEN.
func _opening(h: Round.Hole) -> float:
	return 1.0 - pow(1.0 - minf((_clock - h.opened) / OPEN, 1.0), 3.0)


## The track of the i-th of `n` held balls, from the centre.
static func _track(h: Round.Hole, i: int, n: int) -> float:
	var r := maxf(2.0, h.half() - TRACK_IN)
	return r * 0.5 if n > TRACKS and i % 2 else r


## The point at bearing `a` on the square of half-side `r` round `centre`.
static func _on(centre: Vector2, a: float, r: float) -> Vector2:
	var way := Vector2.from_angle(a)
	return centre + way * r / _square(way)


## The larger of a vector's two parts: its distance on a square.
static func _square(v: Vector2) -> float:
	return maxf(absf(v.x), absf(v.y))


## A square outline `width` wide on the line of half-side `half` round `at`.
static func _box(on: Node2D, at: Vector2, half: float, width: float, colour: Color) -> void:
	on.draw_rect(Rect2(at, Vector2.ZERO).grow(half), colour, false, width)
