class_name Board
extends RefCounted
## The brick grid of one level, and the geometry of the arena around it. A level's bricks as read from its scene
## are a Board (see Levels.read); a Round copies that board and plays on the copy.
##
## ROUND UNITS. Everything in the rules is measured in units. One unit is SCALE screen pixels on a 16-row level, so
## the sizes in docs/art.md's "Level screen" table are the sizes in units at every level size.
##
##   x grows to the right, toward the back wall. y grows downward.
##   (0, 0) is the top left corner of the grid.
##
##      x = -lane()        x = 0                               x = size().x
##        open side          |                                    back wall
##          :   paddle lane  |  grid: cols x rows cells of 16 x 32   |     y = 0         top wall
##          :   (no bricks)  |  squares of 16 x 16, 2 to a cell      |
##          :                |                                       |     y = size().y  bottom wall
##
## The walls are lines with no thickness, at y = 0, y = size().y and x = size().x. The open side is the line
## x = -lane(); a ball that is wholly past it is lost. field() is the rectangle between those four lines. In a round
## with a boss, the back wall rides on the boss's back once that is nearer (Round.back_wall).
##
## TO THE SCREEN. The grid area is fixed on screen at (110, 94), 1140 x 608, for every level (LevelArena.ORIGIN).
## The level screen's Arena node sits at (110, 94) with scale zoom(), and its children draw in units, so
##     screen = Vector2(110, 94) + units * zoom()
## The paddle lane is LANE_PX screen pixels wide at every level size (58 units on a 16-row level), which makes it
## lane() = LANE_PX / zoom() units.
## Text inside the arena (coin pop-ups) is placed with that formula but not scaled.
##
## SQUARES AND BODIES. The rules address the field by square: 16 x 16 units, Vector2i(column, square row), so a
## column is a square wide and a grid row (CELL) two squares tall; the grid is cols x rows * 2 squares. Every brick,
## the boss included, is one body (Brick): its own squares (Brick.shape, measured from Brick.at), one HP pool and one
## kind. `squares` maps each covered square to its body, so a body of any shape can sit anywhere, the gaps of a
## pattern included, and `bricks` lists the bodies. A hit, a blast and a sweep find a body by its squares; the
## signals name bodies, and a body's rect() is where it stands (or stood, once broken).
## Levels are painted on brick cells, Vector2i(column, brick row) of 16 x 64 (a painted brick, 1 x 4 squares), with
## column in 0 ..< cols and brick row in 0 ..< rows / 2: brick row r covers grid rows 2r and 2r + 1
## (docs/design/levels.md counts grid rows: its "rows 8-9" is brick row 4) and squares 4r to 4r + 3. square() turns a
## brick cell into its top square; brick() finds the body there.

const CELL := Vector2(16, 32)  ## One grid cell, in units
const BRICK := Vector2(16, 64)  ## One brick cell, in units. The motif's and the boss's "square" is BRICK.y on each side
const SQUARE := 16.0  ## One square of the rules (SQUARES AND BODIES), in units
const BASE_ROWS := 16  ## The level size at which one unit is SCALE screen pixels
const SCALE := 1.1875  ## Screen pixels per unit on a 16-row level: whole-pixel 19 x 38 cells
const LANE_PX := 58.0 * SCALE  ## The paddle lane's width in screen pixels, the same at every level size
const MOAT := 4  ## Columns left empty in front of the boss, across the whole height (pattern_end)
const CONVEYOR := 2.0  ## Blocks (_conveyor): its pace over every other level's (rows / ROWS columns a second; 437 round 8)
const ROWS := 12  ## Every level's rows before Arena Size (Levels.read), and the rows its pace is a column a second at (schedule)
const MAX_ROWS := 32  ## The most rows a board grows to (grow), Arena Size included
const SCATTER_RAMP := 0.45  ## Scatter (_scatter): the share of its noise, by rank, over which the density rises from 0 to 1
const BIN := 64.0  ## Jostle (file): the side in units of the squares the loose crates are filed by
## Locks (_locks), 311's Airlock by density: Vector3(the density in percent, each wall's block as a share of the height,
## the room's columns). A shut door seals only with blocks of 25% at least, so the least density comes from rooms.
const AIRLOCK: Array[Vector3] = [Vector3(25.0, 0.25, 12), Vector3(33.3, 0.25, 6), Vector3(41.7, 7.0 / 24, 5),
		Vector3(50.0, 7.0 / 24, 2), Vector3(66.7, 1.0 / 3, 0)]
## Teeth (_teeth), 437's round 8 "c" by density: Vector3(the density in percent, a tooth's width, the gap behind it),
## both in columns.
const BITES: Array[Vector3] = [Vector3(25.0, 3, 4), Vector3(33.3, 3, 3), Vector3(41.7, 4, 3), Vector3(50.0, 4, 2),
		Vector3(66.7, 7, 2)]

## Grid rows. A multiple of 4, set by the level.
var rows: int
## Grid columns: always rows * 3.75 (60 on 16 rows), so rows is a multiple of 4. Other rows are floored.
var cols: int:
	get:
		return rows * 15 / 4
