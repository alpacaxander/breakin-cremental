extends RefCounted
## Level 3's first clear: the last bricks of Checkerboard breaking, the clear's rings, flash and shake, then the
## Summary counting up with LEVEL CLEARED and the keys it paid (+5), and the hint on where to spend them. The nodes
## the Admin preset "Level 3.3" owns, which has never cleared level 3, and Store.PLACED_3 as far as it fits. Joined
## `lead` seconds before the clear, played by the bot (tests/clips/_kit.gd); the Summary is held to its end.

const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 9.0
var size := Vector2i(1920, 1080)
var start := 1  # the round's seed: it clears at 15.38 s
var lead := 3.0


func record(main: Main) -> void:
	Kit.preset("Level 3.3", 3, Store.PLACED_3)
	Kit.quiet()
	Progress.hints.erase(&"key")  # the hint a first clear shows on the Summary
	var kit := Kit.new()
	kit.open(main, 3, start)
	var end := kit.find(60 * 120, func(r: Round) -> bool: return r.over)
	if end < 0 or not kit.twin.tally.cleared:
		push_error("first_clear: seed %d does not clear" % start)
		return
	kit.skip(end - roundi(lead * 120))
	await kit.play(roundi(lead * 120) + 10)
	await kit.wait(seconds)  # the Summary and its count-up; the harness stops at `seconds`
