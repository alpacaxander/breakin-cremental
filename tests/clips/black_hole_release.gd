extends RefCounted
## Black Holes pulling several balls in, holding them, and letting them go boosted. Level 1 (Columns, drawn largest)
## with the nodes owned by phase 3.3 (the Admin preset) and only three Black Holes placed, so they are what the eye
## follows. Joined `skip` seconds into the round, before the most balls are held at once, and played by the bot
## (tests/clips/_kit.gd).

const Kit := preload("res://tests/clips/_kit.gd")

const HOLES := [
	{"kind": "black_hole", "x": 340.0, "y": 100.0, "rot": 0.0},
	{"kind": "black_hole", "x": 340.0, "y": 290.0, "rot": 0.0},
	{"kind": "black_hole", "x": 170.0, "y": 200.0, "rot": 0.0},
]

var seconds := 5.5
var size := Vector2i(1920, 1080)
# ponytail: read off this seed by hand (7 balls held at once at 8.68 s); re-scan seeds when the rules change.
var start := 2
var skip := 6.4
var longest := 5.5


func record(main: Main) -> void:
	Kit.preset("Level 3.3", 1, HOLES)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 1, start)
	kit.skip(roundi(skip * 120))
	await kit.play(roundi(longest * 120))
