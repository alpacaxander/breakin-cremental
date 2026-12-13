extends RefCounted
## Trailer beat 1, version D, shot 2: level 1 as shot 1 has it (tb_b1b_tens: the Admin preset "Level 1.2", its
## Booster in the same place), later in a round whose ball went through the Booster twice and so runs at the
## 2x cap: it rattles between two of Columns' brick columns, breaking a brick on each side every ~0.1 s.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb_b1d_l1

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 3.2
var size := Vector2i(1920, 1080)
# ponytail: seed 24 with 2 Booster Speed copies (+0.5 a pass) is at 2x from 1.87 s and rattles between the middle
# and back column pairs from 13.85 s to 15.1 s (found with tb_b1d_scan.gd). Shot 1's seed 8 never touches the
# Booster, so this is another round on the same layout. A change to the rules moves it; rescan.
var start := 24
var boosters := 2  # Booster Speed copies on top of the preset
var at := 13.3  # round time the clip joins
var length := 2.4  # round seconds played


func record(main: Main) -> void:
	Kit.preset("Level 1.2", 1, Kit.PLACED_1, 10)  # the 10 coins shot 1 ends on
	Progress.ranks[&"booster_speed"] = boosters
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 1, start)
	kit.skip(roundi(at * 120))
	var b: Ball = kit.round.balls[0]
	print("tb_b1d_l1: at %.2f s the ball is at %s, boost %.2f" % [kit.round.clock, b.pos.round(), b.boost])
	await kit.play(roundi(length * 120))
