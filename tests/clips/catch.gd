extends "res://tests/clips/mechanic.gd"
## Catch: holding the catch button (right click or Shift) catches every ball that touches the paddle. The opening
## volley's four balls come back and are caught one by one, then fired together down one line.

var catch_from := 1.8  # seconds into the round
var catch_until := 5.5  # fire then at the latest
var _fired := false


func _init() -> void:
	seconds = 8.0
	ranks = {&"catch": 1, &"multiball": 3}


func _tick(round: Round) -> void:
	var t := _step / 120.0
	if t < catch_from or _fired:
		return
	if (round.balls.is_empty() and not round.caught_balls.is_empty()) or t >= catch_until:
		_fired = true
		Input.action_release(&"catch")
		round.catching = false
		print("%5.2f fire %d caught" % [t, round.caught_balls.size()])
		round.launch()
	else:
		Input.action_press(&"catch")  # what the level reads each step
		round.catching = true  # what dry=1 steps with
