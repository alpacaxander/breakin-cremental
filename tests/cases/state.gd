extends RefCounted
## The state lane: the upgrades, stats, buying, paying a round, the save file and the settings file.

const A := Upgrade.Category.ARENA
const P := Upgrade.Category.PLACEABLES
const B := Upgrade.Category.BRICKS
const AB := Upgrade.Category.ABILITIES
## The sketched web (docs/design/upgrades.md): id -> [category, ranks, first cost, stat, amount, percent]. Every
## node's ranks and prices are first values, set with the balance bot.
const TABLE := {
	&"paddle_speed": [A, 2, 5, &"paddle_speed", 1.0, true],
	&"paddle_size": [A, 5, 20, &"paddle_size", 0.4, true],
	&"combo": [A, 1, 4, &"combo_rank", 1.0, false],
	&"combo_window": [A, 2, 40, &"combo_rank", 1.0, false],
	&"combo_reach": [A, 3, 300, &"combo_reach", 0.01, false],
	&"rear_paddle": [A, 2, 450, &"rear_paddle", 0.2, false],
	&"booster": [P, 2, 5, &"booster_count", 1.0, false],
	&"booster_speed": [P, 2, 550, &"booster_speed", 0.2, false],
	&"zap": [AB, 1, 0, &"zap_count", 1.0, false],
	&"zap_range": [AB, 2, 3000, &"zap_range", 2.0, false],
	&"zap_damage": [AB, 2, 4500, &"zap_damage", 1.0, false],
	&"splitter": [P, 5, 250, &"splitter_count", 1.0, false],
	&"splitter_respawn": [P, 3, 4000, &"splitter_respawn", 1.0, false],
	&"splitter_health": [P, 2, 550, &"splitter_health", 1.0, false],
	&"power_brick": [AB, 4, 250, &"power_count", 1.0, false],
	&"blast": [AB, 1, 0, &"blast_count", 1.0, false],
	&"blast_size": [AB, 2, 3000, &"blast_size", 1.0, false],
	&"explosion_damage": [AB, 2, 4500, &"explosion_damage", 1.0, false],
	&"shockwave": [AB, 1, 7500, &"shockwave", 1.0, false],
	&"gold_brick": [B, 3, 4000, &"gold_count", 1.0, false],
	&"hourglass_brick": [B, 3, 225, &"hourglass_count", 1.0, false],
	&"hourglass_time": [B, 2, 700, &"hourglass_time", 5.0, false],
	&"hourglass_freeze": [B, 2, 700, &"hourglass_freeze", 1.0, false],
	&"tough_brick": [B, 3, 3000, &"tough_count", 1.0, false],
	&"guide": [A, 4, 250, &"guide", 250.0, false],
	&"guide_bounces": [A, 1, 400, &"guide_bounces", 1.0, false],
	&"multiball": [A, 3, 450, &"multiball", 1.0, false],
	&"round_time": [A, 3, 40, &"round_time", 10.0, false],
	&"pierce": [A, 3, 4000, &"pierce", 1.0, false],
	&"catch": [A, 1, 4500, &"catch", 1.0, false],
	&"power_efficiency": [A, 2, 6000, &"power_efficiency", 1.0, false],
	&"cannon": [P, 1, 6000, &"cannon_count", 1.0, false],
	&"cannon_pierce": [P, 2, 7500, &"shot_pierce", 2.0, false],
	&"booster_shot": [P, 1, 12000, &"booster_shot", 1.0, false],
	&"valve": [P, 2, 600, &"valve_count", 1.0, false],
	&"valve_cooldown": [P, 2, 3000, &"valve_cooldown", -0.5, false],
	&"valve_size": [P, 2, 900, &"valve_size", 32.0, false],
	&"black_hole": [P, 3, 600, &"black_hole_count", 1.0, false],
	&"black_hole_speed": [P, 2, 3000, &"black_hole_boost", 0.1, false],
	&"wormhole": [P, 3, 4000, &"wormhole", 1.0, false],
}
## The key upgrades and their key prices (upgrades.md: the Valve and the Black Hole are level 2's options at 1 key, Zap and Blast are level
## 3's, 2 keys each). A key upgrade's first copy costs the keys and no coins, and its later copies coins.
const KEYS := {&"valve": 1, &"black_hole": 1, &"zap": 2, &"blast": 2}


