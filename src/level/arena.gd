class_name LevelArena
extends Node2D
## The level screen's Arena node: a round drawn in round units (see Board, "TO THE SCREEN"). It sits at ORIGIN
## plus the effects' shake, scaled by the board's zoom. It reads the round and never changes it.
##
## Each child is one z layer (the numbers are fx.gd's seam). A layer has no script: it is drawn from here through
## its `draw` signal, and only when what it shows has changed.
##   Backdrop     0  the backdrop (BACKDROP), the walls, and    every frame
##                   the loss line as bricks near it
##   BoardView   10  every brick, in one draw                  when a brick is hit, broken or brought back,
##                                                             and when a Refresh block's cooldown ends, and every
##                                                             frame a moving level glows or slides, the boss
##                                                             is shoved or trembles (_boss)
##   ItemViews   10  the free-form placed items                with the round, and every frame a moving level slides
##
## A MOVING LEVEL (Round, MOVING LEVELS) moves in the rules at once; the picture catches up. For Fx.SHIFT_WARN s
## before a group's step its bricks' paddle-side faces glow brighter, holding while the step waits for a ball. On
## `shifted` everything that moved is drawn from the columns it moved back, easing onto its place over Fx.SHIFT_SLIDE s by
## the round's clock: the picture lags the rules, so a ball can meet a face drawn a little behind, never pass
## through a drawn brick. Fx lands it.
##   PaddleView  10  the paddle, cut off at the walls          every frame
##   BallViews   20  the Guide's line while a ball waits, the  every frame of Play
##                   drops, the power queue, the balls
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
## The round steps 120 times a second and the screen draws at its own rate, so the paddle, the balls and the
## drops are drawn between where they were one step ago and where they are now (remember()). That is one step, 8 ms,
## behind the rules, and it is what keeps them steady on a display that is not 60 or 120 Hz.

