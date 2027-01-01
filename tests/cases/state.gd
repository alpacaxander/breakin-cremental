extends RefCounted
## The state lane: the upgrades, stats, buying, paying a round, the save file and the settings file.

const D := Upgrade.Category.DAMAGE
const H := Upgrade.Category.HITS
const P := Upgrade.Category.PROCS
const I := Upgrade.Category.INCOME
const C := Upgrade.Category.CONTROL
## The pacing's list (docs/design/upgrades.md): id -> [category, ranks, first cost, stat, amount, percent]. Every
## node's ranks and prices are first values, for 143 and the owner to tune.
const TABLE := {
	&"paddle_speed": [C, 10, 5, &"paddle_speed", 0.5, true],
	&"paddle_size": [C, 10, 30, &"paddle_size", 0.2, true],
	&"combo": [I, 1, 800, &"combo_rank", 1.0, false],
	&"combo_window": [I, 6, 1000, &"combo_rank", 1.0, false],
	&"multiball": [H, 6, 225, &"multiball", 1.0, false],
	&"guide": [C, 4, 400, &"guide", 250.0, false],
	&"guide_bounces": [C, 1, 1200, &"guide_bounces", 1.0, false],
	&"damage": [D, 50, 8, &"damage", 0.5, false],
	&"damage_percent": [D, 50, 3500, &"damage_percent", 0.25, false],
	&"bounty": [I, 5, 700, &"brick_coins", 1.0, false],
	&"arena_size": [I, 4, 20000, &"arena_rows", 4.0, false],
	&"brick_density": [I, 4, 4000000, &"brick_density", 1.0, false],
	&"vault": [I, 1, 2000, &"vault", 0.04, false],
	&"crit": [D, 10, 2500, &"crit_chance", 0.05, false],
	&"crit_damage": [D, 40, 8000, &"crit_damage", 0.25, false],
	&"combo_damage": [D, 30, 44000, &"combo_damage", 0.1, false],
	&"explosion": [P, 4, 600000, &"explosion_chance", 0.03, false],
	&"explosion_size": [P, 2, 540000, &"explosion_reach", 32.0, false],
	&"explosion_damage": [P, 30, 140000, &"explosion_damage", 0.25, false],
	&"cluster": [P, 1, 1400000, &"explosive_grow", 1.0, false],
	&"payload": [P, 1, 12, &"explosive_grow", 1.0, false],
	&"chain_lightning": [P, 5, 2000, &"lightning_chance", 0.015, false],
	&"static": [P, 5, 1500, &"static_growth", 0.02, false],
	&"capacitor": [P, 4, 2500, &"static_cap", 0.1, false],
	&"lightning_damage": [P, 30, 1200, &"lightning_damage", 0.5, false],
	&"arcs": [P, 4, 3, &"arc_jumps", 2.0, false],
	&"frag": [P, 1, 2000, &"frag_charges", 1.0, false],
	&"magazine": [P, 4, 8000, &"frag_charges", 1.0, false],
	&"shards": [P, 3, 6, &"frag_shards", 2.0, false],
	&"frag_damage": [P, 30, 1500, &"frag_damage", 0.25, false],
	&"burn": [P, 1, 270000, &"burn", 1.0, false],
	&"kindling": [P, 5, 170000, &"burn_threshold", -1.0, false],
	&"burn_damage": [P, 30, 44000, &"burn_damage", 0.25, false],
	&"ball_speed": [H, 20, 4500, &"ball_speed", 0.1, true],
	&"return_lane": [C, 3, 900, &"return_lane", 1.0, false],
	&"boss_rush": [H, 5, 12000, &"boss_boost", 10.0, false],
	&"booster_chance": [H, 5, 10000, &"booster_chance", 0.01, false],
	&"booster_boost": [H, 5, 15000, &"booster_boost", 25.0, false],
	&"booster_charges": [H, 3, 12000, &"booster_charges", 1.0, false],
	&"one_way": [H, 3, 2600000, &"booster_one_way", 1.0, false],
	&"shove": [C, 4, 1700000, &"shove", 0.02, false],
	&"shield": [C, 3, 2500, &"shield", 1.0, false],
	&"splitter_chance": [H, 4, 25000, &"splitter_chance", 0.01, false],
	&"splitter_hits": [H, 4, 110000, &"splitter_hits", 1.0, false],
	&"splitter_split": [H, 1, 5, &"splitter_split", 1.0, false],
	&"boss_damage": [D, 40, 250, &"boss_damage", 0.25, false],
	&"boss_slow": [C, 5, 400, &"boss_slow", 0.1, false],
	&"execute": [D, 40, 8000, &"execute", 0.2, false],
	&"opener": [D, 40, 6000, &"opener", 0.25, false],
	&"deep_strike": [D, 40, 12000, &"deep_strike", 0.01, false],
	# 441's (439)
	&"rampage": [D, 40, 3000, &"rampage", 0.01, false],
	&"boss_rampage": [D, 30, 210000, &"boss_rampage", 10.0, false],
	&"overtime": [D, 30, 44000000, &"overtime", 0.02, false],
	&"bulwark": [D, 30, 40000, &"bulwark", 0.1, false],
	&"regen": [C, 10, 60, &"paddle_regen", 0.02, false],
	&"recovery": [C, 5, 100, &"paddle_regen_delay", -0.5, false],
	&"black_hole": [P, 1, 750000, &"black_hole", 1.0, false],
	&"hair_trigger": [P, 1, 1100000, &"black_hole_streak", -1.0, false],
	&"mass": [P, 1, 980000, &"black_hole_growth", 0.25, false],
	&"accretion": [P, 3, 8, &"black_hole_accretion", 0.03, false],
	&"rebirth": [P, 1, 10000000, &"black_hole_rebirth", 1.0, false],
	&"cannon": [P, 5, 40000, &"cannon", 1.0, false],
	&"cannon_pierce": [P, 3, 110000, &"cannon_pierce", 1.0, false],
	&"cannon_frag": [P, 1, 980000, &"cannon_frag", 1.0, false],
	# the stat tiers (292)
	&"booster_boost_2": [H, 5, 1100000, &"booster_boost", 100.0, false],
	&"boss_damage_2": [D, 30, 2100000, &"boss_damage", 1.0, false],  # Boss Damage III since 441
	&"boss_rush_2": [H, 5, 1100000, &"boss_boost", 40.0, false],
	&"boss_slow_2": [C, 5, 5000000, &"boss_slow", 0.5, false],
	&"bounty_2": [I, 5, 380000, &"brick_coins", 5.0, false],
	&"bounty_3": [I, 5, 5000000, &"brick_coins", 25.0, false],
	&"burn_damage_2": [P, 30, 2100000, &"burn_damage", 1.0, false],
	&"combo_damage_2": [D, 30, 2700000, &"combo_damage", 0.4, false],
	&"crit_damage_2": [D, 30, 980000, &"crit_damage", 1.0, false],
	&"damage_2": [D, 40, 86000, &"damage", 5.0, false],
	&"damage_3": [D, 40, 660000, &"damage", 20.0, false],
	&"damage_4": [D, 40, 3800000, &"damage", 80.0, false],
	&"damage_percent_2": [D, 40, 750000, &"damage_percent", 1.0, false],
	&"damage_percent_3": [D, 30, 5200000, &"damage_percent", 4.0, false],
	&"deep_strike_2": [D, 30, 6800000, &"deep_strike", 0.04, false],
	&"execute_2": [D, 30, 1400000, &"execute", 1.0, false],
	&"explosion_damage_2": [P, 30, 5200000, &"explosion_damage", 1.0, false],
	&"frag_damage_2": [P, 30, 210000, &"frag_damage", 1.0, false],
	&"lightning_damage_2": [P, 30, 2100000, &"lightning_damage", 2.0, false],
	&"opener_2": [D, 30, 2700000, &"opener", 1.0, false],
	&"paddle_size_2": [C, 10, 8000000, &"paddle_size", 1.0, true],
	&"paddle_size_3": [C, 10, 28000000, &"paddle_size", 4.0, true],
	&"paddle_speed_2": [C, 10, 110000, &"paddle_speed", 2.0, true],
	&"paddle_speed_3": [C, 10, 22000000, &"paddle_speed", 8.0, true],
	&"regen_2": [C, 10, 540000, &"paddle_regen", 0.1, false],
	&"arena_size_2": [I, 1, 10000000, &"arena_rows", 4.0, false],
	# 293's, neither tiers nor the Black hole's or the Cannon's
	&"overkill": [D, 4, 20, &"overkill", 0.25, false],
	&"midas": [I, 10, 10, &"coins_per_brick", 0.1, true],
	&"gilded": [I, 5, 30, &"gilded", 0.01, false],
	&"second_wind": [C, 3, 25, &"second_wind", 1.0, false],
	&"vault_rate": [I, 5, 20000, &"vault", 0.01, false],
	&"vault_size": [I, 3, 500000, &"vault_size", 1.0, false],
	&"vault_core": [I, 4, 540000, &"vault_gold", 1.0, false],
	&"long_field": [I, 5, 110000, &"long_field", 0.1, false],
	&"shield_recharge": [C, 5, 380000, &"shield_recharge", -1.0, false],
	&"shove_force": [C, 3, 2600000, &"shove_force", 1.0, false],
}
## The upgrades priced in gold (Upgrade.in_gold); every other in coins (or keys).
const GOLD := [&"arcs", &"payload", &"shards", &"splitter_split", &"accretion", &"overkill", &"midas", &"gilded", &"second_wind"]
## The key upgrades and their key prices, in 230's key order: the first copy for the keys and no coins, the rest for coins.
const KEYS := {&"chain_lightning": 1, &"arena_size": 1, &"splitter_chance": 1, &"damage_2": 1, &"explosion": 1, &"damage_3": 1,
		&"shove": 1, &"brick_density": 1, &"paddle_size_2": 1}
