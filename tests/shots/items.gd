extends RefCounted
## The arena items of the later mechanics, on the zoomed level 1 (133%) and level 3 (80%): the Cannon, its shots
## and a charged one (Booster Shot), the Valve open, bounced, cooling and passed, the Black Hole's pull rings, a held
## ball with Wormhole's exits and their lines, Catch's lips and strip and its release, and a ball piercing a column.
## Setup with each placed and each as the placement ghost. Compare them with docs/art.md ("Level screen" and
## "Effects") and the Arena items mockup.

## Level 1 (768 x 384 units, bricks from x 544), every later item, clear of the bricks and the launch path.
const PLACED_1 := [
	{"kind": "cannon", "x": 200.0, "y": 60.0, "rot": 0.0},
	{"kind": "valve", "x": 300.0, "y": 250.0, "rot": 0.0},
	{"kind": "valve", "x": 440.0, "y": 340.0, "rot": 90.0},
	{"kind": "black_hole", "x": 120.0, "y": 300.0, "rot": 0.0},
	{"kind": "black_hole", "x": 420.0, "y": 130.0, "rot": 0.0},
	{"kind": "black_hole", "x": 210.0, "y": 150.0, "rot": 0.0},
	{"kind": "booster", "x": 330.0, "y": 60.0, "rot": 90.0},
]
## Level 3 (1280 x 640 units, bricks from x 640).
const PLACED_3 := [
	{"kind": "cannon", "x": 300.0, "y": 100.0, "rot": 0.0},
	{"kind": "valve", "x": 400.0, "y": 420.0, "rot": 0.0},
	{"kind": "valve", "x": 520.0, "y": 560.0, "rot": 90.0},
	{"kind": "black_hole", "x": 200.0, "y": 500.0, "rot": 0.0},
	{"kind": "black_hole", "x": 500.0, "y": 240.0, "rot": 0.0},
	{"kind": "black_hole", "x": 300.0, "y": 260.0, "rot": 0.0},
	{"kind": "booster", "x": 450.0, "y": 100.0, "rot": 90.0},
]


func shots() -> Array[Dictionary]:
	return [
		{"name": "setup_1", "save": "maxed", "crt": false, "setup": _open.bind(1, PLACED_1), "settle": 30},
		{"name": "setup_3", "save": "maxed", "setup": _open.bind(3, PLACED_3), "settle": 30},
		{"name": "ghost_hole", "save": "maxed", "crt": false, "setup": _drag.bind(&"black_hole", Vector2(500, 300), 0)},
		{"name": "ghost_valve", "save": "maxed", "crt": false, "setup": _drag.bind(&"valve", Vector2(500, 300), 1)},
		{"name": "ghost_cannon", "save": "maxed", "crt": false, "setup": _drag.bind(&"cannon", Vector2(500, 300), 7)},
		{"name": "ghost_valve_refused", "save": "maxed", "crt": false, "setup": _drag.bind(&"valve", Vector2(900, 300), 0)},
		{"name": "cannon", "save": "maxed", "crt": false, "setup": _cannon.bind(1, PLACED_1), "settle": 0, "frames": 8, "every": 3},
		{"name": "l3_cannon_crt", "save": "maxed", "setup": _cannon.bind(3, PLACED_3), "settle": 0, "frames": 8, "every": 3},
		{"name": "valve_bounce", "save": "maxed", "crt": false, "setup": _ball_at.bind(1, PLACED_1, Vector2(360, 250), Vector2.LEFT), "settle": 0, "frames": 10, "every": 6},
		{"name": "valve_pass", "save": "maxed", "crt": false, "setup": _ball_at.bind(1, PLACED_1, Vector2(250, 240), Vector2.RIGHT), "settle": 0, "frames": 6, "every": 3},
		{"name": "hole", "save": "maxed", "crt": false, "setup": _ball_at.bind(1, PLACED_1, Vector2(250, 300), Vector2.LEFT), "settle": 0, "frames": 10, "every": 5},
		{"name": "l3_hole_crt", "save": "maxed", "setup": _ball_at.bind(3, PLACED_3, Vector2(300, 450), Vector2(-1, 0.4).normalized()), "settle": 0, "frames": 10, "every": 5},
		{"name": "pierce", "save": "maxed", "crt": false, "setup": _ball_at.bind(1, [], Vector2(480, 100), Vector2(1, 0.05).normalized()), "settle": 0, "frames": 8, "every": 3},
		{"name": "catch", "save": "maxed", "crt": false, "setup": _catch.bind(false), "settle": 0, "frames": 4, "every": 4},
		{"name": "catch_release", "save": "maxed", "crt": false, "setup": _catch.bind(true), "settle": 0, "frames": 8, "every": 4},
		{"name": "play_1", "save": "maxed", "crt": false, "setup": _play.bind(1, PLACED_1, 300), "settle": 0, "frames": 8, "every": 10},
		{"name": "l3_play_crt", "save": "maxed", "setup": _play.bind(3, PLACED_3, 300), "settle": 0, "frames": 8, "every": 10},
	]


