extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6a.3, the splitter (plan/188), in Burn's place: as 6b.1 (tb2_ch6_splitter), one ball becoming eight on the
## splitter line maxed, but on level 3's late save as the rest of 6a; no Multiball, no proc. Staged: a lone ball there
## meets a splitter about once in 10 s, so the first ball leaves at the angle whose way goes deepest into one of the
## checkerboard's pockets, and the brick cell at the pocket's back is made a splitter, as the round would have made
## one: the balls it lets out bounce in the pocket and hit it again.


func _init() -> void:
	level = 3
	start = 1  # 1 ball to 6 in 0.4 s, 8 by 2.3 s (seeds 0 to 3)
	seconds = 5.0
	add = [&"SplitterChance", &"SplitterSplit", &"SplitterHits"]


func stage(round: Round) -> void:
	var ghost := Ball.new()
	ghost.size = round.waiting.size
	var best := [-INF, 0.0, Vector2.ZERO]  # how deep, the sway, the point met
	for k in 75:  # 0.5 degrees a step, from 8 (the flattest launch) to 45, below level then above
		var aim := (8.0 + (k / 2) * 0.5) * (1 if k % 2 == 0 else -1)
		round.sway = posmod(asin(aim / Round.LAUNCH_ANGLE) * round.stats.launch_sway / TAU, round.stats.launch_sway)
		ghost.put(round.waiting.pos, round.launch_dir())
		for n in 3:  # off the top or bottom wall on to a brick
			var hit := Collide.sweep(round, ghost, 4000.0)
			if hit == null:
				break
			if hit.brick:
				if hit.normal.x < 0.0 and hit.point.x > best[0]:
					best = [hit.point.x, round.sway, hit.point + ghost.dir * ghost.size]
				break
			ghost.pos = hit.point
			round._turn(ghost, hit)  # ponytail: Round's own bounce, reached into as Round.guide() does it
	round.sway = best[1]
	var square := Board.square_at(best[2])
	var cell := Vector2i(square.x, square.y / 4 * 4)  # the painted brick cell, 1 x 4 squares
	print("aim at %s, cell %s" % [best[2], cell])
	for y in 4:
		var b: Brick = round.board.squares.get(cell + Vector2i(0, y))
		if b:
			round.board.take(b)
	var s := Brick.new(maxi(int(round.stats.splitter_hits), 1))
	s.splitter = true
	s.halves = round.stats.splitter_split > 0.0
	round.board.put(s, cell)
