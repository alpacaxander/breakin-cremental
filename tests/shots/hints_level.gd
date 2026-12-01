extends RefCounted
## The Level bucket of the hints (src/autoload/hints.gd, "# Level"), checked in tests/cases/hints_level.gd: O4's
## tray slot swelling on the first Setup with an item (a strip over one swell), O8's combo line while the ball
## waits, and the Summary: short with its score bar and O2's line, short on a lost ball with O10's line (both with
## Upgrades first, as the round's 9 coins buy a node), and a first clear with its key and O9's line.


func shots() -> Array[Dictionary]:
	return [
		{"name": "o4_tray", "setup": _tray, "settle": 0, "frames": 6, "every": 5},
		{"name": "o8_combo", "setup": _combo},
		{"name": "o2_short", "setup": _summary.bind(Round.End.TIME, 40), "settle": 110},
		{"name": "o10_lost", "setup": _summary.bind(Round.End.BALL_LOST, 40), "settle": 110},
		{"name": "o9_clear", "setup": _summary.bind(Round.End.TIME, 5), "settle": 110},
	]


func _tray(main: Main) -> void:
	Progress.ranks[&"booster"] = 1
	Main.show_level(1)
	await main.get_tree().process_frame


func _combo(main: Main) -> void:
	Progress.ranks[&"combo"] = 1
	Progress.hints[&"launch"] = 3
	var level := Main.show_level(1)
	await main.get_tree().process_frame
	level.start()


## Level 1 with 9 hits scored, ended by `how` against `target`.
func _summary(main: Main, how: Round.End, target: int) -> void:
	var level := Main.show_level(1)
	await main.get_tree().process_frame
	level.start(7)
	var round: Round = level.get("round")
	var cells := round.board.bricks.keys()
	for i in 9:
		round.hit_brick(cells[i], Round.Cause.BLAST, Vector2.RIGHT)
	round.target = target
	round._end(how)
