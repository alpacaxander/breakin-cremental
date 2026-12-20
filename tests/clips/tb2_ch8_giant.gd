extends "res://tests/clips/tb2_ch8_kill.gd"
## Trailer chapter 8 (plan/179): tb2_ch8_kill, but the boss walks in and fills the screen before it dies. At the full
## build one ball's hit deals some 20 million, so the real boss (100,000 HP) dies at the first hit, as it peeks in.
## Staged: until its front is `inside` of the way across the grid the boss cannot drop below `hold` of its HP, while
## the game runs `fast` times over (Boss Slow dropped, so it walks in sooner; footage not to cut from); then, in real
## time, that floor sinks to 0 over `linger` s of the round's clock, so its hole grows hit by hit, and the next hit
## after kills it. Its HP is scaled up BIG times all the while (its hole, HP lost over max HP, shows the same), so no
## one hit kills it early. The clip always ends at `seconds`.

var hold := 0.4
var inside := 0.4
var linger := 6.0

const BIG := 1e6


func _init() -> void:
	seconds = 75.0
	longest = 300.0
	fast = 4.0  # at 6 and 8 the bot loses the ball in the walk in
	drop = "boss_slow"  # its holds slow the walk in; the opening is the same without it


func _stage_round(round: Round) -> void:
	near = int(inside * round.board.cols) - round.board.cols  # the base goes back to real time there
	var boss := round.boss
	var hp := boss.max_hp
	var since := [INF]  # the round's clock when the boss came in
	boss.max_hp = hp * BIG
	boss.hp = boss.max_hp
	(Engine.get_main_loop() as SceneTree).physics_frame.connect(func() -> void:
		if boss.max_hp == hp or boss.hp <= 0:
			return
		if since[0] == INF and boss.at.x <= round.board.cols + near:
			since[0] = round.clock
		var floor := hold * clampf(1.0 - (round.clock - since[0]) / linger, 0.0, 1.0) if since[0] < INF else hold
		if floor > 0.0:
			boss.hp = maxf(boss.hp, floor * boss.max_hp)
		else:
			boss.hp = maxf(boss.hp / BIG, 1.0)
			boss.max_hp = hp
			print("released at clock %.2f" % round.clock))
