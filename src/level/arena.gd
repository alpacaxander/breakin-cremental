class_name LevelArena
extends Node2D
## The level screen's Arena node: a round drawn in round units (see Board, "TO THE SCREEN"). It sits at ORIGIN
## plus the effects' shake, scaled by the board's zoom. It reads the round and never changes it.
##
## Each child is one z layer (the numbers are fx.gd's seam). A layer has no script: it is drawn from here through
## its `draw` signal, and only when what it shows has changed.
##   Backdrop     0  the backdrop (BACKDROP), the walls, and    every frame
##                   the loss line as bricks near it
##   BoardView   10  every brick, in one draw                  when a brick is hit or broken, and every frame a
##                                                             moving level glows or slides, the boss is shoved
##                                                             or trembles (_boss)
##
## A MOVING LEVEL (Round, MOVING LEVELS) moves in the rules at once, wave by wave; the picture catches up. For
## Fx.SHIFT_WARN s before a body's step (Round.step_in) its paddle-side face glows brighter, holding while it waits.
## On each `shifted` what moved is drawn from the columns it moved back, easing onto its place over Fx.SHIFT_SLIDE s
## from its own step by the round's clock: the picture lags the rules, so a ball can meet a face drawn a little behind, never pass
## through a drawn brick. Fx lands it. On `thrown` the boss's throw is drawn the same way, each brick flying in from
## the boss's face to its place over THROW_FLY s.
##   PaddleView  10  the paddle, cut off at the walls          every frame
##   BallViews   20  the Guide's line while a ball waits, the  every frame of Play
##                   cannons and the balls
##   Fx              the effects, last, so their children sort between these (src/level/fx/fx.gd)
##
## BACKDROP (docs/art.md, "Backdrop"). Faint, in the level's tint (Palette.tint), and further away the further back
## it is drawn, so the bricks sit over it. From the back: the tint over the whole screen (level.gd), a vignette of
## RINGS steps lighter toward the middle, the level's motif (level.gd `motif`: drawn at half the bricks' size,
## stepping MOTIF_RATE of the columns the field steps, by Round.moved, once a cycle as its first wave steps, and easing
## in as the bricks slide; while no round runs, in the Summary, it goes on stepping on the level's own rhythm, its
## LevelMove's `first`, `by` and `every`, and Play carries on from where it is), then the dust (half of it nearer:
## bigger, brighter and twice as fast) drifting toward the paddle a unit at a time, and the clusters crawling that
## way along the grid's lines. The dust and the clusters thin out over THIN units from the paddle side. All of it
## runs on the screen's clock, so it moves in every phase and holds still only under the pause panel.
##
## The round steps 120 times a second and the screen draws at its own rate, so the paddle and the balls
## are drawn between where they were one step ago and where they are now (remember()). That is one step, 8 ms,
## behind the rules, and it is what keeps them steady on a display that is not 60 or 120 Hz.

