extends "res://tests/clips/tb2_ch1_rung.gd"
## Trailer 169, chapter 2 (plan/170), the loop once: level 2 late (the Admin preset "Level 2.3": Combo and Chain
## Lightning), one round from the launch through its combos, its cash-outs and the Summary, then UPGRADES, one
## Damage % copy bought, PLAY, PLAY and the next round's launch. Its cash-outs are chapter 1's rung 3 too.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch2_loop


func _init() -> void:
	seconds = 200.0
	level = 2
	phase = 3
	quiet_breaks = true
	buy = "DamagePercent"
	buys = 1  # the second copy costs more than the round leaves
