extends RefCounted
## The three painted patterns (Columns, March, Checkerboard, read by name) against docs/design/levels.md: names, sizes, totals, cells picked from its drawings and how
## each moves. Cells are brick cells, Vector2i(column, brick row); levels.md's "rows 8-9" is brick row 4.

## The cells each level marks for the balance bot to aim at (LevelData.aims): none at present.
const AIMS := {"columns": [], "march": [], "checkerboard": []}
## `advance`: its LevelMove as [waves, by, size, apart, first, every] (docs/design/levels.md, "The advance"); `repeat`: Board.repeat;
## `length`: Board.length, the boss's column, Board.MOAT past where the pattern ends; `boss`: Board.boss_hp; Board.level is its number; `front`, `back`: Board.front_hp, back_hp.
const LEVELS := {
	"columns": {"title": "Columns", "rows": 12, "bricks": 54, "top": 1, "at_top": 54, "hits": 54, "advance": [LevelMove.Waves.LANES, 2, 12, 0.05, 1.0, 2.0], "repeat": 12, "length": 96, "boss": 1400, "front": 2.0, "back": 25.0},
	"march": {"title": "March", "rows": 16, "bricks": 72, "top": 1, "at_top": 72, "hits": 72, "advance": [LevelMove.Waves.BANDS, 6, 8, 3.0, 1.0, 6.0], "repeat": 6, "length": 98, "boss": 25000, "front": 60.0, "back": 120.0},
	"checkerboard": {"title": "Checkerboard", "rows": 20, "bricks": 160, "top": 1, "at_top": 160, "hits": 160,
		"advance": [LevelMove.Waves.PAIRS, 8, 8, 0.1, 1.0, 8.0], "repeat": 32, "length": 104, "boss": 450000, "front": 120.0, "back": 360.0},
}
## HP at a cell, 0 for empty: grid corners, the first and last brick columns, and the pattern's edges. Level 1's
## walls, some right of the grid, and level 2's groups are 3 bricks wide; level 3's squares are 8 columns wide and 2 brick rows tall, in pairs of columns of squares at 20 and 52.
const CELLS := {
	"columns": {
		Vector2i(0, 0): 0, Vector2i(44, 0): 0, Vector2i(0, 5): 0, Vector2i(44, 5): 0,
		Vector2i(28, 3): 0, Vector2i(29, 0): 1, Vector2i(31, 5): 1, Vector2i(32, 2): 0,
		Vector2i(40, 1): 0, Vector2i(41, 0): 1, Vector2i(43, 5): 1, Vector2i(44, 4): 0,
		Vector2i(52, 0): 0, Vector2i(53, 0): 1, Vector2i(55, 5): 1,  # 45 and up wait off screen
	},
	"march": {
		Vector2i(0, 0): 0, Vector2i(71, 0): 0, Vector2i(0, 7): 0, Vector2i(71, 7): 0, Vector2i(21, 0): 0, Vector2i(22, 1): 0,
		Vector2i(22, 0): 1, Vector2i(24, 0): 1, Vector2i(25, 0): 0, Vector2i(52, 0): 1, Vector2i(54, 0): 1, Vector2i(55, 0): 0,
		Vector2i(22, 2): 0, Vector2i(25, 2): 1, Vector2i(27, 2): 1, Vector2i(57, 2): 1, Vector2i(57, 6): 1, Vector2i(58, 0): 0,
		Vector2i(22, 4): 1, Vector2i(25, 6): 1, Vector2i(22, 7): 0,  # the boss lays the rest
	},
	"checkerboard": {
		Vector2i(0, 0): 0, Vector2i(0, 9): 0, Vector2i(19, 0): 0, Vector2i(19, 9): 0,
		Vector2i(20, 0): 1, Vector2i(27, 1): 1, Vector2i(20, 2): 0, Vector2i(20, 9): 1, Vector2i(28, 0): 0, Vector2i(28, 2): 1,
		Vector2i(35, 3): 1, Vector2i(36, 0): 0, Vector2i(51, 0): 0, Vector2i(52, 0): 1, Vector2i(60, 2): 1, Vector2i(67, 7): 1, Vector2i(67, 9): 0, Vector2i(68, 2): 0,
	},
}

## Brick Density (Board.densify): the painted bricks each level makes to its moat at ranks 0 to 4, as painted and
## with a copy of Arena Size; and squares filled (true) or empty at a rank, as levels.md draws them.
const DENSITY := {
	"columns": {"made": [108, 126, 162, 198, 234], "grown": [168, 216, 272, 312, 384], 1: {Vector2i(38, 0): true, Vector2i(37, 23): false}, 3: {Vector2i(35, 0): true, Vector2i(34, 0): false}},
	"march": {"made": [144, 172, 216, 268, 268], "grown": [219, 261, 365, 456, 456],
		3: {Vector2i(26, 0): true, Vector2i(24, 6): true, Vector2i(23, 6): false, Vector2i(22, 24): true, Vector2i(22, 28): false}},
	"checkerboard": {"made": [240, 288, 400, 400, 400], "grown": [288, 384, 570, 570, 570], 1: {Vector2i(44, 0): true, Vector2i(52, 8): true, Vector2i(36, 0): false}, 3: {Vector2i(36, 0): true, Vector2i(44, 8): true, Vector2i(36, 8): false}},
}

## Each level and the pattern it plays (316 and 379: by interest, the owner's order, least interesting first).
const PLACES := {1: "Columns", 2: "March", 3: "Checkerboard", 4: "Scatter", 5: "Stairs", 6: "Jostle", 7: "Teeth", 8: "Invaders", 9: "Locks", 10: "Blocks"}
## Each level's own speed (Board.crossing): seconds a brick takes from the back wall to the loss line.
const SPEED := {"columns": 36.0, "march": 52.0, "checkerboard": 68.0}  # 5 columns less since 291 moved the paddle in for the cannons