## Where the grid's top left corner is on screen, and the arena's frame around it: the paddle lane (Board.LANE_PX)
## on the left, the walls round the rest, under the 84 px top bar (plan/mockups/r/047-4-play-screen-pause.html).
## The back wall's outer edge is x 1256, the top bar's right edge.
const ORIGIN := Vector2(110, 94)
const GRID := Vector2(1140, 608)  ## The grid on screen at every level size (Board, "TO THE SCREEN")
const WALL := 6.0  ## The walls' thickness, in screen pixels at every level size
const FRAME := Rect2(ORIGIN - Vector2(Board.LANE_PX, WALL), GRID + Vector2(Board.LANE_PX + WALL, WALL * 2.0))
const STRIPE := 4.0  ## The paddle's blue stripe, in units
## The backdrop (BACKDROP). A share is how far toward its colour a thing shows on screen; it is drawn at alpha
## share ^ Fx.SCREEN_GAMMA. Sizes and speeds are in units, so they zoom with the level.
const RINGS := 4  ## The vignette's rings, each a square (64 units) in from the last at the sides, half one at top and bottom
const RING := 0.09  ## and each this share further toward the tint's light
const MOTIF_RATE := 0.5
const MOTIF_SHARE := {&"columns": 0.2, &"pairs": 0.49, &"checker": 0.14}
const DUST := 260
const DUST_GRAIN := 3.0  ## Dust sits on a grid this many units apart
const DUST_NEAR := Vector3(3.0, 0.6, 8.0)  ## A near speck's size in units, its share, and its speed in units a second
const DUST_FAR := Vector3(2.0, 0.35, 4.0)
const CLUSTERS := 7  ## Runs of 3 to 5 squares
const CLUSTER := 4.0  ## A cluster's square and its step, in units: CROSSING steps from one grid line to the next
const CROSSING := 16
const CLUSTER_RATE := 4.0  ## Steps a second
const CLUSTER_TURN := 0.3  ## The chance at each crossing that a cluster turns up or down for one square
const CLUSTER_SHARE := 0.52
const THIN := 128.0
## The loss line (Round, THE LOSS LINE): danger red, this many screen pixels wide, lit in as the nearest level brick
## comes within LINE_NEAR units of it (4 brick widths) and gone while none is that close.
const LINE_WIDTH := 2.0
const LINE_NEAR := Round.LOSS_LINE
## The Return Lane's edge (Round.return_edge), with a copy owned: a dashed line of unlit dim blue, in units.
const LANE_WIDTH := 2.0
const LANE_DASH := Vector2(8.0, 16.0)  ## A dash's length and the step from one to the next
const SHIELD_CAP := 2.0  ## The lit cap at each growing end of a Shield layer growing back, in units
## A booster (Round, BOOSTERS; 155's Valve P, 156's T Bare before One-Way), in units: a chevron's depth and height and
## its stroke, One-Way's face down the back side, and the seconds a pass widens the chevrons (twice the stroke) and
## a closing face swells by VALVE_SWELL and fades.
const CHEVRON := Vector2(6.0, 10.0)
const CHEVRON_LINE := 2.0
const VALVE_FACE := 4.0
const VALVE_FLASH := 0.15
const VALVE_SWELL := 6.0
const VALVE_PALE := 0.4  ## How far toward TEXT the closing face's swell is
const VALVE_COOL := 0.3  ## How far toward lit a live chevron is while its booster cools: dim, but its charges still show
## The Guide's line (Round.guide): blue dashes this long and thick, in units, half see-through so it stays under the bloom.
const GUIDE_DASH := 6.0
const GUIDE_WIDTH := 2.0
const GUIDE_ALPHA := 0.5
## A brick the boss throws (Round, THE BOSS) flies in from its face to its place over this many seconds, easing out.
const THROW_FLY := 0.25
## The cannons (Round, THE CANNON; 279's Breech), in units: a shot kicks the barrel back this far over its time, and slides
## the block back along its rod this far, out over the first time and home over the second, a new round dropping in.
const RECOIL := 3.0
const RECOIL_TIME := 0.12
const BLOCK_SLIDE := 8.0
const BLOCK_TIMES := Vector2(0.05, 0.2)

var round: Round

## Where each ball (by id) and the paddle were one step ago.
var _was: Dictionary[int, Vector2] = {}
var _was_paddle := 0.0
## A moving level's last step: what moved, and the clock it moved at.
var _slid: Dictionary[Brick, Vector2] = {}  # what moved: how many columns, and the round's clock it moved at
var _slid_until := -INF  # the round's clock the last of them is at rest
var _flying: Dictionary[Brick, float] = {}  # the bricks of the last throw: units right of its place each starts
var _thrown_at := -INF
var _wall := 0.0  # the back wall's x after the last step (Round.back_wall), how far it moved then, in units, and when
var _wall_slid := 0.0
var _wall_at := -INF
var _glowing := false  # a brick glowed in the last draw (_step_glow)
var _moving := false  # glowing or sliding last frame: one more redraw puts it at rest
var _burns := false  # a brick burned in the last draw: its edge flickers, so it is drawn every frame
var _valves := false  # a booster flashed, cooled or closed in the last draw, so it is drawn every frame
## The level being shown, for its tint and motif; null draws violet with no motif.
var level: LevelData
var _time := 0.0  # the backdrop's clock (BACKDROP), the screen's
var _crawl := 0.0  # time towards the clusters' next step
var _dust: Array[Vector2] = []
var _clusters: Array[Dictionary] = []  # each {trail: Array[Vector2i] in steps, head first, size, dir: -1 up, 1 down, 0 left, left: steps to go}
var _rng := RandomNumberGenerator.new()
var _moved_was := 0  # Round.moved as last seen
## The columns the motif has stepped, the columns of its last step and the _time it stepped at, and while no round
## runs, the _time of its next step on its own.
var _stepped := 0
var _step_by := 0
var _moved_at := -INF
var _next := 0.0
var _idle := false

@onready var fx: Fx = $Fx
@onready var _backdrop: Node2D = $Backdrop
@onready var _bricks: Node2D = $BoardView
@onready var _paddle: Node2D = $PaddleView
@onready var _balls: Node2D = $BallViews


func _ready() -> void:
	_backdrop.draw.connect(_draw_backdrop)
	_bricks.draw.connect(_draw_bricks)
	_paddle.draw.connect(_draw_paddle)
	_balls.draw.connect(_draw_balls)


