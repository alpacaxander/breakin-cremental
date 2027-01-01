extends "res://src/sim/laying/columns.gd"
## Level 7, Teeth (374's round 3; 421): Columns' cycle (columns.gd), its repeat two lanes, a tooth on each wall
## (Board._teeth). The boss holds while the field comes on, until the room in front of it holds the next two lanes, lays
## them and moves a repeat with the field, so it stands right behind each repeat it lays, the moat (Board.MOAT) in
## front of it; Board._teeth sets the lanes on a grid whose last tooth ends the moat before its column before 414,
## Board.length, so its last repeat ends there and from there it steps with the field. Each repeat is laid once both
## combs have stepped, as the teeth may stand closer than a step (Board.BITES), and each tooth grows out of the wall its
## lane switches to at that lane's next switch, a ghost while it grows (Round.sprout).
## It starts at the back wall, just out of view, in a hold, so its holds come at the back of the field and it lays
## each repeat in view; further back if from there it would not get to Board.length by the step before its front
## reaches the arena's middle (Long Field), so it gets there when it did before 414, and behind the lanes painted.


func start(round: Round) -> int:
	var board := round.board
	var p := board.repeat
	var by := board.advance.by
	var m := by * (ceili((board.length - board.cols * 0.5) / by) - 1)  # the field's columns by then, as Columns
	@warning_ignore("integer_division")
	var most := m / (2 * p) * p + mini(p, m % (2 * p))  # the most it holds in them, its cycle begun in a hold
	var at := maxi(maxi(board.cols, board.length - most), round.copy_end(-1) + Board.MOAT)  # behind what is painted
	while round.copy_end() >= 0 and round.copy_end() + Board.MOAT <= at:
		round.lay()
	return at


func _lay(round: Round, _face: int) -> void:
	round.sprout()
