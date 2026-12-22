class_name Levels
## Finds the levels and reads them. The level screen, the hub's thumbnail, the tests and the balance bot all get
## a level through read(); nothing else opens a level scene.
##
## A level is the scene levels/level_<n>.tscn, numbered from 1 with no gaps. Adding a level is adding the next
## file. The balance bot's own `level=0` and `level=-1` are its test boards, not scenes.
##
## HOW A LEVEL IS WRITTEN. The scene's root is a TileMapLayer with levels/level.gd, which gives it `title` and
## `rows` (a multiple of 4; columns are always rows x 3.75). Its tile set is levels/bricks.tres, whose tiles are one brick cell
## (16 x 64), so a map cell is a Board brick cell, Vector2i(column, brick row), and one tile is one brick. A
## tile's HP is its custom data `hp`; each tile shows its HP as a digit and, in the editor, in the game's HP
## colour. A tile outside the grid is
## an error and is left out, except right of it on a moving level (`advance`), where it waits off screen; `repeat`
## carries the pattern on (Board).
##
## The tile whose `hp` is 0 (the hollow one with a cross) is not a brick: it marks a cell a skilled player aims
## for, such as a gap that lets the ball behind a wall. It goes to LevelData.aims, and only the balance bot reads
## those; the game never sees them.

const DIR := "res://levels"


## The scene of level `number`. The file may not exist.
static func path(number: int) -> String:
	return "%s/level_%d.tscn" % [DIR, number]


## How many levels there are: the highest n for which level_1 to level_n all exist.
static func count() -> int:
	var n := 0
	while ResourceLoader.exists(path(n + 1)):
		n += 1
	return n


## The keys level `number`'s first clear pays (its scene's `keys`), without reading its bricks. The level must exist.
static func keys(number: int) -> int:
	var layer: TileMapLayer = load(path(number)).instantiate()
	var n: int = layer.keys
	layer.free()
	return n


## Level `number` as board data, or null if there is no such level. Each call returns a new LevelData, so the
## caller may keep it.
##
## THE GENERATOR. A level is built from three numbers, each the level's own when 0: `rows` (a multiple of 4, at most
## Board.MAX_ROWS; Board.grow tiles the pattern down to them or cuts it), `density`, the share of the pattern that is
## bricks in percent (Board.fills, scaled from the level's own, so Brick Density's ranks step up from it; a round
## packs to the nearest of the scene's layouts, Board.densify), and `speed`, the seconds a brick takes on average from
## the back wall to the loss line (Board.speed, Board.pace). The painted scene is the pattern they work on.
static func read(number: int, rows := 0, density := 0.0, speed := 0.0) -> LevelData:
	if number < 0 or not ResourceLoader.exists(path(number)):
		return null
	return _read(path(number), number, rows, density, speed)


## A pattern not yet in the game's list (211 places it), levels/<name>.tscn such as stairs, read as read() reads a
## level and played as the level after the last (Board.level, so its bricks pay as that level's would). Null if there
## is no such pattern.
static func read_named(name: String, rows := 0, density := 0.0, speed := 0.0) -> LevelData:
	var file := "%s/%s.tscn" % [DIR, name]
	return _read(file, count() + 1, rows, density, speed) if ResourceLoader.exists(file) else null


static func _read(file: String, number: int, rows: int, density: float, speed: float) -> LevelData:
	var layer: TileMapLayer = load(file).instantiate()
	var level := LevelData.new()
	level.number = number
	level.title = layer.title
	level.keys = layer.keys
	level.tint = layer.tint
	level.motif = layer.motif
	level.board = Board.new(layer.rows)
	level.board.advance = layer.advance
	level.board.repeat = layer.repeat
	level.board.density = layer.density
	level.board.slope = layer.slope
	level.board.noise = layer.noise
	level.board.length = layer.length
	level.board.boss_hp = layer.boss_hp
	level.board.level = number
	level.board.front_hp = layer.front_hp
	level.board.back_hp = layer.back_hp
	for cell in layer.get_used_cells():
		var tile := layer.get_cell_tile_data(cell)
		var hp: int = tile.get_custom_data(&"hp")
		var waiting: bool = layer.advance != null and cell.x >= level.board.cols and level.board.has_cell(Vector2i(0, cell.y))
		if not level.board.has_cell(cell) and not waiting:
			push_error("%s: the tile at %s is outside the %d-row grid" % [file, cell, layer.rows])
		elif hp == 0:
			level.aims.append(cell)
		else:
			level.board.put(Brick.new(hp), Board.square(cell))
	level.aims.sort()
	level.board.fill = layer.fills[0] if layer.fills else 0.0
	for f in layer.fills:  # a new array: the scene's is shared
		level.board.fills.append(f * density / layer.fills[0] if density > 0.0 else f)
	level.board.speed = speed
	if rows > 0:
		level.board.grow(snappedi(rows, 4) - layer.rows)
	layer.free()
	return level