func _open(_main: Main, number: int, placed: Array) -> Control:
	Progress.layouts[number] = placed
	return Main.show_level(number)


## Level `number` in Play with seed 7, the first ball launched, after 20 frames.
func _start(main: Main, number: int, placed: Array) -> Round:
	var level := _open(main, number, placed)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	for i in 20:
		await main.get_tree().process_frame
	return round


## Level 1 in Setup with the tray slot of kind `id` dragged to `to` and turned `turns` wheel steps.
func _drag(main: Main, id: StringName, to: Vector2, turns: int) -> void:
	var level := _open(main, 1, PLACED_1.slice(0, 1) if id != &"cannon" else [])
	await main.get_tree().process_frame
	await main.get_tree().process_frame
	var from: Vector2
	for slot: LevelSetupUi.Slot in level.get_node("SetupUi").get("_slots"):
		if slot.kind.id == id:
			from = slot.get_global_rect().get_center()
	_mouse(main, from, true)
	for i in 4:
		_mouse(main, from.lerp(to, (i + 1) / 4.0))
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = to
	wheel.global_position = to
	for i in turns:
		main.view.push_input(wheel, true)


## The Cannon fired twice, the second shot charged as a Booster with Booster Shot would, flying into the bricks.
func _cannon(main: Main, number: int, placed: Array) -> void:
	var round := await _start(main, number, placed)
	round.balls[0].put(Vector2(60, round.board.size().y * 0.5), Vector2(1, 0.4).normalized())
	var cannon: Layout.Item = round.layout.items.filter(func(i: Layout.Item) -> bool: return i.kind.id == &"cannon")[0]
	round.fire_cannon(cannon)
	for i in 8:
		await main.get_tree().physics_frame
	round.fire_cannon(cannon)
	round.shots[-1].charged = true


## The first ball put at `at` heading `dir`.
func _ball_at(main: Main, number: int, placed: Array, at: Vector2, dir: Vector2) -> void:
	var round := await _start(main, number, placed)
	round.balls[0].put(at, dir)


## Catch held while three balls come at the paddle; with `release`, let go and a click once they are caught.
## Without it the catch stays held through the pictures, for the lips: the next shot, catch_release, lets it go.
func _catch(main: Main, release: bool) -> void:
	var round := await _start(main, 1, [])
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


## Level `number` played for `frames` physics ticks by a paddle that follows the ball nearest the open side.
func _play(main: Main, number: int, placed: Array, frames: int) -> void:
	var round := await _start(main, number, placed)
	for i in frames:
		if round.over or round.balls.is_empty():
			break
		var ball := round.balls[0]
		for other in round.balls:
			if other.dir.x < 0.0 and (ball.dir.x >= 0.0 or other.pos.x < ball.pos.x):
				ball = other
		_mouse(main, LevelArena.ORIGIN + ball.pos * round.board.zoom())
		await main.get_tree().physics_frame


func _mouse(main: Main, at: Vector2, press := false) -> void:
	var event: InputEventMouse = InputEventMouseButton.new() if press else InputEventMouseMotion.new()
	if press:
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
	event.position = at
	event.global_position = at
	main.view.push_input(event, true)