## Every body on the board, in the order they were put. A broken brick is taken off (take).
## On a moving level (advance) a level brick may also be right of the grid, off screen: nothing reaches or draws
## it until some of it has moved onto the grid (in_view).
var bricks: Array[Brick] = []
## The body covering each square. A square with no entry is empty. A loose crate's bodies (Jostle) are on none.
var squares: Dictionary[Vector2i, Brick] = {}
## Jostle (Crate, Round, JOSTLE): the crates gone loose with bodies left, in the order they went.
var loose: Array[Crate] = []
var _bins: Dictionary[Vector2i, Array] = {}  # each BIN-unit square of the board -> the loose crates filed over it (file)
var _reach := Vector2.ZERO  # the furthest along x and along y a body moved since _reach_until stands from its squares (reach)
var _reach_until := -INF  # the round's clock the last slide ends at
## A moving level: how it comes on toward the paddle (Round, MOVING LEVELS). Null for a level that stands still.
## Shared and read-only.
var advance: LevelMove
## A moving level whose pattern goes on for ever: the level bricks in the last `repeat` columns of the level as
## built (up to its rightmost brick) are copied every `repeat` columns further right, without end, as the level
## moves (Round, MOVING LEVELS). 0 repeats nothing.
var repeat := 0
## The layouts the pattern packs to (densify): Vector4i(repeat, band, shift, the advance's size), the first as
## painted, as the level's scene gives them (levels/level.gd). Empty for a board with no density. Shared and read-only.
var density: Array[Vector4i] = []
## Stairs (densify): the columns each brick row's bands stand right of the row above's; 0 for a pattern of layouts.
var slope := 0
## Scatter (densify): the noise its density follows, by square; null for a pattern of layouts. Shared and read-only.
var noise: Noise
## Locks (densify, Round, LOCKS): the squares each half of a door moves to shut, half the lane; Teeth (TEETH): the
## squares a tooth moves to switch walls, the height less its length; Invaders (INVADERS): the squares a squadron has
## to sweep, the height less its own; 0 for none.
var lock := 0
## Locks (densify, slab): the empty columns behind each door, before the next A frame; 0 for none.
var room := 0
## Blocks (_conveyor, _blocks): the column a block's front stands at before it crosses, 1 short of the loss line; 0
## for none.
var stop := 0
## The pattern's density as painted, in percent: the first layout's fill (densify).
var fill := 0.0
## The density in percent a round packs to at each Brick Density rank, the first the level's own (Round, BUILDING).
## Levels.read scales them all by the density it is asked for. Shared and read-only.
var fills: Array[float] = []
## Seconds a brick takes on average from the back wall to the loss line (pace); 0 keeps the advance as the level sets it.
var speed := 0.0
## A level's (Levels.read): the seconds from the round's start to the boss's front at the arena's middle, at every
## size and Brick Density (schedule). 0 for a board built by hand, which keeps its own pace and length.
var middle := 0.0
## A repeating pattern's end: no copy is made at or past this column, counted as painted (Round, MOVING LEVELS).
## 0 never ends it. With a boss it is the boss's column, and copies stop MOAT columns short of it (pattern_end,
## Round, THE BOSS).
var length := 0
## The boss's HP; 0 for a board with no boss (Round, THE BOSS).
var boss_hp := 0
## The level's number: what each brick's break pays on top of its size (Coins.worth). 0 for a board built by hand,
## whose painted bricks a round keeps whole; past 0 it cuts them into ones of 1 to 4 squares (Round, FILLING).
var level := 0
## A level brick's HP at the front column of the pattern and at its last (Round, BRICK HP). 1 and 1 keep the painted HP.
var front_hp := 1.0
var back_hp := 1.0


func _init(p_rows := BASE_ROWS) -> void:
	rows = p_rows


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:  # a crate and its bodies hold each other: let them go with the board
		for b in bricks:
			if b.crate:
				b.crate.bricks.clear()


## Screen pixels per unit: SCALE * 16 / rows.
func zoom() -> float:
	return SCALE * BASE_ROWS / rows


## The grid's size in units: cols * 16 by rows * 32. On screen this is always 1140 x 608.
func size() -> Vector2:
	return Vector2(cols, rows) * CELL


## The boss's size in squares: every row, top wall to bottom wall, and as wide as it is tall, so rows * 2 squares a
## side (384, 512 and 640 units square on 12, 16 and 20 rows).
func boss_size() -> Vector2i:
	return Vector2i(rows * 2, rows * 2)


## The paddle lane's width in units.
func lane() -> float:
	return LANE_PX / zoom()


## Everything inside the walls, lane included: from the open side to the back wall.
func field() -> Rect2:
	return Rect2(-lane(), 0.0, lane() + size().x, size().y)


## The grid area: where bricks can be.
func grid() -> Rect2:
	return Rect2(Vector2.ZERO, size())


## True if `cell` is a brick cell of this board.
func has_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < cols and cell.y >= 0 and cell.y < rows / 2


## The top square of a brick cell.
static func square(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x, cell.y * 4)


## The square that contains a point. It may be off the grid.
static func square_at(point: Vector2) -> Vector2i:
	return Vector2i((point / SQUARE).floor())


## Puts `brick` on the board with its shape measured from the square `at`, and returns it. A body on any of its
## squares is taken off first. A body of a crate joins it; in a loose one `at` is in the crate's frame and it covers
## no square, nor does a ghost (Brick.ghost).
func put(brick: Brick, at: Vector2i) -> Brick:
	brick.at = at
	var crate := brick.crate
	if brick.loose():
		if not loose.has(crate):
			loose.append(crate)
	elif not brick.ghost:
		var covers := brick.squares()
		for s in covers:
			if squares.has(s):
				take(squares[s])
		for s in covers:
			squares[s] = brick
	bricks.append(brick)
	if crate:
		crate.bricks.append(brick)
		crate.hull()
		if crate.loose:
			file(crate)
	return brick