func run(t: Node) -> void:
	t.check(Levels.count() == 10, "there are 10 levels")
	t.check(Levels.read(-1) == null and Levels.read(0) == null and Levels.read(11) == null, "read() of a level that does not exist is null")
	t.check(Levels.read(1).board != Levels.read(1).board, "each read() returns a new board")
	# The tile set every level is painted with: tile n is an n + 1 HP brick. No level uses the 3 and 4 HP tiles now.
	var tile_set: TileSet = load("res://levels/bricks.tres")  # kept in a variable: a tile reads its data through its set
	var tiles := tile_set.get_source(0) as TileSetAtlasSource
	for hp in range(1, 5):
		t.check(tiles.get_tile_data(Vector2i(hp - 1, 0), 0).get_custom_data(&"hp") == hp, "tile %d of bricks.tres is a %d HP brick" % [hp - 1, hp])
	t.check(tiles.get_tile_data(Vector2i(4, 0), 0).get_custom_data(&"hp") == 0, "tile 4 of bricks.tres is the bot's aim mark, hp 0")
	t.check(tiles.get_alternative_tiles_count(Vector2i(0, 0)) == 1, "the 1 HP tile has no alternatives: every level brick is plain")
	for n: String in LEVELS:
		var want: Dictionary = LEVELS[n]
		var level := Levels.read_named(n)
		if level == null or level.board == null:
			t.check(false, "%s reads as a LevelData with a board" % n)
			continue
		var board := level.board
		t.check(level.number == Levels.count() + 1 and level.title == want.title, "%s reads as number %d, %s" % [n, Levels.count() + 1, want.title])
		t.check(board.rows == want.rows and board.cols * 4 == want.rows * 15, "%s is %d x %d" % [n, want.rows * 15 / 4, want.rows])
		var hits := 0
		var top := 0
		var at_top := 0
		var legal := true
		for b: Brick in board.bricks:
			var cell := Vector2i(b.at.x, b.at.y >> 2)
			hits += b.hp
			if b.hp > top:
				top = b.hp
				at_top = 0
			at_top += 1 if b.hp == top else 0
			legal = legal and (board.has_cell(cell) or (board.advance != null and cell.x >= board.cols)) and b.hp >= 1 and b.hp <= 4 and not b.boss
		t.check(legal, "%s's bricks are level bricks of 1 to 4 HP, on cells of its grid" % n)
		var m := board.advance
		t.check([m.waves, m.by, m.size, m.apart, m.first, m.every] == want.advance and board.repeat == want.repeat and board.length == want.length and board.boss_hp == want.boss and board.level == Levels.count() + 1,
				"%s moves as %s (waves, by, size, apart, first, every) and repeats every %d columns up to column %d, where a boss of %d HP comes in" % [n, want.advance, want.repeat, want.length, want.boss])
		var uncut := board.copy()
		uncut.level = 0
		var built := Round.new(uncut, Balance.new(), 1).board
		var front: Vector2i = board.bricks.map(func(b: Brick) -> Vector2i: return Vector2i(b.at.x, b.at.y >> 2)).min()
		t.check(board.front_hp == want.front and board.back_hp == want.back and built.brick(front).hp == want.front,
				"%s's brick HP runs from %d at its front column to %d at the pattern's last" % [n, want.front, want.back])
		_filled(t, n, board, built)
		t.check(board.bricks.size() == want.bricks, "%s has %d bricks" % [n, want.bricks])
		t.check(top == want.top and at_top == want.at_top, "%s's toughest bricks have %d HP, and there are %d of them" % [n, want.top, want.at_top])
		t.check(hits == want.hits, "%s takes %d hits to clear" % [n, want.hits])
		t.check(level.aims == Array(AIMS[n], TYPE_VECTOR2I, "", null), "%s marks %s for the bot to aim at" % [n, AIMS[n]])
		# Every brick the level will make: each painted one, copied every `repeat` columns while short of the moat
		# (Round._repeat). The last copy reaches the moat, and the boss stands past it across the whole height, or, on a
		# level whose boss lays it, where its laying starts it (lays_<pattern>.gd checks that).
		var face := board.length
		var last := 0
		for b: Brick in board.bricks:
			@warning_ignore("integer_division")
			last = maxi(last, b.at.x + (face - Board.MOAT - 1 - b.at.x) / board.repeat * board.repeat)
		var round := Round.new(board, Balance.new(), 1)
		t.check(board.bricks.all(func(b: Brick) -> bool: return b.at.x < face - Board.MOAT) and last == face - Board.MOAT - 1
				and round.boss_rect() == Rect2(Vector2(round.boss.at.x if m.lays else face, 0) * Board.SQUARE, Vector2(board.boss_size()) * Board.SQUARE),
				"%s's pattern ends %d columns in front of the boss across the whole height, with nothing beside or behind it" % [n, Board.MOAT])
		for cell: Vector2i in CELLS[n]:
			var b := board.brick(cell)
			var hp := b.hp if b else 0.0
			t.check(hp == CELLS[n][cell], "%s's brick cell %s holds %s" % [n, cell, "%d HP" % hp if CELLS[n][cell] else "nothing"])
		# Arena Size (Board.grow): at each copy the pattern goes on whole down the new rows, each brick row as the one
		# 4 above it (every level repeats by 4 brick rows or a share of 4).
		var right: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).max()
		for copies in range(1, 4):
			var grown := board.copy()
			grown.grow(4 * copies)
			var whole := true
			for y in range(board.rows / 2, grown.rows / 2):
				for x in right + 1:
					whole = whole and (grown.brick(Vector2i(x, y)) == null) == (grown.brick(Vector2i(x, y - 4)) == null)
			t.check(whole, "%s's pattern goes on whole at %d copies of Arena Size: each new brick row as the one 4 above it" % [n, copies])
		_density(t, n, board)
		_generator(t, n, board)
	_stairs(t)
	_scatter(t)
	_locks(t)
	_teeth(t)
	_blocks(t)
	_invaders(t)
	_jostle(t)
	_places(t)


## Brick Density (Board.densify, Round, BUILDING): at each rank, as painted and with a copy of Arena Size, level `n`
## makes its count of bricks, each on squares of its own, the pattern repeating whole every `repeat` columns; and a
## round of it comes on with no body ever a whole step behind (stuck), however its waves fall.
static func _density(t: Node, n: String, board: Board) -> void:
	var want: Dictionary = DENSITY[n]
	for arena in [0, 4]:
		for rank in board.fills.size():
			var packed := board.copy()
			packed.grow(arena)
			packed.densify(board.fills[rank])
			var right: int = packed.bricks.map(func(b: Brick) -> int: return b.at.x).max()
			var made := 0
			var whole := packed.squares.size() == packed.bricks.size() * 4
			for b: Brick in packed.bricks:
				made += 1
				if b.at.x > right - packed.repeat:
					made += range(b.at.x + packed.repeat, packed.pattern_end(), packed.repeat).size()
				elif b.at.x + packed.repeat <= right:
					var like: Brick = packed.squares.get(b.at + Vector2i(packed.repeat, 0))
					whole = whole and like != null and like.at == b.at + Vector2i(packed.repeat, 0)
			var cells: Dictionary = want.get(rank, {}) if arena == 0 else {}
			for s: Vector2i in cells:
				whole = whole and packed.squares.has(s) == cells[s]
			t.check(whole and made == want["grown" if arena else "made"][rank],
					"%s at rank %d of Brick Density%s makes %d bricks to its moat, each on its own squares, the pattern repeating whole every %d columns"
					% [n, rank, " and a copy of Arena Size" if arena else "", made, packed.repeat])
			var stats: Balance = Progress.balance.duplicate()
			stats.brick_density = rank
			stats.arena_rows = arena
			_comes_on(t, "%s at rank %d%s" % [n, rank, " and Arena Size" if arena else ""], board, stats)
	for k in board.density.size():  # every layout, as the generator's density picks it
		var round := _comes_on(t, "%s at layout %d's density" % [n, k], Levels.read_named(n, 0, board._fill(k)).board, Progress.balance.duplicate())
		t.check(round.board.repeat == board.density[k].x, "%s at %.1f%% density packs to layout %d" % [n, board._fill(k), k])


## A round of `board` at `stats` comes on with no body ever a whole step behind (stuck), however its waves fall.
static func _comes_on(t: Node, what: String, board: Board, stats: Balance) -> Round:
	stats.ball_speed = 0.0  # no ball in the way
	var round := Round.new(board, stats, 1)
	var behind := 0
	while round.clock < round.board.advance.first + round.board.advance.every * 8 and not round.over:
		round.step(1.0 / 60.0, round.paddle.y)
		for b: Brick in round.board.bricks:
			behind = maxi(behind, b.owed)
	t.check(behind <= round.board.advance.by and round.moved >= round.board.advance.by * 7,
			"%s comes on %d columns with no body ever a whole step behind" % [what, round.moved])
	return round