func run(t: Node) -> void:
	_upgrades(t)
	_stats(t)
	_buy(t)
	_keys(t)
	_undo(t)
	_finish_round(t)
	_round_trip(t)
	_bad_saves(t)
	_play_log(t)
	_settings(t)


func _upgrades(t: Node) -> void:
	var all := Progress.upgrades()
	var ids := all.map(func(u: Upgrade) -> StringName: return u.id)
	var sorted := TABLE.keys()
	sorted.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	t.check(ids == sorted, "there are the web's 42 upgrades, sorted by id: %s" % [ids])
	var purchases := 0
	for u in all:
		var row: Array = TABLE.get(u.id, [])
		if row.is_empty():
			continue
		purchases += u.max_rank
		t.check(u.title != "" and u.text != "", "%s has a title and a text" % u.id)
		t.check([u.category, u.max_rank, u.first_cost, u.stat] == row.slice(0, 4), "%s has the category, ranks, first cost and stat of the table" % u.id)
		t.check(is_equal_approx(u.amount, row[4]) and u.percent == row[5], "%s adds %s%s per rank" % [u.id, row[4], " of the base" if row[5] else ""])
		t.check(u.cost(0) == (0 if u.keys else u.first_cost) and u.cost(1) == roundi(u.first_cost * (1.0 if u.keys else u.growth)), "%s's first rank costs its first cost, or a key and no coins, and the ladder goes on from first_cost" % u.id)
		t.check(u.keys == KEYS.get(u.id, 0), "%s costs %d keys" % [u.id, KEYS.get(u.id, 0)])
		t.check(Progress.upgrade(u.id) == u, "Progress.upgrade finds %s" % u.id)
	t.check(purchases == 92, "the web holds 92 purchases, not %d" % purchases)
	t.check(Progress.upgrade(&"nope") == null, "an unknown id is no upgrade")


func _stats(t: Node) -> void:
	var base := Progress.balance
	t.check(Progress.stat(&"paddle_size") == base.paddle_size and Progress.stat(&"zap_count") == 0.0, "a fresh save has base stats")
	Progress.ranks[&"paddle_size"] = 1
	Progress.ranks[&"combo"] = 1
	Progress.ranks[&"combo_window"] = 1
	Progress.ranks[&"zap"] = 1
	Progress.ranks[&"power_brick"] = 1
	t.check(is_equal_approx(Progress.stat(&"paddle_size"), base.paddle_size * 1.4), "Paddle Size rank 1 is 140% of the base")
	t.check(Progress.stat(&"combo_rank") == base.combo_rank + 2.0, "Combo and Combo Window both raise combo_rank")
	var s := Progress.snapshot()
	t.check(is_equal_approx(s.paddle_size, base.paddle_size * 1.4) and s.combo_rank == base.combo_rank + 2.0, "the snapshot carries the upgraded stats")
	t.check(s.count(&"zap") == 1 and s.count(&"power") == 1 and s.count(&"gold") == 0, "the counts land in the snapshot as <kind id>_count")
	t.check(s.extra.get(&"power_count") == 1.0 and not s.extra.has(&"power_brick_count"), "a special brick's count is named after the kind, not the upgrade")
	t.check(is_equal_approx(s.paddle_speed, base.paddle_speed) and s.ball_size == base.ball_size, "what no rank changes stays at its base")
	t.check(base.paddle_size == (load(Progress.BALANCE) as Balance).paddle_size and base.extra.is_empty(), "a snapshot leaves balance.tres alone")
	Progress.reset()