## The key upgrade the key checks buy.
const KEY := &"chain_lightning"


func run(t: Node) -> void:
	_upgrades(t)
	_stats(t)
	_buy(t)
	_keys(t)
	_undo(t)
	_gold(t)
	_finish_round(t)
	_round_trip(t)
	_bad_saves(t)
	_play_log(t)
	_metrics(t)
	_settings(t)


func _upgrades(t: Node) -> void:
	var all := Progress.upgrades()
	var ids := all.map(func(u: Upgrade) -> StringName: return u.id)
	var sorted := TABLE.keys()
	sorted.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	t.check(ids == sorted, "there are the web's %d upgrades, sorted by id: %s" % [TABLE.size(), ids])
	var purchases := 0
	for u in all:
		var row: Array = TABLE.get(u.id, [])
		if row.is_empty():
			continue
		purchases += u.max_rank
		t.check(u.title != "" and u.text != "", "%s has a title and a text" % u.id)
		t.check([u.category, u.max_rank, u.first_cost, u.stat] == row.slice(0, 4), "%s has the category, ranks, first cost and stat of the table" % u.id)
		t.check(u.in_gold == (u.id in GOLD), "%s is priced in %s" % [u.id, "gold" if u.id in GOLD else "coins"])
		t.check(is_equal_approx(u.amount, row[4]) and u.percent == row[5], "%s adds %s%s per rank" % [u.id, row[4], " of the base" if row[5] else ""])
		t.check(u.cost(0) == (0 if u.keys else u.first_cost) and u.cost(1) == (u.first_cost if u.keys else roundi(u.first_cost * u.growth)),
				"%s's first rank costs its first cost (a key node's, its keys: its second the first cost), and the ladder goes on from it" % u.id)
		t.check(u.keys == KEYS.get(u.id, 0), "%s costs %d keys" % [u.id, KEYS.get(u.id, 0)])
		t.check(Progress.upgrade(u.id) == u, "Progress.upgrade finds %s" % u.id)
	t.check(purchases == 1391, "the upgrades hold 1391 purchases, not %d" % purchases)
	t.check(Progress.upgrade(&"nope") == null, "an unknown id is no upgrade")


