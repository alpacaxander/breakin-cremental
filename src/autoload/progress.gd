extends Node
## Autoload `Progress`: the one save slot, and the stats that come out of it.
##
## THE SAVE is one JSON file:
##     {
##       "version": 3,
##       "coins": 142,
##       "ranks": {"paddle_speed": 2, "combo": 1},
##       "owned": ["PaddleSpeed", "Combo"],
##       "unlocked": 2,
##       "hints": {"target": 1, "launch": 3}
##     }
##   version   VERSION of the build that wrote it. A later build reads an older file by upgrading it step by step.
##   ranks     upgrade id -> ranks owned. A missing id is rank 0. Each rank is a copy, bought on the upgrade's one
##             web node. An id with no file is dropped (and refunded if it is in GONE), and a rank above the
##             upgrade's max_rank is lowered to it and the copies above it refunded.
##   owned     the names of the web nodes owned (nodes of the hub's web.tscn), each from its first copy, as buy()
##             was told them. A name that is no node of the web is dropped, and with it every copy of an upgrade
##             whose node is no longer owned is refunded (see _load). Otherwise Progress only records them: whether
##             the web still hangs together is the hub's business.
##   unlocked  the highest level unlocked, counted from 1: one more than the highest level cleared. So once the
##             last level is cleared it is one past the last level. That is how the win is saved, and a level
##             added later is then already open.
##   hints    hint id -> times it has been shown (Hints). A missing id, or a file with no "hints", has seen none.
## Nothing about a round in progress is saved, nor are the keys: keys() counts them from `unlocked`, the levels' payouts and `ranks`.
## A missing file is a fresh save: 0 coins, no ranks, no nodes, level 1 unlocked. A version 1 file
## (or one with no version) had ranks and no node names: its ranks are dropped and refunded (see _load). Whatever
## version it is, a web node or upgrade renamed or removed since the file was written is dropped and refunded (the
## refund rule in _load). A file that cannot be read, or whose version is newer than VERSION, is renamed to
## <path>.bad and the game starts fresh. An older file's "layouts" (from when items were placed) is ignored.
##
## It saves after every purchase (buy) and undo (undo), and after every round (finish_round).
## Changing a field directly does not save.
##
## The number of levels is `level_count`, which a test may set, so unlocking can be checked before any level scene
## exists.

## The coin balance changed.
signal coins_changed(coins: int)
## An upgrade was bought or undone. rank(upgrade) is its new rank.
signal rank_changed(upgrade: Upgrade)
## A level was unlocked. `level` is the new highest level, and it exists: clearing the last level emits nothing.
signal level_unlocked(level: int)

const VERSION := 3
## Upgrades whose file was removed: id -> the coin price of each copy then, for the refund. Removing an upgrade's
## .tres means adding it here, or a save that owns it loses those coins. A key upgrade's first copy is 0: it
## refunds no coins, its keys come back by themselves. Version 3 removed these four and Overgrowth (a key upgrade).
## Ticket 080, the cut of the powers, added those from power_brick to multiply; ticket 081, the cut of the special
## bricks, those from booster to splitter_spread; ticket 082 (Catch, the Guide, the Rear Paddle, Combo Reach and
## Pierce) those after it; ticket 099 Proc Damage (and made explosion_damage, once Blast Damage, an upgrade again).
const GONE := {&"wall_segment": [40, 400], &"growth": [100, 450], &"growth_reach": [300, 3000], &"pulse_rate": [1000, 6000],
		&"power_efficiency": [6000, 24000], &"valve_cooldown": [3000, 9000], &"valve_size": [900, 2700],
		&"power_brick": [250, 500, 1000, 2000], &"zap": [0], &"zap_range": [3000, 12000], &"zap_damage": [4500, 18000],
		&"blast": [0], &"blast_size": [3000, 12000], &"shockwave": [7500],
		&"valve": [0, 3000], &"valve_duration": [3000, 9000], &"valve_kick": [3000, 9000], &"volley": [500],
		&"multiply": [6000], &"booster": [5, 250], &"booster_speed": [550, 1815], &"booster_shot": [12000],
		&"knockback_brick": [225, 900, 3600], &"knockback_distance": [700, 3500], &"knockback_freeze": [700, 2520],
		&"black_hole": [0, 3000, 7500], &"black_hole_speed": [3000, 9000], &"wormhole": [4000, 12000, 36000],
		&"tough_brick": [3000, 7500, 18750], &"gold_brick": [4000, 10000, 25000], &"cannon": [6000],
		&"cannon_pierce": [7500, 22500], &"splitter": [250, 450, 810, 1458, 2624], &"splitter_health": [550, 1815],
		&"splitter_spread": [4000, 10000, 25000], &"catch": [4500], &"guide": [250, 550, 1210, 2662],
		&"guide_bounces": [400], &"rear_paddle": [450, 1530], &"combo_reach": [300, 1500, 7500],
		&"pierce": [4000, 10000, 25000], &"proc_damage": [2000, 8000, 32000, 128000]}