## Moves the bodies `group`, all on the board, `step` squares, keeping their place in `bricks`. Every square they
## move onto must be free or one of theirs. Each takes its new squares at once and slides onto them from where it
## stands at the round's clock `now`, steadily, over `time` s (Brick.slide; at 0, at once), a ghost no sooner than its
## slide out of the boss ends (Round, THE BOSS). A loose crate goes as far at once, its bodies keeping their squares in
## its frame.
func move(group: Array[Brick], step: Vector2i, now: float, time: float) -> void:
	var crates := {}
	if reach(now) == Vector2.ZERO:
		_reach = Vector2.ZERO
	for brick in group:  # all off first, so what moves is never written over by itself
		if brick.crate:
			crates[brick.crate] = true
		if not brick.loose() and not brick.ghost:
			for s in brick.squares():
				squares.erase(s)
	for brick in group:
		if not brick.loose():
			var lands := brick.slid_at + brick.slid_for  # a ghost still lands on time (Round, THE BOSS)
			brick.at += step
			brick.slid = brick.slide(now) - Vector2(step) * SQUARE
			brick.slid_at = Brick.tick(now)  # from the TICK it stands at, so no motion is lost
			brick.slid_for = maxf(time, lands - brick.slid_at) if brick.ghost else time
			_reach = _reach.max(brick.slid.abs())
			if not brick.ghost:
				for s in brick.squares():
					squares[s] = brick
	_reach_until = maxf(_reach_until, now + time)
	for c: Crate in crates:
		c.pos += Vector2(step) * SQUARE
		if not c.loose:
			c.home = c.pos  # its frame is the board's
		else:
			file(c)


## Seconds a step slides over (LevelMove.slide_time); 0 on a level that stands still.
func slide_time() -> float:
	return advance.slide_time() if advance else 0.0


## True on a moving level whose field creeps on and never stops (LevelMove.creeps).
func creeps() -> bool:
	return advance != null and advance.creeps()


## True on a moving level whose steps are drawn heavy (LevelMove.heavy).
func heavy() -> bool:
	return advance != null and advance.heavy


## On a moving level: in units, the furthest along x and along y any body may stand from its squares at the round's
## clock `now` as it slides onto them (move), or zero once every slide has ended and a TICK more: how far round a
## square to look for what stands on it.
func reach(now: float) -> Vector2:
	return _reach if now < _reach_until + Brick.TICK else Vector2.ZERO


## Takes `brick` off the board. It keeps its `at`, and leaves its crate, which shrinks to the bodies it has left.
func take(brick: Brick) -> void:
	bricks.erase(brick)
	var crate := brick.crate
	if not brick.loose() and not brick.ghost:
		for s in brick.squares():
			squares.erase(s)
	if crate:
		crate.bricks.erase(brick)
		crate.hull()
		if crate.bricks.is_empty():
			loose.erase(crate)
			file(crate)


## Makes `brick`, on the board, a ghost (Brick.ghost; Round, THE BOSS): off its squares, standing `from` units off
## them until the round's clock `at`, then sliding onto them steadily over `time` s (Brick.slide).
func ghost(brick: Brick, from: Vector2, at: float, time: float) -> void:
	for s in brick.squares():
		squares.erase(s)
	brick.ghost = true
	brick.slid = from
	brick.slid_at = Brick.tick(at)
	brick.slid_for = time
	_reach = _reach.max(brick.slid.abs())
	_reach_until = maxf(_reach_until, at + time)


## A ghost back on its squares (Brick.ghost), solid. ponytail: over whatever stands there; the boss lays only into the
## room it holds open in front of it.
func land(brick: Brick) -> void:
	brick.ghost = false
	for s in brick.squares():
		squares[s] = brick


## True if `brick` is on the board, and not a ghost (Brick.ghost), which nothing finds or harms.
func holds(brick: Brick) -> bool:
	if brick == null or brick.ghost:
		return false
	if brick.loose():
		return brick.crate.bricks.has(brick)
	return squares.get(brick.at + brick.shape[0].position) == brick


## Jostle (Round, JOSTLE): `crate`, if racked, goes loose: its bodies leave the squares and stand in its frame, where
## they stood at the round's clock `now` as they slid with the field.
func loosen(crate: Crate, now: float) -> void:
	if crate.loose:
		return
	if crate.bricks:
		crate.pos += crate.bricks[0].slide(now)  # its bodies slid together
	for b in crate.bricks:
		b.slid_for = 0.0
		for s in b.squares():
			squares.erase(s)
	crate.loose = true
	loose.append(crate)
	file(crate)


## Jostle: files the loose crate `c` under the bins its rect() covers, out of those it was under, or under none once
## it is racked or empty. A crate is found by the bins it was last filed under (crates_in), so whatever moves one
## files it again: Board.move, loosen and Round._jostle.
func file(c: Crate) -> void:
	for k in c.bins:
		var under: Array = _bins[k]
		under.erase(c)
		if under.is_empty():
			_bins.erase(k)
	c.bins.clear()
	if not c.loose or c.bricks.is_empty():
		return
	var r := c.rect()
	var a := Vector2i((r.position / BIN).floor())
	var b := Vector2i((r.end / BIN).floor())
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var k := Vector2i(x, y)
			_bins.get_or_add(k, []).append(c)
			c.bins.append(k)


## Jostle: the loose crates whose rect() overlaps `area`, by the bins they were last filed under (file).
func crates_in(area: Rect2) -> Array[Crate]:
	var out: Array[Crate] = []
	if _bins.is_empty():
		return out
	var seen := {}
	var a := Vector2i((area.position / BIN).floor())
	var b := Vector2i((area.end / BIN).floor())
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var k := Vector2i(x, y)
			if not _bins.has(k):
				continue
			for c: Crate in _bins[k]:
				if not seen.has(c):
					seen[c] = true
					if c.rect().intersects(area):
						out.append(c)
	return out


