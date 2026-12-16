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
## A MOVING LEVEL (Round, MOVING LEVELS) moves in the rules at once; the picture catches up. For Fx.SHIFT_WARN s
## before a group's step its bricks' paddle-side faces glow brighter, holding while the step waits for a ball. On
## `shifted` everything that moved is drawn from the columns it moved back, easing onto its place over Fx.SHIFT_SLIDE s by
## the round's clock: the picture lags the rules, so a ball can meet a face drawn a little behind, never pass
## through a drawn brick. Fx lands it. On `thrown` the boss's throw is drawn the same way, each brick flying in from
## the boss's face to its cell over THROW_FLY s.
##   PaddleView  10  the paddle, cut off at the walls          every frame
##   BallViews   20  the balls                                 every frame of Play
##   Fx              the effects, last, so their children sort between these (src/level/fx/fx.gd)
##
## BACKDROP (docs/art.md, "Backdrop"). Faint, in the level's tint (Palette.tint), and further away the further back
## it is drawn, so the bricks sit over it. From the back: the tint over the whole screen (level.gd), a vignette of
## RINGS steps lighter toward the middle, the level's motif (level.gd `motif`: drawn at half the bricks' size,
## stepping MOTIF_RATE of its group's columns each time the group steps, by Round.moved, and easing in as the bricks
## slide; while no round runs, in the Summary, it goes on stepping on the level's own rhythm, the groups'
## `first` and `every`, and Play carries on from where it is), then the dust (half of it nearer:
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
## A brick the boss throws (Round, THE BOSS) flies in from its face to its cell over this many seconds, easing out.
const THROW_FLY := 0.25

var round: Round

## Where each ball (by id) and the paddle were one step ago.
var _was: Dictionary[int, Vector2] = {}
var _was_paddle := 0.0
## A moving level's last step: what moved, and the clock it moved at.
var _slid_cells: Dictionary[Vector2i, int] = {}  # what moved at the last step, and how many columns
var _slid_at := -INF
var _flying: Dictionary[Vector2i, float] = {}  # the bricks of the last throw: units right of its cell each starts
var _thrown_at := -INF
var _wall := 0.0  # the back wall's x after the last step (Round.back_wall), and how far it moved then, in units
var _wall_slid := 0.0
var _moving := false  # glowing or sliding last frame: one more redraw puts it at rest
var _burns := false  # a brick burned in the last draw: its edge flickers, so it is drawn every frame
## The level being shown, for its tint and motif; null draws violet with no motif.
var level: LevelData
var _time := 0.0  # the backdrop's clock (BACKDROP), the screen's
var _crawl := 0.0  # time towards the clusters' next step
var _dust: Array[Vector2] = []
var _clusters: Array[Dictionary] = []  # each {trail: Array[Vector2i] in steps, head first, size, dir: -1 up, 1 down, 0 left, left: steps to go}
var _rng := RandomNumberGenerator.new()
var _moved_was: Array[int] = []  # Round.moved as last seen
## For each group: the columns its motif has stepped, the _time it last stepped at, and while no round runs, the
## _time of its next step on its own.
var _stepped: Array[int] = []
var _moved_at: Array[float] = []
var _next: Array[float] = []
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
	round.brick_broken.connect(_bricks.queue_redraw.unbind(5))
	round.caught.connect(_bricks.queue_redraw.unbind(1))
	round.shifted.connect(_on_shifted)
	round.thrown.connect(_on_thrown)
	_slid_cells.clear()
	_slid_at = -INF
	_flying.clear()
	_wall = round.back_wall()
	_wall_slid = 0.0
	_moved_was = round.moved.duplicate()
	if _stepped.size() != _moved_was.size():
		_stepped.resize(_moved_was.size())
		_moved_at.resize(_moved_was.size())
		_moved_at.fill(-INF)
		_next.resize(_moved_was.size())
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
	for g in _next.size():
		var move := round.board.moves[g]
		if idle and not _idle:
			_next[g] = _time + move.first
		elif idle and _time >= _next[g]:
			_stepped[g] += move.by
			_moved_at[g] = _time
			_next[g] += move.every
	_idle = idle
	while _crawl >= 1.0 / CLUSTER_RATE:
		_crawl -= 1.0 / CLUSTER_RATE
		_step_clusters()
	_backdrop.queue_redraw()
	var p := round.paddle
	_paddle.position = Vector2(p.x - p.thickness, lerpf(_was_paddle, p.y, _between()) - p.length * 0.5)
	_paddle.queue_redraw()  # half of it can be past a wall, and the part past it is cut off
	_balls.queue_redraw()
	var moving := _slide() > 0.0 or _fly() > 0.0 or _glow(-1) > 0.0 or fx.boss_hit < Fx.BOSS_BACK or _trembles() or _burns  # the boss's shove, a burn's flicker
	if moving or _moving:
		_bricks.queue_redraw()
	_moving = moving