func _stats(t: Node) -> void:
	var base := Progress.balance
	t.check(Progress.stat(&"paddle_size") == base.paddle_size and Progress.stat(&"multiball") == 0.0, "a fresh save has base stats")
	Progress.ranks[&"paddle_size"] = 1
	Progress.ranks[&"combo"] = 1
	Progress.ranks[&"combo_window"] = 1
	t.check(is_equal_approx(Progress.stat(&"paddle_size"), base.paddle_size * 1.2), "Paddle Size rank 1 is 120% of the base")
	t.check(Progress.stat(&"combo_rank") == base.combo_rank + 2.0, "Combo and Combo Window both raise combo_rank")
	Progress.ranks[&"chain_lightning"] = 2
	t.check(is_equal_approx(Progress.stat(&"lightning_chance"), base.lightning_chance + 0.075), "Chain Lightning's first copy adds 6%, its second 1.5% (first_amount)")
	var s := Progress.snapshot()
	t.check(is_equal_approx(s.paddle_size, base.paddle_size * 1.2) and s.combo_rank == base.combo_rank + 2.0, "the snapshot carries the upgraded stats")
	t.check(is_equal_approx(s.paddle_speed, base.paddle_speed) and s.ball_size == base.ball_size, "what no rank changes stays at its base")
	t.check(base.paddle_size == (load(Progress.BALANCE) as Balance).paddle_size, "a snapshot leaves balance.tres alone")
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
	t.check(Progress.rank(u) == 2 and Progress.coins == 165, "the second copy takes 30, and 165 coins are short of the third's 180")
	Progress.ranks[u.id] = u.max_rank
	Progress.coins = 1 << 40
	heard.clear()
	t.check(not Progress.buy(u) and Progress.rank(u) == u.max_rank and heard.is_empty(), "buy refuses at the top rank, whatever the coins")
	Progress.coins_changed.disconnect(on_coins)
	Progress.rank_changed.disconnect(on_rank)


