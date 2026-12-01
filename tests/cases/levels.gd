extends RefCounted
## The three levels against docs/design/levels.md: names, sizes, totals and cells picked from its drawings.
## Cells are brick cells, Vector2i(column, brick row); levels.md's "rows 8-9" is brick row 4.

## The cells each level marks for the balance bot to aim at (LevelData.aims): none at present.
const AIMS := {1: [], 2: [], 3: []}
const LEVELS := {
	1: {"title": "Three Columns", "rows": 12, "bricks": 36, "top": 1, "at_top": 36, "hits": 36, "shift": 3.0},
	2: {"title": "Pairs", "rows": 16, "bricks": 64, "top": 1, "at_top": 64, "hits": 64, "shift": 0.0},
	3: {"title": "Checkerboard", "rows": 20, "bricks": 200, "top": 1, "at_top": 200, "hits": 200, "shift": 0.0},
}
## HP at a cell, 0 for empty: grid corners, the first and last brick columns, and the pattern's edges. Level 1
## moves (shift_every): its bricks start 4 columns back, the last column right of the grid.
const CELLS := {
	1: {
		Vector2i(0, 0): 0, Vector2i(47, 0): 0, Vector2i(0, 5): 0, Vector2i(47, 5): 0,
		Vector2i(33, 3): 0, Vector2i(34, 0): 1, Vector2i(35, 5): 1, Vector2i(36, 2): 0,
		Vector2i(41, 1): 0, Vector2i(42, 0): 1, Vector2i(43, 5): 1, Vector2i(44, 4): 0,
		Vector2i(49, 0): 0, Vector2i(50, 0): 1, Vector2i(51, 5): 1,  # 50-51 wait off screen
	},
	2: {
		Vector2i(0, 0): 0, Vector2i(63, 0): 0, Vector2i(0, 7): 0, Vector2i(63, 7): 0, Vector2i(23, 0): 0, Vector2i(56, 2): 0,
		Vector2i(24, 0): 1, Vector2i(25, 0): 1, Vector2i(26, 0): 0, Vector2i(52, 0): 1, Vector2i(53, 0): 1, Vector2i(54, 0): 0,
		Vector2i(24, 1): 0, Vector2i(24, 2): 0, Vector2i(26, 2): 1, Vector2i(27, 2): 1, Vector2i(55, 2): 1,
		Vector2i(24, 4): 1, Vector2i(26, 6): 1, Vector2i(55, 6): 1, Vector2i(26, 7): 0,
	},
	3: {
		Vector2i(0, 0): 0, Vector2i(79, 0): 0, Vector2i(0, 9): 0, Vector2i(79, 9): 0, Vector2i(29, 0): 0, Vector2i(70, 9): 0,
		Vector2i(30, 0): 1, Vector2i(33, 0): 1, Vector2i(34, 0): 0, Vector2i(37, 0): 0, Vector2i(38, 0): 1,
		Vector2i(30, 1): 0, Vector2i(34, 1): 1, Vector2i(66, 0): 0, Vector2i(66, 1): 1, Vector2i(69, 1): 1,
		Vector2i(30, 9): 0, Vector2i(34, 9): 1, Vector2i(69, 9): 1,
	},
}


func run(t: Node) -> void:
	t.check(Levels.count() == 3, "there are 3 levels")
	t.check(Levels.read(-1) == null and Levels.read(0) == null and Levels.read(4) == null, "read() of a level that does not exist is null")
	t.check(Levels.read(1).board != Levels.read(1).board, "each read() returns a new board")
	# The tile set every level is painted with: tile n is an n + 1 HP brick. No level uses the 3 and 4 HP tiles now.
	var tile_set: TileSet = load("res://levels/bricks.tres")  # kept in a variable: a tile reads its data through its set
	var tiles := tile_set.get_source(0) as TileSetAtlasSource
	for hp in range(1, 5):
		t.check(tiles.get_tile_data(Vector2i(hp - 1, 0), 0).get_custom_data(&"hp") == hp, "tile %d of bricks.tres is a %d HP brick" % [hp - 1, hp])
	t.check(tiles.get_tile_data(Vector2i(4, 0), 0).get_custom_data(&"hp") == 0, "tile 4 of bricks.tres is the bot's aim mark, hp 0")
	t.check(tiles.get_tile_data(Vector2i(0, 0), 1).get_custom_data(&"kind") == "power", "the 1 HP tile's alternative 1 paints a Power Brick")  # no level paints one now
	for n: int in LEVELS:
		var want: Dictionary = LEVELS[n]
		var level := Levels.read(n)
		if level == null or level.board == null:
			t.check(false, "level %d reads as a LevelData with a board" % n)
			continue
		var board := level.board
		t.check(level.number == n and level.title == want.title, "level %d is number %d, %s" % [n, n, want.title])
		t.check(board.rows == want.rows and board.cols == want.rows * 4, "level %d is %d x %d" % [n, want.rows * 4, want.rows])
		var hits := 0
		var top := 0
		var at_top := 0
		var legal := true
		for cell: Vector2i in board.bricks:
			var b := board.brick(cell)
			hits += b.hp
			if b.hp > top:
				top = b.hp
				at_top = 0
			at_top += 1 if b.hp == top else 0
			legal = legal and (board.has_cell(cell) or (board.shift_every > 0.0 and cell.x >= board.cols)) and b.hp >= 1 and b.hp <= 4 and b.kind == &"" and not b.placed
		t.check(legal, "level %d's bricks are standard, 1 to 4 HP, on cells of its grid" % n)
		t.check(board.shift_every == want.shift, "level %d moves every %s s (0 stands still)" % [n, want.shift])
		t.check(board.bricks.size() == want.bricks and board.remaining() == want.bricks, "level %d has %d bricks" % [n, want.bricks])
		t.check(top == want.top and at_top == want.at_top, "level %d's toughest bricks have %d HP, and there are %d of them" % [n, want.top, want.at_top])
		t.check(hits == want.hits, "level %d takes %d hits to clear" % [n, want.hits])
		t.check(level.aims == Array(AIMS[n], TYPE_VECTOR2I, "", null), "level %d marks %s for the bot to aim at" % [n, AIMS[n]])
		for cell: Vector2i in CELLS[n]:
			var b := board.brick(cell)
			var hp := b.hp if b else 0
			t.check(hp == CELLS[n][cell], "level %d's brick cell %s holds %s" % [n, cell, "%d HP" % hp if CELLS[n][cell] else "nothing"])