## Where the grid's top left corner is on screen, and the arena's frame around it: the paddle lane (Board.LANE_PX)
## on the left, the walls round the rest, under the 84 px top bar (plan/mockups/r/047-4-play-screen-pause.html).
## The back wall's outer edge is x 1256, the top bar's right edge.
const ORIGIN := Vector2(110, 94)
const GRID := Vector2(1140, 608)  ## The grid on screen at every level size (Board, "TO THE SCREEN")
const WALL := 6.0  ## The walls' thickness, in screen pixels at every level size
const FRAME := Rect2(ORIGIN - Vector2(Board.LANE_PX, WALL), GRID + Vector2(Board.LANE_PX + WALL, WALL * 2.0))
const STRIPE := 4.0  ## The paddle's cyan stripe, in units
const MARK_RIM := 2.0  ## The lemon rim round a charged ball, in units; the ball inside it stays white
const LIP := 8.0  ## While the catch is held (Catch): how far a lip stands out from each end of the paddle's face, in units
const LIP_WIDTH := 2.0  ## and its width, in screen pixels
const CATCH_SLIDE := 0.1  ## Seconds a caught ball takes to slide onto the face or into the strip
const BLOCK_EDGE := 3.0  ## A block that never breaks (Refresh) is a frame this thick round base-colour panes, in units
const GATE_LINE := 2.0  ## A gate brick (the Booster) is its dim colour with a dashed lit line this thick down its middle,
const GATE_DASH := 8.0  ## in dashes this long
const CANNON_BORE := Vector2(24.0 / 64.0, 4.0 / 12.0)  ## A Cannon's bore: its share of the bar's length and width
const CANNON_KICK := 3.0  ## How far a Cannon is kicked back as it fires, in units
const CANNON_KICK_TIME := 0.12  ## and the seconds it takes to ease home
## A Valve (docs/art.md): a FACE lit side down the side that bounces (+x before it is turned), the rest of its width dim
## with lit chevrons on it, VALVE_CHEVRON tall and deep, one centred in each VALVE_PITCH of length, pointing +x.
const VALVE_FACE := 4.0
const VALVE_CHEVRON := Vector2(6.0, 10.0)
const VALVE_PITCH := 16.0
const VALVE_LINE := 2.0
const VALVE_FLASH := 0.15  ## Passing: the chevrons are drawn twice as wide for this long
const VALVE_GLOW := 8.0  ## Palette.lit's boost on that flash (Palette.LIT, the item's own, under reduce flashing)
## A Black Hole (Round, BLACK HOLES): a frame this thick round the base colour, a lit centre square this big, and its pull
## as HOLE_RINGS square rings under the bricks, each falling from the reach to the frame over HOLE_FALL s. While it
## holds a ball its frame is twice as wide and glows at VALVE_GLOW, and an exit grows a dashed line to HOLE_LINE.
const HOLE_FRAME := 3.0
const HOLE_CORE := 4.0
const HOLE_RINGS := 3
const HOLE_FALL := 1.5
const HOLE_LINE := 64.0
const HOLE_BRICK := 10.0  ## A Black Hole Brick shows a Black Hole this big at its centre
const CANNON_BRICK := Vector2(12, 5)  ## A Cannon Brick shows a Cannon this big at its centre
const CANNON_FALL := 0.5  ## A falling Cannon is drawn at this share of its size
const SHOT_TRAIL := 8.0  ## A shot's trail squares are this far apart, in units,
const SHOT_TRAIL_SIZE := Vector2(5, 3)  ## from this big to this, in units,
const SHOT_TRAIL_ALPHA := Vector2(0.4, 0.1)  ## and from this alpha to this
const SHOT_FRAME := 1.0  ## A charged shot's frame (Booster Shot): this thick and this far out from the shot, in units
const FUSE_FRAME := 2.0  ## A special brick waiting to go off (Round, CHAINS) is a frame this thick, in units, in its colour,
const FUSE_GLOW := 8.0  ## glowing from Palette.LIT up to this as its time comes (Palette.LIT throughout under reduce flashing)
const DASH := 6.0  ## The Guide line's and the exit line's dashes: this long
## The Guide's line (Round.guide): cyan dashes this thick, half see-through so it stays under the bloom.
const GUIDE_WIDTH := 2.0
const GUIDE_ALPHA := 0.5
## Caught balls (Catch) are stacked this many ball sizes apart.
const CATCH_PITCH := 1.5
## The power queue's icons (queue_slot): each this many units square, this many apart, the next to fire on top.
const QUEUE_ICON := 16.0
const QUEUE_PITCH := 18.0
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

var round: Round

## Where each ball and each drop (by id) and the paddle were one step ago.
var _was: Dictionary[int, Vector2] = {}
var _was_drops: Dictionary[int, Vector2] = {}
var _was_paddle := 0.0
var _catches: Dictionary[int, Array] = {}  # a caught ball's id -> [where it was caught, the _time it was]
var _kicks: Dictionary = {}  # Layout.Item (a Cannon): the _time it last fired
var _passes: Dictionary = {}  # Layout.Item (a Valve): the _time a ball or shot last went through it
var _cooling := 0
## A moving level's last step: what moved, and the clock it moved at.
var _slid_cells: Dictionary[Vector2i, int] = {}  # what moved at the last step, and how many columns
var _slid_items: Dictionary = {}  # Layout.Item: columns
var _slid_at := -INF
var _wall := 0.0  # the back wall's x after the last step (Round.back_wall), and how far it moved then, in units
var _wall_slid := 0.0
var _moving := false  # glowing or sliding last frame: one more redraw puts it at rest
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
@onready var _items: Node2D = $ItemViews
@onready var _paddle: Node2D = $PaddleView
@onready var _balls: Node2D = $BallViews


func _ready() -> void:
	_backdrop.draw.connect(_draw_backdrop)
	_bricks.draw.connect(_draw_bricks)
	_items.draw.connect(_draw_items)
	_paddle.draw.connect(_draw_paddle)
	_balls.draw.connect(_draw_balls)


