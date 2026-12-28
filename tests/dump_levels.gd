extends Node
# 221 (explore, not committed): every level as Round builds it on a fresh save, for each rows and density, to JSON.

const NAMES := ["columns", "march", "checkerboard", "stairs", "scatter", "locks", "teeth", "blocks"]
const ROWS := [0, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60, 64]
const DENS := [0, 10, 15, 20, 25, 30, 33, 35, 40, 45, 50, 55, 60, 65, 67, 70, 75, 80, 85, 90]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path: String = args[0]
	Progress.reset()
	var stats := Progress.snapshot()
	var out := []
	for name in NAMES:
		var lv := {}
		var boards := {}
		for rows in ROWS:
			for d in DENS:
				var data := _read(name, rows, d)
				var round := Round.new(data.board, stats, 1)
				_extend(round)
				var b := round.board
				var adv := b.advance
				var flat := []
				for brick in b.bricks:
					if brick.boss:
						continue
					flat.append_array([brick.at.x, brick.at.y, brick.shape.size()])
					for r in brick.shape:
						flat.append_array([r.position.x, r.position.y, r.size.x, r.size.y])
				boards["%d,%d" % [rows, d]] = {
					"rows": b.rows, "cols": b.cols, "line": Round.loss_line(b, stats) / Board.SQUARE,
					"length": b.length, "boss": b.boss_size().x, "every": adv.every if adv else 0.0,
					"by": adv.by if adv else 0, "first": adv.first if adv else 0.0, "end": b.pattern_end(),
					"cross": b.crossing(Round.loss_line(b, stats)) if adv else 0.0, "b": flat}
				if rows == 0 and d == 0:
					lv = {"title": data.title, "rows": data.board.rows, "fills": data.board.fills}
		lv["boards"] = boards
		out.append(lv)
		print(name, " done")
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	get_tree().quit()


func _read(name: String, rows: int, d: float) -> LevelData:
	return Levels.read(int(name), rows, d) if name.is_valid_int() else Levels.read_named(name, rows, d)


# Round._repeat with no reach: the pattern's copies all the way to its end, as they would be made as it comes on.
func _extend(round: Round) -> void:
	var b := round.board
	if b.repeat <= 0:
		return
	var end := b.pattern_end()
	var made: Array[Brick] = []
	for seed in round._seeds:
		var brick: Brick = seed[1]
		while b.length == 0 or seed[0].x < end:
			if b.length == 0 and seed[0].x > b.cols * 3:
				break
			if b.fits(brick, seed[0]):
				made.append(round._make(b.put(brick.copy(), seed[0]), seed[0].x))
			seed[0] += Vector2i(b.repeat, 0)
	round._fill(made)