func _buy(t: Node) -> void:
	var u := Progress.upgrade(&"paddle_speed")
	var heard := []
	var on_coins := func(c: int) -> void: heard.append(c)
	var on_rank := func(x: Upgrade) -> void: heard.append(x)
	Progress.coins_changed.connect(on_coins)
	Progress.rank_changed.connect(on_rank)
	Progress.coins = 1
	heard.clear()
	t.check(not Progress.buy(u) and Progress.rank(u) == 0 and Progress.coins == 1 and heard.is_empty(), "buy refuses when the coins do not cover it")
	Progress.coins = 200
	heard.clear()
	t.check(Progress.buy(u) and Progress.rank(u) == 1 and Progress.coins == 195, "buy takes 5 coins for Paddle Speed rank 1")
	t.check(heard == [195, u], "buy emits coins_changed and rank_changed")
	t.check(FileAccess.file_exists(Progress.path) and _saved().get("coins") == 195.0, "buy saves")
	while Progress.buy(u):
		pass
	t.check(Progress.maxed(u) and Progress.rank(u) == 2 and Progress.coins == 45, "Paddle Speed tops out at rank 2, the second for 150")
	heard.clear()
	t.check(not Progress.buy(u) and Progress.rank(u) == 2 and heard.is_empty(), "buy refuses at the top rank")
	Progress.coins_changed.disconnect(on_coins)
	Progress.rank_changed.disconnect(on_rank)


func _keys(t: Node) -> void:
	Progress.reset()
	Progress.level_count = 3
	var zap := Progress.upgrade(&"zap")
	var blast := Progress.upgrade(&"blast")
	Progress.coins = 99999
	t.check(Progress.keys() == 0 and not Progress.can_buy(zap) and not Progress.buy(zap), "with no level cleared there is no key, and coins can't buy Zap")
	t.check(Progress.level_keys == ([1, 3, 5] as Array[int]), "the first clears of levels 1, 2 and 3 pay 1, 3 and 5 keys (%s)" % [Progress.level_keys])
	Progress.finish_round(1, 0, true)
	t.check(Progress.keys() == 1 and not Progress.can_buy(zap), "level 1's first clear pays one key, short of Zap's 2")
	Progress.finish_round(1, 0, true)
	t.check(Progress.keys() == 1, "clearing it again pays no second key")
	Progress.finish_round(2, 0, true)
	t.check(Progress.keys() == 4 and Progress.can_buy(zap), "level 2's first clear pays 3 more")
	t.check(Progress.buy(zap, &"Zap") and Progress.rank(zap) == 1 and Progress.coins == 99999, "Zap costs 2 keys and no coins")
	t.check(Progress.keys() == 2 and Progress.can_buy(blast), "2 keys are left, enough for Blast too")
	t.check(Progress.owned == ([&"Zap"] as Array[StringName]), "buy records the node it was given")
	Progress.unlocked = 9
	t.check(Progress.keys() == 7, "keys count only the levels there are: 9 from 3 cleared, less Zap's 2")
	# A key upgrade of two copies (the Valve): the first costs its key and no coins, the second coins and no key.
	Progress.reset()
	Progress.level_count = 3
	Progress.unlocked = 2
	var valve := Progress.upgrade(&"valve")
	Progress.coins = 1000
	t.check(Progress.cost(valve) == 0 and Progress.buy(valve, &"Valve") and Progress.coins == 1000 and Progress.keys() == 0,
			"the Valve's first copy costs level 1's key and no coins")
	t.check(Progress.cost(valve) == 600 and valve.key_cost(1) == 0 and Progress.buy(valve, &"Valve2") and Progress.coins == 400
			and Progress.keys() == 0 and Progress.maxed(valve), "its second costs 600 coins and no key")
	t.check(Progress.undo(valve, &"Valve2") and Progress.coins == 1000 and Progress.keys() == 0, "undoing the second gives back its 600 coins")
	t.check(Progress.undo(valve, &"Valve") and Progress.coins == 1000 and Progress.keys() == 1 and Progress.owned.is_empty(),
			"and undoing the first gives back the key and no coins")
	# Level 2's other option, the Black Hole, of three copies: a key, then 600 and 1,500 coins.
	var hole := Progress.upgrade(&"black_hole")
	Progress.coins = 2100
	t.check(Progress.cost(hole) == 0 and Progress.buy(hole, &"BlackHole") and Progress.coins == 2100 and Progress.keys() == 0
			and not Progress.can_buy(valve), "the Black Hole's first copy takes the key, so the Valve waits for another")
	t.check(Progress.buy(hole, &"BlackHole2") and Progress.cost(hole) == 1500 and Progress.buy(hole, &"BlackHole3") and Progress.coins == 0
			and Progress.maxed(hole), "its second costs 600 coins and its third 1,500")
	t.check(Progress.undo(hole, &"BlackHole3") and Progress.coins == 1500 and Progress.rank(hole) == 2, "undoing the third gives back 1,500")
	Progress.reset()