func _on_shifted(cells: Array[Vector2i], columns: int) -> void:
	if round.clock != _slid_at:  # groups that move in the same step slide together
		_slid_cells.clear()
		_wall_slid = 0.0
	if round.back_wall() != _wall:  # as a brick, the wall slides in from its last move only
		_wall_slid = _wall - round.back_wall()
	_wall = round.back_wall()
	for c in cells:
		_slid_cells[c] = columns
	_slid_at = round.clock
	for g in round.moved.size():
		if round.moved[g] != _moved_was[g]:
			_stepped[g] += round.moved[g] - _moved_was[g]
			_moved_was[g] = round.moved[g]
			_moved_at[g] = _time
	_flying.clear()  # ponytail: a throw still in flight lands at once when the field steps under it
	_bricks.queue_redraw()


func _on_thrown(cells: Array[Vector2i]) -> void:
	_flying.clear()
	for c in cells:
		_flying[c] = round.boss_rect().position.x - round.board.cell_rect(c).end.x  # its back on the boss's face
	_thrown_at = round.clock
	_bricks.queue_redraw()


## How much of its flight the last throw has still to go: 1 easing out to 0 over THROW_FLY s.
func _fly() -> float:
	var u := (round.clock - _thrown_at) / THROW_FLY
	return 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u)


## How much of its step what moved at the last step is still drawn back: 1 easing out to 0. Times the columns it
## moved, that is how far right of its place it is drawn.
func _slide() -> float:
	var u := (round.clock - _slid_at) / Fx.SHIFT_SLIDE  # in 8 ms steps: smooth enough for 0.12 s
	return 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u)


## How far the glow before group `group`'s next step has come (-1: the soonest group's), 0 to 1 (Fx.SHIFT_WARN).
func _glow(group: int) -> float:
	return clampf(1.0 - (round.next_shift(group) - round.clock) / Fx.SHIFT_WARN, 0.0, 1.0)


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
	return round.back_wall() + _slide() * _wall_slid + fx.boss_knock()


# The motif (BACKDROP) in `colour`, cut to `grid`. Each is its level's bricks' pattern at half size.
# ponytail: one per demo level, each tied to its level's groups; a new level picks one or adds a match arm.
func _draw_motif(motif: StringName, colour: Color, grid: Rect2) -> void:
	var col := Board.BRICK.x
	var cols := float(round.board.cols)
	var sq := Board.BRICK.y
	match motif:
		&"columns":  # a band 1 column wide every 4, at half the bricks' 2 every 8, on group 0's clock
			var off := _motif_off(0)
			var k := 3.0 + 4.0 * floorf(off / 4.0) - 4.0
			while k < cols + off + 4.0:
				_fill(Rect2((k - off) * col, 0, col, grid.size.y), grid, colour)
				k += 4.0
		&"pairs":  # in each empty brick row, two lines 1 unit thick in dashes 2 columns long every 4, on the clock of the brick row under it
			for row in range(1, round.board.rows / 2, 2):
				var off := _motif_off(0 if row % 4 == 1 else 1)  # Pairs: rows 2 and 6 are group 0, the rest group 1
				var d := 4.0 * floorf(off / 4.0) - 4.0
				while d < cols + off + 4.0:
					for y: float in [row * sq + sq * 0.3, row * sq + sq * 0.7 - 1.0]:
						_fill(Rect2((d - off) * col, y, 2.0 * col, 1.0), grid, colour)
					d += 4.0
		&"checker":  # squares of a square (4 columns, half the bricks' 8) in strips 8 columns wide, strip i on group i's clock
			for i in ceili(cols / 8.0):
				var off := _motif_off(i)
				var strip := Rect2(i * 8 * col, 0, 8 * col, grid.size.y).intersection(grid)
				var k := floori((i * 8 + off) / 4.0) - 1
				while k * 4 < i * 8 + 8 + off:
					for j in round.board.rows / 2:
						if posmod(k + j, 2) == 0:
							_fill(Rect2((k * 4 - off) * col, j * sq, 4 * col, sq), strip, colour)
					k += 1


