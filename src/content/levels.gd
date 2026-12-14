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
## colour. A tile's custom data `kind` is "" for a standard brick, which every demo level's bricks are, or the id
## of a special brick painted into the level (the lemon alternative of the 1 HP tile is a Power Brick); those
## are there every round, on top of the ones the round rolls. No brick read is placed. A tile outside the grid is
## an error and is left out, except right of it on a moving level (`moves`), where it waits off screen. Each
## level brick takes the first move whose cells hold it (Brick.group); `repeat` carries the pattern on (Board).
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
static func read(number: int) -> LevelData:
	if number < 0 or not ResourceLoader.exists(path(number)):
		return null
	var layer: TileMapLayer = load(path(number)).instantiate()
	var level := LevelData.new()
	level.number = number
	level.title = layer.title
	level.keys = layer.keys
	level.tint = layer.tint
	level.motif = layer.motif
	level.board = Board.new(layer.rows)
	level.board.moves = layer.moves
	level.board.repeat = layer.repeat
	level.board.length = layer.length
	level.board.boss_hp = layer.boss_hp
	level.board.boss_pay = layer.boss_pay
	for cell in layer.get_used_cells():
		var tile := layer.get_cell_tile_data(cell)
		var hp: int = tile.get_custom_data(&"hp")
		var waiting: bool = not layer.moves.is_empty() and cell.x >= level.board.cols and level.board.has_cell(Vector2i(0, cell.y))
		if not level.board.has_cell(cell) and not waiting:
			push_error("%s: the tile at %s is outside the %d-row grid" % [path(number), cell, layer.rows])
		elif hp == 0:
			level.aims.append(cell)
		else:
			var brick := Brick.new(hp, StringName(tile.get_custom_data(&"kind")))
			for i in layer.moves.size():
				if layer.moves[i].holds(cell):
					brick.group = i
					break
			level.board.bricks[cell] = brick
	level.aims.sort()
	layer.free()
	return level
