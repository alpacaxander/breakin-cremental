extends Laying
## Level 8, Invaders (375's round 3; 422, 431): the boss launches the level's squadrons (Board._invaders) one at a time
## out of its face. It starts out of view, with only the squadrons a pitch (LevelMove.size) or more in front of its
## first laid; the rest wait off the board, as built. Once the next fits in front of its moat (Board.MOAT) at its place
## in today's formation, a pitch behind the rearmost, it launches it there: a ghost sliding out of its face whole
## (Round.haunt) and sweeping in step with the squadron two ahead (Round.enlist), so the field is today's squadron for
## squadron. After each launch it moves a pitch, up to LevelMove.by columns a cycle and never into the moat in front of
## the rearmost's back, then holds; the squadron it launched comes on two pitches meanwhile, so it comes on at half the
## field's speed. It is never behind where the boss with no laying stands at the least (step), and comes on with that
## boss once it catches up; with none left to lay it holds till that boss comes, then steps with it. So it reaches the
## arena's middle when the board with no laying has it there (tests/middle.json).

## Columns of the way today's rearmost still has to come on, at the boss's last launch, before its back is at the
## arena's middle: time for the boss to fall in with the one with no laying, where the squadrons' jams at the loss line
## hold that one up, which the rule cannot see. ponytail: the least that holds the schedule at every Brick Density,
## Arena Size and Long Field rank at level 8 (431, checked once against the board with no laying); another place may
## need more. The upgrade: follow that boss exactly, stepping it against today's rearmost at each cycle's start, in
## place of the least in step.
const LEAD := 20

var _left: Array[Array] = []  # the squadrons still to launch, front to back: their bodies, off the board as built
var _width := 0  # a squadron's columns
var _move := 0  # columns it still moves before it holds


## It starts where it launches as many squadrons as leave LEAD after its last (about two pitches of the field's way a
## launch), its moat just behind the first's back, or just out of view if that is in view.
func start(round: Round) -> int:
	var board := round.board
	var pitch := board.advance.size
	var first: int = board.bricks.map(func(b: Brick) -> int: return b.at.x).min()
	var lanes := {}  # a squadron a lane (Round, INVADERS)
	for b in board.bricks:
		lanes.get_or_add(board.advance.lane(b.at.x, first), []).append(b)
	var order := lanes.keys()
	order.sort()
	var fronts: Array = order.map(func(j: int) -> int: return lanes[j].map(func(b: Brick) -> int: return b.at.x).min())
	_width = lanes[order.back()].map(func(b: Brick) -> int: return int(b.rect().end.x / Board.SQUARE)).max() - fronts.back()
	var after := floori((fronts.back() + _width - board.cols * 0.5 - LEAD) / (2.0 * pitch))
	var at: int = maxi(board.cols, fronts[clampi(fronts.size() - 1 - after, 0, fronts.size() - 1)] + _width + Board.MOAT)
	for i in order.size():
		if fronts[i] + pitch + _width + Board.MOAT > at:  # less than a pitch in front of its first
			for b: Brick in lanes[order[i]]:
				board.take(b)
			_left.append(lanes[order[i]])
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
	var back: int = ends[alive.back()] if alive else -1  # the rearmost's
	var room: int = face - Board.MOAT - back if alive else board.advance.by
	if _move == 0 and _left:
		var x: int = squads[alive.back()].at.x + board.advance.size if alive else face - Board.MOAT - _width
		if x + _width + Board.MOAT <= face:  # it fits: launch it
			_launch(round, x, squads[alive[-2]] if alive.size() > 1 else null, squads[alive.back()] if alive else null)
			_move = board.advance.size
			back = x + _width
			room = face - Board.MOAT - back
	# Where the boss with no laying stands after this step, at the least: the field's steps from Board.length, and,
	# while it has more to launch, today's rearmost's back (a pitch behind the rearmost's for each) and the moat.
	var today: int = board.length - round.moved
	if back >= 0 and _left:
		today = maxi(today, back + _left.size() * board.advance.size + Board.MOAT)
	var n := clampi(maxi(mini(_move, room), face - today), 0, board.advance.by)  # its move, never behind that boss
	_move = maxi(_move - n, 0)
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