const BALANCE := "res://data/balance.tres"
const UPGRADES := "res://data/upgrades"

## Where the save is. Change it with use(), never directly.
var path := "user://save.json"
## The base numbers, loaded from BALANCE. Read-only: stat() and snapshot() are how to get a number.
var balance: Balance = load(BALANCE)
var coins := 0:
	set(v):
		coins = v
		coins_changed.emit(coins)
## Upgrade id -> ranks owned. Read it with rank().
var ranks: Dictionary[StringName, int] = {}
## The names of the web nodes owned, in the order of their first copies, as buy() and undo() were told them.
var owned: Array[StringName] = []
## The highest level unlocked, counted from 1. It is level_count + 1 once the last level is cleared, so it is
## not always a level: ask is_unlocked and is_cleared, and clamp it before showing it as one.
var unlocked := 1
## Hint id -> times shown. Hints reads and writes it; reset() brings every hint back.
var hints: Dictionary[StringName, int] = {}
## How many levels there are: Levels.count(). A test may set it; use() puts it back.
var level_count := Levels.count()
## The keys each level's first clear pays, level 1 first: Levels.keys(). Read with level_count.
var level_keys: Array[int] = _level_keys()

## Upgrade id -> upgrade, in id order. Read once, on first use.
var _upgrades: Dictionary[StringName, Upgrade] = {}


func _ready() -> void:
	use(path)


## Switches to another save file: forgets everything in memory, then loads `new_path` (a missing file is a fresh
## save). Tests and the screenshot harness call this with a path inside the checkout before they do anything
## else, so the real save is never touched.
func use(new_path: String) -> void:
	path = new_path
	level_count = Levels.count()
	level_keys = _level_keys()
	reset()
	_load()


## Back to a fresh save in memory. Does not write the file.
func reset() -> void:
	ranks = {}
	owned = []
	unlocked = 1
	hints = {}
	coins = 0


## Writes the save to `path`.
func save() -> void:
	var data := {"version": VERSION, "coins": coins, "ranks": ranks, "owned": owned, "unlocked": unlocked, "hints": hints}
	# Written beside the save and then moved over it, so a crash mid-write never leaves half a save.
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("cannot write the save to %s: %s" % [tmp, error_string(FileAccess.get_open_error())])
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	DirAccess.rename_absolute(tmp, path)


## Every upgrade: each .tres in UPGRADES, sorted by id. The id is the file name (see Upgrade.id).
func upgrades() -> Array[Upgrade]:
	var out: Array[Upgrade] = []
	out.assign(_all().values())
	return out


## The upgrade with this id, or null.
func upgrade(id: StringName) -> Upgrade:
	return _all().get(id)


## Ranks owned of an upgrade.
func rank(u: Upgrade) -> int:
	return ranks.get(u.id, 0)


## True if every rank is owned.
func maxed(u: Upgrade) -> bool:
	return rank(u) >= u.max_rank


## The price of the next rank: u.cost(rank(u)). Meaningless once maxed.
func cost(u: Upgrade) -> int:
	return u.cost(rank(u))


## Keys in hand: what the levels cleared paid (level_keys), less the key price (Upgrade.keys) of each key upgrade
## whose first copy is owned.
## Below 0 only on a save that owns more key nodes than its clears pay for (Admin, or prices raised since).
func keys() -> int:
	var paid := 0
	for i in mini(unlocked - 1, level_count):
		paid += level_keys[i]
	for u: Upgrade in _all().values():
		paid -= u.keys * mini(rank(u), 1)
	return paid