func _keys(t: Node) -> void:
	Progress.reset()
	Progress.level_count = 3
	var key := Progress.upgrade(KEY)
	Progress.coins = 99999
	t.check(Progress.keys() == 0 and not Progress.can_buy(key) and not Progress.buy(key), "with no level cleared there is no key, and coins can't buy a key node")
	t.check(Progress.level_keys.size() == Levels.count() and Progress.level_keys.all(func(k: int) -> bool: return k == 1), "every level's first clear pays 1 key (%s)" % [Progress.level_keys])
	Progress.finish_round(1, 0, true)
	t.check(Progress.keys() == 1 and Progress.can_buy(key), "level 1's first clear pays one key, enough for a key node")
	Progress.finish_round(1, 0, true)
	t.check(Progress.keys() == 1, "clearing it again pays no second key")
	t.check(Progress.buy(key) and Progress.rank(key) == 1 and Progress.coins == 99999, "the key node's first copy costs 1 key and no coins")
	t.check(Progress.keys() == 0 and not Progress.can_buy(Progress.upgrade(&"explosion")), "no key is left for a second key node")
	t.check(Progress.copies() == ([&"ChainLightning"] as Array[StringName]), "the copy is on the upgrade's node")
	t.check(Progress.buy(key) and Progress.keys() == 0 and Progress.coins == 99999 - key.cost(1) and key.cost(1) == key.first_cost,
			"its second copy costs coins, its first cost, and no key")
	Progress.finish_round(2, 0, true)
	t.check(Progress.keys() == 1, "level 2's first clear pays one more")
	Progress.unlocked = 9
	t.check(Progress.keys() == 2, "keys count only the levels there are: 3 from 3 cleared, less the key node's 1, whatever its copies")
	Progress.reset()


func _undo(t: Node) -> void:
	Progress.reset()
	Progress.level_count = 3
	Progress.unlocked = 3
	var u := Progress.upgrade(&"paddle_size")
	var hole := Progress.upgrade(KEY)
	var heard := []
	var on_rank := func(x: Upgrade) -> void: heard.append(x)
	Progress.rank_changed.connect(on_rank)
	t.check(not Progress.undo(u) and heard.is_empty(), "undo refuses with no copy owned")
	Progress.coins = u.cost(0) + u.cost(1)
	Progress.buy(u)
	Progress.buy(u)
	Progress.buy(hole)
	heard.clear()
	t.check(Progress.undo(u) and Progress.rank(u) == 1 and Progress.coins == u.cost(1) and heard == [u],
			"undo gives back what the last copy cost (%d)" % u.cost(1))
	t.check(Progress.owned_count() == 2 and _saved().get("ranks") == {"paddle_size": 1.0, "chain_lightning": 1.0} and not _saved().has("owned"),
			"and keeps the node while a copy is left, and saves the ranks and no list of nodes")
	t.check(Progress.undo(hole) and Progress.copies() == ([&"PaddleSize"] as Array[StringName]), "the node goes with its last copy")
	t.check(Progress.keys() == 2 and Progress.coins == u.cost(1), "undoing the key node gives back its keys and no coins")
	t.check(Progress.undo(u) and not Progress.ranks.has(u.id) and Progress.coins == u.cost(0) + u.cost(1), "the last copy undone leaves no rank and every coin back")
	Progress.rank_changed.disconnect(on_rank)
	Progress.reset()