## Draws `p_round` from now on.
func show_round(p_round: Round) -> void:
	round = p_round
	scale = Vector2.ONE * round.board.zoom()
	round.brick_hit.connect(_bricks.queue_redraw.unbind(3))
	round.brick_broken.connect(_bricks.queue_redraw.unbind(4))
	round.caught.connect(_bricks.queue_redraw.unbind(1))
	round.shifted.connect(_on_shifted)
	round.thrown.connect(_on_thrown)
	_slid.clear()
	_flying.clear()
	_wall = round.back_wall()
	_wall_slid = 0.0
	_wall_at = -INF
	_moved_was = round.moved
	_idle = false
	if _dust.is_empty():
		_scatter()
	remember()
	for layer: Node2D in [_backdrop, _bricks, _paddle, _balls]:
		layer.queue_redraw()
	_process(0.0)


## Notes where the paddle and the balls are. The level screen calls it on every physics tick, before
## it steps the round or decides not to, so a round that stands still is drawn still.
func remember() -> void:
	_was_paddle = round.paddle.y
	_was.clear()
	for ball: Ball in round.balls:
		_was[ball.id] = ball.pos


## A point of the screen (the level screen's own coordinates) in round units. The shake is left out.
func to_units(point: Vector2) -> Vector2:
	return (point - ORIGIN) / round.board.zoom()


func _process(delta: float) -> void:
	position = ORIGIN + fx.shake
	if round == null:
		return
	_time += delta
	_crawl += delta
	var idle := round.over
	var move := round.board.advance
	if move and idle:
		if not _idle:
			_next = _time + move.first
		elif _time >= _next:
			_stepped += move.by
			_step_by = move.by
			_moved_at = _time
			_next += move.every
	_idle = idle
	while _crawl >= 1.0 / CLUSTER_RATE:
		_crawl -= 1.0 / CLUSTER_RATE
		_step_clusters()
	_backdrop.queue_redraw()
	var p := round.paddle
	_paddle.position = Vector2(p.x - p.thickness, lerpf(_was_paddle, p.y, _between()) - p.length * 0.5)
	_paddle.queue_redraw()  # half of it can be past a wall, and the part past it is cut off
	_balls.queue_redraw()
	if round.clock >= _slid_until:
		_slid.clear()
	var moving := not _slid.is_empty() or _slide(_wall_at) > 0.0 or _fly() > 0.0 or _glowing or round.moved != _moved_was or fx.boss_hit < Fx.BOSS_BACK or _trembles() or _burns or _valves  # the boss's shove, a burn's flicker, a booster's face
	if moving or _moving:
		_bricks.queue_redraw()
	_moving = moving


func _on_shifted(bricks: Array[Brick], columns: int) -> void:
	if round.back_wall() != _wall:  # as a brick, the wall slides in from its last move only
		_wall_slid = _wall - round.back_wall()
		_wall_at = round.clock
	_wall = round.back_wall()
	for b in bricks:  # each wave slides from its own step
		_slid[b] = Vector2(columns, round.clock)
	_slid_until = round.clock + Fx.SHIFT_SLIDE
	if round.moved != _moved_was:
		_step_by = round.moved - _moved_was
		_stepped += _step_by
		_moved_was = round.moved
		_moved_at = _time
	_flying.clear()  # ponytail: a throw still in flight lands at once when the field steps under it
	_bricks.queue_redraw()


func _on_thrown(bricks: Array[Brick]) -> void:
	_flying.clear()
	for b in bricks:
		_flying[b] = round.boss_rect().position.x - b.rect().end.x  # its back on the boss's face
	_thrown_at = round.clock
	_bricks.queue_redraw()


## How much of its flight the last throw has still to go: 1 easing out to 0 over THROW_FLY s.
func _fly() -> float:
	var u := (round.clock - _thrown_at) / THROW_FLY
	return 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u)


## How much of its step what moved at the round's clock `at` is still drawn back: 1 easing out to 0. Times the
## columns it moved, that is how far right of its place it is drawn.
func _slide(at: float) -> float:
	var u := (round.clock - at) / Fx.SHIFT_SLIDE  # in 8 ms steps: smooth enough for 0.12 s
	return 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u)


## How far the glow before `brick`'s next step has come, 0 to 1 (Fx.SHIFT_WARN), held while it waits.
func _step_glow(brick: Brick) -> float:
	return clampf(1.0 - round.step_in(brick) / Fx.SHIFT_WARN, 0.0, 1.0)


# How far the picture is from the step before (0) to the last step (1).
func _between() -> float:
	return Engine.get_physics_interpolation_fraction()


