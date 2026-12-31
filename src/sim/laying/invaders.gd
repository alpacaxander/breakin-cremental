extends Laying
## Level 8, Invaders (375's round 3; 422): the boss launches the level's squadrons (Board._invaders) one at a time out
## of its face. It starts out of view, with only the squadrons a pitch (LevelMove.size) or more in front of its first
## laid; the rest wait off the board, as built. As its first cycle is sorted it launches the next just in front of its
## moat (Board.MOAT), and after that each next a pitch behind the one before, once it fits there in front of the moat:
## a ghost sliding out of its face whole (Round.haunt) and sweeping in step with the squadron two ahead (Round.enlist),
## so the formation keeps its close order. After each launch it moves a pitch, up to LevelMove.by columns a cycle and
## never into the moat in front of the rearmost's back, then holds; the squadron it launched comes on two pitches
## meanwhile, so it comes on at half the field's speed. With none left to lay it steps with the field, as before 422.

## By Brick Density rank: [columns out of view it starts, the round's clock its first cycle begins at], so that it
## reaches the arena's middle at level 8's time before 414 (tests/middle.json); the first launch's place is the coarse
## knob, its cycle the fine. ponytail: fitted at level 8's place, untouched; another place, Arena Size or Long Field
## keeps the rule but not a schedule. Fit them there too (as 422 did, by running the round) if one should hold.
const KNOBS := [[8, 1.0], [4, 0.567], [4, 0.767], [26, 0.734], [7, 0.3]]

var _left: Array[Array] = []  # the squadrons still to launch, front to back: their bodies, off the board as built
var _width := 0  # a squadron's columns
var _move := 0  # columns it still moves before it holds
var _launched := false  # it has launched one: the next goes a pitch behind the rearmost


func start(round: Round) -> int:
	var board := round.board
	var knob: Array = KNOBS[mini(int(round.stats.brick_density), KNOBS.size() - 1)]
	var at: int = board.cols + knob[0]
	board.advance.first = knob[1]  # the round's own: Board._invaders duplicated it
	var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var lanes := {}  # a squadron a lane (Round, INVADERS)
	for b in board.bricks:
		lanes.get_or_add(board.advance.lane(b.at.x, first), []).append(b)
	var order := lanes.keys()
	order.sort()
	for j in order:
		var front: int = lanes[j].map(func(b: Brick) -> int: return b.at.x).min()
		_width = lanes[j].map(func(b: Brick) -> int: return int(b.rect().end.x / Board.SQUARE)).max() - front
		if front + board.advance.size + _width + Board.MOAT > at:  # less than a pitch in front of its first
			for b: Brick in lanes[j]:
				board.take(b)
			_left.append(lanes[j])
	return at


func step(round: Round) -> int:
	var board := round.board
	var squads := round.squads()
	var ends: Array[int] = []  # each squadron's back column, past its last; -1 with no bodies left
	ends.resize(squads.size())
	ends.fill(-1)
	for b in board.bricks:
		if b.squad >= 0:
			ends[b.squad] = maxi(ends[b.squad], int(b.rect().end.x / Board.SQUARE))
	var alive := range(squads.size()).filter(func(i: int) -> bool: return ends[i] >= 0)
	var face := round.boss.at.x
	var room: int = face - Board.MOAT - ends[alive.back()] if alive else board.advance.by
	if _move == 0 and _left:
		var x: int = squads[alive.back()].at.x + board.advance.size if _launched and alive else face - Board.MOAT - _width
		if x + _width + Board.MOAT <= face:  # it fits: launch it
			_launch(round, x, squads[alive[-2]] if alive.size() > 1 else null, squads[alive.back()] if alive else null)
			_move = board.advance.size
			_launched = true
			room = face - Board.MOAT - x - _width
	if _move == 0 and not _left:
		return board.advance.by
	var n := clampi(mini(_move, room), 0, board.advance.by)
	_move -= n
	return n


# The next squadron, its front at column `x`, out of the boss's face as a ghost, sweeping with `twin` (the squadron
# two ahead), or with none from the middle of its room against `rear`.
func _launch(round: Round, x: int, twin: Round.Squad, rear: Round.Squad) -> void:
	var bodies: Array[Brick] = []
	bodies.assign(_left.pop_front())
	var at := Vector2i(1 << 30, 1 << 30)  # the square it is measured from, as built
	for b in bodies:
		at = at.min(b.at)
	var to := Vector2i(x, twin.at.y if twin else at.y)
	var face := round.boss.at.x
	for b in bodies:
		round.board.put(b, b.at - at + to)
	for b in bodies:  # whole: each body from its place in the squadron, the squadron's front at the boss's face
		round.haunt([b], face + round.moved + b.at.x - x)
	var s := round.enlist(bodies, twin.dir if twin else (-rear.dir if rear else 1))
	if twin:
		s.next = twin.next
