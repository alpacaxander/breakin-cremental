extends RefCounted
## A verb (docs/demo-release.md, item 27): in Setup, a placeable brick (a Splitter) taken from the tray and
## dropped into an empty grid cell between level 1's columns; the ghost hops from cell to cell on the slow last
## stretch. The save owns the phase table's nodes up to level 3's arrival (src/debug/phases.gd).

const Hand := preload("res://tests/clips/hand.gd")

var seconds := 5.5
var size := Vector2i(1920, 1080)
var level := 1
var kind := "splitter"
var col := 38  # the brick cell it lands in
var row := 2
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	Progress.unlocked = 3
	Hand.own(Phases.owned(3, 1))
	var screen := Main.show_level(level)
	Hand.pointer(main, Vector2(820, 430), pointer)
	await Hand.wait(main, 0.5)
	var slot: Control = screen.find_child("Slot_" + kind, true, false)
	var board := (screen.get("round") as Round).board
	var to := LevelArena.ORIGIN + board.cell_rect(Vector2i(col, row)).get_center() * board.zoom()
	await Hand.glide(main, slot.get_global_rect().get_center(), 0.6)
	await Hand.wait(main, 0.25)
	Hand.button(main, true)
	await Hand.wait(main, 0.2)
	await Hand.glide(main, to + Vector2(-150, 110), 0.8, MOUSE_BUTTON_MASK_LEFT)
	await Hand.glide(main, to, 1.0, MOUSE_BUTTON_MASK_LEFT)
	await Hand.wait(main, 0.3)
	Hand.button(main, false)
	await Hand.wait(main, 0.3)
	await Hand.glide(main, to + Vector2(70, 80), 0.4)
	print("placed: ", Progress.layouts.get(level, []))
	await Hand.wait(main, 1.0)
