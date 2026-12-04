extends RefCounted
## A verb (docs/demo-release.md, item 27): in Setup, a free-form item dragged from the tray onto the board, turned
## on the way (E, as a player would), and dropped where it fits. The save owns the phase table's nodes up to level
## 3's arrival (src/debug/phases.gd), so the tray holds what a player has then.

const Hand := preload("res://tests/clips/hand.gd")

var seconds := 6.0
var size := Vector2i(1920, 1080)
var level := 1
var kind := "booster"
var drop := Vector2(250, 110)  # where it lands, in round units
var turns := 2  # E presses while it is held
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	Progress.unlocked = 3
	Hand.own(Phases.owned(3, 1))
	var screen := Main.show_level(level)
	Hand.pointer(main, Vector2(700, 420), pointer)
	await Hand.wait(main, 0.6)
	var slot: Control = screen.find_child("Slot_" + kind, true, false)
	var to := LevelArena.ORIGIN + drop * (screen.get("round") as Round).board.zoom()
	await Hand.glide(main, slot.get_global_rect().get_center(), 0.7)
	await Hand.wait(main, 0.25)
	Hand.button(main, true)
	await Hand.wait(main, 0.2)
	await Hand.glide(main, Hand.at.lerp(to, 0.65), 0.8, MOUSE_BUTTON_MASK_LEFT)
	for i in turns:
		await Hand.key(main, KEY_E)
		await Hand.wait(main, 0.2)
	await Hand.glide(main, to, 0.5, MOUSE_BUTTON_MASK_LEFT)
	await Hand.wait(main, 0.3)
	Hand.button(main, false)
	await Hand.wait(main, 0.4)
	await Hand.glide(main, to + Vector2(60, 90), 0.5)
	print("placed: ", Progress.layouts.get(level, []))
	await Hand.wait(main, 1.0)