# How many columns toward the paddle the motif of group `g` (clamped to the groups there are) is drawn: MOTIF_RATE
# of the columns it has stepped, its last step easing in as bricks slide (_slide).
func _motif_off(g: int) -> float:
	if _stepped.is_empty():
		return 0.0
	g = clampi(g, 0, _stepped.size() - 1)
	var u := (_time - _moved_at[g]) / Fx.SHIFT_SLIDE
	var back := 0.0 if u >= 1.0 else (1.0 - u) * (1.0 - u) * round.board.moves[g].by
	return MOTIF_RATE * (_stepped[g] - back)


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
	var slide := _slide()
	var fly := _fly()
	var boss := Rect2()  # the boss's cells on screen, drawn as one after the loop
	var bombs: Dictionary[Brick, Rect2] = {}  # an explosive brick's, the same
	var px := 1.0 / board.zoom()
	_burns = false
	for cell: Vector2i in board.bricks:
		if not board.has_cell(cell):
			continue  # waiting off screen on a moving level
		var brick := board.bricks[cell]
		var rect := board.cell_rect(cell)
		if slide > 0.0 and _slid_cells.has(cell):
			rect.position.x += slide * Board.BRICK.x * _slid_cells[cell]
			rect = rect.intersection(board.grid())  # one coming into view is cut at the back wall
			if rect.size.x <= 2.0:
				continue  # still wholly behind it
		if fly > 0.0 and _flying.has(cell):
			rect.position.x += fly * _flying[cell]
		if brick == round.boss:
			boss = boss.merge(rect) if boss.has_area() else rect
			continue
		var colour := Palette.lit_brick(brick)
		if brick.pieces:  # a Fracture brick, a Splitter Split one or a Vault's cell: each piece drawn as a brick, with its own hole
			for p in brick.pieces:
				if p.explosive:  # one brick over its cells, drawn whole after the loop
					bombs[p] = bombs[p].merge(Board.part(rect, p.span)) if bombs.has(p) else Board.part(rect, p.span)
				else:
					_brick(Board.part(rect, p.span), p, px, Palette.lit_brick(p) if p.core else colour)
		else:
			_brick(rect, brick, px, colour)
		if brick.burn > 0.0:
			_smoulder(rect.grow(-1.0), 1.0 - brick.hp / brick.max_hp, px, cell.x + cell.y)
		var glow := _glow(brick.group) if brick.group >= 0 else 0.0  # only a group that moves glows before it
		if glow > 0.0:
			_bricks.draw_rect(Rect2(rect.position + Vector2.ONE, Vector2(Fx.SHIFT_EDGE, rect.size.y - 2.0)),
					Palette.lit(Palette.brick(brick).lerp(Palette.TEXT, Fx.SHIFT_PALE * glow), Palette.LIT + Fx.SHIFT_GLOW * glow))
	for p: Brick in bombs:
		_brick(bombs[p], p, px, Palette.lit_brick(p))
	if boss.has_area():  # one big square with a square hole, as a brick's
		_boss(boss, px)


## `brick` in `rect`, 1 unit in on every side, holed by the share of its HP lost. One with a Fracture break left
## (Brick.fracture) shows that break only: a hairline across its middle, in the background's colour, one unit and at
## least a pixel thick (115's look C).
func _brick(rect: Rect2, brick: Brick, px: float, colour: Color) -> void:
	holed(_bricks, rect.grow(-1.0), 1.0 - brick.hp / brick.max_hp, px, colour)
	if brick.fracture > 0:
		var seam := maxf(1.0, px)
		_bricks.draw_rect(Rect2(rect.position.x, rect.get_center().y - seam * 0.5, rect.size.x, seam), Palette.BASE)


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
	var top := maxf(0.0, -_paddle.position.y)  # the part between the walls, in the paddle's own units
	var span := minf(p.length, round.board.size().y - _paddle.position.y) - top
	_paddle.draw_rect(Rect2(0, top, p.thickness, span), Palette.PADDLE)
	_paddle.draw_rect(Rect2(p.thickness - STRIPE, top, STRIPE, span), Palette.lit(Palette.PLAYER))


func _draw_balls() -> void:
	var t := _between()
	for ball in round.balls:
		var at: Vector2 = _was.get(ball.id, ball.pos).lerp(ball.pos, t)
		var side := fx.ball_size(ball)  # a crit swells it
		var square := Rect2(at - Vector2.ONE * side * 0.5, Vector2.ONE * side)
		_balls.draw_rect(square, Palette.lit(Palette.BALL, Palette.LIT_BALL))