func _undo(t: Node) -> void:
	Progress.reset()
	Progress.level_count = 3
	Progress.unlocked = 3
	var u := Progress.upgrade(&"paddle_size")
	var zap := Progress.upgrade(&"zap")
	var heard := []
	var on_rank := func(x: Upgrade) -> void: heard.append(x)
	Progress.rank_changed.connect(on_rank)
	t.check(not Progress.undo(u) and heard.is_empty(), "undo refuses with no copy owned")
	Progress.coins = u.cost(0) + u.cost(1)
	Progress.buy(u, &"PaddleSize")
	Progress.buy(u, &"PaddleSize2")
	Progress.buy(zap, &"Zap")
	heard.clear()
	t.check(not Progress.undo(u, &"Nope") and Progress.rank(u) == 2 and heard.is_empty(), "undo refuses a node that is not owned")
	t.check(Progress.undo(u, &"PaddleSize") and Progress.rank(u) == 1 and Progress.coins == u.cost(1) and heard == [u],
			"undo gives back what the last copy cost (%d), whichever node it names" % u.cost(1))
	t.check(Progress.owned == ([&"PaddleSize2", &"Zap"] as Array[StringName]) and _saved().get("owned") == ["PaddleSize2", "Zap"], "and forgets the node, and saves")
	t.check(Progress.undo(u) and not Progress.ranks.has(u.id) and Progress.coins == u.cost(0) + u.cost(1), "the last copy undone leaves no rank and every coin back")
	t.check(Progress.keys() == 2 and Progress.undo(zap, &"Zap") and Progress.keys() == 4 and Progress.coins == u.cost(0) + u.cost(1),
			"undoing Zap gives back its 2 keys and no coins")
	t.check(Progress.owned == ([&"PaddleSize2"] as Array[StringName]), "an undo with no node leaves owned alone")
	Progress.rank_changed.disconnect(on_rank)
	Progress.reset()


func _finish_round(t: Node) -> void:
	Progress.reset()
	Progress.level_count = 3
	var unlocked := []
	var on_unlock := func(l: int) -> void: unlocked.append(l)
	Progress.level_unlocked.connect(on_unlock)
	Progress.finish_round(1, 7, false)
	t.check(Progress.coins == 7 and Progress.unlocked == 1 and unlocked.is_empty(), "a failed round pays and unlocks nothing")
	t.check(_saved().get("coins") == 7.0, "finish_round saves")
	Progress.finish_round(1, 10, true)
	t.check(Progress.coins == 17 and Progress.unlocked == 2 and unlocked == [2], "clearing level 1 unlocks level 2")
	Progress.finish_round(1, 10, true)
	t.check(Progress.coins == 27 and Progress.unlocked == 2 and unlocked == [2], "clearing it again pays again and unlocks nothing")
	Progress.finish_round(2, 0, true)
	t.check(Progress.is_unlocked(3) and not Progress.is_unlocked(4), "is_unlocked follows unlocked")
	t.check(Progress.is_cleared(2) and not Progress.is_cleared(3), "the last level is open and not cleared yet")
	Progress.finish_round(3, 5, true)
	t.check(Progress.is_cleared(3) and unlocked == [2, 3] and Progress.coins == 32, "clearing the last level is recorded, and announces no level")
	t.check(_saved().get("unlocked") == 4.0, "the win is saved: unlocked is one past the last level")
	Progress.use(Progress.path)
	t.check(Progress.is_cleared(3), "and it comes back from the file")
	Progress.level_unlocked.disconnect(on_unlock)