## Draws `p_round` from now on.
func show_round(p_round: Round) -> void:
	round = p_round
	scale = Vector2.ONE * round.board.zoom()
	round.brick_hit.connect(_bricks.queue_redraw.unbind(3))
	round.brick_broken.connect(_bricks.queue_redraw.unbind(5))
	round.restored.connect(_bricks.queue_redraw.unbind(2))
	round.shifted.connect(_on_shifted)
	round.ball_caught.connect(_on_ball_caught)
	round.fired.connect(_on_fired)
	round.valve_passed.connect(func(item: Layout.Item, _ball: Ball) -> void: _passes[item] = _time)
	_catches.clear()
	_kicks.clear()
	_passes.clear()
	_slid_cells.clear()
	_slid_items.clear()
	_slid_at = -INF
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
	for layer: Node2D in [_backdrop, _bricks, _items, _paddle, _balls]:
		layer.queue_redraw()
	_process(0.0)


## Notes where the paddle, the balls and the drops are. The level screen calls it on every physics tick, before
## it steps the round or decides not to, so a round that stands still is drawn still.
func remember() -> void:
	_was_paddle = round.paddle.y
	_was.clear()
	for ball: Ball in round.balls + round.caught_balls + round.shots:
		_was[ball.id] = ball.pos
	_was_drops.clear()
	for d in round.drops:
		_was_drops[d.id] = d.pos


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
	var cooling := 0  # a block's cooldown ends with no signal: redraw when the number cooling changes
	for item in round.layout.items:
		var brick := round.board.brick(item.cell)
		if brick and brick.ready_at > round.clock:
			cooling += 1
	if cooling != _cooling:
		_cooling = cooling
		_bricks.queue_redraw()
	var moving := _slide() > 0.0 or _glow(-1) > 0.0 or fx.boss_hit < Fx.BOSS_BACK or _trembles()  # the boss's shove
	for item: Layout.Item in _kicks.keys():  # one more redraw after the kick puts the Cannon home
		if _time - _kicks[item] > CANNON_KICK_TIME:
			_kicks.erase(item)
		moving = true
	for item: Layout.Item in _passes.keys():  # the chevrons' flash
		if _time - _passes[item] > VALVE_FLASH:
			_passes.erase(item)
		moving = true
	# a holding Black Hole's exit line grows; a fuse burns; a spawned Black Hole comes and goes; a falling Cannon is set up;
	# a Valve's face shrinks
	if not round.holds.is_empty() or not round.fuses.is_empty() or not round.holes.is_empty() or not round.falling.is_empty() or round.valve != null:
		moving = true
	if moving or _moving:
		_bricks.queue_redraw()
		_items.queue_redraw()
	_moving = moving


