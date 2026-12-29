extends SceneTree
# 319: the first seconds of each level's round, from the rules (Round), to plan/briefs/318-field/<level>.json, for
# the backdrop harness (318-backdrop.js) to draw the field over a backdrop: a fresh save, the ball launched at once, a
# paddle that follows the first ball, the bricks on the grid only. Run from the repo root:
#   nix develop -c godot --headless --path . -s plan/briefs/318-field.gd
# A frame lists only the bricks that moved, appeared or went since the last one (see ABOUT).

const FPS := 12
const SECONDS := 12.0
const OUT := "res://plan/briefs/318-field/"
const ABOUT := "Made by plan/briefs/318-field.gd from the game's rules. Units as the game's: the grid is size[0] x size[1], cols columns 16 wide and rows rows 32 tall. frames[i] at i / fps s = [moved, changed, gone, paddle_y, balls]: moved is Round.moved (the columns the field has stepped, which the motif follows); changed a flat list of id, x, y, w, h, boss (0 or 1) for each brick new or moved since frame i - 1, its rectangle rounded to whole units; gone the ids broken or off the grid since; paddle_y the paddle's centre; balls a flat list of x, y, the centre of each ball."


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	for n in range(1, 11):
		var f := FileAccess.open(OUT + "%d.json" % n, FileAccess.WRITE)
		f.store_string(JSON.stringify(_record(n)))
		f.close()
	quit()


func _record(n: int) -> Dictionary:
	var data := Levels.read(n)
	# A fresh save: Progress.snapshot() with every upgrade at rank 0 is the base Balance, and -s cannot reach the autoload.
	var stats := (load("res://data/balance.tres") as Balance).copy()
	var round := Round.new(data.board, stats, 1)
	round.hold()
	round.launch()
	var b := round.board
	var mv := b.advance
	var frames := []
	var last := {}
	var ids := {}  # instance id to a small one, which JSON keeps exact
	for i in roundi(SECONDS * FPS):
		var now := {}
		var changed := []
		for brick in b.bricks:
			if not b.in_view(brick):
				continue
			var r := brick.place(round.clock)
			var row := [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y), 1 if brick.boss else 0]
			var id: int = ids.get_or_add(brick.get_instance_id(), ids.size())
			now[id] = row
			if last.get(id) != row:
				changed.append(id)
				changed.append_array(row)
		var gone := []
		for id: int in last:
			if not now.has(id):
				gone.append(id)
		var balls := []
		for ball in round.balls:
			balls.append_array([roundi(ball.pos.x), roundi(ball.pos.y)])
		frames.append([round.moved, changed, gone, roundi(round.paddle.y), balls])
		last = now
		for k in 120 / FPS:  # the level screen steps the round 120 times a second
			if round.over:
				break
			round.step(1.0 / 120.0, round.balls[0].pos.y if round.balls else b.size().y / 2.0)
	print(n, " ", data.title, ": ", frames.size(), " frames")
	return {"about": ABOUT, "level": n, "pattern": data.title, "tint": String(data.tint), "motif": String(data.motif),
		"rows": b.rows, "cols": b.cols, "size": [b.size().x, b.size().y], "fps": FPS,
		"paddle": {"x": round.paddle.x, "length": round.paddle.length, "thickness": round.paddle.thickness},
		"ball": stats.ball_size,
		"move": {"by": mv.by, "first": mv.first, "every": mv.every, "slide": b.slide_time()} if mv else null,
		"frames": frames}