func _draw_backdrop() -> void:
	var size := round.board.size()
	var grid := Rect2(Vector2.ZERO, size)
	var tint := Palette.tint(level.tint if level else &"violet")
	for k in range(1, RINGS + 1):
		var inset := Vector2(Board.BRICK.y, Board.BRICK.y * 0.5) * k
		_backdrop.draw_rect(Rect2(inset, size - inset * 2.0), tint[0].lerp(tint[1], 1.0 - pow(1.0 - RING, k)))
	if level:
		_draw_motif(level.motif, Color(tint[1], pow(MOTIF_SHARE.get(level.motif, 0.0), Fx.SCREEN_GAMMA)), grid)
	for i in _dust.size():
		var d := DUST_FAR if i % 2 else DUST_NEAR
		var at := Vector2(fposmod(_dust[i].x - floorf(_time * d.z), size.x), _dust[i].y)
		_backdrop.draw_rect(Rect2(at, Vector2(d.x, d.x)), Color(tint[2], pow(d.y * _thin(at.x), Fx.SCREEN_GAMMA)))
	for c in _clusters:
		for p: Vector2i in c.trail:
			var at := Vector2(p) * CLUSTER - Vector2.ONE * (CLUSTER * 0.5 - 1.0)  # centred on a 2-unit grid line
			_backdrop.draw_rect(Rect2(at, Vector2(CLUSTER, CLUSTER)), Color(tint[2], pow(CLUSTER_SHARE * _thin(at.x), Fx.SCREEN_GAMMA)))
	var px := 1.0 / round.board.zoom()
	var near := 1.0 - round.line_gap() / LINE_NEAR  # the loss line
	if near > 0.0:
		_backdrop.draw_rect(Rect2(Round.loss_line(round.board, round.stats) - LINE_WIDTH * px * 0.5, 0.0, LINE_WIDTH * px, size.y),
				Palette.lit(Color(Palette.DANGER, minf(near, 1.0))))
	if round.stats.return_lane >= 1.0:  # the Return Lane's edge
		var x := round.return_edge() - LANE_WIDTH * 0.5
		var y := 0.0
		while y < size.y:
			_backdrop.draw_rect(Rect2(x, y, LANE_WIDTH, minf(LANE_DASH.x, size.y - y)), Palette.PLAYER_DIM)
			y += LANE_DASH.y
	_draw_shield(size.y)
	# The walls keep their place and thickness on screen at every zoom. The back wall rides on the boss (_back), with
	# the screen's own tint behind it, so the arena shrinks.
	var frame := Rect2((FRAME.position - ORIGIN) * px, FRAME.size * px)
	var back := _back()
	frame.end.x = back + WALL * px
	_backdrop.draw_rect(Rect2(frame.end.x, frame.position.y, size.x - back, frame.size.y), tint[0])
	_backdrop.draw_rect(Rect2(frame.position, Vector2(frame.size.x, WALL * px)), tint[2])
	_backdrop.draw_rect(Rect2(frame.position.x, size.y, frame.size.x, WALL * px), tint[2])
	_backdrop.draw_rect(Rect2(back, frame.position.y, WALL * px, frame.size.y), tint[2])


## The Shield (076's C; Round, THE SHIELD): each layer up a lit blue strip; the one growing back a dim body growing
## from its middle out, with a lit cap at each growing end; as it lights it glows twice as wide for Fx.SHIELD_FLASH.
func _draw_shield(height: float) -> void:
	var lit := Palette.lit(Palette.PLAYER)
	var w := Round.SHIELD_STRIP
	for i in round.shield:
		_backdrop.draw_rect(Rect2(round.shield_face(i) - w, 0.0, w, height), lit)
	if round.shield < round.shield_layers():
		var grown := height * round.shield_charge / round.stats.shield_recharge
		var body := Rect2(round.shield_face(round.shield) - w, (height - grown) * 0.5, w, grown)
		_backdrop.draw_rect(body, Palette.PLAYER_DIM)
		if grown > SHIELD_CAP * 2.0:
			_backdrop.draw_rect(Rect2(body.position, Vector2(w, SHIELD_CAP)), lit)
			_backdrop.draw_rect(Rect2(body.position.x, body.end.y - SHIELD_CAP, w, SHIELD_CAP), lit)
	var flash := 1.0 - fx.shield_up / Fx.SHIELD_FLASH
	if flash > 0.0 and round.shield > 0:
		var boost := Palette.LIT if Settings.reduce_flashing else Fx.RING_BOOST
		_backdrop.draw_rect(Rect2(round.shield_face(round.shield - 1) - w * 1.5, 0.0, w * 2.0, height),
				Palette.lit(Color(Palette.PLAYER, flash), boost))


## The back wall's x as drawn: Round.back_wall, still sliding in with what moved at the last step (_slide), and
## shoved with the boss on its back (Fx.boss_knock).
func _back() -> float:
	return round.back_wall() + _slide(_wall_at) * _wall_slid + fx.boss_knock()