func _on_shifted(cells: Array[Vector2i], items: Array[Layout.Item], columns: int) -> void:
	if round.clock != _slid_at:  # groups that move in the same step slide together
		_slid_cells.clear()
		_slid_items.clear()
		_wall_slid = 0.0
	if round.back_wall() != _wall:  # as a brick, the wall slides in from its last move only
		_wall_slid = _wall - round.back_wall()
	_wall = round.back_wall()
	for c in cells:
		_slid_cells[c] = columns
	for item in items:
		_slid_items[item] = columns
	_slid_at = round.clock
	for g in round.moved.size():
		if round.moved[g] != _moved_was[g]:
			_stepped[g] += round.moved[g] - _moved_was[g]
			_moved_was[g] = round.moved[g]
			_moved_at[g] = _time
	_bricks.queue_redraw()
	_items.queue_redraw()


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
	# A Black Hole's pull, under the bricks: rings falling in from its reach, faster as they go (the size drops with
	# the square of the time), each showing half the pull's strength where it is, so the reach has no hard edge.
	var reach := round.stats.black_hole_reach
	for item in round.layout.items:
		if item.kind.hole:
			var rim := item.size().x * 0.5
			for i in HOLE_RINGS:
				var u := fposmod(_time / HOLE_FALL + float(i) / HOLE_RINGS, 1.0)
				var half := lerpf(reach, rim, u * u)
				_backdrop.draw_rect(Rect2(item.pos - Vector2.ONE * half, Vector2.ONE * half * 2.0),
						Color(Palette.PLACEABLE_DIM, pow(0.5 * (1.0 - half / reach), Fx.SCREEN_GAMMA)), false, px)
	var near := 1.0 - round.line_gap() / LINE_NEAR  # the loss line
	if near > 0.0:
		_backdrop.draw_rect(Rect2(Round.loss_line(round.board, round.stats) - LINE_WIDTH * px * 0.5, 0.0, LINE_WIDTH * px, size.y),
				Palette.lit(Color(Palette.DANGER, minf(near, 1.0))))
	# The walls keep their place and thickness on screen at every zoom. The back wall rides on the boss (_back), with
	# the screen's own tint behind it, so the arena shrinks.
	var frame := Rect2((FRAME.position - ORIGIN) * px, FRAME.size * px)
	var back := _back()
	frame.end.x = back + WALL * px
	_backdrop.draw_rect(Rect2(frame.end.x, frame.position.y, size.x - back, frame.size.y), tint[0])
	_backdrop.draw_rect(Rect2(frame.position, Vector2(frame.size.x, WALL * px)), tint[2])
	_backdrop.draw_rect(Rect2(frame.position.x, size.y, frame.size.x, WALL * px), tint[2])
	_backdrop.draw_rect(Rect2(back, frame.position.y, WALL * px, frame.size.y), tint[2])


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
	var boss := Rect2()  # the boss's cells on screen, drawn as one after the loop
	var px := 1.0 / board.zoom()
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
		if brick == round.boss:
			boss = boss.merge(rect) if boss.has_area() else rect
			continue
		var special := Kinds.of(brick.kind)
		var kind := special as PlaceableKind
		var gate := Kinds.gate(brick.kind)
		var cooling := brick.ready_at > round.clock  # a Refresh block waiting: dim
		holed(_bricks, rect.grow(-1.0), 1.0 - float(brick.hp) / maxi(brick.max_hp, 1), px,
				Palette.dim(special.colour) if cooling or gate else Palette.lit_brick(brick))
		if gate:  # a dashed line down its middle, the way through, so it never reads as a wall
			var x := rect.get_center().x
			_bricks.draw_dashed_line(Vector2(x, rect.position.y + 1.0), Vector2(x, rect.end.y - 1.0), Palette.lit_brick(brick),
					GATE_LINE, GATE_DASH)
		if brick.kind == &"black_hole":  # a small Black Hole in it, so it reads as what it spawns
			black_hole(_bricks, rect.get_center(), HOLE_BRICK, HOLE_FRAME * 0.5, Palette.lit_brick(brick), Palette.BASE)
		elif brick.kind == &"cannon":  # a small Cannon in it, firing right as the one it lets out will
			cannon(_bricks, rect.get_center(), CANNON_BRICK, 0.0, Palette.BASE, Palette.lit_brick(brick))
		if kind and kind.unbreakable:
			panes(_bricks, rect.grow(-1.0 - BLOCK_EDGE), kind.panes, BLOCK_EDGE, Palette.BASE)
		var glow := _glow(brick.group) if brick.group >= 0 else 0.0  # only a group that moves glows before it
		if glow > 0.0 and not brick.placed:
			_bricks.draw_rect(Rect2(rect.position + Vector2.ONE, Vector2(Fx.SHIFT_EDGE, rect.size.y - 2.0)),
					Palette.lit(Palette.brick(brick).lerp(Palette.TEXT, Fx.SHIFT_PALE * glow), Palette.LIT + Fx.SHIFT_GLOW * glow))
	for fuse in round.fuses:
		if board.has_cell(fuse.cell):
			var burnt := 1.0 - clampf((fuse.at - round.clock) / Round.CHAIN_DELAY, 0.0, 1.0)
			var boost := Palette.LIT if Settings.reduce_flashing else lerpf(Palette.LIT, FUSE_GLOW, burnt)
			_bricks.draw_rect(board.cell_rect(fuse.cell).grow(-1.0 - FUSE_FRAME * 0.5), Palette.lit(Palette.brick(fuse.brick), boost), false, FUSE_FRAME)
	if boss.has_area():  # one big square with a square hole, as a brick's
		_boss(boss, px)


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
	var lost := 1.0 - float(boss.hp) / boss.max_hp + punch / (minf(outer.size.x, outer.size.y) * 0.5)
	holed(_bricks, outer, lost, px, Palette.lit(Palette.brick(boss), boost))
	var strip := 1.0 - age / Fx.BOSS_STRIP_TIME
	if strip > 0.0:
		_frame(_bricks, hole_in(outer, lost, px), hole_in(outer, fx.boss_was, px),
				Color(Palette.lit(Palette.brick(boss).lerp(Palette.TEXT, Fx.BOSS_STRIP_PALE), Palette.LIT), strip))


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


