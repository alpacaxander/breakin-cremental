extends RefCounted
## Trailer chapter 4, before and after (plan/171): the BEFORE. Level `level` from the launch on, the bot's player
## (tests/shots/store.gd) at the mouse, on the save a player has there: phase `phase` of the phase table
## (src/debug/phases.gd), 0 for a fresh save with nothing owned. tb2_ch4_maxed.gd is the AFTER: the same level,
## seed and player with every node owned, so frame t of one lines up with frame t of the other for a wipe or a cut
## (tests/media/beats/tb2_ch4_wipe.sh). Prints the clip's time at each combo change and at the round's end.

const Hand := preload("res://tests/clips/hand.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 10.0
var size := Vector2i(1920, 1080)
var level := 1
var phase := 0
var start := 7  # the round's seed, shared with tb2_ch4_maxed.gd
var maxed := 0
var after := 1.5  # s held once the round is over


func record(main: Main) -> void:
	Hand.quiet()
	if maxed:
		Progress.unlocked = Levels.count() + 1
		HubWeb.own_first(Progress.upgrades().size(), true)  # every node the 3 keys reach, each maxed
	elif phase:
		Progress.unlocked = level
		Hand.own(Phases.owned(level, phase))
	var lv := Main.show_level(level)
	lv.call("start", start)
	var round: Round = lv.get("round")
	var ticks := [0, 1]  # physics steps so far, the multiplier last printed
	var at := func() -> float: return ticks[0] / float(Engine.physics_ticks_per_second)
	round.combo_changed.connect(func(_c: int, m: int) -> void:
		if m != ticks[1]:
			ticks[1] = m
			print("%6.3f x%d" % [at.call(), m]))
	round.ended.connect(func(r: int) -> void: print("%6.3f ended %d" % [at.call(), r]))
	round.launch()
	Store.play(main, lv, round)
	while is_instance_valid(lv) and not round.over:
		await main.get_tree().physics_frame
		ticks[0] += 1
	await main.get_tree().create_timer(after).timeout
