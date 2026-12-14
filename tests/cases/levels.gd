extends RefCounted
## The three levels against docs/design/levels.md: names, sizes, totals, cells picked from its drawings and how
## each moves. Cells are brick cells, Vector2i(column, brick row); levels.md's "rows 8-9" is brick row 4.

## The cells each level marks for the balance bot to aim at (LevelData.aims): none at present.
const AIMS := {1: [], 2: [], 3: []}
## `moves`: each LevelMove as [by, first, every]: one, the whole field one column at a time; `repeat`: Board.repeat;
## `length`: Board.length, the boss's column, Board.MOAT past where the pattern ends; `boss`: Board.boss_hp; `pay`: Board.boss_pay.
const LEVELS := {
	1: {"title": "Columns", "rows": 12, "bricks": 36, "top": 1, "at_top": 36, "hits": 36, "gold": 0, "moves": [[1, 1.0, 1.0]], "repeat": 8, "length": 72, "boss": 25, "pay": 40},
	2: {"title": "Pairs", "rows": 16, "bricks": 96, "top": 1, "at_top": 96, "hits": 96, "gold": 0, "moves": [[1, 1.2, 1.2]], "repeat": 4, "length": 88, "boss": 125, "pay": 1600},
	3: {"title": "Checkerboard", "rows": 20, "bricks": 200, "top": 1, "at_top": 200, "hits": 200, "gold": 25,
		"moves": [[1, 0.8, 0.8]], "repeat": 8, "length": 120, "boss": 150, "pay": 18000},
}
## HP at a cell, 0 for empty: grid corners, the first and last brick columns, and the pattern's edges. Level 1's
## bricks start 4 columns back, the last column right of the grid; level 3's 8 back, two columns of squares right of it.
## (Those were drawn on 4 columns a row; on 3.75 (ticket 052) more of each pattern waits off screen.)
const CELLS := {
	1: {
		Vector2i(0, 0): 0, Vector2i(44, 0): 0, Vector2i(0, 5): 0, Vector2i(44, 5): 0,
		Vector2i(33, 3): 0, Vector2i(34, 0): 1, Vector2i(35, 5): 1, Vector2i(36, 2): 0,
		Vector2i(41, 1): 0, Vector2i(42, 0): 1, Vector2i(43, 5): 1, Vector2i(44, 4): 0,
		Vector2i(49, 0): 0, Vector2i(50, 0): 1, Vector2i(51, 5): 1,  # 45 and up wait off screen
	},
	2: {
		Vector2i(0, 0): 0, Vector2i(71, 0): 0, Vector2i(0, 7): 0, Vector2i(71, 7): 0, Vector2i(23, 0): 0, Vector2i(24, 1): 0,
		Vector2i(24, 0): 1, Vector2i(25, 0): 1, Vector2i(26, 0): 0, Vector2i(68, 0): 1, Vector2i(69, 0): 1, Vector2i(70, 0): 0,
		Vector2i(24, 2): 0, Vector2i(26, 2): 1, Vector2i(27, 2): 1, Vector2i(71, 2): 1, Vector2i(71, 6): 1,
		Vector2i(24, 4): 1, Vector2i(26, 6): 1, Vector2i(24, 7): 0,  # 60 and up wait off screen
	},
	3: {
		Vector2i(0, 0): 0, Vector2i(0, 9): 0, Vector2i(47, 0): 0, Vector2i(47, 9): 0,
		Vector2i(48, 0): 1, Vector2i(51, 0): 1, Vector2i(52, 0): 0, Vector2i(55, 0): 0, Vector2i(56, 0): 1,
		Vector2i(48, 1): 0, Vector2i(52, 1): 1, Vector2i(76, 0): 0, Vector2i(79, 1): 1, Vector2i(84, 0): 0, Vector2i(84, 1): 1,
		Vector2i(48, 9): 0, Vector2i(52, 9): 1, Vector2i(87, 9): 1, Vector2i(88, 0): 0,  # 75-87 wait off screen
	},
}
## The group (Brick.group: its index in Board.moves) of a brick at a cell: the whole field is one.
const GROUPS := {
	1: {Vector2i(34, 0): 0, Vector2i(51, 5): 0},
	2: {Vector2i(24, 0): 0, Vector2i(26, 2): 0, Vector2i(71, 6): 0},
	3: {Vector2i(48, 0): 0, Vector2i(52, 1): 0, Vector2i(87, 9): 0},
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
	t.check(tiles.get_tile_data(Vector2i(0, 0), 2).get_custom_data(&"kind") == "gold", "the 1 HP tile's alternative 2 paints a Gold Brick")
	for n: int in LEVELS:
		var want: Dictionary = LEVELS[n]
		var level := Levels.read(n)
		if level == null or level.board == null:
			t.check(false, "level %d reads as a LevelData with a board" % n)
			continue
		var board := level.board
		t.check(level.number == n and level.title == want.title, "level %d is number %d, %s" % [n, n, want.title])
		t.check(board.rows == want.rows and board.cols * 4 == want.rows * 15, "level %d is %d x %d" % [n, want.rows * 15 / 4, want.rows])
		var hits := 0
		var top := 0
		var at_top := 0
		var legal := true
		var gold := 0
		for cell: Vector2i in board.bricks:
			var b := board.brick(cell)
			hits += b.hp
			if b.hp > top:
				top = b.hp
				at_top = 0
			at_top += 1 if b.hp == top else 0
			legal = legal and (board.has_cell(cell) or (not board.moves.is_empty() and cell.x >= board.cols)) and b.hp >= 1 and b.hp <= 4 and b.kind in [&"", &"gold"] and not b.placed
			gold += 1 if b.kind == &"gold" else 0
		t.check(legal, "level %d's bricks are standard or painted gold, 1 to 4 HP, on cells of its grid" % n)
		t.check(gold == want.gold, "level %d paints %d gold bricks" % [n, want.gold])
		var moves := board.moves.map(func(m: LevelMove) -> Array: return [m.by, m.first, m.every])
		t.check(moves == want.moves and board.repeat == want.repeat and board.length == want.length and board.boss_hp == want.boss and board.boss_pay == want.pay,
				"level %d moves as %s (by, first, every) and repeats every %d columns up to column %d, where a boss of %d HP worth %d comes in" % [n, want.moves, want.repeat, want.length, want.boss, want.pay])
		t.check(board.bricks.size() == want.bricks and board.remaining() == want.bricks, "level %d has %d bricks" % [n, want.bricks])
		t.check(top == want.top and at_top == want.at_top, "level %d's toughest bricks have %d HP, and there are %d of them" % [n, want.top, want.at_top])
		t.check(hits == want.hits, "level %d takes %d hits to clear" % [n, want.hits])
		t.check(level.aims == Array(AIMS[n], TYPE_VECTOR2I, "", null), "level %d marks %s for the bot to aim at" % [n, AIMS[n]])
		# Every brick the level will make, as painted: with a Gold Brick for each, the build picks them all (Round.ahead).
		var stats := Balance.new()
		stats.put(&"gold_count", 100000)
		var round := Round.new(board, null, stats, 1)
		var cells := round.ahead.keys()
		cells.append_array(round.board.bricks.keys().filter(func(c: Vector2i) -> bool: return round.board.bricks[c] != round.boss))
		var face := board.length
		t.check(cells.all(func(c: Vector2i) -> bool: return c.x < face - Board.MOAT) and cells.any(func(c: Vector2i) -> bool: return c.x == face - Board.MOAT - 1),
				"level %d's pattern ends %d columns in front of the boss across the whole height, with nothing beside or behind it" % [n, Board.MOAT])
		for cell: Vector2i in CELLS[n]:
			var b := board.brick(cell)
			var hp := b.hp if b else 0
			t.check(hp == CELLS[n][cell], "level %d's brick cell %s holds %s" % [n, cell, "%d HP" % hp if CELLS[n][cell] else "nothing"])
		for cell: Vector2i in GROUPS[n]:
			var b := board.brick(cell)
			t.check(b != null and b.group == GROUPS[n][cell], "level %d's brick at %s moves with group %d" % [n, cell, GROUPS[n][cell]])
