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
##          :                |                                       |
##          :   paddle lane  |  grid: cols x rows cells of 16 x 32   |     y = 0         top wall
##          :   (no bricks)  |  bricks sit in brick cells of 16 x 64 |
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
## BRICK CELLS. A brick is 1 column by 2 rows and always starts on an even row, so bricks are addressed by brick
## cell: Vector2i(column, brick row), with column in 0 ..< cols and brick row in 0 ..< rows / 2. Brick row r
## covers grid rows 2r and 2r + 1 (docs/design/levels.md counts grid rows: its "rows 8-9" is brick row 4).
## Every `cell` in the rules and in signals is a brick cell. cell_rect() gives its rectangle.

const CELL := Vector2(16, 32)  ## One grid cell, in units
const BRICK := Vector2(16, 64)  ## One brick cell, in units. Also "a square" is BRICK.y on each side
const BASE_ROWS := 16  ## The level size at which one unit is SCALE screen pixels
const SCALE := 1.1875  ## Screen pixels per unit on a 16-row level: whole-pixel 19 x 38 cells
const LANE_PX := 58.0 * SCALE  ## The paddle lane's width in screen pixels, the same at every level size
const MOAT := 4  ## Columns left empty in front of the boss, across the whole height (pattern_end)

## Grid rows. A multiple of 4, set by the level.
var rows: int
## Grid columns: always rows * 3.75 (60 on 16 rows), so rows is a multiple of 4. Other rows are floored.
var cols: int:
	get:
		return rows * 15 / 4
## Every brick on the board, by brick cell. A cell with no entry is empty. A broken brick is erased.
## On a moving level (moves) a level brick may also be right of the grid, off screen: nothing reaches or draws
## it until it has moved onto a cell of the grid (has_cell).
var bricks: Dictionary[Vector2i, Brick] = {}
## A moving level: its groups of bricks and when each steps toward the paddle (Round, MOVING LEVELS; a level
## brick's group is Brick.group). Empty for a level that stands still. Shared and read-only.
var moves: Array[LevelMove] = []
## A moving level whose pattern goes on for ever: the level bricks in the last `repeat` columns of the level as
## built (up to its rightmost brick) are copied every `repeat` columns further right, without end, as the level
## moves (Round, MOVING LEVELS). 0 repeats nothing.
var repeat := 0
## A repeating pattern's end: no copy is made at or past this column, counted as painted (Round, MOVING LEVELS).
## 0 never ends it. With a boss it is the boss's column, and copies stop MOAT columns short of it (pattern_end,
## Round, THE BOSS).
var length := 0
## The boss's HP; 0 for a board with no boss (Round, THE BOSS).
var boss_hp := 0
## The lump sum in points killing the boss pays, once and never multiplied (tally.boss, Coins).
var boss_pay := 0
## A level brick's HP at the front column of the pattern and at its last (Round, BRICK HP). 1 and 1 keep the painted HP.
var front_hp := 1.0
var back_hp := 1.0


func _init(p_rows := BASE_ROWS) -> void:
	rows = p_rows


## Screen pixels per unit: SCALE * 16 / rows.
func zoom() -> float:
	return SCALE * BASE_ROWS / rows


## The grid's size in units: cols * 16 by rows * 32. On screen this is always 1140 x 608.
func size() -> Vector2:
	return Vector2(cols, rows) * CELL


## The boss's size in brick cells: every brick row, top wall to bottom wall, and as wide as it is tall, so rows * 2
## columns (384, 512 and 640 units square on 12, 16 and 20 rows).
func boss_size() -> Vector2i:
	return Vector2i(rows * 2, rows / 2)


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


## The rectangle of a brick cell, in units. A brick is drawn 1 unit smaller on every side (14 x 62).
func cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell) * BRICK, BRICK)


## What of the brick at `cell` stands, as rectangles in units: each of its pieces (Brick.pieces), else its
## cell_rect. The rules hit, sweep and reach it by these.
func brick_rects(cell: Vector2i) -> Array[Rect2]:
	var brick := bricks[cell]
	if brick.pieces.is_empty():
		return [cell_rect(cell)]
	var out: Array[Rect2] = []
	for p in brick.pieces:
		out.append(part(cell_rect(cell), p.span))
	return out


## The part of `rect` a Fracture piece's span (Brick.span) names, in quarters of it from the top.
static func part(rect: Rect2, span: Vector2i) -> Rect2:
	var quarter := rect.size.y * 0.25
	return Rect2(rect.position.x, rect.position.y + span.x * quarter, rect.size.x, span.y * quarter)


## The brick cell that contains a point. It may be outside the board; check with has_cell().
func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / BRICK).floor())


## The brick at a cell, or null.
func brick(cell: Vector2i) -> Brick:
	return bricks.get(cell)


## Every cell holding a brick whose rectangle overlaps `area` (touching edges do not count), by column from the
## paddle side and then down, with one cell for a brick that has several (the boss). A blast reaches this way.
func bricks_in(area: Rect2) -> Array[Vector2i]:
	var first := cell_at(area.position).max(Vector2i.ZERO)
	var last := cell_at(area.end).min(Vector2i(cols - 1, rows / 2 - 1))  # never a brick off the grid
	var cells: Array[Vector2i] = []
	var seen := {}
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var c := Vector2i(x, y)
			if bricks.has(c) and not seen.has(bricks[c]) and brick_rects(c).any(func(r: Rect2) -> bool: return r.intersects(area)):
				seen[bricks[c]] = true
				cells.append(c)
	return cells


## The column, as painted, at and past which a repeating pattern makes no copy: length, less the moat before a boss.
func pattern_end() -> int:
	return length - (MOAT if boss_hp > 0 else 0)


## Arena Size (Round, BUILDING): `extra` more rows, a multiple of 4, so more columns too, and the bricks as painted
## tiled down into the new rows, each copy a brick like the one it copies. A length grows by the columns added, so the
## boss still starts as far past the back wall; it grows with the rows (boss_size).
func grow(extra: int) -> void:
	var period := rows / 2  # brick rows as painted
	var was := cols
	rows += extra
	if length > 0:
		length += cols - was
	for cell: Vector2i in bricks.keys():
		for y in range(cell.y + period, rows / 2, period):
			bricks[Vector2i(cell.x, y)] = bricks[cell].copy()


## A board that shares nothing with this one.
func copy() -> Board:
	var b := Board.new(rows)
	b.moves = moves
	b.repeat = repeat
	b.length = length
	b.boss_hp = boss_hp
	b.boss_pay = boss_pay
	b.front_hp = front_hp
	b.back_hp = back_hp
	for cell: Vector2i in bricks:
		b.bricks[cell] = bricks[cell].copy()
	return b