## The body of a loose crate under `point`, or null.
func loose_at(point: Vector2) -> Brick:
	for c in crates_in(Rect2(point, Vector2.ZERO).grow(0.5)):
		if c.rect().has_point(point):
			var p := c.xform().affine_inverse() * point
			for b in c.bricks:
				if b.box().has_point(p):
					return b
	return null


## True if every square `brick` would cover from `at` is free.
func fits(brick: Brick, at: Vector2i) -> bool:
	return not brick.squares(at).any(func(s: Vector2i) -> bool: return squares.has(s))


## True if some of `brick` is on the grid, so the rules reach it and the arena draws it.
func in_view(brick: Brick) -> bool:
	return brick.rect().intersects(grid())


## The body on a brick cell's top square, or null: a level is painted on brick cells.
func brick(cell: Vector2i) -> Brick:
	return squares.get(square(cell))


## The point of `brick` a proc goes to or from, near `near`: its centre, but on a body more than a brick cell long
## (the boss) the nearest point at least half a brick cell in from its edges, as near as a brick cell's centre in it.
static func point(brick: Brick, near: Vector2) -> Vector2:
	var r := brick.rect()
	var inset := (r.size * 0.5).min(BRICK * 0.5)
	return near.clamp(r.position + inset, r.end - inset)


## Every body with a square on the grid that overlaps `area` (touching edges do not count), by column from the
## paddle side and then down, by its first such square, then each of a loose crate whose rect() does. A blast
## reaches this way.
func bricks_in(area: Rect2) -> Array[Brick]:
	var first := square_at(area.position)
	first.y = maxi(first.y, 0)  # past the paddle-side edge too: a body sliding across the loss line may stand there (Round, SLIDES)
	var last := square_at(area.end).min(Vector2i(cols - 1, rows * 2 - 1))  # never a square off the grid
	var out: Array[Brick] = []
	var seen := {}
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var b: Brick = squares.get(Vector2i(x, y))
			if b and not seen.has(b) and Rect2(Vector2(x, y) * SQUARE, Vector2.ONE * SQUARE).intersects(area):
				seen[b] = true
				out.append(b)
	for c in crates_in(area):  # then a loose crate's, by its rect(), after those
		for b in c.bricks:
			if b.rect().intersects(area):  # ponytail: a turned body's bounding box; its own box in the crate's frame if a blast's corners show it
				out.append(b)
	return out


## The column, as painted, at and past which a repeating pattern makes no copy: length, less the moat before a boss.
func pattern_end() -> int:
	return length - (MOAT if boss_hp > 0 else 0)


## Arena Size and the rows Levels.read is asked for (Round, BUILDING): `extra` more rows, a multiple of 4, up to
## MAX_ROWS, so more columns too, and the bricks as painted tiled down into the new rows by the pattern's own period
## (_period), each copy a brick like the one it copies, so a pattern that repeats every 4 brick rows on a 10-row grid
## goes on whole. Below 0 the rows go and the bricks on them with them. A length grows by the columns added, so the
## boss still starts as far past the back wall; it grows with the rows (boss_size).
func grow(extra: int) -> void:
	var height := rows * 2  # squares as painted
	var period := _period()
	var was := cols
	rows = clampi(rows + extra, 4, MAX_ROWS)
	if length > 0:
		length += cols - was
	for b in bricks.duplicate():
		if b.squares().any(func(s: Vector2i) -> bool: return s.y >= rows * 2):
			take(b)
		elif b.at.y >= height - period:  # the pattern's last period carries on down
			for y in range(b.at.y + period, rows * 2, period):
				put(b.copy(), Vector2i(b.at.x, y))


# The squares down the painted pattern repeats by: the least whole number of brick rows that finds a brick like each
# brick that far below and above it, wherever that is on the grid; the grid's height if no less will do.
func _period() -> int:
	var height := rows * 2
	for p in range(4, height, 4):
		if bricks.all(func(b: Brick) -> bool: return _like(b, b.at.y + p) and _like(b, b.at.y - p)):
			return p
	return height


# True if square row `y` of `b`'s column is off the grid, or holds a brick like `b` (shape and HP) starting there.
func _like(b: Brick, y: int) -> bool:
	if y < 0 or y >= rows * 2:
		return true
	var c: Brick = squares.get(Vector2i(b.at.x, y))
	return c != null and c.at == Vector2i(b.at.x, y) and c.hp == b.hp and c.shape == b.shape