func _round_trip(t: Node) -> void:
	Progress.reset()
	Progress.coins = 142
	Progress.ranks[&"zap"] = 1
	Progress.ranks[&"shockwave"] = 1
	Progress.owned.assign([&"Zap", &"Shockwave"])
	Progress.unlocked = 2
	Progress.layouts[1] = [{"kind": "bumper", "x": 512.0, "y": 256.0, "rot": 0.0}, {"kind": "splitter", "col": 30, "row": 3}]
	Progress.layouts[3] = []
	Progress.save()
	var want := [Progress.coins, Progress.ranks.duplicate(), Progress.unlocked, _json(Progress.layouts), Progress.owned.duplicate()]
	Progress.use(Progress.path)
	t.check(Progress.coins == want[0] and Progress.ranks == want[1] and Progress.unlocked == want[2], "coins, ranks and the highest level come back from the file")
	t.check(Progress.owned == want[4], "the owned nodes come back from the file: %s" % [Progress.owned])
	t.check(Progress.layouts.keys() == [1, 3] and _json(Progress.layouts) == want[3], "the layouts come back by level number")
	t.check(Progress.layouts[1][1]["col"] == 30.0, "a layout comes back as JSON gave it")
	var file := _saved()
	t.check(file.get("version") == Progress.VERSION and file.get("layouts", {}).has("1"), "the file has its version and string level keys")
	Progress.reset()
	t.check(Progress.coins == 0 and Progress.ranks.is_empty() and Progress.owned.is_empty() and Progress.layouts.is_empty(), "reset forgets everything in memory")