## The inside of a block that never breaks: `count` panes of `colour` stacked in `inside`, `gap` apart, so the
## frame drawn under them shows between.
static func panes(on: CanvasItem, inside: Rect2, count: int, gap: float, colour: Color) -> void:
	var tall := (inside.size.y - gap * (count - 1)) / count
	for i in count:
		on.draw_rect(Rect2(inside.position.x, inside.position.y + i * (tall + gap), inside.size.x, tall), colour)


## A Valve, `size` wide by long, centred on `at` and turned `angle` radians: a `body` bar with its +x side, the face, in
## `face` over the middle `share` of its length and `body` beyond, and `chevron` chevrons `line` thick on the rest,
## pointing +x, the way through.
static func valve(on: CanvasItem, at: Vector2, size: Vector2, angle: float, face: Color, body: Color, chevron: Color,
		share: float, line: float) -> void:
	on.draw_set_transform(at, angle)
	var half := size * 0.5
	on.draw_rect(Rect2(-half, size), body)
	var lit := size.y * share
	on.draw_rect(Rect2(half.x - VALVE_FACE, -lit * 0.5, VALVE_FACE, lit), face)
	var x := -VALVE_FACE * 0.5  # the middle of the dim side
	var c := VALVE_CHEVRON * 0.5
	for i in floori(size.y / VALVE_PITCH):
		var y := -half.y + VALVE_PITCH * (i + 0.5)
		on.draw_polyline(PackedVector2Array([Vector2(x - c.x, y - c.y), Vector2(x + c.x, y), Vector2(x - c.x, y + c.y)]), chevron, line)
	on.draw_set_transform(Vector2.ZERO)


## A Cannon, `size` long by wide, centred on `at` and turned `angle` radians: a bar in `body` with a bore in
## `bore` down the middle of its firing end (the +x end before it is turned), open at that end. The rails beside
## the bore are the barrel, so the open end shows which way it fires.
static func cannon(on: CanvasItem, at: Vector2, size: Vector2, angle: float, body: Color, bore: Color) -> void:
	on.draw_set_transform(at, angle)
	on.draw_rect(Rect2(-size * 0.5, size), body)
	var long := size.x * CANNON_BORE.x
	var wide := size.y * CANNON_BORE.y
	on.draw_rect(Rect2(size.x * 0.5 - long, -wide * 0.5, long, wide), bore)
	on.draw_set_transform(Vector2.ZERO)


## A Black Hole, `size` square, centred on `at`: a `frame` thick `lit` frame round an `inside` square, and a lit
## HOLE_CORE square at its centre.
static func black_hole(on: CanvasItem, at: Vector2, size: float, frame: float, lit: Color, inside: Color) -> void:
	on.draw_rect(Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), lit)
	on.draw_rect(Rect2(at - Vector2.ONE * (size * 0.5 - frame), Vector2.ONE * (size - frame * 2.0)), inside)
	on.draw_rect(Rect2(at - Vector2.ONE * HOLE_CORE * 0.5, Vector2.ONE * HOLE_CORE), lit)


