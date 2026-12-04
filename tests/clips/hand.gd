extends RefCounted
## Not a clip (it has no record()): the player's hand, for the clips that show a verb. Every move, click and key
## is a real input event pushed into Main's View in the 1280 x 720 frame's coordinates, as tests/shots/store.gd
## does, so the screens react as they do to a person. The pointer is drawn into View (the movie maker records no
## OS cursor), under the CRT's curve like everything else, unless a clip turns it off.
##
##     const Hand := preload("res://tests/clips/hand.gd")
##     Hand.quiet()                           # before the first screen: no onboarding hints
##     Hand.pointer(main, Vector2(640, 360))  # after navigating
##     await Hand.glide(main, to, 0.6)        # eased, one motion a frame
##     await Hand.click(main)                 # press and release where the pointer is
##     await Hand.key(main, KEY_E)

static var at := Vector2(640, 360)
static var _pointer: Pointer


## The arrow, tip at its origin: cyan (the palette's cursor colour, unlit) on a dark edge.
class Pointer:
	extends Node2D

	const SHAPE := [Vector2(0, 0), Vector2(0, 19), Vector2(5, 14), Vector2(9, 22), Vector2(12, 21), Vector2(8, 13), Vector2(14, 13)]

	func _draw() -> void:
		var shape := PackedVector2Array(SHAPE)
		draw_colored_polygon(shape, Palette.PLAYER)
		shape.append(shape[0])
		draw_polyline(shape, Palette.BASE, 1.5)


## Marks every onboarding hint as seen but those in `keep` (Hints, rows), so a verb shows without coaching.
static func quiet(keep: Array[StringName] = []) -> void:
	for row: Dictionary in Hints.rows:
		if row.id not in keep:
			Progress.hints[row.id] = 999


## Owns exactly the web nodes named (HubWeb.own), as the save for a clip; no coins move.
static func own(names: Array) -> void:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	web.own(names)
	web.free()


## Shows the pointer at `p`, over everything in View. `show` 0 leaves it out (the events still go).
static func pointer(main: Main, p: Vector2, show := 1) -> void:
	at = p
	_pointer = null
	if show:
		_pointer = Pointer.new()
		_pointer.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
		main.view.add_child(_pointer)
	_send(main, InputEventMouseMotion.new())


## Moves the pointer to `to` over `seconds` (eased in and out), one motion a frame. A held button goes in
## `mask`, so a drag reads as one.
static func glide(main: Main, to: Vector2, seconds := 0.5, mask := 0) -> void:
	var from := at
	var frames := maxi(1, roundi(seconds * 60.0))
	for i in frames:
		var event := InputEventMouseMotion.new()
		event.button_mask = mask
		var was := at
		at = from.lerp(to, ease((i + 1.0) / frames, -2.0))
		event.relative = at - was
		_send(main, event)
		await main.get_tree().process_frame


## Presses (or releases) `button` where the pointer is.
static func button(main: Main, pressed: bool, index := MOUSE_BUTTON_LEFT, double := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = index
	event.pressed = pressed
	event.double_click = double
	if pressed:
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if index == MOUSE_BUTTON_LEFT else 0
	_send(main, event)


## A click where the pointer is: the press, a few frames, the release.
static func click(main: Main, index := MOUSE_BUTTON_LEFT) -> void:
	button(main, true, index)
	await wait(main, 0.08)
	button(main, false, index)
	await main.get_tree().process_frame


## Presses and releases a key, a few frames apart.
static func key(main: Main, code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		main.view.push_input(event, true)
		await wait(main, 0.08)


static func wait(main: Main, seconds: float) -> void:
	await main.get_tree().create_timer(seconds).timeout


static func _send(main: Main, event: InputEventMouse) -> void:
	event.position = at
	event.global_position = at
	main.view.push_input(event, true)
	if is_instance_valid(_pointer):
		_pointer.position = at
