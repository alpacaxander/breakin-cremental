extends "res://tests/clips/mechanic.gd"
## Trailer beat 6, version b6b (a music video cut): one round that runs Splitter -> Catch -> Pierce. The opening
## volley hits a wall of five Splitters and fans out; the fan comes back and is caught on the paddle, then fired
## together straight down one line that drills a tunnel.

var catch_from := 1.6  # seconds into the round
var catch_until := 4.5  # fire then at the latest
var _fired := false


func _init() -> void:
	seconds = 8.0
	ranks = {&"splitter": 5, &"splitter_health": 2, &"splitter_respawn": 3, &"multiball": 3, &"catch": 1}
	for row in range(5, 10):
		placed.append({"kind": "splitter", "col": 36, "row": row})


func _tick(round: Round) -> void:
	var t := _step / 120.0
	if t < catch_from or _fired:
		return
	# ponytail: Pierce 3 handed over as the catch starts, so the opening volley still bounces off the Splitters;
	# caught balls fill their pierce from it (Round, CATCH).
	round.stats.pierce = 3
	if (round.balls.is_empty() and not round.caught_balls.is_empty()) or t >= catch_until:
		_fired = true
		Input.action_release(&"catch")
		round.catching = false
		round.sway = 0.0  # straight on
		print("%5.2f fire %d caught" % [t, round.caught_balls.size()])
		round.launch()
	else:
		Input.action_press(&"catch")
		round.catching = true