# The motif (BACKDROP) in `colour`, cut to `grid`. Each is its level's bricks' pattern at half size.
# ponytail: one per demo level, each tied to its level's pattern; a new level picks one or adds a match arm.
func _draw_motif(motif: StringName, colour: Color, grid: Rect2) -> void:
	var col := Board.BRICK.x
	var cols := float(round.board.cols)
	var sq := Board.BRICK.y
	var off := _motif_off()
	match motif:
		&"columns":  # a band 1.5 columns wide every 6, at half the bricks' 3 every 12
			var k := 4.5 + 6.0 * floorf(off / 6.0) - 6.0
			while k < cols + off + 6.0:
				_fill(Rect2((k - off) * col, 0, 1.5 * col, grid.size.y), grid, colour)
				k += 6.0
		&"pairs":  # in each empty brick row, two lines 1 unit thick in dashes 3 columns long every 6
			for row in range(1, round.board.rows / 2, 2):
				var d := 6.0 * floorf(off / 6.0) - 6.0
				while d < cols + off + 6.0:
					for y: float in [row * sq + sq * 0.3, row * sq + sq * 0.7 - 1.0]:
						_fill(Rect2((d - off) * col, y, 3.0 * col, 1.0), grid, colour)
					d += 6.0
		&"checker":  # squares of a square: 4 columns, half the bricks' 8
			var k := floori(off / 4.0) - 1
			while k * 4 < cols + off:
				for j in round.board.rows / 2:
					if posmod(k + j, 2) == 0:
						_fill(Rect2((k * 4 - off) * col, j * sq, 4 * col, sq), grid, colour)
				k += 1


# How many columns toward the paddle the motif is drawn: MOTIF_RATE of the columns it has stepped, its last step
# easing in as bricks slide (_slide).
func _motif_off() -> float:
	var u := (_time - _moved_at) / Fx.SHIFT_SLIDE
	var back := 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u) * _step_by
	return MOTIF_RATE * (_stepped - back)


func _fill(r: Rect2, clip: Rect2, colour: Color) -> void:
	r = r.intersection(clip)
	if r.has_area():
		_backdrop.draw_rect(r, colour)


# How much of the dust and the clusters shows at `x`: none at the paddle side, all from THIN units in.
func _thin(x: float) -> float:
	return clampf(x / THIN, 0.0, 1.0)


# Places the dust and the clusters for this board, the same every time for the same size.
func _scatter() -> void:
	var size := round.board.size()
	_rng.seed = round.board.rows
	for i in DUST:
		_dust.append(Vector2(floorf(_rng.randf() * size.x / DUST_GRAIN), floorf(_rng.randf() * size.y / DUST_GRAIN)) * DUST_GRAIN)
	for i in CLUSTERS:
		var head := Vector2i(_rng.randi_range(0, int(size.x / CLUSTER) - 1), CROSSING * _rng.randi_range(1, _lines()))
		var trail: Array[Vector2i] = []
		var n := _rng.randi_range(3, 5)
		for k in n:
			trail.append(head + Vector2i(k, 0))
		_clusters.append({trail = trail, size = n, dir = 0, left = 0})


# The grid's lines inside the board, top and bottom left out, that the clusters crawl on.
func _lines() -> int:
	return maxi(1, round.board.rows / 2 - 1)


# One step of every cluster: left along its line, at a crossing sometimes up or down a square instead, and once
# wholly past the paddle side, back in at the back wall on a line picked at random.
func _step_clusters() -> void:
	for c in _clusters:
		var head: Vector2i = c.trail[0]
		if c.dir == 0:
			head.x -= 1
			if head.x % CROSSING == 0 and head.x > 0 and _rng.randf() < CLUSTER_TURN:
				var up: bool = head.y > CROSSING
				var down: bool = head.y < _lines() * CROSSING
				c.dir = -1 if up and (not down or _rng.randf() < 0.5) else 1 if down else 0
				c.left = CROSSING
		else:
			head.y += c.dir
			c.left -= 1
			if c.left == 0:
				c.dir = 0
		c.trail.push_front(head)
		if c.trail.size() > c.size:
			c.trail.pop_back()
		if c.trail.all(func(p: Vector2i) -> bool: return p.x < -2):
			c.trail = [Vector2i(int(round.board.size().x / CLUSTER) + CROSSING, CROSSING * _rng.randi_range(1, _lines()))] as Array[Vector2i]
			c.dir = 0