## Brick Density and the density Levels.read is asked for (Round, BUILDING): the bricks as painted (and grown) laid
## out again at the layout of `density` whose fill (_fill) is nearest `percent`; the first lays nothing out. The
## pattern is bands density[0].y squares tall from the top; band i's bricks, every density[0].x columns
## from the pattern's front column (density[0].z further back in an odd band), go to the same place in band i of the
## layout's numbers, and the bands go on down while a band's bricks fit, each as the band two above it. Each brick
## left of the rightmost is then copied every layout's repeat columns up to it, so the last `repeat` columns are the
## pattern whole (Round, MOVING LEVELS). `repeat` and the advance's `size` take the layout's, and a ladder's `by`
## its repeat (LevelMove.ladder). With a `slope` it lays out stairs instead (_stairs), with a `noise` Scatter
## (_scatter), with an advance of LOCKS Locks (_locks), with one of TEETH Teeth (_teeth), with one of SHOVE Blocks
## (_blocks), with one of INVADERS Invaders (_invaders), and with one of JOSTLE Jostle (_jostle).
func densify(percent: float) -> void:
	if advance and advance.waves == LevelMove.Waves.JOSTLE and not bricks.is_empty():
		_jostle(percent)
		return
	if advance and advance.waves == LevelMove.Waves.INVADERS and not bricks.is_empty():
		_invaders(percent)
		return
	if advance and advance.waves == LevelMove.Waves.LOCKS and not bricks.is_empty():
		_locks(percent)
		return
	if advance and advance.waves == LevelMove.Waves.TEETH and not bricks.is_empty():
		_teeth(percent)
		return
	if advance and advance.waves == LevelMove.Waves.SHOVE and not bricks.is_empty():
		_blocks(percent)
		return
	if noise and not bricks.is_empty():
		_scatter(percent)
		return
	if slope > 0 and not bricks.is_empty():
		_stairs(percent)
		return
	var layout := 0
	for k in density.size():
		if absf(_fill(k) - percent) < absf(_fill(layout) - percent):
			layout = k
	if layout <= 0 or bricks.is_empty():
		return
	var was := density[0]
	var now := density[layout]
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var height := rows * 2
	var bands := ceili(float(height) / was.y)
	var laid := []  # [brick, where it goes]
	for i in ceili(float(height) / now.y):
		var from := i
		while from >= bands:
			from -= 2
		for b in bricks:
			@warning_ignore("integer_division")
			if b.at.y / was.y != from:
				continue
			var k := floori(float(b.at.x - first - was.z * (i % 2)) / was.x)  # its period in the band
			var at := b.at + Vector2i(k * (now.x - was.x) + (now.z - was.z) * (i % 2), i * now.y - from * was.y)
			if b.squares(at).all(func(s: Vector2i) -> bool: return s.y < height):
				laid.append([b, at])
	var right: int = laid.map(func(l: Array) -> int: return l[1].x).max()
	for l in laid.duplicate():
		for x in range(l[1].x + now.x, right + 1, now.x):
			laid.append([l[0], Vector2i(x, l[1].y)])
	bricks.clear()
	squares.clear()
	for l in laid:
		put(l[0].copy(), l[1])
	repeat = now.x
	if advance:
		advance = advance.duplicate()
		advance.size = now.w
		if advance.ladder:  # a step of a whole repeat, at the same columns a second
			var scale := float(now.x) / advance.by
			advance.every *= scale
			advance.apart *= scale
			advance.by = now.x


# Stairs (densify): the pattern laid out again, one period of it from its front column, as diagonal bands of bricks, each brick
# row's `slope` columns right of the row above's, so the channel between two bands runs on into the row below
# through an opening of the channel less the slope. The channel stays as painted (`repeat` less the top row's band
# from the front column) and the band is widened or narrowed to `percent`, so the opening is the same at every
# density; `repeat` becomes the band and channel. A band is never narrower than the slope, or the bands would part
# and the opening grow: 8 columns of channel and a slope of 4 hold 33% at the least. ponytail: one HP all over, the
# first painted brick's; a stairs scene paints 1 HP. Over 95% asked lays 95%.
func _stairs(percent: float) -> void:
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var channel := repeat - bricks.filter(func(b: Brick) -> bool: return b.at.y == 0 and b.at.x < first + repeat).size()
	var p := clampf(percent, 1.0, 95.0)
	var band := maxi(slope, roundi(channel * p / (100.0 - p)))
	var hp := bricks[0].hp
	bricks.clear()
	squares.clear()
	repeat = band + channel
	@warning_ignore("integer_division")
	for r in rows / 2:
		for x in range(first, first + repeat):  # one period: the round and its boss lay the rest (Round, MOVING LEVELS)
			if posmod(x - first - slope * r, repeat) < band:
				put(Brick.new(hp), square(Vector2i(x, r)))


# Scatter (densify), 204's Halftone: one run of `noise` over the whole pattern, from its front column (the leftmost
# painted) to pattern_end() and down every square row. A square's density is 0 on the noise's lowest ranks and rises
# evenly to 1 over the next SCATTER_RAMP of them; the ramp is risen until the density averages `percent` (Brick
# Density's Rise: the solid cores spread and the thin edges fill in), and an 8 x 8 Bayer dither paints the square
# where its density beats its threshold. Painted by square: each run of painted squares in a brick cell is a painted
# brick of that many, with its share of the HP. The noise is by square, so grown rows run on at the same scale.
# `repeat` becomes the pattern's span, so nothing is copied. ponytail: one HP all
# over, the first painted brick's, as _stairs.
func _scatter(percent: float) -> void:
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var hp := bricks[0].hp
	var height := rows * 2
	var values := PackedFloat32Array()
	for x in range(first, pattern_end()):
		for y in height:
			values.append(noise.get_noise_2d(x + 0.5, y + 0.5))  # off the lattice, where Perlin is 0
	var ranks := values.duplicate()
	ranks.sort()
	var rise := _rise(clampf(percent, 0.0, 100.0) / 100.0)
	bricks.clear()
	squares.clear()
	repeat = pattern_end() - first
	var i := 0
	for x in range(first, pattern_end()):
		var on: Array[bool] = []
		for y in height:
			var density := clampf((ranks.bsearch(values[i]) / (values.size() - 1.0) - rise) / SCATTER_RAMP, 0.0, 1.0)
			on.append((_bayer(x % 8, y % 8) + 0.5) / 64.0 < density)
			i += 1
		for y in height:
			if on[y] and (y % 4 == 0 or not on[y - 1]):  # a run's top, in its brick cell
				var run := 1
				while y + run < height and (y + run) % 4 != 0 and on[y + run]:
					run += 1
				put(Brick.new(hp * run / 4.0, Vector2i(1, run)), Vector2i(x, y))