## The gold upgrades are priced in gold (ticket 119; 142; 192: in_gold, not a category): Arcs costs 3, 5, 7 and 10 gold, and no coins.
func _gold(t: Node) -> void:
	Progress.reset()
	var u := Progress.upgrade(&"arcs")
	Progress.coins = 99999
	Progress.gold = 2
	t.check(u.in_gold and not Progress.can_buy(u) and not Progress.buy(u) and Progress.rank(u) == 0, "coins can't buy Arcs, nor 2 gold")
	Progress.gold = 8
	t.check(Progress.buy(u) and Progress.gold == 5 and Progress.coins == 99999, "its first copy takes 3 gold and no coins")
	t.check(_saved().get("gold") == 5.0, "and the save holds the gold left")
	t.check(Progress.buy(u) and Progress.gold == 0 and not Progress.can_buy(u), "its second takes 5, and 0 gold buys no third")
	t.check(Progress.undo(u) and Progress.gold == 5 and Progress.rank(u) == 1 and Progress.coins == 99999, "undo gives the 5 gold back, and no coins")
	t.check(Progress.undo(u) and Progress.gold == 8 and Progress.rank(u) == 0, "and undoing the first gives back its 3")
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
	Progress.finish_round(3, 0, false, 2)
	Progress.finish_round(3, 0, false, 1)
	t.check(Progress.gold == 3 and _saved().get("gold") == 3.0, "a round adds the gold it paid to the balance, and saves it")
	t.check(_saved().get("unlocked") == 4.0, "the win is saved: unlocked is one past the last level")
	Progress.use(Progress.path)
	t.check(Progress.is_cleared(3), "and it comes back from the file")
	Progress.level_unlocked.disconnect(on_unlock)


func _round_trip(t: Node) -> void:
	Progress.reset()
	Progress.coins = 142
	Progress.gold = 9
	Progress.ranks[&"multiball"] = 1
	Progress.ranks[&"crit"] = 1
	Progress.unlocked = 2
	Progress.save()
	var want := [Progress.coins, Progress.ranks.duplicate(), Progress.unlocked, Progress.gold]
	Progress.use(Progress.path)
	t.check(Progress.coins == want[0] and Progress.ranks == want[1] and Progress.unlocked == want[2] and Progress.gold == want[3], "coins, gold, ranks and the highest level come back from the file")
	var copies := Progress.copies()
	t.check(copies.size() == 2 and &"Multiball" in copies and &"Crit" in copies, "and so do the nodes owned, from the ranks: %s" % [copies])
	var file := _saved()
	t.check(file.get("version") == Progress.VERSION and not file.has("layouts") and not file.has("owned"),
			"the file has its version, no layouts (nothing is placed) and no list of nodes (the ranks say it)")
	Progress.reset()
	t.check(Progress.coins == 0 and Progress.gold == 0 and Progress.ranks.is_empty(), "reset forgets everything in memory")