func _draw_bricks() -> void:
	var board := round.board
	var fly := _fly()
	var px := 1.0 / board.zoom()
	_burns = false
	_valves = false
	_glowing = false
	for brick in board.bricks:
		# ponytail: a body is drawn as its whole rect(); draw each of its shape's rects once a level makes one that is not a rectangle.
		var rect := brick.rect()
		var turned := brick.loose()  # Jostle's: drawn in its crate's frame, uncut
		if turned:
			if not board.in_view(brick):
				continue
			rect = brick.box()
			_bricks.draw_set_transform_matrix(brick.crate.xform())
		else:
			if _slid.has(brick):
				rect.position.x += _slide(_slid[brick].y) * Board.SQUARE * _slid[brick].x
			if fly > 0.0 and _flying.has(brick):
				rect.position.x += fly * _flying[brick]
			rect = rect.intersection(board.grid())  # one coming into view is cut at the back wall
			if rect.size.x <= 2.0:
				continue  # waiting off screen on a moving level, or still wholly behind the back wall
		if brick == round.boss:
			_boss(rect, px)
			continue
		if brick.booster:
			_booster(rect, brick)
		else:
			_brick(rect, brick, px, Palette.lit_brick(brick))
		if brick.burn > 0.0:
			_smoulder(rect.grow(-1.0), 1.0 - brick.hp / brick.max_hp, px, brick.at.x + brick.at.y / 4)
		if turned:
			_bricks.draw_set_transform_matrix(Transform2D.IDENTITY)
			continue  # no step glow: it never steps on its own (Round, JOSTLE)
		var glow := _step_glow(brick)
		if glow > 0.0:
			_glowing = true
			_bricks.draw_rect(Rect2(rect.position + Vector2.ONE, Vector2(Fx.SHIFT_EDGE, rect.size.y - 2.0)),
					Palette.lit(Palette.brick(brick).lerp(Palette.TEXT, Fx.SHIFT_PALE * glow), Palette.LIT + Fx.SHIFT_GLOW * glow))


## `brick` in `rect`, 1 unit in on every side, holed by the share of its HP lost. A splitter with halves to leave
## (Brick.halves) shows that break only: a hairline across its middle, in the background's colour, one unit and at
## least a pixel thick (115's look C).
func _brick(rect: Rect2, brick: Brick, px: float, colour: Color) -> void:
	holed(_bricks, rect.grow(-1.0), 1.0 - brick.hp / brick.max_hp, px, colour)
	if brick.halves:
		var seam := maxf(1.0, px)
		_bricks.draw_rect(Rect2(rect.position.x, rect.get_center().y - seam * 0.5, rect.size.x, seam), Palette.BASE)


## A booster in `rect` (Round, BOOSTERS), 1 unit in: its dim body, unlit, and a lit chevron for each charge, spread
## evenly down it and pointing away from the paddle, the spent ones dark from the top. Before One-Way that is all
## (156's T Bare, the chevrons centred). With it (155's Valve P), a lit face down the back side: while the booster
## cools it fills back from its middle and the live chevrons dim, and as it closes it swells and fades, paler but for
## reduce flashing. A pass widens the chevrons for VALVE_FLASH s, at the brick's own light.
func _booster(rect: Rect2, brick: Brick) -> void:
	var body := rect.grow(-1.0)
	_bricks.draw_rect(body, Palette.PLAYER_DIM)
	var cool := Round.booster_cooldown(round.stats.booster_one_way)  # INF with no One-Way
	var one_way := cool < INF
	var left := brick.open_until - round.clock  # seconds it still cools; below 0, since it closed
	var cooling := one_way and left > 0.0
	var lit := Palette.lit_brick(brick)
	var x := body.get_center().x
	if one_way:
		var face := Rect2(body.end.x - VALVE_FACE, body.position.y, VALVE_FACE, body.size.y)
		x = (body.position.x + face.position.x) * 0.5
		var share := 1.0 - left / cool if cooling else 1.0
		_bricks.draw_rect(Rect2(face.position.x, face.get_center().y - face.size.y * share * 0.5, VALVE_FACE, face.size.y * share), lit)
		var fade := 1.0 + left / VALVE_FLASH  # 1 as it closes, 0 VALVE_FLASH s later
		if fade > 0.0 and fade <= 1.0:
			var pale := lit if Settings.reduce_flashing else Palette.lit(Palette.BOOSTER.lerp(Palette.TEXT, VALVE_PALE))
			_bricks.draw_rect(face.grow(VALVE_SWELL * fade * 0.5), Color(pale, fade))
			_valves = true
	var flash: bool = round.clock - brick.passed_at < VALVE_FLASH
	var line := CHEVRON_LINE * (2.0 if flash else 1.0) / sin(atan2(CHEVRON.y * 0.5, CHEVRON.x))  # across, for that stroke
	var live := Palette.PLAYER_DIM.lerp(Palette.BOOSTER, VALVE_COOL) if cooling else lit
	var n := int(brick.max_hp)
	for k in n:
		var at := Vector2(x, body.position.y + body.size.y * (k + 1) / (n + 1))
		var back := at - CHEVRON * 0.5 - Vector2(line * 0.5, 0.0)  # the top end's back corner
		var tip := Vector2(at.x + CHEVRON.x * 0.5 - line * 0.5, at.y)
		_bricks.draw_colored_polygon(PackedVector2Array([back, back + Vector2(line, 0.0), tip + Vector2(line, 0.0),
				back + Vector2(line, CHEVRON.y), back + Vector2(0.0, CHEVRON.y), tip]),
				Palette.BOOSTER_SPENT if k < brick.max_hp - brick.hp else live)
	_valves = _valves or cooling or flash