## True once a level has been cleared, so the first key has been paid. Until then the game says nothing of keys:
## the hub hides the key counter and the key nodes.
func keys_unlocked() -> bool:
	return unlocked > 1


## True if the next rank exists and the keys (for a key upgrade's first copy) and the coins cover it. Whether the node is
## reachable in the web is the hub's business: the web scene holds the connections, and the hub only offers a
## node whose neighbour is owned.
func can_buy(u: Upgrade) -> bool:
	return not maxed(u) and keys() >= u.key_cost(rank(u)) and coins >= cost(u)


## Buys the next rank if can_buy: takes the coins (a key upgrade's first copy takes none: owning it spends its keys), raises
## the rank, records `node` in `owned` when given and not there yet, saves, and emits coins_changed and rank_changed.
## Returns false and changes nothing otherwise.
func buy(u: Upgrade, node := &"") -> bool:
	if not can_buy(u):
		return false
	var price := cost(u)
	ranks[u.id] = rank(u) + 1
	if node and node not in owned:
		owned.append(node)
	coins -= price
	save()
	rank_changed.emit(u)
	return true


## Undoes one copy: lowers the rank by one, gives back what that copy cost (u.cost of the new rank; nothing for a
## key upgrade's first copy, whose keys come back through keys()), forgets `node` when given and that was the last
## copy, saves, and emits coins_changed and rank_changed. Needs a copy owned, and `node` in `owned` when given; returns false and changes nothing
## otherwise. Whether the web still hangs together without the node is the hub's question, not this one's.
func undo(u: Upgrade, node := &"") -> bool:
	if rank(u) == 0 or (node and node not in owned):
		return false
	var r := rank(u) - 1
	if r > 0:
		ranks[u.id] = r
	else:
		ranks.erase(u.id)
		owned.erase(node)
	coins += u.cost(r)
	save()
	rank_changed.emit(u)
	return true


## The value of a stat: its base value from balance.tres plus, for every upgrade that changes it, its amount
## times the ranks owned. A percent amount is a share of the base value, so a 10% upgrade at rank 3 is
## base + base * 0.1 * 3. Stat names are Balance's "Stats" properties.
func stat(stat_name: StringName) -> float:
	var base := balance.base(stat_name)
	var value := base
	for u: Upgrade in _all().values():
		if u.stat == stat_name:
			value += rank(u) * (u.amount * base if u.percent else u.amount)
	return value


## Every number a round needs, with the upgrades applied: a copy of balance.tres in which each stat is stat().
## The level screen takes one when a round starts and passes it to Round.new. Changing the copy changes nothing else.
func snapshot() -> Balance:
	var b := balance.copy()
	for u: Upgrade in _all().values():  # only an upgrade moves a stat off its base
		b.put(u.stat, stat(u.stat))
	return b


## True if the level may be played.
func is_unlocked(level: int) -> bool:
	return level <= unlocked


## True if the level has been cleared at least once. For the last level, that is the game won.
func is_cleared(level: int) -> bool:
	return level < unlocked


## Called once when a round ends, however it ends: adds `earned` coins, and on a level's first clear raises
## `unlocked` to level + 1, emitting level_unlocked if that level exists (level < level_count). Then it saves.
func finish_round(level: int, earned: int, cleared: bool) -> void:
	coins += earned
	if cleared and level >= unlocked:
		unlocked = level + 1
		if level < level_count:
			level_unlocked.emit(unlocked)
	save()


static func _level_keys() -> Array[int]:
	var out: Array[int] = []
	for n in Levels.count():
		out.append(Levels.keys(n + 1))
	return out


func _all() -> Dictionary[StringName, Upgrade]:
	if _upgrades.is_empty():
		var files := Array(ResourceLoader.list_directory(UPGRADES))
		files.sort()  # the id is the file name, so this is id order
		for file: String in files:
			var u: Upgrade = load(UPGRADES.path_join(file)) as Upgrade if file.get_extension() == "tres" else null
			if u:
				_upgrades[u.id] = u
	return _upgrades