func _draw_items() -> void:
	var slide := _slide()
	for item in round.layout.items:
		var shift := Vector2(slide * Board.BRICK.x * _slid_items.get(item, 0), 0.0)
		_items.draw_set_transform(shift)
		if item.kind.placement != PlaceableKind.Placement.FREE:
			continue
		if item.kind.id == &"turret":
			var angle := deg_to_rad(item.kind.turn + item.rot)
			# A Cannon that fired is kicked back along its length, easing home.
			var u := clampf((_time - _kicks.get(item, -INF)) / CANNON_KICK_TIME, 0.0, 1.0)
			var kick := -Vector2.RIGHT.rotated(angle) * CANNON_KICK * (1.0 - u) * (1.0 - u)
			cannon(_items, item.pos + shift + kick, item.kind.size, angle, Palette.lit(Palette.of(item.kind.colour)), Palette.BASE)
		elif item.kind.one_way:
			_valve(item, shift)
		elif item.kind.hole:
			_hole(item, item.pos + shift)
		else:
			_shape(_items, item, Palette.lit(Palette.of(item.kind.colour)))


func _draw_paddle() -> void:
	var p := round.paddle
	var top := maxf(0.0, -_paddle.position.y)  # the part between the walls, in the paddle's own units
	var span := minf(p.length, round.board.size().y - _paddle.position.y) - top
	_paddle.draw_rect(Rect2(0, top, p.thickness, span), Palette.PADDLE)
	_paddle.draw_rect(Rect2(p.thickness - STRIPE, top, STRIPE, span), Palette.lit(Palette.PLAYER))
	var grown := (p.length - round.stats.paddle_size) * 0.5  # Combo Reach's length, at each end in the combo's colours
	if grown > 0.0:
		var fire := Palette.lit(Palette.fire(Fx.heat_of(round.combo.count)))
		for y: float in [0.0, p.length - grown]:
			var a := maxf(y, top)
			var b := minf(y + grown, top + span)
			if b > a:
				_paddle.draw_rect(Rect2(0, a, p.thickness, b - a), Palette.COINS_DIM)
				_paddle.draw_rect(Rect2(p.thickness - STRIPE, a, STRIPE, b - a), fire)
	if round.stats.rear_paddle > 0.0:  # Round.on_rear_paddle: the back wall's stretch facing this paddle
		var rear := _back() - p.x
		_paddle.draw_rect(Rect2(rear, top, p.thickness, span), Palette.PADDLE)
		_paddle.draw_rect(Rect2(rear, top, STRIPE, span), Palette.lit(Palette.PLAYER))
	if round.catching and round.stats.catch >= 1.0:  # a cup: a lip out of each end of the face
		var w := LIP_WIDTH / round.board.zoom()
		for y: float in [top, top + span - w]:
			_paddle.draw_rect(Rect2(p.thickness, y, LIP, w), Palette.lit(Palette.PLAYER))