func _bad_saves(t: Node) -> void:
	var path: String = Progress.path
	var bad := path + ".bad"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bad))
	_write(path, JSON.stringify({"version": 2, "coins": 50, "ranks": {"zap": 9, "gone": 2, "booster": "x"},
			"owned": ["Zap", 3], "unlocked": 2, "layouts": {"2": [{"kind": "zap"}], "x": [], "4": "no"}, "future": true}))
	Progress.use(path)
	t.check(Progress.coins == 50 and Progress.unlocked == 2, "a save with an unknown field keeps coins and level")
	t.check(Progress.ranks == ({&"zap": 1} as Dictionary[StringName, int]), "a rank above the top is lowered, and unknown ids and bad ranks are dropped")
	t.check(Progress.owned == ([&"Zap"] as Array[StringName]), "a node name that is not a string is dropped")
	t.check(Progress.layouts.keys() == [2], "only well-formed layouts are kept")
	t.check(not FileAccess.file_exists(bad), "a readable save is not set aside")

	# Version 1 had ranks and no node names: its ranks are refunded at today's prices, keys refund nothing.
	var ps := Progress.upgrade(&"paddle_size")
	var refund := ps.cost(0) + ps.cost(1) + ps.cost(2)
	for version: Variant in [1, null]:
		var v1 := {"coins": 50, "ranks": {"paddle_size": 3, "zap": 1}, "unlocked": 3, "layouts": {"1": []}}
		if version:
			v1.version = version
		_write(path, JSON.stringify(v1))
		Progress.use(path)
		t.check(Progress.ranks.is_empty() and Progress.owned.is_empty() and Progress.coins == 50 + refund,
				"a version %s save's ranks are dropped and refunded: %d coins, not %d" % [version, 50 + refund, Progress.coins])
		t.check(Progress.unlocked == 3 and Progress.layouts.keys() == [1] and Progress.keys() == 4, "and it keeps the levels, the layouts and so the keys: 1 + 3 for levels 1 and 2 (%d)" % Progress.keys())

	# Version 3 removed Wall Segment, Growth, Growth Reach, Growth Pulses and Overgrowth. A version 2 save's copies of
	# them are refunded at the prices they had (40 + 400, 100, 300 + 3000, 1000), their nodes are dropped,
	# Overgrowth's key comes back, and its layouts' Wall Segments and Growth areas are skipped on load.
	_write(path, JSON.stringify({"version": 2, "coins": 50, "unlocked": 4,
			"ranks": {"wall_segment": 2, "growth": 1, "growth_reach": 2, "pulse_rate": 1, "overgrowth": 1, "zap": 1},
			"owned": ["PaddleSpeed", "WallSegment", "WallSegment2", "Growth", "GrowthReach", "GrowthReach2", "GrowthPulses", "Overgrowth", "Zap"],
			"layouts": {"1": [{"kind": "wall_segment", "x": 300.0, "y": 200.0, "rot": 30.0}, {"kind": "growth", "col": 40, "row": 3},
				{"kind": "bumper", "x": 500.0, "y": 300.0, "rot": 0.0}]}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 4840, "a version 2 save's copies of the removed upgrades are refunded: %d coins, not %d" % [50 + 4840, Progress.coins])
	t.check(Progress.owned == ([&"PaddleSpeed", &"Zap"] as Array[StringName]) and Progress.ranks == ({&"zap": 1} as Dictionary[StringName, int]),
			"and their nodes and ranks are dropped (%s, %s)" % [Progress.owned, Progress.ranks])
	t.check(Progress.keys() == 7, "and Overgrowth's key is free again: 3 levels cleared (9), Zap owned (2), 7 keys (%d)" % Progress.keys())
	t.check(Progress.layout(1).items.map(func(i: Layout.Item) -> StringName: return i.kind.id) == [&"bumper"],
			"a saved layout's Wall Segment and Growth area are skipped on load, the rest kept")
	Progress.save()
	Progress.use(path)
	t.check(Progress.coins == 50 + 4840, "a version 3 file refunds nothing again")

	# A web node renamed or removed since the save was written: its name is dropped and its copy refunded at today's
	# price (the third Paddle Size), and a key node's keys come back (Zap's 2: levels 1 and 2 paid 1 + 3).
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 3, "ranks": {"paddle_size": 3, "zap": 1},
			"owned": ["PaddleSize", "PaddleSize2", "PaddleSizeOld", "ZapOld"]}))
	Progress.use(path)
	t.check(Progress.owned == ([&"PaddleSize", &"PaddleSize2"] as Array[StringName]) and Progress.ranks == ({&"paddle_size": 2} as Dictionary[StringName, int]),
			"a node no longer in the web is dropped with its copy (%s, %s)" % [Progress.owned, Progress.ranks])
	t.check(Progress.coins == 50 + ps.cost(2) and Progress.keys() == 4,
			"and refunded: %d coins and 4 keys, not %d and %d" % [50 + ps.cost(2), Progress.coins, Progress.keys()])

	_write(path, JSON.stringify({"version": 1, "coins": "lots", "unlocked": 3}))
	Progress.use(path)
	t.check(Progress.coins == 0 and Progress.unlocked == 3, "a field of the wrong type is skipped, the rest kept")

	for text in ["{ not json", JSON.stringify({"version": Progress.VERSION + 1, "coins": 9}), "[1, 2]"]:
		_write(path, text)
		Progress.use(path)
		t.check(Progress.coins == 0 and Progress.unlocked == 1 and FileAccess.file_exists(bad) and not FileAccess.file_exists(path),
				"an unreadable save (%s) is set aside as .bad and the game starts fresh" % text)
		t.check(FileAccess.get_file_as_string(bad) == text, "the set-aside file is the original")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(bad))


