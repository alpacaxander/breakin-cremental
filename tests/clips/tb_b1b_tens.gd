extends RefCounted
## The trailer's first rung (beat 1, THE LADDER): the smallest cash-out there is. Level 1 early on (the Admin preset
## "Level 1.2": Combo, Paddle Speed, a Booster) from 0 coins, joined `lead` seconds before the round's first x2
## combo ends; its 10 coins smash, fly and land on an empty counter, and `after` seconds more.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb_b1b_tens

const Kit := preload("res://tests/clips/_kit.gd")

var seconds := 5.0
var size := Vector2i(1920, 1080)
# ponytail: seed 8 cashes out x2 for 10 coins at 9.91 s on an empty counter (read off tb_b1b_scan.gd's way of
# looking); a change to the rules moves it, and the clip errors if no such combo comes.
var start := 8
var lead := 2.0
var after := 1.5


func record(main: Main) -> void:
	Kit.preset("Level 1.2", 1, Kit.PLACED_1, 0)
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 1, start)
	var prev := [0, 0]  # the combo's count and multiplier a step ago
	var end := kit.find(60 * 120, func(t: Round) -> bool:
		var ended: bool = t.combo.count == 0 and prev[0] > 0 and prev[1] >= LevelHud.CASH_FROM
		prev[0] = t.combo.count
		prev[1] = t.combo.multiplier
		return ended)
	if end < 0:
		push_error("tb_b1b_tens: seed %d never cashes out" % start)
		return
	print("tb_b1b_tens: the cash-out pays %d at %.2f s" % [kit.twin.coins, end / 120.0])
	kit.skip(end - roundi(lead * 120))
	await kit.play(roundi((lead + LevelHud.CASH_LAND + after) * 120))