func _draw_balls() -> void:
	var guide := round.guide()  # empty unless a ball waits on the paddle and the Guide is owned
	for i in guide.size() - 1:
		_balls.draw_dashed_line(guide[i], guide[i + 1], Color(Palette.PLAYER, GUIDE_ALPHA), GUIDE_WIDTH, DASH)
	var t := _between()
	for d in round.drops:  # over the bricks and items they pass through, under the balls
		var at: Vector2 = _was_drops.get(d.id, d.pos).lerp(d.pos, t)
		_balls.draw_rect(Rect2(at - Vector2.ONE * d.size * 0.5, Vector2.ONE * d.size), Palette.lit(Palette.ABILITY))
	# Falling Cannons, small, the same way. ponytail: drawn where they are, not eased between steps as drops are; at
	# drop speed that is about 2 units a step. Ease them if they ever judder.
	for item in round.falling:
		cannon(_balls, item.pos, item.kind.size * CANNON_FALL, 0.0, Palette.lit(Palette.of(item.kind.colour)), Palette.BASE)
	# A Cannon's shots, lit blue and never white, over the bricks and under the balls, each with a trail of squares
	# straight behind it; a charged one (Booster Shot) in a frame, the base colour in the gap, with a longer trail.
	# ponytail: the trail is laid along the shot's way now, so it swings round at a bounce; keep a path as Fx does
	# for the ball's if that reads wrong.
	var lit := Palette.lit(Palette.PLACEABLE)
	for shot in round.shots:
		var at: Vector2 = _was.get(shot.id, shot.pos).lerp(shot.pos, t)
		var trail := 5 if shot.charged else 3
		for i in trail:
			var u := float(i) / (trail - 1)
			var side := lerpf(SHOT_TRAIL_SIZE.x, SHOT_TRAIL_SIZE.y, u)
			_balls.draw_rect(Rect2(at - shot.dir * SHOT_TRAIL * (i + 1) - Vector2.ONE * side * 0.5, Vector2.ONE * side),
					Color(lit, lerpf(SHOT_TRAIL_ALPHA.x, SHOT_TRAIL_ALPHA.y, u)))
		var square := Rect2(at - Vector2.ONE * shot.size * 0.5, Vector2.ONE * shot.size)
		if shot.charged:
			_balls.draw_rect(square.grow(SHOT_FRAME * 2.0), lit)
			_balls.draw_rect(square.grow(SHOT_FRAME), Palette.BASE)
		_balls.draw_rect(square, lit)
	# The power queue: each power's glyph in the strip behind the paddle, riding with it, the next to fire lit.
	var centre := _paddle.position.y + round.paddle.length * 0.5
	for i in queue_shown(round):
		UpgradeIcon.draw(_balls, round.queue[i], queue_slot(round, i, centre),
				Palette.lit(Palette.ABILITY) if i == 0 else Palette.ABILITY_DIM, Palette.BASE)
	# Caught balls (Catch): the first on the paddle's face, drawn as a ball, unless a ball waits there; the rest down
	# the same strip from the top wall. Each slides from where it was caught for CATCH_SLIDE.
	# ponytail: the same strip as the queue, so the two overlap when both are long; give one the other side if
	# Catch and a long queue ever meet often.
	var s := round.stats.ball_size
	var face_free := round.waiting == null
	for i in round.caught_balls.size():
		var ball := round.caught_balls[i]
		var on_face := face_free and i == 0
		var at: Vector2 = _was.get(ball.id, ball.pos).lerp(ball.pos, t) if on_face else \
				Vector2(-round.board.lane() + round.stats.paddle_inset * 0.5, ((i - int(face_free)) * CATCH_PITCH + 1.0) * s)
		var caught: Array = _catches.get(ball.id, [at, -INF])
		at = caught[0].lerp(at, ease(clampf((_time - caught[1]) / CATCH_SLIDE, 0.0, 1.0), 0.5))
		var square := Rect2(at - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size)
		if on_face and ball.charge != &"":
			_balls.draw_rect(square.grow(MARK_RIM), Palette.lit(Palette.ABILITY))
		_balls.draw_rect(square, Palette.lit(Palette.BALL, Palette.LIT_BALL) if on_face else Palette.lit(Palette.BALL))
	for hold in round.holds:  # a ball held in a Black Hole sits at its centre, over the frame
		var square := Rect2(hold.ball.pos - Vector2.ONE * hold.ball.size * 0.5, Vector2.ONE * hold.ball.size)
		if hold.ball.charge != &"":
			_balls.draw_rect(square.grow(MARK_RIM), Palette.lit(Palette.ABILITY))
		_balls.draw_rect(square, Palette.lit(Palette.BALL, Palette.LIT_BALL))
	for ball in round.balls:
		var at: Vector2 = _was.get(ball.id, ball.pos).lerp(ball.pos, t)
		var square := Rect2(at - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size)
		if ball.charge != &"":  # it carries a power
			_balls.draw_rect(square.grow(MARK_RIM), Palette.lit(Palette.ABILITY))
		_balls.draw_rect(square, Palette.lit(Palette.BALL, Palette.LIT_BALL))