## The boss, `cells` on screen, with its last hit (Fx, the BOSS_ constants): knocked back and squashed, swelling
## and brighter as it flashes, its hole punched wider and the strip the hit took off lit. Near death it trembles.
func _boss(cells: Rect2, px: float) -> void:
	var boss := round.boss
	var age := fx.boss_hit
	var squash := Fx.BOSS_SQUASH * maxf(1.0 - age / Fx.BOSS_SQUASH_TIME, 0.0)
	var tremble := (px if int(_time * Fx.BOSS_TREMBLE) % 2 else -px) if _trembles() else 0.0
	var flash := maxf(1.0 - age / Fx.BOSS_FLASH_TIME, 0.0)
	var swell := Fx.BOSS_SWELL * flash - 1.0  # sideways only: its top and bottom stay inside the walls
	var outer := cells.grow_individual(swell - squash, -1.0, swell, -1.0)
	outer.position.x += fx.boss_knock() + tremble
	var boost := Palette.LIT if Settings.reduce_flashing else maxf(Palette.LIT, Fx.RING_BOOST * pow(flash, Fx.FADE))
	var punch := Fx.BOSS_PUNCH * maxf(1.0 - age / Fx.BOSS_PUNCH_TIME, 0.0)  # as a share of HP: units over the half width
	var lost := 1.0 - boss.hp / boss.max_hp + punch / (minf(outer.size.x, outer.size.y) * 0.5)
	holed(_bricks, outer, lost, px, Palette.lit(Palette.brick(boss), boost))
	if boss.burn > 0.0:
		_smoulder(outer, lost, px, 0.0)
	var strip := 1.0 - age / Fx.BOSS_STRIP_TIME
	if strip > 0.0:
		_frame(_bricks, hole_in(outer, lost, px), hole_in(outer, fx.boss_was, px),
				Color(Palette.lit(Palette.brick(boss).lerp(Palette.TEXT, Fx.BOSS_STRIP_PALE), Palette.LIT), strip))


## A burning brick, `outer`, with `lost` of its HP gone (Fx, the BURN_ constants; 073's Burn C): an orange line
## round its hole, or on a whole brick round the slit its first hole will open, flickering by `phase`; steady
## under reduce flashing.
func _smoulder(outer: Rect2, lost: float, px: float, phase: float) -> void:
	_burns = not Settings.reduce_flashing  # a steady edge needs no redraw
	var hole := hole_in(outer, maxf(lost, 1e-6), px)
	var flicker := 1.0 if Settings.reduce_flashing else lerpf(Fx.BURN_FLICKER, 1.0, 0.5 + 0.5 * sin(_time * Fx.BURN_RATE + phase))
	_frame(_bricks, hole.grow(Fx.BURN_EDGE).intersection(outer), hole, Palette.lit(Palette.BURN, Palette.LIT * flicker))


## True while the boss is alive at Fx.BOSS_NEAR of its HP or less.
func _trembles() -> bool:
	return round.boss and round.boss.hp > 0 and round.boss.hp <= round.boss.max_hp * Fx.BOSS_NEAR


## A brick or the boss, `outer`, in `colour`, with the HP it lost shown as a hole that shows the backdrop
## (variant A of plan/048, hole_in). At 0 or less it is whole.
static func holed(on: CanvasItem, outer: Rect2, lost: float, px: float, colour: Color) -> void:
	if lost <= 0.0:
		on.draw_rect(outer, colour)
	else:
		_frame(on, outer, hole_in(outer, lost, px), colour)


## The hole in `outer` for `lost`, the share of HP gone (0 to 1): inset the same on every side, from a slit down
## the middle of a brick to a rim `px` thick, snapped to whole `px`. At 0 or less, a point at the centre.
static func hole_in(outer: Rect2, lost: float, px: float) -> Rect2:
	if lost <= 0.0:
		return Rect2(outer.get_center(), Vector2.ZERO)
	var half := minf(outer.size.x, outer.size.y) * 0.5
	return outer.grow(-clampf(roundf(half * (1.0 - lost) / px) * px, px, half - px))