## Reads the file at `path` into the fresh state reset() left. Keeps every field it can read and skips the rest.
func _load() -> void:
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()  # not JSON.parse_string, which logs an error on a broken file
	var data: Variant = json.data if json.parse(FileAccess.get_file_as_string(path)) == OK else null
	var version: Variant = data.get("version") if data is Dictionary else null
	if not data is Dictionary or (_num(version) and version > VERSION):
		push_warning("%s cannot be read: it is kept as %s.bad and the game starts fresh" % [path, path])
		DirAccess.rename_absolute(path, path + ".bad")
		return
	if _num(data.get("coins")):
		coins = maxi(0, int(data.coins))
	if _num(data.get("unlocked")):
		unlocked = maxi(1, int(data.unlocked))
	# THE REFUND RULE, for a save that outlives a change to the web. Whatever was bought and no longer exists is
	# dropped, and what it cost goes back into the coins: through _refund, at today's prices, for an upgrade that
	# still has a file; at GONE's prices for one that does not. A key upgrade's first copy refunds no coins: once it
	# is dropped its keys come back by themselves (keys()). The version 1 step below refunds the same way.
	var saved_ranks: Variant = data.get("ranks")
	if saved_ranks is Dictionary:
		for id: Variant in saved_ranks:
			var r: Variant = saved_ranks[id]
			var u := upgrade(StringName(str(id)))
			if u and _num(r):
				ranks[u.id] = clampi(int(r), 0, u.max_rank)
				_refund(u, ranks[u.id], int(r))  # copies above a max_rank lowered since
			elif _num(r):
				for price: int in GONE.get(StringName(str(id)), []).slice(0, maxi(0, int(r))):
					coins += price
	# ponytail: a version 1 file (or one with no version) has ranks but no node names, so it cannot say which web
	# nodes are owned. Its ranks are dropped and refunded. The next format change adds its step here too.
	if not _num(version) or version < 2:
		for id: StringName in ranks:
			_refund(upgrade(id), 0, ranks[id])
		ranks = {}
	var saved_owned: Variant = data.get("owned")
	if saved_owned is Array and not saved_owned.is_empty():
		var web := web_nodes()
		var dropped := false
		for n: Variant in saved_owned:
			if n is String and StringName(n) in web:
				owned.append(StringName(n))
			else:
				dropped = true
		# A node renamed or removed in web.tscn was dropped above (the copies' own nodes, PaddleSize2 and on, before
		# 093 gave each upgrade one node). An upgrade whose node is no longer owned is refunded every copy.
		# ponytail: only when a name was dropped, since tests and the bot set ranks with no nodes; a player's ranks
		# always match their nodes (buy and undo keep them so). Square them always if a save ever drifts otherwise.
		if dropped:
			for u: Upgrade in _all().values():
				if rank(u) > 0 and not owned.any(func(n: StringName) -> bool: return web[n] == u.id):
					_refund(u, 0, rank(u))
					ranks.erase(u.id)
	var saved_hints: Variant = data.get("hints")
	if saved_hints is Dictionary:
		for id: Variant in saved_hints:
			if _num(saved_hints[id]):
				hints[StringName(str(id))] = int(saved_hints[id])


## Adds to the coins what copies `from` to `to` - 1 of `u` cost at today's prices (Upgrade.cost; a key upgrade's
## first copy costs none). The one refund path of _load.
func _refund(u: Upgrade, from: int, to: int) -> void:
	for r in range(from, to):
		coins += u.cost(r)


## The nodes owned, each once per copy of its upgrade owned: the purchases, as HubWeb.own takes them.
func copies() -> Array[StringName]:
	var web := web_nodes()
	var out: Array[StringName] = []
	for n in owned:
		for i in rank(upgrade(web[n])):
			out.append(n)
	return out


## Web node name -> the id of the upgrade it sells, for every node of the hub's web scene (HubWeb.SCENE),
## read from the packed scene without making it.
static func web_nodes() -> Dictionary[StringName, StringName]:
	var s := (load(HubWeb.SCENE) as PackedScene).get_state()
	var out: Dictionary[StringName, StringName] = {}
	for i in s.get_node_count():
		for p in s.get_node_property_count(i):
			if s.get_node_property_name(i, p) == &"upgrade":
				out[s.get_node_name(i)] = (s.get_node_property_value(i, p) as Upgrade).id
	return out


static func _num(v: Variant) -> bool:
	return v is float or v is int
