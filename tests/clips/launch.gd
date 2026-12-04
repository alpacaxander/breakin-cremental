extends RefCounted
## A verb (docs/demo-release.md, item 27): Start pressed in Setup, the paddle brought to a height with the mouse
## while the ball rides it and the aim sways, and a click that launches it, with the opening volley behind it.
## The save owns the phase table's nodes up to level 2's last stage (src/debug/phases.gd), Multiball among them.

const Hand := preload("res://tests/clips/hand.gd")

var seconds := 6.0
var size := Vector2i(1920, 1080)
var level := 2
var stage := 3  # the phase table's stage of `level` whose nodes are owned
var start := 7  # the round's seed
var aim := 300.0  # the paddle's height at the launch, in screen pixels
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	Progress.unlocked = level
	Hand.own(Phases.owned(level, stage))
	seed(start)  # Setup rolls its round's seed with randi(): this fixes it, so a rerun plays the same
	var screen := Main.show_level(level)
	Hand.pointer(main, Vector2(760, 420), pointer)
	await Hand.wait(main, 0.5)
	var button: Control = screen.find_child("Start", true, false)
	await Hand.glide(main, button.get_global_rect().get_center(), 0.7)
	await Hand.wait(main, 0.2)
	await Hand.click(main)
	await Hand.wait(main, 0.4)
	await Hand.glide(main, Vector2(300, aim), 0.9)
	await Hand.wait(main, 0.8)
	await Hand.click(main)
	print("launched: ", not (screen.get("round") as Round).held)
	await Hand.wait(main, 2.2)