## The generator (Levels.read): the level's own speed and density as painted, rows up to Board.MAX_ROWS and no
## further, cut short below its own, and a speed paced to the loss line.
static func _generator(t: Node, n: String, board: Board) -> void:
	var stats := Progress.balance
	var line := Round.loss_line(board, stats)
	t.check(is_equal_approx(board.crossing(line), SPEED[n]), "%s's bricks take %d s from the back wall to the loss line" % [n, SPEED[n]])
	var right: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).max()
	var last := board.squares.keys().filter(func(s: Vector2i) -> bool: return s.x > right - board.repeat).size()
	t.check(is_equal_approx(100.0 * last / (board.repeat * board.rows * 2), board.fill), "%s's pattern as painted is %d%% bricks" % [n, board.fill])
	var big := Levels.read_named(n, Board.MAX_ROWS).board
	var arena: Balance = stats.duplicate()
	arena.arena_rows = 12.0
	t.check(big.rows == Board.MAX_ROWS and Levels.read_named(n, Board.MAX_ROWS + 16).board.rows == Board.MAX_ROWS and Round.new(big, arena, 1).board.rows == Board.MAX_ROWS, "%s grows to %d rows and no further" % [n, Board.MAX_ROWS])
	var small := Levels.read_named(n, 12).board
	t.check(small.rows == 12 and small.squares.keys().all(func(s: Vector2i) -> bool: return s.y < 24), "%s cut to 12 rows keeps only the bricks on them" % n)
	for rows in [12, 40]:
		var paced := Round.new(Levels.read_named(n, rows, 0.0, 30.0).board, stats, 1).board
		t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "%s at %d rows and a speed of 30 s takes 30 s to the loss line" % [n, rows])


