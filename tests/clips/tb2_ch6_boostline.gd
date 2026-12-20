extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6a.4, the booster (plan/188): Multiball's volley, one line of balls, flies through a wall of boosters
## with nothing behind it, so the balls come out the back much faster. Staged: level 3's late save with the booster
## line maxed but One-Way (4 charges, +150 units/s a pass), the field cleared but for a wall `wall` squares thick at
## the pattern's front, boosters top to bottom, and no copy of the pattern comes in behind it.

var wall := 4  # boosters across: a ball through all of them goes 500 + 4 x 150 units/s
var charges := 0  # staged charges a booster has, 0 for the game's (4 with Booster Charges maxed)
var aim := 12.0  # degrees below level the volley leaves at (the launch sway set to it), so it crosses the empty field


func _init() -> void:
	level = 3
	start = 0
	seconds = 6.0
	add = [&"Booster", &"BoosterSpeed", &"BoosterCharges", &"Multiball"]


func stage(round: Round) -> void:
	round.sway = asin(aim / Round.LAUNCH_ANGLE) * round.stats.launch_sway / TAU
	var board := round.board
	var front: int = board.bricks.filter(func(b: Brick) -> bool: return not b.boss).map(
			func(b: Brick) -> int: return b.at.x).min()
	for b: Brick in board.bricks.duplicate():
		if not b.boss:
			board.take(b)
	round._seeds.clear()  # ponytail: reaches into Round so the pattern repeats no more; a staged clip only
	for x in range(front, front + wall):
		for y in range(0, board.rows * 2, 4):
			var b := Brick.new(charges if charges > 0 else maxf(round.stats.booster_charges, 1.0))
			b.booster = true
			board.put(b, Vector2i(x, y))