# Locks (densify), 311's Airlock: from the pattern's front column (the leftmost painted) to pattern_end(), as many
# whole units as fit, each an A frame and a B door the advance's `size` columns wide each, and `room` empty columns
# behind them (slab; Round, LOCKS moves the doors). Every column of a frame or a door is a block against each wall,
# the share of the grid's height AIRLOCK gives at the density nearest `percent` (so Arena Size keeps the shares):
# 4-square bricks from the wall in and what is left as one smaller brick at the block's inner face, with its share of
# the HP. Brick Density shrinks the rooms first, then thickens the blocks. `lock` becomes half the lane, so a shut
# door's halves meet in the middle over the frame's lane, and `repeat` the pattern's span, so nothing is copied. The
# last unit stands flush to the moat, the room in front of it taking the columns left over, so the boss that lays it
# stands the moat behind it (423).
# ponytail: one HP all over, the first painted brick's, as _stairs.
func _locks(percent: float) -> void:
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var hp := bricks[0].hp
	var height := rows * 2
	var air := _nearest(AIRLOCK, percent)
	var block := roundi(height * air.y)
	lock = rows - block
	room = int(air.z)
	var w := advance.size
	repeat = pattern_end() - first
	bricks.clear()
	squares.clear()
	var units := range(first, pattern_end() - 2 * w + 1, 2 * w + room)
	if units:
		units[-1] = pattern_end() - 2 * w
	for c in units:
		for x in range(c, c + 2 * w):
			for k in range(0, block, 4):
				var run := mini(4, block - k)
				put(Brick.new(hp * run / 4.0, Vector2i(1, run)), Vector2i(x, k))
				put(Brick.new(hp * run / 4.0, Vector2i(1, run)), Vector2i(x, height - k - run))


# The row of `table` (AIRLOCK, BITES) whose density, its x, is nearest `percent`; the first on a tie.
static func _nearest(table: Array[Vector3], percent: float) -> Vector3:
	var best := table[0]
	for row in table:
		if absf(row.x - percent) < absf(best.x - percent):
			best = row
	return best


## Locks (_locks): the slab the column `x` as painted is in, counted from the pattern's front column `first`: A frames
## even and B doors odd (door k is slab 2k + 1), -1 in a room or past the last unit, flush to the moat.
func slab(x: int, first: int) -> int:
	var w := advance.size
	var period := 2 * w + room
	var last := floori(float(pattern_end() - 2 * w - first) / period)
	var k := mini(floori(float(x - first) / period), last)
	var u := x - first - k * period if k < last else x - pattern_end() + 2 * w
	@warning_ignore("integer_division")
	return -1 if u < 0 or u >= 2 * w else k * 2 + u / w


# Teeth (densify), 206's Molars: lanes on a grid whose last tooth ends the moat (Board.MOAT's 4 columns) before
# `length` (the boss's column, 421), each a tooth and the gap behind it, and as many as reach the pattern's front column
# (the leftmost painted), the front one cut there (the advance's `cut`); the teeth against the floor and the ceiling by
# turns from the front lane's floor (Round, TEETH switches them). BITES gives the width and the gap at the density
# nearest `percent` (437's round 8 "c"): Brick Density brings the teeth closer and thicker together, 3 columns 4 apart
# to 7 columns 2 apart, and each is as long as fills `percent` of its lane, 7/12 of the grid's height at the least and
# 11/12 at the most, so Arena Size grows it and the tips overlap. 4-square bricks from the wall in and what is left as
# one smaller brick at the tip, with its share of the HP. `lock` becomes the height less the length, the advance's
# `size` the lane, and `repeat` two lanes, a tooth on each wall: only the lanes before the back's whole repeats, one
# repeat more and each that ends in view are painted, and the round copies the last on to the moat, or its boss lays
# it (src/sim/laying/teeth.gd). ponytail: one HP all over, the first painted brick's, as _stairs.
func _teeth(percent: float) -> void:
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var hp := bricks[0].hp
	var height := rows * 2
	var bite := _nearest(BITES, percent)
	var width := int(bite.y)
	var size := width + int(bite.z)
	var tall := roundi(height * clampf(percent / 100.0 * size / width, 7.0 / 12.0, 11.0 / 12.0))
	var lanes := ceili(float(length - MOAT - first) / size)  # the most whose tooth reaches `first`
	var from := length - MOAT - width - (lanes - 1) * size  # the front lane's column, uncut
	lock = height - tall
	advance = advance.duplicate()
	advance.size = size
	advance.cut = maxi(first - from, 0)
	repeat = size * 2
	var painted := mini(lanes, 3 + (lanes - 1) % 2)  # to the first whole repeat from the back, and one more
	while painted + 2 <= lanes and from + (painted + 2) * size <= cols:  # and each repeat more that ends in view
		painted += 2
	bricks.clear()
	squares.clear()
	for x in range(maxi(first, from), from + painted * size):
		if posmod(x - from, size) >= width:
			continue
		@warning_ignore("integer_division")
		var top := (x - from) / size % 2 == 1
		for k in range(0, tall, 4):
			var run := mini(4, tall - k)
			put(Brick.new(hp * run / 4.0, Vector2i(1, run)), Vector2i(x, k if top else height - k - run))


