extends RefCounted
## The later mechanics in the arena, on the zoomed level 1 (133%): Catch's lips and strip and its release, and a
## ball piercing a column. The placed items' pictures (the Cannon, the Valve, the Black Hole) went with Setup
## (ticket 031); their special bricks' tickets bring them back. Compare them with docs/art.md ("Level screen" and
## "Effects") and the Arena items mockup.


func shots() -> Array[Dictionary]:
	return [
		{"name": "pierce", "save": "maxed", "crt": false, "setup": _ball_at.bind(1, Vector2(480, 100), Vector2(1, 0.05).normalized()), "settle": 0, "frames": 8, "every": 3},
		{"name": "catch", "save": "maxed", "crt": false, "setup": _catch.bind(false), "settle": 0, "frames": 4, "every": 4},
		{"name": "catch_release", "save": "maxed", "crt": false, "setup": _catch.bind(true), "settle": 0, "frames": 8, "every": 4},
	]


## Level `number` in Play with seed 7, the first ball launched, after 20 frames.
func _start(main: Main, number: int) -> Round:
	var level := Main.show_level(number)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	for i in 20:
		await main.get_tree().process_frame
	return round


## The first ball put at `at` heading `dir`.
func _ball_at(main: Main, number: int, at: Vector2, dir: Vector2) -> void:
	var round := await _start(main, number)
	round.balls[0].put(at, dir)


## Catch held while three balls come at the paddle; with `release`, let go and a click once they are caught.
## Without it the catch stays held through the pictures, for the lips: the next shot, catch_release, lets it go.
func _catch(main: Main, release: bool) -> void:
	var round := await _start(main, 1)
	var face := round.paddle.rect(round.board.size().y)
	Input.action_press(&"catch")
	round.balls[0].put(Vector2(face.end.x + 30.0, face.get_center().y), Vector2.LEFT)
	round.add_ball(Vector2(face.end.x + 60.0, face.get_center().y + 10.0), Vector2(-1, -0.1).normalized())
	round.add_ball(Vector2(face.end.x + 90.0, face.get_center().y - 20.0), Vector2(-1, 0.15).normalized())
	for i in 40:
		await main.get_tree().physics_frame
	if release:
		Input.action_release(&"catch")
		round.launch()
