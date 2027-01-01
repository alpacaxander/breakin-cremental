extends RefCounted
## Level 10's conveyor (Board._conveyor, Board._blocks, src/sim/laying/blocks.gd; 444). At 12 to 32 rows and every
## Brick Density rank, on an untouched field: each block is a square, larger with Brick Density; the boss lays each
## whole at once, out of sight; before each cycle, once the last step has slid, the blocks stand a lane apart, the
## newest at the back of the arena and the one before 1 column short of the loss line, and the boss a lane behind the
## last once it is laid; each block then goes over the line, and so does the boss, which loses the round.

const Middle := preload("res://tests/cases/middle.gd")


func run(t: Node) -> void:
	for extra in range(0, Board.MAX_ROWS - Board.ROWS + 1, 4):
		var sides := []
		for rank in Levels.read(10).board.fills.size():
			sides.append(_conveyor(t, rank, extra))
		t.check(sides.all(func(s: int) -> bool: return s > 0)
				and range(1, sides.size()).all(func(i: int) -> bool: return sides[i] >= sides[i - 1]),
				"at %d rows Blocks' squares grow with Brick Density: %s columns a side" % [Board.ROWS + extra, sides])


# The side of the squares at `rank` and `extra` rows of Arena Size, 0 if a check failed.
static func _conveyor(t: Node, rank: int, extra: int) -> int:
	var round := Middle.untouched(Levels.read(10).board, rank, extra)
	var board := round.board
	var boss := round.boss
	var move := board.advance
	var lane := move.size
	var n := floori(float(board.length - board.stop) / lane) - 1  # the blocks before the boss
	var seen := {}
	for b: Brick in board.bricks:
		seen[b] = true
	var side := -1
	var sight := true  # each block laid whole in one tick, out of sight
	var stands := []  # where it went wrong: [the cycle, the blocks' fronts, the boss's]
	for c in n + 2:
		while round.clock < move.first + c * move.every - 1.0 and not round.over:  # the last step slid, the next to come
			round.step(Brick.TICK, round.paddle.y)
			if board.bricks.is_empty() or seen.has(board.bricks.back()):  # Board.put appends: nothing laid this tick
				continue
			var squares := 0
			for b: Brick in board.bricks:
				if not seen.has(b):
					seen[b] = true
					squares += b.squares().size()
					sight = sight and b.at.x >= board.cols
			sight = sight and (squares == 0 or squares == side * side)
		var blocks := {}  # each lane's squares
		for b: Brick in board.bricks:
			if b != boss:
				blocks.get_or_add(move.lane(b.at.x, board.stop), []).append_array(b.squares())
		var fronts := []
		for k: int in blocks:
			var box := Rect2i(blocks[k][0], Vector2i.ONE)
			for s: Vector2i in blocks[k]:
				box = box.expand(s).expand(s + Vector2i.ONE)
			side = box.size.x if side < 0 else side
			if box.size != Vector2i(side, side) or blocks[k].size() != side * side:
				stands.append([c, "not a square", box])
			fronts.append(box.position.x)
		fronts.sort()
		var want := range(maxi(c - 1, 0), mini(c, n - 1) + 1).map(func(k: int) -> int: return board.stop + lane * (1 + k - c))
		var at := board.stop + lane * clampi(n + 1 - c, 0, 3)
		if fronts != want or boss.at.x != at or round.over:
			stands.append([c, fronts, boss.at.x])
	while not round.over and round.clock < move.first + (n + 2) * move.every + move.slide_time() + 1.0:
		round.step(Brick.TICK, round.paddle.y)
	var ok := sight and stands.is_empty() and round.over and round.reason == Round.End.LINE
	t.check(ok, "at %d rows and rank %d of Brick Density, Blocks' %d squares of %d columns (lanes of %d from column %d) are each laid whole out of sight (%s), stand a cycle at the back and a cycle short of the line, the boss a lane behind the last, then go over it (off: %s)"
			% [board.rows, rank, n, side, lane, board.stop, sight, stands])
	return side if ok else 0
