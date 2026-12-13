extends "res://tests/clips/mechanic.gd"
## Trailer beat 1, shot 4 (level 3): the four-ball opening volley comes down one line through a Booster onto a
## Cannon (each hit fires a shot through a second Booster, so it blasts what it hits), on into a Black Hole, and out
## multiplied (Wormhole 3) from the two other Black Holes, which sit in the checkerboard's empty squares. Every
## Black Hole node at its max. The positions are knobs for dry runs (cx= h1x= ... sway=).

var cx := 370.0
var cy := 470.0
var crot := 0.0
var h1x := 470.0
var h1y := 424.0
var h2x := 800.0
var h2y := 224.0
var h3x := 864.0
var h3y := 416.0
var b1x := 150.0  # on the volley's line
var b1y := 383.0
var b2x := 600.0  # on the Cannon's line
var b2y := 470.0


func _init() -> void:
	seconds = 3.5  # the trailer holds this shot about 2 s from 0.69
	# ponytail: read off dry runs by hand (Cannon hits 0.72-1.17 s, into the hole 0.82-1.27, out 1.32-1.77; seed 26's
	# Wormhole exits: one copy of 12 leaves the entry hole); re-scan seeds when the rules change.
	start = 26
	sway = 1.2945  # seed 7's: 18.8 degrees down
	ranks = {&"cannon": 1, &"cannon_pierce": 2, &"booster": 2, &"booster_speed": 2, &"booster_shot": 1,
			&"multiball": 3, &"black_hole": 3, &"black_hole_speed": 2, &"wormhole": 3}


func record(main: Main) -> void:
	placed = [
		{"kind": "cannon", "x": cx, "y": cy, "rot": crot},
		{"kind": "booster", "x": b1x, "y": b1y, "rot": 0.0},
		{"kind": "booster", "x": b2x, "y": b2y, "rot": 0.0},
		{"kind": "black_hole", "x": h1x, "y": h1y, "rot": 0.0},
		{"kind": "black_hole", "x": h2x, "y": h2y, "rot": 0.0},
		{"kind": "black_hole", "x": h3x, "y": h3y, "rot": 0.0},
	]
	await super.record(main)


func _tick(round: Round) -> void:
	if _step == 0:  # which hole: the printout's hole_captured shows only the item
		print("sway %s" % round.sway)
		round.hole_captured.connect(func(item: Layout.Item, b: Ball) -> void:
			print("%5.2f  into hole at %s%s" % [_step / 120.0, item.pos, " (copy)" if b.copy else ""]))
		round.hole_launched.connect(func(_b: Ball, _e: Layout.Item, exit: Layout.Item, copy: bool) -> void:
			print("%5.2f  out of hole at %s%s" % [_step / 120.0, exit.pos, " (copy)" if copy else ""]))
