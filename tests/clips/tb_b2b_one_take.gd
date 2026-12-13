extends RefCounted
## Trailer beat 2, ONE TAKE (tests/media/beats/b2b.sh): one round of level 3 from Setup to the Summary with no
## cut. The hand drags the last Black Hole from the tray onto the board and clicks Start; the pointer goes with
## Setup (a player's hand is not part of play), the ball sits on the paddle a moment and is launched, and the bot
## (tests/clips/_kit.gd) plays the round to its end, the cash-out and the Summary's count-up. b2b.sh speeds the
## middle of it up; the master itself is real time.

const Hand := preload("res://tests/clips/hand.gd")
const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 26.0
var size := Vector2i(1920, 1080)
var save := "max"  # "max" for every node, or an Admin preset (src/debug/admin.gd)
var start := 3  # the round's seed, Setup's too (its special bricks): maxed, the bot clears it in 12.7 s of play at x43
var kind := "black_hole"
var drop := Vector2(500, 240)  # where the hand drops it, in round units (PLACED_3's own spot for it)
var rest := 0.35  # seconds the ball sits on the paddle before the launch
var tail := 4.0  # seconds held after the round ends: the cash-out and the Summary


func record(main: Main) -> void:
	# PLACED_3 with the dropped item left in the tray.
	var placed := Store.PLACED_3.filter(func(i: Dictionary) -> bool: return not (i.kind == kind and i.get("x") == drop.x and i.get("y") == drop.y))
	if save == "max":
		Kit.maxed(3, placed)
	else:
		Kit.preset(save, 3, placed)
	Progress.coins = 12840  # a balance a player could have here, not Kit.maxed's 99999
	Hand.quiet()
	var level := Main.show_level(3)
	level.set("_seed", start)  # Setup rolled its own; this one, built again before the first frame, is the round's
	level.call("_build")
	var to := LevelArena.ORIGIN + drop * (level.get("round") as Round).board.zoom()
	Hand.pointer(main, Vector2(470, 470))  # resting on the open board, above the tray
	await Hand.wait(main, 0.3)
	var slot: Control = level.find_child("Slot_" + kind, true, false)  # laid out by now
	await Hand.glide(main, slot.get_global_rect().get_center(), 0.55)
	await Hand.wait(main, 0.1)
	Hand.button(main, true)
	await Hand.wait(main, 0.1)
	await Hand.glide(main, to, 0.8, MOUSE_BUTTON_MASK_LEFT)
	await Hand.wait(main, 0.1)
	Hand.button(main, false)
	print("dropped at frame %d" % Engine.get_process_frames())
	await Hand.wait(main, 0.25)
	var button: Control = level.find_child("Start", true, false)
	await Hand.glide(main, button.get_global_rect().get_center(), 0.65)
	await Hand.wait(main, 0.08)
	Hand.button(main, true)
	await Hand.wait(main, 0.08)
	Hand.button(main, false)  # Start: Setup goes, and the pointer with it
	Hand._pointer.queue_free()
	print("started at frame %d" % Engine.get_process_frames())
	level.set_physics_process(false)  # the kit steps the round from here (see _kit.gd)
	var kit := Kit.new()
	kit.main = main
	kit.level = level
	kit.arena = level.get_node("Arena")
	kit.round = level.get("round")
	var end := kit.find(120 * 120, func(r: Round) -> bool: return r.over)
	print("layout %s; the twin ends at %.2f s of play: %s, coins %d" % [(level.get("_layout") as Layout).items.map(func(i) -> String: return "%s %s" % [i.kind.id, i.pos]), end / 120.0, kit.twin.reason, kit.twin.coins])
	await kit.wait(rest)
	await kit.play(120 * 120)
	print("round over at frame %d: %s, %s, coins %d" % [Engine.get_process_frames(), kit.round.over, kit.round.reason, kit.round.coins])
	await kit.wait(tail)