## The power queue's icon `i` (Round.queue, first to fire at 0), in units: a column in the strip behind the paddle,
## centred on the paddle's centre `centre` and kept inside the walls.
static func queue_slot(p_round: Round, i: int, centre: float) -> Rect2:
	var n := queue_shown(p_round)
	var top := clampf(centre - n * QUEUE_PITCH * 0.5, 0.0, p_round.board.size().y - n * QUEUE_PITCH)
	var gap := (QUEUE_PITCH - QUEUE_ICON) * 0.5
	return Rect2(-p_round.board.lane() + (p_round.stats.paddle_inset - QUEUE_ICON) * 0.5, top + i * QUEUE_PITCH + gap,
			QUEUE_ICON, QUEUE_ICON)


## How many of the queue's icons are drawn: all of them, up to as many as fit between the walls.
## ponytail: the queue has no limit but the column does (14 on an 8-row board); a "+n" past it if queues get that long.
static func queue_shown(p_round: Round) -> int:
	return mini(p_round.queue.size(), int(p_round.board.size().y / QUEUE_PITCH))


## The Valve's wall. Its lit face shrinks toward its middle over the last stats.valve_duration s it stands, so a
## Valve about to go shows it; for VALVE_FLASH after a pass the chevrons are twice as wide and glow at VALVE_GLOW, or
## at the item's own LIT under reduce flashing.
func _valve(item: Layout.Item, shift: Vector2) -> void:
	var colour := Palette.of(item.kind.colour)
	var lit := Palette.lit(colour)
	var share := 1.0
	if item == round.valve:
		share = clampf((round.valve_until - round.clock) / maxf(round.stats.valve_duration, 0.001), 0.0, 1.0)
	var passing: bool = _time - _passes.get(item, -INF) < VALVE_FLASH
	var chevron := Palette.lit(colour, Palette.LIT if Settings.reduce_flashing else VALVE_GLOW) if passing else lit
	valve(_items, item.pos + shift, item.size(), deg_to_rad(item.kind.turn + item.rot), lit, Palette.dim(item.kind.colour),
			chevron, share, VALVE_LINE * (2.0 if passing else 1.0))


## A placed Black Hole at `at`. While a ball is held, the hole holding it and every hole that will send it or a copy
## out have the frame twice as wide, glowing at VALVE_GLOW (the item's own LIT under reduce flashing), and each exit
## grows the dashed exit line, in the Guide line's look, from its frame to HOLE_LINE units over the hold.
func _hole(item: Layout.Item, at: Vector2) -> void:
	var colour := Palette.of(item.kind.colour)
	var size := item.size().x
	var lit := Palette.lit(colour)
	for hold in round.holds:
		if hold.entry != item and item not in hold.exits:
			continue
		lit = Palette.lit(colour, Palette.LIT if Settings.reduce_flashing else VALVE_GLOW)
		_items.draw_rect(Rect2(at - Vector2.ONE * (size * 0.5 + HOLE_FRAME), Vector2.ONE * (size + HOLE_FRAME * 2.0)), lit)
		if item in hold.exits:
			var dir := round._legal(hold.dir)  # the way it will leave
			var u := 1.0 - clampf((hold.until - round.clock) / maxf(round.stats.black_hole_hold, 0.001), 0.0, 1.0)
			var start := at + dir * size * 0.5 / maxf(absf(dir.x), absf(dir.y))  # on the frame
			_items.draw_dashed_line(start, start + dir * HOLE_LINE * u, Color(colour, GUIDE_ALPHA), GUIDE_WIDTH, DASH)
		break
	black_hole(_items, at, size, HOLE_FRAME, lit, Palette.BASE)


# A free-form item's shape, filled.
func _shape(on: Node2D, item: Layout.Item, colour: Color) -> void:
	on.draw_colored_polygon(item.outline(), colour)


func _on_ball_caught(ball: Ball) -> void:
	_catches[ball.id] = [ball.pos, _time]


func _on_fired(item: Layout.Item, _shot: Shot) -> void:
	_kicks[item] = _time
