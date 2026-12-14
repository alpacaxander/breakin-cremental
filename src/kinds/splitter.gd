extends BrickKind
## The Splitter: a special brick (redesign.md, "Special bricks"). Every time a ball hits it, that ball splits in two:
## it bounces back off it as usual, and a new ball goes on the way it came in, out of the Splitter's far side. It
## has hp + stats.splitter_health HP (Round.special_hp) and pays like a level brick; a charged ball spends its charge
## on it. Broken with no ball (a blast, a Zap, a cannon shot), it lets out one new ball from its cell, along the hit.
## Splitter Spread: when one breaks, each copy of stats.splitter_spread gives `spread` chance that a plain level
## brick round it (the 8 cells about it) becomes a Splitter. No cap: the chance keeps the chain short.

## The chance each Splitter Spread copy gives that a broken Splitter turns a neighbour into a Splitter.
@export var spread := 0.1


## The ball that hit it has already bounced off it. If the Splitter broke, the new ball starts where the ball is
## and goes through the gap it leaves (or, for a ball that pierced it and did not turn, back the bounced way). If it
## still stands, the new ball starts on the far side, as if it had passed through, unless that is in a brick, in a
## solid placed item or past a wall: then it leaves on the near side, mirrored to the bounced ball along the face,
## so the two still go opposite ways. A shot or a blast that only dents it splits nothing.
func on_hit(round: Round, cell: Vector2i, brick: Brick, _cause: Round.Cause, dir: Vector2, ball: Ball) -> void:
	if ball == null or ball is Shot:
		return
	var pos := ball.pos
	var way := dir if ball.dir != dir else Vector2(-dir.x, dir.y)
	if brick.hp > 0:
		var side := signf(ball.dir.x) != signf(dir.x)  # the bounce flipped x: it hit a left or right face
		var axis := Vector2(1, 0) if side else Vector2(0, 1)
		var centre := round.board.cell_rect(cell).get_center()
		pos = ball.pos - 2.0 * axis * (ball.pos - centre).dot(axis)
		var box := Rect2(pos - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size).grow(-Collide.SKIN)
		var blocked := not Rect2(Vector2.ZERO, round.board.size()).encloses(box) or not round.board.bricks_in(box).is_empty()
		for item in round.layout.items:
			if not blocked and item.kind.placement == PlaceableKind.Placement.FREE and not item.kind.gate and not item.kind.hole:
				blocked = Collide.overlap(Collide.box(box), item.outline())
		if blocked:
			pos = ball.pos
			way = ball.dir * (axis * 2.0 - Vector2.ONE)  # the bounced way, flipped along the face
	round.add_ball(pos, way, ball.boost).kept = ball.kept


func on_broken(round: Round, cell: Vector2i, brick: Brick, cause: Round.Cause, dir: Vector2, ball: Ball) -> void:
	if ball == null or ball is Shot:
		round.add_ball(round.board.cell_rect(cell).get_center(), dir)
	else:
		on_hit(round, cell, brick, cause, dir, ball)
	var chance := spread * round.stats.splitter_spread
	if chance <= 0.0 or round.rng.randf() >= chance:
		return
	var plain: Array[Vector2i] = []
	for x in range(-1, 2):
		for y in range(-1, 2):
			var b := round.board.brick(cell + Vector2i(x, y))
			if b and b.kind == &"" and not b.placed:  # never a special, a placed brick or the boss (kind &"boss")
				plain.append(cell + Vector2i(x, y))
	if not plain.is_empty():
		round.make_special(plain[round.rng.randi_range(0, plain.size() - 1)], self)