func _bad_saves(t: Node) -> void:
	var path: String = Progress.path
	var bad := path + ".bad"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bad))
	_write(path, JSON.stringify({"version": 2, "coins": 50, "ranks": {"combo": 9, "gone": 2, "booster": "x"},
			"owned": ["Combo", 3], "unlocked": 2, "layouts": {"2": [{"kind": "bumper"}], "x": [], "4": "no"}, "future": true}))
	Progress.use(path)
	var extra: int = range(1, 9).reduce(func(sum: int, r: int) -> int: return sum + Progress.upgrade(&"combo").cost(r), 0)
	t.check(Progress.coins == 50 + extra and Progress.unlocked == 2, "a save with an unknown field keeps coins and level, and the copies above the top are refunded")
	t.check(Progress.gold == 0, "a save from before gold (118) loads with none")
	t.check(Progress.ranks == ({&"combo": 1} as Dictionary[StringName, int]), "a rank above the top is lowered, and unknown ids and bad ranks are dropped")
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
		t.check(Progress.ranks.is_empty() and Progress.coins == 50 + refund,
				"a version %s save's ranks are dropped and refunded: %d coins, not %d" % [version, 50 + refund, Progress.coins])
		t.check(Progress.unlocked == 3 and Progress.keys() == 2, "and it keeps the levels and so the keys: 1 + 1 for levels 1 and 2 (%d)" % Progress.keys())

	# Version 3 removed Wall Segment, Growth, Growth Reach, Growth Pulses and Overgrowth. A version 2 save's copies of
	# them are refunded at the prices they had (40 + 400, 100, 300 + 3000, 1000), their nodes are dropped,
	# and Overgrowth's key comes back. Its layouts load as nothing: saved layouts went with Setup (ticket 031).
	_write(path, JSON.stringify({"version": 2, "coins": 50, "unlocked": 4,
			"ranks": {"wall_segment": 2, "growth": 1, "growth_reach": 2, "pulse_rate": 1, "overgrowth": 1, "multiball": 1},
			"owned": ["PaddleSpeed", "WallSegment", "WallSegment2", "Growth", "GrowthReach", "GrowthReach2", "GrowthPulses", "Overgrowth", "Multiball"],
			"layouts": {"1": [{"kind": "wall_segment", "x": 300.0, "y": 200.0, "rot": 30.0}, {"kind": "growth", "col": 40, "row": 3},
				{"kind": "bumper", "x": 500.0, "y": 300.0, "rot": 0.0}]}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 4840, "a version 2 save's copies of the removed upgrades are refunded: %d coins, not %d" % [50 + 4840, Progress.coins])
	t.check(Progress.ranks == ({&"multiball": 1} as Dictionary[StringName, int]), "and their ranks are dropped (%s)" % [Progress.ranks])
	t.check(Progress.keys() == 3, "and Overgrowth's key is free again: 3 levels cleared, 3 keys (%d)" % Progress.keys())
	Progress.save()
	t.check(not _saved().has("layouts"), "an old save's layouts are dropped when it is written again")
	Progress.use(path)
	t.check(Progress.coins == 50 + 4840, "the file, saved again, refunds nothing again")

	# Version 4 priced Arena Size in gold: a version 3 save's copies of it, bought with coins, are dropped and
	# refunded in coins at the prices they had (1,000 + 5,000), and its gold is kept.
	_write(path, JSON.stringify({"version": 3, "coins": 50, "gold": 4, "ranks": {"arena_size": 2, "paddle_speed": 1}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 6000 and Progress.gold == 4 and Progress.ranks == ({&"paddle_speed": 1} as Dictionary[StringName, int]),
			"a version 3 save's Arena Size copies are dropped and refunded: %d coins and 4 gold, not %d and %d" % [50 + 6000, Progress.coins, Progress.gold])
	Progress.save()
	Progress.use(path)
	t.check(Progress.coins == 50 + 6000, "and saved again, it refunds nothing again")
	# Version 5 (142) priced Arena Size in coins again and Arcs in gold, and made Chain Lightning and Explosion key
	# nodes of one copy: a version 4 save's copies of them are dropped and refunded at the prices they had, Arena Size's
	# in gold (3 + 8), Arcs' (40,000), Chain Lightning's coin copies (1,000 + 3,200) and Explosion's (80 + 272) in coins.
	_write(path, JSON.stringify({"version": 4, "coins": 50, "gold": 1, "unlocked": 2,
			"ranks": {"arena_size": 2, "arcs": 1, "chain_lightning": 3, "explosion": 2, "paddle_speed": 1}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 44552 and Progress.gold == 1 + 11 and Progress.ranks == ({&"paddle_speed": 1} as Dictionary[StringName, int])
			and Progress.keys() == 1, "a version 4 save's moved upgrades are dropped and refunded: %d coins, 12 gold and its key, not %d, %d and %d"
			% [50 + 44552, Progress.coins, Progress.gold, Progress.keys()])

	# Ticket 441 cut Boss Damage III and IV: two of III (2,100,000 + 2,940,000) and one of IV (44,000,000) are
	# refunded; Boss Damage II's +100% (boss_damage_2) keeps its copies on III's node.
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 1,
			"ranks": {"boss_damage_3": 2, "boss_damage_4": 1, "boss_damage_2": 3, "paddle_speed": 1}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 49040000 and Progress.ranks == ({&"boss_damage_2": 3, &"paddle_speed": 1} as Dictionary[StringName, int]),
			"a save's Boss Damage III and IV are refunded, 49,040,000 coins, and its Boss Damage II copies kept (%d, %s)" % [Progress.coins, Progress.ranks])

	# Ticket 080 cut the powers: a save's copies of them are refunded at GONE's prices (two Power Bricks, 250 + 500;
	# a Valve's second copy, 3,000; a key copy, nothing), their nodes are dropped, and the keys come back.
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 3,
			"ranks": {"power_brick": 2, "zap": 1, "valve": 2, "paddle_speed": 1}, "owned": ["PowerBrick", "PowerBrick2", "Zap", "Valve", "Valve2", "PaddleSpeed"]}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 3750 and Progress.ranks == ({&"paddle_speed": 1} as Dictionary[StringName, int])
			and Progress.keys() == 2, "a save's cut powers are dropped and refunded: %d coins and 2 keys, not %d and %d" % [50 + 3750, Progress.coins, Progress.keys()])
	# Ticket 081 cut the special bricks the same way: two Splitters (250 + 450)
	# and a Black Hole Speed (3,000). Its Black Hole is an upgrade again (290).
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 3,
			"ranks": {"splitter": 2, "black_hole_speed": 1}, "owned": ["Splitter", "Splitter2", "BlackHoleSpeed"]}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 3700 and Progress.ranks.is_empty() and Progress.keys() == 2,
			"a save's cut special bricks are dropped and refunded: %d coins and 2 keys, not %d and %d" % [50 + 3700, Progress.coins, Progress.keys()])
	# Ticket 082 cut Catch, the Rear Paddle, Combo Reach and Pierce (and the Guide, back since 152): a Rear Paddle
	# (450), a Combo Reach (300), a Pierce (4,000) and Catch (4,500).
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 1,
			"ranks": {"rear_paddle": 1, "combo_reach": 1, "pierce": 1, "catch": 1, "paddle_speed": 1},
			"owned": ["PaddleSpeed", "RearPaddle", "ComboReach", "Pierce", "Catch"]}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 9250 and Progress.ranks == ({&"paddle_speed": 1} as Dictionary[StringName, int]),
			"a save's cut skill tools are dropped and refunded: %d coins, not %d" % [50 + 9250, Progress.coins])
	# Ticket 111 cut Spare Ball: three copies (40 + 400 + 4,000).
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 1, "ranks": {"spare_ball": 3, "paddle_speed": 1}}))
	Progress.use(path)
	t.check(Progress.coins == 50 + 4440 and Progress.ranks == ({&"paddle_speed": 1} as Dictionary[StringName, int]),
			"a save's Spare Balls are dropped and refunded: %d coins, not %d" % [50 + 4440, Progress.coins])

	# A file's "owned" (before 108) is ignored: its old node names (PaddleSize2 was a copy's own node before 093) drop
	# nothing, and every copy and coin stays. An upgrade whose web node was removed (one made here, on no node) is
	# refunded every copy at today's prices.
	var orphan := Upgrade.new()
	orphan.id = &"orphan"
	orphan.first_cost = 100
	orphan.max_rank = 3
	Progress._all()[orphan.id] = orphan
	_write(path, JSON.stringify({"version": Progress.VERSION, "coins": 50, "unlocked": 3,
			"ranks": {"paddle_size": 3, "multiball": 1, "crit": 2, "orphan": 2}, "owned": ["PaddleSize", "PaddleSize2", "CritOld", "Orphan"]}))
	Progress.use(path)
	Progress._all().erase(orphan.id)
	t.check(Progress.ranks == ({&"paddle_size": 3, &"multiball": 1, &"crit": 2} as Dictionary[StringName, int]) and Progress.keys() == 2,
			"a file's node list is ignored: the ranks are the copies (%s)" % [Progress.ranks])
	t.check(Progress.coins == 50 + orphan.cost(0) + orphan.cost(1),
			"and an upgrade on no web node is dropped and refunded: %d coins, not %d" % [50 + orphan.cost(0) + orphan.cost(1), Progress.coins])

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
	var r := Round.new(Levels.read(1).board, Progress.snapshot(), 7)
	r.coins = 30
	HubWeb.own_named([&"PaddleSpeed"])
	PlayLog.add(1, r)
	r.over = true
	r.reason = Round.End.LINE
	HubWeb.own_named([&"PaddleSpeed", &"PaddleSpeed", &"PaddleSize"])  # a second copy counts as bought too
	PlayLog.add(1, r)
	PlayLog._read_from = ""  # a new session: the counts come from the file
	r.tally.cleared = true
	PlayLog.add(1, r, true)
	PlayLog.add(2, r)
	var lines: Array = Array(FileAccess.get_file_as_string(PlayLog.path).split("\n", false)).map(JSON.parse_string)
	var got := lines.map(func(l: Dictionary) -> Array: return [l.level, l.round, l.outcome, l.coins, l.first_clear, l.bought])
	t.check(got == [[1.0, 1.0, "left", 0.0, false, ["PaddleSpeed"]], [1.0, 2.0, "line crossed", 30.0, false, ["PaddleSpeed", "PaddleSize"]],
			[1.0, 3.0, "cleared", 30.0, true, []], [2.0, 1.0, "cleared", 30.0, false, []]], "the play log's lines: %s" % [got])
	PlayLog.path = was
	PlayLog._read_from = ""
	Progress.reset()