## `outer` less `hole`, which is inside it, in `colour`.
static func _frame(on: CanvasItem, outer: Rect2, hole: Rect2, colour: Color) -> void:
	on.draw_rect(Rect2(outer.position, Vector2(outer.size.x, hole.position.y - outer.position.y)), colour)
	on.draw_rect(Rect2(outer.position.x, hole.end.y, outer.size.x, outer.end.y - hole.end.y), colour)
	on.draw_rect(Rect2(outer.position.x, hole.position.y, hole.position.x - outer.position.x, hole.size.y), colour)
	on.draw_rect(Rect2(hole.end.x, hole.position.y, outer.end.x - hole.end.x, hole.size.y), colour)


func _draw_paddle() -> void:
	var p := round.paddle
	if p.length <= 0.0:  # gone: nothing to draw
		return
	var top := maxf(0.0, -_paddle.position.y)  # the part between the walls, in the paddle's own units
	var span := minf(p.length, round.board.size().y - _paddle.position.y) - top
	_paddle.draw_rect(Rect2(0, top, p.thickness, span), Palette.PADDLE)
	_paddle.draw_rect(Rect2(p.thickness - STRIPE, top, STRIPE, span), Palette.lit(Palette.PLAYER))


func _draw_balls() -> void:
	_draw_cannons()
	var guide := round.guide()  # empty unless a ball waits on the paddle and the Guide is owned
	for i in guide.size() - 1:
		_balls.draw_dashed_line(guide[i], guide[i + 1], Color(Palette.PLAYER, GUIDE_ALPHA), GUIDE_WIDTH, GUIDE_DASH)
	var t := _between()
	for ball in round.balls:
		var at: Vector2 = _was.get(ball.id, ball.pos).lerp(ball.pos, t)
		var side := fx.ball_size(ball)  # a crit swells it
		var f := fx.ball_stretch(ball)  # the Black hole stretches it along its way, its front kept, turning off the grid
		if f <= 0.0:
			_balls.draw_rect(Rect2(at - Vector2.ONE * side * 0.5, Vector2.ONE * side), Palette.lit(Palette.BALL, Palette.LIT_BALL))
			continue
		var size := Vector2(1.0 + 2.0 * f, 1.0 - 0.67 * f) * side
		var way := ball.dir.angle()
		var grid := roundf(way / (PI * 0.5)) * PI * 0.5
		_balls.draw_set_transform(at - ball.dir * (size.x - side) * 0.5, lerp_angle(grid, way, minf(1.0, 3.0 * f)))
		_balls.draw_rect(Rect2(-size * 0.5, size), Palette.lit(Palette.BALL, Palette.LIT_BALL))
	_balls.draw_set_transform(Vector2.ZERO)


## The cannons (Round, THE CANNON): 270's Breech, its bore open between its two sides so the backdrop shows through,
## lit sky while behind the paddle (a paddle hit fires it) and the dim body unlit otherwise. A shot kicks the barrel
## back and slides the block back along its slate rod and home, a new round dropping into the gap.
func _draw_cannons() -> void:
	var out := func(u: float) -> float: return 1.0 - pow(1.0 - clampf(u, 0.0, 1.0), 3.0)
	for c in round.cannons:
		var colour := Palette.lit(Palette.PLAYER) if round.in_reach(c) else Palette.PLAYER_DIM
		var since := round.clock - c.fired
		var kick: float = RECOIL * (1.0 - out.call(since / RECOIL_TIME))
		var slide: float = BLOCK_SLIDE * (out.call(since / BLOCK_TIMES.x) if since < BLOCK_TIMES.x else 1.0 - out.call((since - BLOCK_TIMES.x) / BLOCK_TIMES.y))
		var back := -13.0 - kick
		_balls.draw_set_transform(c.pos, c.angle)
		_balls.draw_rect(Rect2(back, -6.0, 21.0, 12.0), colour)  # the barrel's solid back
		_balls.draw_rect(Rect2(8.0 - kick, -6.0, 24.0, 4.0), colour)  # the bore's two sides
		_balls.draw_rect(Rect2(8.0 - kick, 2.0, 24.0, 4.0), colour)
		if slide > 0.5:
			_balls.draw_rect(Rect2(back - slide - 1.0, -1.0, slide + 1.0, 2.0), Palette.PADDLE)
		if slide > 4.0:
			var drop: float = 8.0 * (1.0 - out.call((since - 0.02) / 0.06))
			_balls.draw_rect(Rect2(back - 3.0 - slide * 0.5, -2.0 - drop, 4.0, 4.0), Palette.lit(Palette.PLAYER))
		_balls.draw_rect(Rect2(back - 19.0 - slide, -6.0, 18.0, 12.0), colour)  # the block
		_balls.draw_rect(Rect2(back - 15.0 - slide, -2.0, 2.0, 4.0), Palette.BASE)
	_balls.draw_set_transform(Vector2.ZERO)