func _settings(t: Node) -> void:
	var path: String = Settings.path
	t.check(Settings.crt and not Settings.reduce_flashing and Settings.music_volume == 0.5 and Settings.sound_volume == 0.5, "the settings start at their defaults")
	t.check(_bus(Settings.BUS_MUSIC, 0.5) and _bus(Settings.BUS_SOUND, 0.5), "use() sets both bus volumes")
	var count := [0]
	var on_changed := func() -> void: count[0] += 1
	Settings.changed.connect(on_changed)
	Settings.crt = false
	Settings.reduce_flashing = true
	Settings.music_volume = 0.25
	Settings.sound_volume = 2.0
	t.check(count[0] == 4, "every change emits changed")
	t.check(_bus(Settings.BUS_MUSIC, 0.25) and _bus(Settings.BUS_SOUND, 1.0), "a volume change reaches its bus, clamped to 1")
	t.check(FileAccess.file_exists(path) and not FileAccess.file_exists(Progress.path), "the settings have their own file")
	Settings.music_volume = 0.0
	t.check(_bus(Settings.BUS_MUSIC, 0.0), "volume 0 silences the bus")
	Settings.music_volume = 0.25
	Settings.use(path)
	t.check(count[0] == 7, "use() emits changed once")
	t.check(not Settings.crt and Settings.reduce_flashing and Settings.music_volume == 0.25 and Settings.sound_volume == 1.0, "the four settings come back from the file")
	Settings.changed.disconnect(on_changed)
	t.check(Settings.mute_unfocused and not AudioServer.is_bus_mute(0), "mute in background is on by default, and Master plays while focused")
	Settings.focused = false
	t.check(AudioServer.is_bus_mute(0), "losing the focus mutes Master")
	Settings.mute_unfocused = false
	t.check(not AudioServer.is_bus_mute(0), "turning the setting off unmutes it")
	Settings.mute_unfocused = true
	Settings.focused = true
	t.check(not AudioServer.is_bus_mute(0), "the focus coming back unmutes it")

	_write(path, "[settings]\ncrt=\"yes\"\nmusic_volume=0.1\nfuture=3\n")
	Settings.use(path)
	t.check(Settings.crt and Settings.music_volume == 0.1 and Settings.sound_volume == 0.5, "a bad or missing key keeps its default")
	t.check(_bus(Settings.BUS_MUSIC, 0.1), "use() sets the bus from the loaded volume")
	_write(path, "not a [config")
	Settings.use(path)
	t.check(Settings.crt and Settings.music_volume == 0.5, "an unreadable settings file gives the defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Settings.use(path)


func _bus(bus: StringName, volume: float) -> bool:
	return is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus)), volume)


## One line per round: a round left counts and pays nothing, the round number counts per level over the whole file,
## and `bought` is what the line before did not own, read back from the file in a new session.
func _play_log(t: Node) -> void:
	var was := PlayLog.path
	PlayLog.path = Progress.path.get_base_dir().path_join("test_playlog.jsonl")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PlayLog.path))
	var r := Round.new(Levels.read(1).board, null, Progress.snapshot(), 7)
	r.coins = 30
	Progress.owned.assign([&"PaddleSpeed"])
	PlayLog.add(1, r)
	r.over = true
	r.reason = Round.End.LINE
	Progress.owned.append(&"PaddleSize")
	PlayLog.add(1, r)
	PlayLog._read_from = ""  # a new session: the counts come from the file
	r.tally.cleared = true
	PlayLog.add(1, r, true)
	PlayLog.add(2, r)
	var lines: Array = Array(FileAccess.get_file_as_string(PlayLog.path).split("\n", false)).map(JSON.parse_string)
	var got := lines.map(func(l: Dictionary) -> Array: return [l.level, l.round, l.outcome, l.coins, l.first_clear, l.bought])
	t.check(got == [[1.0, 1.0, "left", 0.0, false, ["PaddleSpeed"]], [1.0, 2.0, "line crossed", 30.0, false, ["PaddleSize"]],
			[1.0, 3.0, "cleared", 30.0, true, []], [2.0, 1.0, "cleared", 30.0, false, []]], "the play log's lines: %s" % [got])
	PlayLog.path = was
	PlayLog._read_from = ""


func _saved() -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(Progress.path))
	return data if data is Dictionary else {}


## A value as it reads back from JSON: string keys, every number a float.
func _json(v: Variant) -> Variant:
	return JSON.parse_string(JSON.stringify(v))


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
