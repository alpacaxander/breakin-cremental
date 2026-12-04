extends RefCounted
## The timer running out mid-chaos, then the Summary's tally counting up. Level 2 (Pairs, which never empties, so
## the round ends on time) with the nodes the Admin preset "Level 3.2" owns and Kit.PLACED_2 as far as it fits.
## Joined `lead` seconds before the time runs out, played by the bot (tests/clips/_kit.gd), and held while the
## Summary counts up.

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 9.5
var size := Vector2i(1920, 1080)
var start := 4  # the round's seed: 20 balls in play at 57.2 s, 9 held at 58.5 s, time up at 60 s
var lead := 3.5


func record(main: Main) -> void:
	Kit.preset("Level 3.2", 2, Kit.PLACED_2)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 2, start)
	var end := kit.find(120 * 120, func(r: Round) -> bool: return r.over)
	if end < 0 or kit.twin.reason != Round.End.TIME:
		push_error("timer_summary: seed %d does not end on time" % start)
		return
	kit.skip(end - roundi(lead * 120))
	await kit.play(roundi(lead * 120) + 10)
	await kit.wait(seconds)  # the Summary and its count-up; the harness stops at `seconds`