## Playtest metrics (src/debug/metrics.gd): a Metrics outside the scene run records nothing by itself; a session's
## lines read back in order, each with its session, a buy told from an undo and a round ended from one left; the
## next session is told apart.
func _metrics(t: Node) -> void:
	var file := Progress.path.get_base_dir().path_join("test_metrics.jsonl")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	var under := Node.new()  # as Main is under a harness's scene
	t.add_child(under)
	var ids := []
	for i in 2:
		var m: Node = load("res://src/debug/metrics.gd").new()
		m.path = file
		under.add_child(m)
		t.check(m.session == "", "metrics record nothing when Main is not the scene run")
		m.begin()
		ids.append(m.session)
		if i == 0:
			var u := Progress.upgrade(&"paddle_speed")
			Progress.coins = 200
			Progress.buy(u)
			Progress.undo(u)
			var r := Round.new(Levels.read(1).board, Progress.snapshot(), 7)
			m.watch(1, r)
			r.coins = 30
			r.over = true
			r.reason = Round.End.LINE
			r.ended.emit(r.reason)
			m.watch(1, Round.new(Levels.read(1).board, Progress.snapshot(), 8))
		m.free()  # closes the session: the round still going is left
	under.free()
	var lines: Array = Array(FileAccess.get_file_as_string(file).split("\n", false)).map(JSON.parse_string)
	lines = lines.filter(func(l: Dictionary) -> bool: return l.event != "hint")
	var got := lines.map(func(l: Dictionary) -> Array:
		return [l.session == ids[0], l.event, l.get("upgrade", ""), l.get("outcome", ""), l.get("coins", 0.0), l.get("phase", 0.0)])
	t.check(ids[0] != ids[1] and got == [[true, "start", "", "", 0.0, 0.0], [true, "buy", "paddle_speed", "", 195.0, 0.0],
			[true, "undo", "paddle_speed", "", 200.0, 0.0], [true, "round", "", "line crossed", 30.0, 1.0],
			[true, "round", "", "left", 0.0, 1.0], [true, "end", "", "", 0.0, 0.0],
			[false, "start", "", "", 200.0, 0.0], [false, "end", "", "", 0.0, 0.0]], "the metrics' lines: %s" % [got])
	Progress.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progress.path))  # the buy saved; _settings wants no save


func _saved() -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(Progress.path))
	return data if data is Dictionary else {}


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