# Blocks (densify), 437 round 8's conveyor (_conveyor): a square block a lane from the back of the arena, as many as
# fit before the boss's place (`length`) a lane behind the last, so Long Field adds blocks. Each stands in the middle
# of the height, as many columns wide as squares tall, its side the one that fills `percent` of its lane (14 to 16
# columns at 12 rows, 42 to 50 at 32), 4 at least and 2 short of the lane and the height at most. 4-square bricks from
# its top down and what is left as one smaller brick at its foot, with its share of the HP; a round cuts them and
# gives them their kinds and their column's HP as any painted brick (Round, FILLING, BRICK HP). `repeat` becomes the
# run, so nothing is copied. ponytail: one HP all over, the first painted brick's, as _stairs.
func _blocks(percent: float) -> void:
	var hp := bricks[0].hp
	var height := rows * 2
	var lane := advance.size
	var first := stop + lane
	var side := clampi(roundi(sqrt(percent / 100.0 * lane * height)), 4, mini(height, lane) - 2)
	@warning_ignore("integer_division")
	var top := (height - side) / 2
	bricks.clear()
	squares.clear()
	for k in maxi(floori(float(length - first) / lane), 1):
		for x in range(first + k * lane, first + k * lane + side):
			for y in range(top, top + side, 4):
				var run := mini(4, top + side - y)
				put(Brick.new(hp * run / 4.0, Vector2i(1, run)), Vector2i(x, y))
	repeat = pattern_end() - first


# Invaders (densify), 208's Squadrons: from the pattern's front column (the leftmost painted) to pattern_end(), as many
# squadrons as fit, the advance's `size` columns apart, each 4 files of aliens, an alien a painted brick tall and its
# style's width. Its styles are 208 round 2's Brick Density ranks, [alien width in columns, file pitch in columns, alien
# pitch in squares, least sweep room in squares, squadron pitch in columns]: aliens 2 wide every 6 squares, then
# closer (every 5) and the squadrons closer, then 3 wide. A file holds as many aliens as fit leaving its style's least
# room (Arena Size makes the squadrons taller), every squadron from the middle of that room. The style is the one whose
# fill at its own pitch is nearest `percent` (27, 36 and 50% at 24 rows), and the squadrons' pitch, a column apart at
# the least, the one that brings its fill nearest; about 50% at most. `lock` becomes the room, and `repeat` the run, so
# nothing is copied. ponytail: one HP all over, the first painted brick's, as _stairs.
func _invaders(percent: float) -> void:
	const FILES := 4
	const STYLES := [[2, 3, 6, 14, 15], [2, 3, 5, 10, 13], [3, 4, 5, 9, 16]]
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var hp := bricks[0].hp
	var height := rows * 2
	var aliens_of := func(s: Array) -> int: return maxi(1, floori(float(height - s[3] - 4) / s[2]) + 1)
	var off := func(s: Array, p: int) -> float: return absf(100.0 * FILES * aliens_of.call(s) * s[0] * 4 / (p * height) - percent)
	var style: Array = STYLES[0]
	for s: Array in STYLES:
		if off.call(s, s[4]) < off.call(style, style[4]):
			style = s
	var width: int = (FILES - 1) * style[1] + style[0]
	var pitch := width + 1
	for p in range(width + 1, pattern_end() - first + 1):
		if off.call(style, p) < off.call(style, pitch):
			pitch = p
	var aliens: int = aliens_of.call(style)
	lock = height - (aliens - 1) * style[2] - 4
	@warning_ignore("integer_division")
	var top := lock / 2
	advance = advance.duplicate()
	advance.size = pitch
	repeat = pattern_end() - first
	bricks.clear()
	squares.clear()
	for file in FILES:
		for r in aliens:
			for dx: int in style[0]:
				var at := Vector2i(file * style[1] + dx, r * style[2])
				for x in range(first, pattern_end() - width + 1, pitch):
					put(Brick.new(hp), at + Vector2i(x, top))


# Jostle (densify), 223's Rack: from the pattern's front column (the leftmost painted) to pattern_end(), strips of
# crates (Crate) front to back, each strip's crates of one side, in squares, by turns from SIDES (half the strips small,
# a third medium, a sixth large, as 223's mixed). A strip holds as many crates as bring its fill to `percent` at a
# column more than their side wide, at most RACK_FULL of the height, spread evenly down it on whole brick rows and
# at its back edge (377: so the strips the boss lays stand MOAT in front of it, src/sim/laying/jostle.gd), each strip
# as far early as the first one's crates would stand behind its front, so the first's stand at the front column, and
# is as wide as brings its fill nearest `percent` (small strips fill the end): from one crate of a strip to about 70% at
# most. A crate is its side in columns by its side over 4 painted bricks, racked, every one exactly on the grid. The
# sides stay as the arena grows, so a taller arena holds more crates. `repeat` becomes the run, so nothing is copied.
# ponytail: one HP all over, the first painted brick's, as _stairs.
func _jostle(percent: float) -> void:
	const SIDES := [4, 8, 4, 12, 4, 8]
	const RACK_FULL := 0.92
	var first: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var hp := bricks[0].hp
	var height := rows * 2
	@warning_ignore("integer_division")
	var shelves := rows / 2  # brick rows
	var f := clampf(percent / 100.0, 0.01, 1.0)
	repeat = pattern_end() - first
	bricks.clear()
	squares.clear()
	var x := first
	var k := 0
	var early := -1  # the columns every strip goes early
	while true:
		var side: int = SIDES[k % SIDES.size()]
		@warning_ignore("integer_division")
		var tall := side / 4
		var n := clampi(ceili(f * (side + 1) * height / (side * side)), 1, maxi(1, floori(RACK_FULL * shelves / tall)))
		var w := maxi(side + 1, roundi(n * side * side / (f * height)))
		if x + w > pattern_end():  # small strips fill what is left
			if side == SIDES[0]:
				break
			k += 1
			continue
		if early < 0:
			early = w - side
		var left := x - early + w - side
		for i in n:
			var crate := Crate.new()
			var top := clampi(roundi((i + 0.5) * shelves / n - tall * 0.5), 0, shelves - tall)
			for dx in side:
				for r in tall:
					var b := Brick.new(hp)
					b.crate = crate
					put(b, square(Vector2i(left + dx, top + r)))
		x += w
		k += 1


