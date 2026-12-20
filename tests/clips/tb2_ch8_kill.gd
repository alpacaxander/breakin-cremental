extends RefCounted
## Trailer chapter 8 (plan/173): level 3's first clear (unlocked 3, so the boss's kill pays its key), played by the
## balance bot's player at the mouse. The opening runs in real time (the pattern breaking up under the procs) until
## `cashed` s after the first combo of `big` or more cashes out (`chaos` s at most); then the game runs `fast` times
## over (footage not to cut from) until the boss's front is `near` columns past the grid's right edge and down to
## `hp_left` of its HP; then in real time again through the kill, and `after` s more for the key and the Summary.
## It prints the combo's milestones, the speed changes and the end, in seconds of the clip, to pick in-points by.

const Store := preload("res://tests/shots/store.gd")

var seconds := 70.0
var size := Vector2i(1920, 1080)
var chaos := 30.0
var big := 100
var cashed := 3.0
var fast := 6.0
var near := 6
var longest := 120.0  # s of the round's clock
var after := 4.0
var start := 7  # the round's seed
var unlocked := 3  # 3: level 3 not yet won, so its clear pays its key; 4: won before, so it pays none
## The build: every node maxed but the key nodes not in `keyed` (as many as level 3's first clear has keys for) and
## the upgrades in `drop`. Nodes behind a dropped one stay owned, so the web could not reach this exact save.
## (The bot's phase 3 build, src/debug/phases.gd, cannot clear the pattern in front of the boss when the bot plays
## through the mouse, so it loses before the boss shows.)
var keyed := "explosion,chain_lightning"
var drop := ""
## Fast until the boss is near and also down to this share of its HP, so a long fight's last moments are kept.
var hp_left := 1.0

const KEY_NODES: Array[StringName] = [&"explosion", &"chain_lightning", &"frag", &"splitter_chance"]


func record(main: Main) -> void:
	Progress.unlocked = unlocked
	HubWeb.own_first(Progress.upgrades().size())
	for id in KEY_NODES:
		if not String(id) in keyed.split(","):
			Progress.ranks.erase(id)
	for id in drop.split(",", false):
		Progress.ranks.erase(StringName(id))
	print("keys in hand %d; key nodes owned: %s" % [Progress.keys(),
			KEY_NODES.filter(func(id: StringName) -> bool: return Progress.ranks.get(id, 0) > 0)])
	var level := Main.show_level(3)
	level.call("start", start)
	var round: Round = level.get("round")
	_stage_round(round)
	var frame := [0]
	var tree := main.get_tree()
	tree.process_frame.connect(func() -> void: frame[0] += 1)
	var at := func() -> String: return "%.2f s (clock %.2f)" % [frame[0] / 60.0, round.clock]
	var best := [0]
	var cash := [INF]  # the frame the first big combo cashed out
	round.combo_changed.connect(func(count: int, multiplier: int) -> void:
		if count == 0 and best[0] >= big and cash[0] == INF:
			cash[0] = frame[0]
			print("%s cashed out a combo of %d+" % [at.call(), best[0]])
		if count >= best[0] + 50:
			best[0] = count
			print("%s combo %d x%d coins %d" % [at.call(), count, multiplier, round.coins]))
	round.ended.connect(func(reason: Round.End) -> void: print("%s ended %s" % [at.call(), Round.End.keys()[reason]]))
	round.launch()
	Store.play(main, level, round)
	var step := 0
	while not round.over and round.clock < longest:
		if step == 0 and (frame[0] >= chaos * 60 or frame[0] >= cash[0] + cashed * 60):
			step = 1
			Engine.time_scale = fast
			print("%s fast" % at.call())
		elif step == 1 and round.boss and round.boss.at.x <= round.board.cols + near \
				and round.boss.hp <= hp_left * round.boss.max_hp:
			step = 2
			Engine.time_scale = 1.0
			print("%s real time, the boss at column %d of %d, %d%% HP" % [at.call(), round.boss.at.x,
					round.board.cols, 100 * round.boss.hp / round.boss.max_hp])
		await tree.process_frame
	Engine.time_scale = 1.0
	print("%s played, round over: %s" % [at.call(), round.over])
	if round.over:
		await tree.create_timer(after).timeout


## A hook for a clip that extends this one (tb2_ch8_giant): the round, once it is built.
func _stage_round(_round: Round) -> void:
	pass
