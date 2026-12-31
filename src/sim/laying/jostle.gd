extends Laying
## Level 6, Jostle (377's round 3; 420): the boss lays the last of the strips Board._jostle racks to the moat, one a
## cycle of its own, and the rest stand up front. For a strip w columns wide it stands still while the field creeps w
## on, opening its room in front of the moat; pushes its crates out of its face, each a ghost sliding whole to its
## place (Round.haunt); and moves w with the field. A strip's crates stand at its back edge, so those it has just laid
## stand Board.MOAT in front of it. So it comes on at half the field's speed. After its last strip it steps with the
## field. It lays the most strips that leave it out of view at the start, its last stand short of the arena's middle,
## and starts that many columns short of Board.length, the moat behind the field up front: standing a column for each
## it lays, it gets to the middle when it did before 414. What the field ends short of the moat is a seam in front of
## the last strip up front. ponytail: a ghost passes through loose crates and may land over one in its room; shove them
## aside as it slides (377's question 3) if that shows.

var _strips: Array[Array] = []  # the strips still to lay, front first: [its back column as painted, its width, its bodies]
var _move := 0  # columns it still moves with the field before it stands again


func start(round: Round) -> int:
	var board := round.board
	var strips := {}  # each strip's back column -> its bodies
	for b in board.bricks:
		if b.crate:
			strips.get_or_add(roundi(b.crate.rect().end.x / Board.SQUARE), []).append(b)
	var ends := strips.keys()
	ends.sort()
	var n := ends.size()
	if n == 0:
		return board.length
	var laid := func(k: int) -> int: return ends[n - 1] - ends[n - 1 - k] if k else 0  # the last k strips' columns
	var k := 0
	while k + 1 < n and board.length - laid.call(k + 1) >= board.cols \
			and board.length - 2 * laid.call(k + 1) + laid.call(1) > board.cols * 0.5:
		k += 1
	var seam: int = board.pattern_end() - ends[n - 1]
	var shifted: Array[Brick] = []
	for i in range(n - 1 - k, n):
		shifted.append_array(strips[ends[i]])
	board.move(shifted, Vector2i(seam, 0), 0.0, 0.0)
	for i in range(n - k, n):
		var bodies: Array[Brick] = []
		bodies.assign(strips[ends[i]])
		for b in bodies:
			board.take(b)
		_strips.append([ends[i] + seam, ends[i] - ends[i - 1], bodies])
	return board.length - laid.call(k)


func step(round: Round) -> int:
	var by := round.board.advance.by
	var left := by
	var at := round.boss.at.x - round.boss.owed + round.moved - left  # its place in the field, as painted, as the cycle began
	var from := at
	while left > 0 and _strips:
		if _move > 0:
			var n := mini(left, _move)
			_move -= n
			left -= n
			continue
		var to: int = _strips[0][0] + Board.MOAT
		var n := clampi(to - at, 0, left)
		at += n
		left -= n
		if at >= to:
			var strip: Array = _strips.pop_front()
			_move = strip[1]
			var bodies: Array[Brick] = strip[2]
			var front: int = bodies.map(func(b: Brick) -> int: return b.at.x).min()  # its crates' front column, as painted
			for b in bodies:
				var face := at + b.at.x - front  # each as far behind the boss's face as in its crate, so a crate slides whole
				b.ghost = true
				round.board.put(b, b.at - Vector2i(round.moved - by, 0))  # where the field stands until its step (Round._drift)
				var one: Array[Brick] = [b]
				round.haunt(one, face)
	return by - (at - from)  # every column but those it stood for