# Scatter (_scatter): the rank at which its density starts above 0 for the density to average `mean` over ranks
# spread evenly from 0 to 1, found by halving.
static func _rise(mean: float) -> float:
	var ramp := func(x: float) -> float:  # the density's integral from the ramp's foot to x past it
		return 0.0 if x <= 0.0 else (x * x / (2.0 * SCATTER_RAMP) if x < SCATTER_RAMP else x - SCATTER_RAMP / 2.0)
	var lo := -SCATTER_RAMP
	var hi := 1.0
	for k in 30:
		var at := (lo + hi) / 2.0
		if ramp.call(1.0 - at) - ramp.call(-at) > mean:
			lo = at
		else:
			hi = at
	return lo


# An 8 x 8 Bayer matrix's threshold at (x, y), 0 to 63 (_scatter).
static func _bayer(x: int, y: int) -> int:
	var v := 0
	for k in 3:
		v |= (((x >> k) & 1) ^ ((y >> k) & 1)) << (5 - 2 * k) | ((y >> k) & 1) << (4 - 2 * k)
	return v


# Layout `k`'s fill in percent (densify): `fill` times the first layout's period (repeat x band) over its own.
func _fill(k: int) -> float:
	return fill * density[0].x * density[0].y / (density[k].x * density[k].y)


## Speed: the advance's `every` and `apart` scaled so a brick takes `speed` s on average from the back wall to the
## loss line, `line` units in (Round.loss_line); `first` stays. With no speed the advance stays as the level sets it.
func pace(line: float) -> void:
	if speed > 0.0 and advance:
		_slow(speed / crossing(line))


## A level's pace and length (middle), as its round is built, at its rows: the advance paced to rows / ROWS columns a
## second, or to `speed` if it has one (pace), and `length` the longest at which the boss, coming on with the field
## from the advance's `first`, has its front at the arena's middle by `middle` s (Laying.reaches). The round then
## puts its first cycle off by what a whole column cannot take up (Round, BUILDING), so it is there at `middle` s.
## A board with no middle is paced to its speed only. Blocks (SHOVE) takes its own pace and length (_conveyor).
func schedule(line: float) -> void:
	if advance and advance.waves == LevelMove.Waves.SHOVE:
		_conveyor(line)
		return
	if advance and middle > 0.0 and speed <= 0.0:
		_slow(float(advance.by) / advance.every * ROWS / rows)
	pace(line)
	if advance == null or middle <= 0.0 or boss_hp <= 0:
		return
	var rule := laying()
	length = ceili(cols * 0.5)
	while advance.first + rule.reaches(self, length + 1, line) <= middle:
		length += 1


# Blocks (SHOVE, schedule), 437 round 8's conveyor: the arena from `stop`, a column past the loss line `line`, to the
# back wall is two lanes, and the field steps a whole lane a cycle, all at once, at CONVEYOR times every level's pace
# whatever its speed, sliding over the scene's glide and standing still the rest (60%). The first cycle begins once
# the first block has stood as long, so each block stands a cycle at the back of the arena and a cycle at `stop`, then
# goes over the line (laying/blocks.gd). With a middle, the length is the whole number of blocks that brings the boss's
# front to the arena's middle nearest `middle` s (Laying.reaches), so not on it.
func _conveyor(line: float) -> void:
	stop = roundi(line / SQUARE) + 1
	var lane := ceili((cols - stop) * 0.5)
	advance = advance.duplicate()
	advance.size = lane
	advance.by = lane
	advance.every = lane / (CONVEYOR * rows / ROWS)
	advance.first = advance.every - advance.slide_time()
	if middle <= 0.0 or boss_hp <= 0:
		return
	var off := func(at: int) -> float: return absf(advance.first + laying().reaches(self, at, line) - middle)
	length = stop + lane * 2  # a block
	while off.call(length + lane) < off.call(length):
		length += lane


## The advance's laying rule: Laying's own, the boss stepping with the field, where it names none.
func laying() -> Laying:
	return advance.lays if advance.lays else Laying.new()


# The advance's `every` and `apart` times `scale`: its columns a second over `scale`, its waves' shape kept.
func _slow(scale: float) -> void:
	advance = advance.duplicate()
	advance.every *= scale
	advance.apart *= scale


## The seconds a brick takes on average from the back wall to the loss line `line` units in, at the advance's
## columns a second (`by` over `every`).
func crossing(line: float) -> float:
	return (size().x - line) / SQUARE * advance.every / advance.by


## A board that shares nothing with this one.
func copy() -> Board:
	var b := Board.new(rows)
	b.advance = advance
	b.repeat = repeat
	b.density = density
	b.slope = slope
	b.noise = noise
	b.lock = lock
	b.room = room
	b.stop = stop
	b.fill = fill
	b.fills = fills
	b.speed = speed
	b.middle = middle
	b.length = length
	b.boss_hp = boss_hp
	b.level = level
	b.front_hp = front_hp
	b.back_hp = back_hp
	var crates := {}  # each crate's copy. ponytail: racked only, as every board is copied before its round plays
	for brick in bricks:
		var c := brick.copy()
		if c.crate:
			c.crate = crates.get_or_add(brick.crate, Crate.new())
		b.put(c, brick.at)
	return b