## Stairs (levels/stairs.tscn, Levels.read_named, not in the list): at 25 and 67% and each Brick Density rank its
## bands, each brick row's 4 columns right of the row above's, leave channels 8 wide that open 4 columns onto the row
## below, the bands widening with the rank (Board._stairs); it grows to 32 rows and paces to a speed; its rows step
## down, then up, by turns, the boss with the last (LevelMove ROWS); it comes on with no body stuck.
static func _stairs(t: Node) -> void:
	var level := Levels.read_named("stairs")
	var n := Levels.count() + 1
	t.check(Levels.read_named("none") == null and level.title == "Stairs" and level.board.level == n and level.board.rows == 20,
			"Stairs reads by name as level %d, 20 rows, past the list's last" % n)
	var stats: Balance = Progress.balance.duplicate()
	var repeats := []  # each one's period: its band and channel
	for built in [[0.0, 0], [0.0, 1], [0.0, 2], [0.0, 3], [0.0, 4], [25.0, 0], [67.0, 0]]:  # 25 and 33 (33 at the least), 42, 50, 67; 25, 67%
		stats.brick_density = built[1]
		var board := Round.new(Levels.read_named("stairs", 0, built[0]).board, stats, 1).board
		repeats.append(board.repeat)
		var steps := true
		for r in board.rows / 2 - 1:
			var channel := 0
			var opening := 0
			for x in range(24, 24 + board.repeat):
				var empty := not board.squares.has(Vector2i(x, 4 * r))
				channel += int(empty)
				opening += int(empty and not board.squares.has(Vector2i(x, 4 * r + 4)))
			steps = steps and channel == 8 and opening == 4
		t.check(steps, "Stairs at %d%% and rank %d keeps channels 8 wide, opening 4 columns onto the row below (every %d columns)" % [built[0], built[1], board.repeat])
	t.check(repeats == [12, 12, 14, 16, 24, 12, 24], "Stairs' bands widen from 4 columns by Brick Density, 4 at the least: every %s columns" % [repeats])
	stats.brick_density = 0
	var big := Round.new(Levels.read_named("stairs", 32, 50.0).board, stats, 1).board
	t.check(big.rows == 32 and big.squares.has(Vector2i(24, 60)) != big.squares.has(Vector2i(32, 60)), "Stairs grows to 32 rows, the stairs going on to the last")
	var paced := Round.new(Levels.read_named("stairs", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Stairs at 40 rows and a speed of 30 s takes 30 s to the loss line")
	var m := level.board.advance
	var h := level.board.rows * 2
	var at := func(span: Rect2i, cycle: int) -> float: return m.wave_at(span, 0, 0, 0, 0, h, cycle) / m.every
	var top := Rect2i(0, 0, 1, 4)
	var bottom := Rect2i(0, h - 4, 1, 4)
	var boss := Rect2i(0, 0, 1, h)
	t.check(m.by == 1 and at.call(top, 0) == 0.0 and is_equal_approx(at.call(bottom, 0), 0.9) and is_equal_approx(at.call(top, 1), 0.9)
			and at.call(bottom, 1) == 0.0 and is_equal_approx(at.call(boss, 0), 0.9) and is_equal_approx(at.call(boss, 1), 0.9),
			"Stairs steps 1 column, its rows rolling over the cycle down, then up, by turns, the boss with the last")
	_comes_on(t, "Stairs", level.board, Progress.balance.duplicate())
	_comes_on(t, "Stairs at 32 rows and 67%", Levels.read_named("stairs", 32, 67.0).board, Progress.balance.duplicate())


## Scatter (levels/scatter.tscn, Levels.read_named, not in the list): one run of noise over the whole pattern,
## dithered by square (Board._scatter), packs to the density asked and each Brick Density rank, holes and all, with
## nothing copied; it grows to 32 rows, the noise running on into them; the whole field steps a column a second, paced
## to a speed; its odd kinds roll on bricks painted by square; it comes on with no body stuck.
static func _scatter(t: Node) -> void:
	var level := Levels.read_named("scatter")
	var n := Levels.count() + 1
	t.check(level.title == "Scatter" and level.board.level == n and level.board.rows == 20, "Scatter reads by name as level %d, 20 rows" % n)
	var fill := func(board: Board) -> float:  # its squares over the pattern's, front column to the moat
		return 100.0 * board.squares.values().filter(func(b: Brick) -> bool: return not b.boss).size() / ((board.pattern_end() - 24) * board.rows * 2)
	for percent in [25.0, 33.3, 41.7, 50.0, 66.7]:
		var packed := Levels.read_named("scatter", 0, percent).board
		packed.densify(percent)
		t.check(absf(fill.call(packed) - percent) < 1.5 and packed.repeat == packed.pattern_end() - 24
				and packed.bricks.all(func(b: Brick) -> bool: return b.squares().size() <= 4 and b.at.y / 4 == (b.at.y + b.squares().size() - 1) / 4),
				"Scatter at %d%% fills %.1f%% of its pattern, painted by square in its brick cells, one run with nothing copied" % [percent, fill.call(packed)])
	var stats: Balance = Progress.balance.duplicate()
	for rank in level.board.fills.size():
		stats.brick_density = rank
		t.check(is_equal_approx(fill.call(Round.new(level.board, stats, 1).board), fill.call(Round.new(Levels.read_named("scatter", 0, level.board.fills[rank]).board, Progress.balance, 1).board)),
				"Scatter at rank %d of Brick Density packs as the generator at %.1f%%" % [rank, level.board.fills[rank]])
	stats.brick_density = 0
	var big := Levels.read_named("scatter", 32).board  # as laid out, before the boss takes off what it prints
	big.densify(25.0)
	t.check(big.rows == 32 and big.squares.keys().any(func(s: Vector2i) -> bool: return s.y >= 60) and absf(fill.call(big) - 25.0) < 1.5,
			"Scatter grows to 32 rows, the noise running on to the last at 25%")
	var m := level.board.advance
	t.check(m.waves == LevelMove.Waves.FIELD and m.by == 1 and m.every == 1.0 and is_equal_approx(level.board.crossing(Round.loss_line(level.board, stats)), 68.0),
			"Scatter steps whole, a column a second, 68 s from the back wall to the loss line")
	var paced := Round.new(Levels.read_named("scatter", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Scatter at 40 rows and a speed of 30 s takes 30 s to the loss line")
	var odd := Balance.new()
	for kind: StringName in [&"splitter_chance", &"shove", &"booster_chance"]:
		odd.put(kind, 0.15)
	odd.explosion_chance = 0.5
	odd.explosive_grow = 1.0
	odd.vault = 1.0
	var rolled := Round.new(level.board, odd, 1).board
	var bodies := rolled.bricks.filter(func(b: Brick) -> bool: return not b.boss)
	var covered: int = bodies.reduce(func(sum: int, b: Brick) -> int: return sum + b.squares().size(), 0)
	t.check([&"explosive", &"splitter", &"shove", &"booster"].all(func(k: StringName) -> bool: return bodies.any(func(b: Brick) -> bool: return b.get(k)))
			and covered == rolled.squares.size() - rolled.boss_size().x * rolled.boss_size().y,
			"with every odd kind rolling, Scatter's bricks painted by square hold them, every square filled once")
	_comes_on(t, "Scatter", level.board, Progress.balance.duplicate())
	_comes_on(t, "Scatter at 32 rows and 67%", Levels.read_named("scatter", 32, 67.0).board, Progress.balance.duplicate())


## Locks (levels/locks.tscn, Levels.read_named, not in the list): 311's Airlock, units of an A frame and a B door 6
## columns wide each and a room behind from column 24 to the moat, every frame and door column a block against each
## wall (Board._locks), Brick Density shrinking the rooms, then thickening the blocks, and Arena Size keeping the
## shares; shut, every door and its frame wall the lane off at every rank and size; no body is cut across two slabs
## (Round, FILLING); it paces to a speed; the doors' halves slide shut in the middle from the first cycle's start, stand
## shut Round.SHUT_CYCLES cycles and open Round.OPEN_CYCLES, over and over to the round's end, the field stepping half
## a cycle on in each (Round, LOCKS); it comes on with no body stuck.
static func _locks(t: Node) -> void:
	var level := Levels.read_named("locks")
	var n := Levels.count() + 1
	t.check(level.title == "Locks" and level.board.level == n and level.board.rows == 20, "Locks reads by name as level %d, 20 rows" % n)
	var blocks := func(board: Board) -> Array:  # [the block every frame and door column has at each wall, the room], empty if any differs
		var h := board.rows * 2
		var block := 0
		while board.squares.has(Vector2i(24, block)):
			block += 1
		var back := 0  # behind the units laid up front, the rest still to come out of the boss (423)
		for b: Brick in board.bricks.filter(func(b: Brick) -> bool: return not b.boss):
			for s in b.squares():
				back = maxi(back, s.x + 1)
		for x in range(24, back):
			var whole := board.slab(x, 24) >= 0  # in a unit, the last flush to the moat
			for y in h:
				if board.squares.has(Vector2i(x, y)) != (whole and (y < block or y >= h - block)):
					return []
		return [block, board.room] if board.repeat == board.pattern_end() - 24 and board.lock * 2 == h - 2 * block else []
	var stats: Balance = Progress.balance.duplicate()
	var got := []
	for built in [[20, 0.0, 0], [20, 0.0, 1], [20, 0.0, 2], [20, 0.0, 3], [20, 0.0, 4], [20, 25.0, 0], [20, 67.0, 0], [32, 0.0, 0]]:
		stats.brick_density = built[2]
		got.append(blocks.call(Round.new(Levels.read_named("locks", built[0], built[1]).board, stats, 1).board))
	t.check(got == [[10, 12], [10, 6], [12, 5], [12, 2], [13, 0], [10, 12], [13, 0], [16, 12]],
			"Locks' blocks at each wall and rooms, by Brick Density, density and rows, are 311's Airlock: %s squares and columns" % [got])
	stats.ball_speed = 0.0  # no ball in the way
	var leaks := []  # [rows, rank] where a shut door and its frame leave a square open, or no door shut
	for rows in range(12, Board.MAX_ROWS + 1, 4):
		for rank in 5:
			stats.brick_density = rank
			var shut := Round.new(Levels.read_named("locks", rows).board, stats, 1)
			while shut.clock < shut.board.advance.first + shut.board.advance.every * 0.4:  # every door home, the field not yet stepped
				shut.step(1.0 / 60.0, shut.paddle.y)
			var doors := 0
			for x in range(24, shut.board.pattern_end()):
				if shut.board.slab(x, 24) % 2 == 1 and shut.board.squares.has(Vector2i(x - 6, 0)):  # a door laid, its frame against the wall
					doors += 1
					for y in rows * 2:
						if not shut.board.squares.has(Vector2i(x, y)) and not shut.board.squares.has(Vector2i(x - 6, y)):
							leaks.append([rows, rank, x, y])
							break
			if doors == 0:
				leaks.append([rows, rank])
	t.check(leaks.is_empty(), "Locks' shut doors and their frames wall the lane off at every rank and 12 to 32 rows: %s" % [leaks.slice(0, 4)])
	var locked := Round.new(Levels.read(9, 20).board, Progress.balance, 1)  # a ball that moves; level 9 at 20 rows lays door 1 up front (423)
	var lm := locked.board.advance
	while locked.clock < lm.first + lm.every * 0.3:  # the doors shut
		locked.step(1.0 / 60.0, locked.paddle.y)
	var caught := locked.add_ball(Vector2(42.5, locked.board.rows) * Board.SQUARE, Vector2(1, 0.3))  # in the room behind door 0
	var span := Vector2(INF, -INF)
	while locked.clock < lm.first + lm.every * 0.95:  # until just before they open, the field stepping 2 columns
		locked.step(1.0 / 60.0, locked.paddle.y)
		span = Vector2(minf(span.x, caught.pos.x), maxf(span.y, caught.pos.x))
	t.check(caught in locked.balls and span.x > 34 * Board.SQUARE and span.y < 54 * Board.SQUARE,
			"a ball between two shut doors of Locks stays locked in until they open: from x %.0f to %.0f" % [span.x, span.y])
	var odd := Balance.new()
	for kind: StringName in [&"splitter_chance", &"shove", &"booster_chance"]:
		odd.put(kind, 0.15)
	odd.explosion_chance = 0.5
	odd.explosive_grow = 2.0
	odd.vault = 1.0
	var rolled := Round.new(level.board, odd, 1)
	t.check(rolled.board.bricks.all(func(b: Brick) -> bool: return b.boss or rolled.board.slab(b.rect().position.x / Board.SQUARE, 24) == rolled.board.slab(b.rect().end.x / Board.SQUARE - 1, 24)),
			"Locks cuts no body across two slabs, with every odd kind rolling")
	stats.brick_density = 0
	var paced := Round.new(Levels.read_named("locks", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Locks at 40 rows and a speed of 30 s takes 30 s to the loss line")
	stats.ball_speed = 0.0  # no ball in the way
	var round := Round.new(level.board, stats, 1)
	var m := round.board.advance
	var middle := round.board.rows
	var seen := []  # 0.3 into each cycle: the front column, an A column's middle, a B column's middle and its top wall
	for c in 7:
		while round.clock < m.first + m.every * (c + 0.3):  # every door home
			round.step(1.0 / 60.0, round.paddle.y)
		var a: int = round.board.bricks.filter(func(b: Brick) -> bool: return not b.boss).map(func(b: Brick) -> int: return b.at.x).min()
		seen.append([a, round.board.squares.has(Vector2i(a, middle)), round.board.squares.has(Vector2i(a + 6, middle)), round.board.squares.has(Vector2i(a + 6, 0))])
	var shut := [24, false, true, false]
	var open := [24, false, false, true]
	var want := [shut, shut, shut, shut, open, open, shut].map(func(s: Array) -> Array: return s.duplicate())
	for c in want.size():
		want[c][0] -= 2 * c
	t.check(seen == want, "Locks' B slabs shut in the middle for %d cycles and open for %d, the field stepping 2 columns a cycle: %s" % [Round.SHUT_CYCLES, Round.OPEN_CYCLES, seen])
	var off := []  # 0.3 into each cycle on to the round's end with a door in the field: [the cycle, 1 every door shut, 0 every one open, -1 mixed] where off the rhythm
	var line := Round.loss_line(round.board, stats) + m.size * Board.SQUARE  # one at the loss line waits for the ball on the paddle
	var c := seen.size()
	var counted := 0
	while not round.over:
		while round.clock < m.first + m.every * (c + 0.3) and not round.over:
			round.step(1.0 / 60.0, round.paddle.y)
		var kinds := {}
		for b: Brick in round.board.bricks:
			if not b.boss and not b.ghost and b.rect().position.x > line and round.board.slab(b.at.x + round.moved - m.by, round._first) % 2 == 1:  # its step to come
				kinds[int(round._homes.has(b) and b.at.y != round._homes[b])] = true
		var state: int = kinds.keys()[0] if kinds.size() == 1 else -1
		if kinds and not round.over:
			counted += 1
			if state != int(c % (Round.SHUT_CYCLES + Round.OPEN_CYCLES) < Round.SHUT_CYCLES):
				off.append([c, state])
		c += 1
	t.check(counted > 12 and off.is_empty(),
			"Locks' doors stand shut %d cycles and open %d, over and over, over %d cycles to the round's end: off at %s (cycle, shut)" % [Round.SHUT_CYCLES, Round.OPEN_CYCLES, counted, off])
	_comes_on(t, "Locks", level.board, Progress.balance.duplicate())
	_comes_on(t, "Locks at 32 rows and 67%", Levels.read_named("locks", 32, 67.0).board, Progress.balance.duplicate())


## Teeth (levels/teeth.tscn, Levels.read_named, not in the list): lanes of a tooth and the gap behind it on a grid
## ending the moat before the boss's column before 414 (421), the front tooth cut at column 24, the teeth on the floor
## and the ceiling by turns from the front lane's floor, closer, thicker and longer by density (Board._teeth, BITES), so
## Arena Size grows them and Brick Density packs them, as many laid up front as stand before the boss
## (src/sim/laying/teeth.gd); it paces to a speed; the ceiling's comb steps 4, the floor's 0.15 s on, the ceiling's
## comb switches walls half a cycle on and the other a second after, so the combs trade walls every cycle (Round,
## TEETH); it comes on with no body stuck.
static func _teeth(t: Node) -> void:
	var level := Levels.read_named("teeth")
	var n := Levels.count() + 1
	t.check(level.title == "Teeth" and level.board.level == n and level.board.rows == 20, "Teeth reads by name as level %d, 20 rows" % n)
	var shape := func(round: Round) -> Array:  # [the teeth's width, their length] as laid up front, empty if any lane differs
		var board := round.board
		var h := board.rows * 2
		var size := board.advance.size
		var cols := {}
		for s in board.squares:
			if not board.squares[s].boss:
				cols[s.x] = true
		var front: int = cols.keys().min()
		var back: int = cols.keys().max()
		var origin := front - board.advance.cut  # the front tooth's column, uncut: at 24 when cut, or up to its gap behind
		var lane := func(x: int) -> int: return board.advance.lane(x, 24)
		var second := origin + size  # the second lane's tooth, whole, on the ceiling
		var w := 0
		while board.squares.has(Vector2i(second + w, 0)):
			w += 1
		var length := 0
		while board.squares.has(Vector2i(second, length)):
			length += 1
		if posmod(board.length - Board.MOAT - origin, size) != w or board.repeat != size * 2 or board.lock != h - length or front < 24 or front > 28 or round.boss.at.x - back <= 4:
			return []
		for x in range(front, back + 1):
			var tooth := posmod(x - origin, size) < w
			var top: bool = (lane.call(x) - lane.call(front)) % 2 == 1
			for y in h:
				if board.squares.has(Vector2i(x, y)) != (tooth and (y < length if top else y >= h - length)):
					return []
		return [w, size - w, length]
	var stats: Balance = Progress.balance.duplicate()
	var got := []
	for built in [[20, 0.0, 0], [20, 0.0, 1], [20, 0.0, 2], [20, 0.0, 3], [20, 0.0, 4], [20, 25.0, 0], [20, 67.0, 0], [24, 0.0, 0], [32, 0.0, 0]]:
		stats.brick_density = built[2]
		got.append(shape.call(Round.new(Levels.read_named("teeth", built[0], built[1]).board, stats, 1)))
	t.check(got == [[3, 4, 23], [3, 3, 27], [4, 3, 29], [4, 2, 30], [7, 2, 34], [3, 4, 23], [7, 2, 34], [3, 4, 28], [3, 4, 37]],
			"Teeth's width, gap and length in squares, by Brick Density, density and rows: %s" % [got])
	stats.brick_density = 0
	var paced := Round.new(Levels.read_named("teeth", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Teeth at 40 rows and a speed of 30 s takes 30 s to the loss line")
	stats.ball_speed = 0.0  # no ball in the way
	var round := Round.new(Levels.read_named("teeth").board, stats, 1)
	var seen := []  # at each time: the front tooth's column and whether it is on the ceiling, and the next's
	for at in [1.05, 1.2, 3.05, 4.05, 5.05, 5.2, 7.05, 8.05, 9.2]:
		while round.clock < at:
			round.step(1.0 / 60.0, round.paddle.y)
		var teeth := round.board.bricks.filter(func(b: Brick) -> bool: return not b.boss)
		var a: int = teeth.map(func(b: Brick) -> int: return b.at.x).min()
		var b: int = teeth.map(func(b: Brick) -> int: return b.at.x).filter(func(x: int) -> bool: return x >= a + 4).min()
		seen.append([a, round.board.squares.has(Vector2i(a, 0)), b, round.board.squares.has(Vector2i(b, 0))])
	t.check(seen == [[27, false, 31, true], [23, false, 30, true], [23, false, 30, false], [23, true, 30, false],
			[19, true, 30, false], [19, true, 26, false], [19, true, 26, true], [19, false, 26, true], [15, false, 22, true]],
			"Teeth's ceiling comb steps, the floor's after it, then they switch walls a second apart: %s" % [seen])
	_comes_on(t, "Teeth", level.board, Progress.balance.duplicate())
	_comes_on(t, "Teeth at 32 rows and 67%", Levels.read_named("teeth", 32, 67.0).board, Progress.balance.duplicate())


## Blocks (levels/blocks.tscn, Levels.read_named, not in the list): blocks 24 columns wide from column 24, tall and
## short by turns, a 4-square gap at each wall and the short ones stepped in further, the space between them and the
## step closing together with density (Board._blocks), so Arena Size stretches them and Brick Density packs them; it
## paces to a speed; the boss steps first and the blocks back to front 0.2 s apart, 2 columns every 2 s (LevelMove
## SHOVE); it comes on with no body stuck. The layout and the shove are read with no laying, the pattern whole up
## front (the boss's laying is lays_blocks.gd's).
static func _blocks(t: Node) -> void:
	var level := Levels.read_named("blocks")
	var n := Levels.count() + 1
	t.check(level.title == "Blocks" and level.board.level == n and level.board.rows == 20, "Blocks reads by name as level %d, 20 rows" % n)
	var shape := func(board: Board) -> Array:  # [the space between the blocks, the short ones' step in], empty if any column differs
		var h := board.rows * 2
		var space := 0
		while not board.squares.has(Vector2i(48 + space, h / 2)):
			space += 1
		var step := 0
		while not board.squares.has(Vector2i(48 + space, 4 + step)):
			step += 1
		if board.advance.size != 24 + space or board.repeat != board.pattern_end() - 24:
			return []
		for x in range(24, 24 + board.repeat):
			var top := 4 + step * (board.advance.lane(x, 24) % 2)
			for y in h:
				if board.squares.has(Vector2i(x, y)) != (posmod(x - 24, 24 + space) < 24 and y >= top and y < h - top):
					return []
		return [space, step]
	var whole := func(board: Board) -> Board:  # with no laying (LevelMove.lays), as before 414
		board.advance = board.advance.duplicate()
		board.advance.lays = null
		return board
	var stats: Balance = Progress.balance.duplicate()
	var got := []
	for built in [[20, 0.0, 0], [20, 0.0, 1], [20, 0.0, 2], [20, 0.0, 3], [20, 0.0, 4], [20, 25.0, 0], [24, 0.0, 0], [32, 0.0, 0], [32, 67.0, 0], [12, 0.0, 0], [32, 0.0, 4]]:
		stats.brick_density = built[2]
		got.append(shape.call(Round.new(whole.call(Levels.read_named("blocks", built[0], built[1]).board), stats, 1).board))
	t.check(got == [[10, 8], [8, 6], [6, 4], [4, 4], [3, 4], [10, 8], [10, 8], [10, 8], [3, 4], [10, 4], [3, 4]],
			"Blocks' space and step in squares, by Brick Density, density and rows: %s" % [got])
	stats.brick_density = 0
	var paced := Round.new(Levels.read_named("blocks", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Blocks at 40 rows and a speed of 30 s takes 30 s to the loss line")
	stats.ball_speed = 0.0  # no ball in the way
	var round := Round.new(whole.call(Levels.read_named("blocks", 0, 47.0).board), stats, 1)  # 47%, the density these columns were read at
	var fronts: Array = [24, 58, 92].map(func(x: int) -> Brick: return round.board.squares[Vector2i(x, 20)])
	var seen := []  # at each time: each block's front column, front to back, and the boss's
	for at in [1.05, 1.25, 1.45, 1.65, 3.05, 3.65]:
		while round.clock < at:
			round.step(1.0 / 60.0, round.paddle.y)
		seen.append(fronts.map(func(b: Brick) -> int: return b.at.x) + [round.boss.at.x])
	t.check(seen == [[24, 58, 92, 102], [24, 58, 90, 102], [24, 56, 90, 102], [22, 56, 90, 102], [22, 56, 90, 100], [20, 54, 88, 100]],
			"Blocks' boss steps first, then the blocks back to front 0.2 s apart: %s" % [seen])
	_comes_on(t, "Blocks", level.board, Progress.balance.duplicate())
	_comes_on(t, "Blocks at 32 rows and 67%", Levels.read_named("blocks", 32, 67.0).board, Progress.balance.duplicate())


## Invaders (levels/invaders.tscn, Levels.read_named, not in the list): squadrons of 4 files of aliens from column 44
## to the moat, as tall as the rows let them, in the style and at the pitch the density picks (Board._invaders), so
## Arena Size makes them taller and Brick Density packs them; it paces to a speed; each squadron sweeps a square a tick,
## turning at the edge of its bricks still standing, and steps 4 columns at a wall, 1 column a second whole and quicker
## as it thins, waiting while it would come within a column of the one ahead, the boss stepping alone behind them
## (LevelMove INVADERS; with no laying, which lays_invaders.gd checks); a sweep shoves a ball out of its way; and it
## comes on with no body stuck.
static func _invaders(t: Node) -> void:
	var level := Levels.read_named("invaders", 0, 27.0)  # 27%, the density its moves were read at
	var n := Levels.count() + 1
	t.check(level.title == "Invaders" and level.board.level == n and level.board.rows == 24, "Invaders reads by name as level %d, 24 rows" % n)
	var squadron := func(round: Round, j: int) -> Array: return round.board.bricks.filter(func(b: Brick) -> bool: return b.squad == j)
	var place := func(round: Round, j: int) -> Vector2i:  # a squadron's front column and top square
		var at := Vector2i(1 << 30, 1 << 30)
		for b: Brick in squadron.call(round, j):
			at = at.min(Board.square_at(b.rect().position))
		return at
	var run_to := func(round: Round, at: float) -> void:
		while round.clock < at:
			round.step(1.0 / 60.0, round.paddle.y)
	var stats: Balance = Progress.balance.duplicate()
	var got := []
	for built in [[24, 0.0, 0], [24, 0.0, 1], [24, 0.0, 2], [24, 0.0, 3], [24, 0.0, 4], [28, 0.0, 0], [32, 0.0, 0], [24, 10.0, 0], [12, 0.0, 0]]:
		var board := Levels.read_named("invaders", built[0], built[1]).board
		board.densify(board.fills[built[2]])  # as a round lays it out, before its boss takes off those it launches (lays_invaders.gd)
		var front: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
		var lanes := {}  # each squadron's squares
		for b in board.bricks:
			lanes.get_or_add(board.advance.lane(b.at.x, front), []).append_array(b.squares())
		var first: Array = lanes[0]
		var whole := true  # each squadron is the first, `size` columns on
		for j: int in lanes:
			whole = whole and lanes[j].size() == first.size() and first.all(func(s: Vector2i) -> bool: return board.squares.has(s + Vector2i(board.advance.size * j, 0)))
		got.append([board.advance.size, board.lock, lanes.size(), first.size()] if whole else [])
	t.check(got == [[16, 14, 4, 192], [14, 14, 5, 224], [12, 14, 6, 224], [16, 9, 4, 384], [16, 9, 4, 384], [16, 16, 5, 224], [16, 18, 6, 256], [40, 14, 2, 192], [16, 10, 1, 96]],
			"Invaders' squadron pitch, sweep room, squadrons and squares a squadron, by Brick Density, density and rows: %s" % [got])
	stats.brick_density = 0
	var paced := Round.new(Levels.read_named("invaders", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Invaders at 40 rows and a speed of 30 s takes 30 s to the loss line")
	stats.ball_speed = 0.0  # no ball in the way
	var plain := level.board.copy()  # every squadron up front and the boss at its length: how it marches, laying aside
	plain.advance = plain.advance.duplicate()
	plain.advance.lays = null
	var round := Round.new(plain, stats, 1)
	for b: Brick in squadron.call(round, 2):
		if b.rect().end.y > (7 + 30) * Board.SQUARE:
			round.board.take(b)  # squadron 2's bottom aliens: it sweeps on further down
	var tick: float = round._beat(round._squads[0], round._squads[0].total)
	var seen := []  # at each time: squadrons 0 to 2's places, and the boss's column
	for at in [0.3, 2.1, 2.2, 4.0, 4.4, 5.1]:
		run_to.call(round, at)
		seen.append([place.call(round, 0), place.call(round, 1), place.call(round, 2), round.boss.at.x])
	var want := [[Vector2i(44, 8), Vector2i(59, 6), Vector2i(74, 8), 119], [Vector2i(44, 14), Vector2i(59, 0), Vector2i(74, 15), 115],
			[Vector2i(40, 14), Vector2i(55, 0), Vector2i(74, 15), 115], [Vector2i(40, 7), Vector2i(55, 7), Vector2i(70, 18), 115],
			[Vector2i(40, 6), Vector2i(55, 8), Vector2i(70, 17), 115], [Vector2i(40, 3), Vector2i(55, 11), Vector2i(70, 14), 111]]
	t.check(is_equal_approx(tick, 4.0 / 15.0) and is_equal_approx(round._beat(round._squads[0], 0), tick / (1.0 + Round.THIN_FAST)) and seen == want,
			"Invaders' squadrons sweep a square every %.3f s, quicker as they thin, and step 4 columns at a wall, at the edge of their bricks still standing, the boss alone: %s" % [tick, seen])
	stats.brick_density = 1  # squadrons 2 columns apart: one steps only as the one ahead does
	round = Round.new(plain, stats, 1)
	for b: Brick in squadron.call(round, 0):
		if b.rect().end.y > (7 + 30) * Board.SQUARE:
			round.board.take(b)  # squadron 0 sweeps on further down, and squadron 1 waits at its wall for it
	seen = []
	for at in [2.0, 3.1, 3.4, 3.6]:
		run_to.call(round, at)
		seen.append([place.call(round, 0), place.call(round, 1)])
	t.check(seen == [[Vector2i(44, 15), Vector2i(57, 0)], [Vector2i(44, 19), Vector2i(57, 0)], [Vector2i(40, 19), Vector2i(57, 0)], [Vector2i(40, 18), Vector2i(53, 0)]],
			"At Brick Density 1, Invaders' squadron 1 waits at its wall while a step would bring it within a column of squadron 0: %s" % [seen])
	stats.brick_density = 0
	round = Round.new(plain, stats, 1)
	var ball: Ball = round.balls[0]
	ball.put(Vector2(44.5, 11.5) * Board.SQUARE, Vector2.LEFT)  # just below squadron 0's first alien, which sweeps down
	var alien: Brick = round.board.squares[Vector2i(44, 10)]
	run_to.call(round, 0.5)  # its first tick, sliding a square down over the tick, has reached the ball
	t.check(is_equal_approx(ball.pos.y, alien.place(round.clock).end.y + ball.size * 0.5 + Round.EDGE_SLOP) and alien.place(round.clock).end.y > 184.0,
			"Invaders' sweep shoves a ball in its way on ahead of it: at %s" % ball.pos)
	_comes_on(t, "Invaders", level.board, Progress.balance.duplicate())
	_comes_on(t, "Invaders at 32 rows and 67%", Levels.read_named("invaders", 32, 67.0).board, Progress.balance.duplicate())


## Jostle (levels/jostle.tscn, Levels.read_named, not in the list): crates of 4, 8 and 12 squares a side, racked
## exactly on the grid at its density, rows and rank (Board._jostle), filled within each crate; a ball's hit knocks one
## loose, sliding and spinning; a turned crate turns the ball and stops it entering, a blast and a shard reach it, and
## it crosses the loss line; and the field steps whole (Round, JOSTLE).
static func _jostle(t: Node) -> void:
	var level := Levels.read_named("jostle")
	var n := Levels.count() + 1
	t.check(level.title == "Jostle" and level.board.level == n and level.board.rows == 20, "Jostle reads by name as level %d, 20 rows" % n)
	var got := []
	var racked := true  # every crate a whole square of painted bricks, exactly on brick cells
	for built in [[20, 25.0], [20, 40.0], [20, 55.0], [20, 70.0], [32, 40.0], [12, 40.0]]:
		var board := Levels.read_named("jostle", built[0]).board
		var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
		board.densify(built[1])
		var crates := {}
		for b: Brick in board.bricks:
			racked = racked and b.crate and b.shape == [Rect2i(0, 0, 1, 4)] and b.at.y % 4 == 0
			crates.get_or_add(b.crate, []).append(b)
		for c: Crate in crates:
			var side := c.half.x * 2.0 / Board.SQUARE
			racked = racked and side in [4.0, 8.0, 12.0] and c.half.x == c.half.y and crates[c].size() * 4 == side * side and not c.loose \
					and fmod(c.rect().position.y, Board.BRICK.y) == 0.0 and fmod(c.rect().position.x, Board.SQUARE) == 0.0
		got.append(roundi(100.0 * board.squares.size() / ((board.pattern_end() - first) * board.rows * 2)))
	t.check(racked and got == [26, 39, 53, 68, 39, 38], "Jostle racks crates 4, 8 and 12 squares a side, each its painted bricks whole on brick cells, at 25, 40, 55 and 70%%, 32 and 12 rows: %s%%" % [got])
	var stats: Balance = Progress.balance.duplicate()
	var round := Round.new(level.board, stats, 1)
	var within := round.board.bricks.all(func(b: Brick) -> bool: return b.boss or (b.crate and b.crate.box().encloses(b.box())))
	t.check(within and round.board.bricks.any(func(b: Brick) -> bool: return b.squares().size() < 4), "Jostle's crates are filled as any bricks, no body across two")
	var paced := Round.new(Levels.read_named("jostle", 40, 0.0, 30.0).board, stats, 1).board
	t.check(is_equal_approx(paced.crossing(Round.loss_line(paced, stats)), 30.0), "Jostle at 40 rows and a speed of 30 s takes 30 s to the loss line")
	var run_to := func(r: Round, at: float) -> void:
		while r.clock < at and not r.over:
			r.step(1.0 / 60.0, r.paddle.y)
	var front := func(r: Round) -> Crate:  # the frontmost crate
		var best: Crate = null
		for b: Brick in r.board.bricks:
			if b.crate and (best == null or b.crate.pos.x < best.pos.x):
				best = b.crate
		return best
	# A ball's hit knocks a crate loose: off the squares, sliding away and spinning.
	var c: Crate = front.call(round)
	var was := c.pos
	round.balls[0].put(c.pos - Vector2(c.half.x + 20.0, 20.0), Vector2.RIGHT)
	run_to.call(round, 0.5)
	var off := c.bricks.all(func(b: Brick) -> bool: return not b.squares().any(func(s: Vector2i) -> bool: return round.board.squares.get(s) == b))
	t.check(c.loose and off and c.pos.x > was.x and c.angle != 0.0 and round.board.loose.size() <= 3,
			"a ball's hit knocks Jostle's crate loose, off the squares, sliding (%.0f units) and spinning (%.2f rad) into the rest: %d loose" % [c.pos.x - was.x, c.angle, round.board.loose.size()])
	# A turned crate: the ball bounces off its face, turned with it, and never enters it.
	round = Round.new(level.board, stats, 1)
	c = front.call(round)
	round.board.loosen(c, round.clock)
	c.angle = PI / 4.0
	round.board.file(c)
	var hits: Array[Brick] = []
	round.brick_hit.connect(func(x: Brick, _hp: float, _c: Round.Cause) -> void: hits.append(x))
	round.brick_broken.connect(func(x: Brick, _c: Round.Cause, _d: Vector2, _p: int) -> void: hits.append(x))
	var ball: Ball = round.balls[0]
	ball.put(c.pos - Vector2(c.half.length() + 30.0, 10.0), Vector2.RIGHT)
	var inside := false
	while hits.is_empty() and round.clock < 1.0:
		round.step(1.0 / 60.0, round.paddle.y)
		inside = inside or round.board.loose_at(ball.pos) != null
	t.check(hits and hits[0].crate == c and not inside and ball.dir.x < 0.0 and absf(ball.dir.y) > absf(ball.dir.x),
			"a ball meeting Jostle's crate turned 45 degrees bounces off its face, turned with it, never inside it: off along %s" % ball.dir)
	# A blast and a shard reach a turned crate's bodies.
	round = Round.new(level.board, stats, 1)
	c = front.call(round)
	round.board.loosen(c, round.clock)
	c.angle = 0.3
	round.board.file(c)
	var b: Brick = c.bricks[0]
	round.explode(b.rect().get_center(), 4.0, 1.0)
	var blasted := b.hp < b.max_hp or not round.board.holds(b)
	var shard := Round.Shard.new()
	shard.pos = c.pos - Vector2(c.half.length() + 10.0, 0.0)
	shard.dir = Vector2.RIGHT
	shard.left = 400.0
	shard.base = 1.0
	round.shards.append(shard)
	var struck: Array[Brick] = []
	round.shard_hit.connect(func(s: Brick, _p: Vector2, _d: Vector2) -> void: struck.append(s))
	run_to.call(round, 0.3)
	t.check(blasted and c.vel != Vector2.ZERO and struck.size() == 1 and struck[0].crate == c, "a blast and a shard reach the bodies of Jostle's turned crate, and the blast knocks it")
	# The field creeps on whole, racked and loose alike (Round, SLIDES); a loose crate crosses the loss line.
	stats.ball_speed = 0.0  # no ball in the way
	round = Round.new(level.board, stats, 1)
	c = front.call(round)
	round.board.loosen(c, round.clock)
	var still: Brick = round.board.bricks.filter(func(x: Brick) -> bool: return x.crate and x.crate != c)[0]
	var at := [still.at.x, c.pos.x]
	var move := round.board.advance
	run_to.call(round, move.first + move.every * 0.5)
	var half := move.by * Board.SQUARE * 0.5
	t.check(still.at.x == at[0] - 1 and absf(still.place(round.clock).position.x - (at[0] * Board.SQUARE - half)) < 1.0 and absf(c.pos.x - (at[1] - half)) < 1.0
			and round.board.loose.size() == 1, "Jostle's field creeps on steadily, racked and loose crates alike: half a step in half a cycle")
	var gone: Array[Brick] = []
	round.crossed.connect(gone.append_array)
	c.vel = Vector2(-600.0, 0.0)
	run_to.call(round, round.clock + 3.0)
	t.check(gone and gone.all(func(x: Brick) -> bool: return x.crate == c) and round.paddle.length < stats.paddle_size,
			"a loose crate sliding onto the loss line breaks there, %d bodies, and shrinks the paddle" % gone.size())
	_comes_on(t, "Jostle", level.board, Progress.balance.duplicate())
	_comes_on(t, "Jostle at 32 rows and 67%", Levels.read_named("jostle", 32, 67.0).board, Progress.balance.duplicate())



## FILLING (Round): a round of level `n` cuts its painted bricks into bricks of 1 to 4 squares, size 3 the most common
## of 4, 3 and 2, that fill every square the bricks of `whole` (the same level built uncut) cover, each once, with
## their HP by share; a size-3 brick's break pays its 3 squares plus the level. With every odd kind rolling, they come
## into those squares too, and the squares are still filled once.
static func _filled(t: Node, n: String, board: Board, whole: Board) -> void:
	var level := func(b: Brick) -> bool: return not b.boss
	var hp := func(on: Board) -> float: return on.bricks.filter(level).reduce(func(sum: float, b: Brick) -> float: return sum + b.hp, 0.0)
	var cover := func(on: Board) -> Array:  # the squares of its level bricks, sorted, as many times as bodies cover them
		var out := []
		for b: Brick in on.bricks.filter(level):
			out.append_array(b.squares())
		out.sort()
		return out
	var want: Array = cover.call(whole)
	var round := Round.new(board, Balance.new(), 1)
	var sizes := {}
	for b: Brick in round.board.bricks.filter(level):
		sizes[b.squares().size()] = sizes.get(b.squares().size(), 0) + 1
	t.check(cover.call(round.board) == want and is_equal_approx(hp.call(round.board), hp.call(whole)) and sizes.keys().all(func(k: int) -> bool: return k >= 1 and k <= 4)
			and sizes.get(3, 0) > sizes.get(4, 0) and sizes.get(3, 0) > sizes.get(2, 0),
			"%s's bricks are cut into bricks of 1 to 4 squares, 3 the most common of 4, 3 and 2, filling every square once with the HP by share (%s)" % [n, sizes])
	var three: Brick = round.board.bricks.filter(func(b: Brick) -> bool: return b.squares().size() == 3)[0]
	round.hit_brick(three, Round.Cause.BALL, Vector2.RIGHT, 1e9)
	t.check(round.tally.scored == 3 + board.level, "a size-3 brick on %s pays 3 + %d" % [n, board.level])
	var stats := Balance.new()
	for odd: StringName in [&"splitter_chance", &"shove", &"booster_chance"]:
		stats.put(odd, 0.15)
	stats.explosion_chance = 0.5
	stats.explosive_grow = 1.0  # 2 x 2: an eighth of the bricks
	stats.vault = 1.0  # last: every brick no other kind took and with room for one
	round = Round.new(board, stats, 1)
	var bricks := round.board.bricks.filter(level)
	var all := [&"explosive", &"splitter", &"shove", &"booster", &"core"].all(func(k: StringName) -> bool: return bricks.any(func(b: Brick) -> bool: return b.get(k)))
	t.check(all and cover.call(round.board) == want, "with every odd kind rolling, %s holds each of them in its pattern, every square still filled once" % n)


## Levels 4 to 10 (298, 438): each a place that plays a pattern scene (levels/level.gd `pattern`, Levels.read), its
## bricks and moves the pattern's, cut or tiled to Board.ROWS, at the place's HP and boss and a column a second
## (Board.schedule, the pattern's `by` and waves' shape kept); a round of it comes on with no body stuck as placed and
## with Arena Size and Arena Size II and Brick Density maxed (32 rows).
static func _places(t: Node) -> void:
	for n: int in PLACES:
		var name: String = PLACES[n]
		var place: Node = load(Levels.path(n)).instantiate()
		var level := Levels.read(n)
		var board := level.board
		var own := Levels.read_named(name.to_lower()).board
		var m := board.advance
		t.check(level.title == name and board.rows == Board.ROWS and board.boss_hp == place.boss_hp
				and board.front_hp == place.front_hp and m.waves == own.advance.waves and m.by == own.advance.by
				and is_equal_approx(m.by / m.every, 1.0) and is_equal_approx(m.apart / m.every, own.advance.apart / own.advance.every),
				"level %d plays %s at %d rows, a column a second and its own HP and boss" % [n, name, Board.ROWS])
		place.free()
		var built := Round.new(board, Progress.balance, 1).board
		t.check(built.squares.keys().any(func(s: Vector2i) -> bool: return s.y >= built.rows * 2 - 4), "level %d's %s reaches its last row" % [n, name])
		_comes_on(t, "level %d's %s" % [n, name], board, Progress.balance.duplicate())
		var stats: Balance = Progress.balance.duplicate()
		stats.arena_rows = Board.MAX_ROWS - Board.ROWS
		stats.brick_density = 4.0
		_comes_on(t, "level %d's %s with Arena Size and Brick Density maxed" % [n, name], board, stats)
