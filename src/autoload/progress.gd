extends Node
## Autoload `Progress`: the one save slot, and the stats that come out of it.
##
## THE SAVE is one JSON file:
##     {
##       "version": 5,
##       "coins": 142,
##       "gold": 3,
##       "ranks": {"paddle_speed": 2, "combo": 1},
##       "unlocked": 2,
##       "hints": {"target": 1, "launch": 3}
##     }
##   version   VERSION of the build that wrote it. A later build reads an older file by upgrading it step by step.
##   ranks     upgrade id -> ranks owned. A missing id is rank 0. Each rank is a copy, bought on the upgrade's one
##             web node, so the ranks also say which nodes are owned (copies()); whether the web still hangs
##             together is the hub's business. An id with no file is dropped (and refunded if it is in GONE), an
##             upgrade with no node in the web is dropped and refunded, and a rank above the upgrade's max_rank is
##             lowered to it and the copies above it refunded.
##   gold      the gold the Vaults' cores paid (Round, VAULTS), less what the gold upgrades (Upgrade.in_gold) took.
##             A file with none, as one from before 118, holds 0.
##   unlocked  the highest level unlocked, counted from 1: one more than the highest level cleared. So once the
##             last level is cleared it is one past the last level. That is how the win is saved, and a level
##             added later is then already open.
##   hints    hint id -> times it has been shown (Hints). A missing id, or a file with no "hints", has seen none.
## Nothing about a round in progress is saved, nor are the keys: keys() counts them from `unlocked`, the levels' payouts and `ranks`.
## A missing file is a fresh save: 0 coins, no ranks, level 1 unlocked. A version 1 file (or one with no version)
## had ranks and no node names: its ranks are dropped and refunded (see _load). A file older than a version that moved an
## upgrade to another resource (MOVED) has its copies of it dropped and refunded in the resource they cost. Whatever version it is, an upgrade
## removed since the file was written, or whose web node was, is dropped and refunded (the refund rule in _load). A
## file that cannot be read, or whose version is newer than VERSION, is renamed to <path>.bad and the game starts
## fresh. An older file's "layouts" (from when items were placed) and "owned" (the nodes owned, which the ranks
## have said since 093 gave each upgrade one node) are ignored.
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

const VERSION := 6
## Upgrades whose file was removed: id -> the coin price of each copy then, for the refund. Removing an upgrade's
## .tres means adding it here, or a save that owns it loses those coins. A key upgrade's first copy is 0: it
## refunds no coins, its keys come back by themselves. Version 3 removed these four and Overgrowth (a key upgrade).
## Ticket 080, the cut of the powers, added those from power_brick to multiply; ticket 081, the cut of the special
## bricks, those from booster to splitter_spread; ticket 082 (Catch, the Guide, the Rear Paddle, Combo Reach and
## Pierce) those after it, less the Guide and Guide Bounces, which ticket 152 made upgrades again; ticket 099 Proc
## Damage (and made explosion_damage, once Blast Damage, an upgrade again); ticket 111 Spare Ball; ticket 154
## Fracture and Fault Lines. Ticket 290 brought the Black Hole back as a new upgrade, so its file is there again,
## and 291 the Cannon and its Pierce (cannon_pierce). Ticket 441 (439's changes) Boss Damage III and IV (+400% and +1,600%
## to the boss): III's node now holds boss_damage_2 (+100%, retitled Boss Damage III, its copies kept), IV's Overtime.
const GONE := {&"wall_segment": [40, 400], &"growth": [100, 450], &"growth_reach": [300, 3000], &"pulse_rate": [1000, 6000],
		&"power_efficiency": [6000, 24000], &"valve_cooldown": [3000, 9000], &"valve_size": [900, 2700],
		&"power_brick": [250, 500, 1000, 2000], &"zap": [0], &"zap_range": [3000, 12000], &"zap_damage": [4500, 18000],
		&"blast": [0], &"blast_size": [3000, 12000], &"shockwave": [7500],
		&"valve": [0, 3000], &"valve_duration": [3000, 9000], &"valve_kick": [3000, 9000], &"volley": [500],
		&"multiply": [6000], &"booster": [5, 250], &"booster_speed": [550, 1815], &"booster_shot": [12000],
		&"knockback_brick": [225, 900, 3600], &"knockback_distance": [700, 3500], &"knockback_freeze": [700, 2520],
		&"black_hole_speed": [3000, 9000], &"wormhole": [4000, 12000, 36000],
		&"tough_brick": [3000, 7500, 18750], &"gold_brick": [4000, 10000, 25000],
		&"splitter": [250, 450, 810, 1458, 2624], &"splitter_health": [550, 1815],
		&"splitter_spread": [4000, 10000, 25000], &"catch": [4500],
		&"rear_paddle": [450, 1530], &"combo_reach": [300, 1500, 7500],
		&"pierce": [4000, 10000, 25000], &"proc_damage": [2000, 8000, 32000, 128000],
		&"spare_ball": [40, 400, 4000], &"fracture": [3800, 30400, 243200, 1945600, 15564800], &"fault_lines": [120000],
		&"boss_damage_3": [2100000, 2940000, 4116000, 5762400, 8067360, 11294304, 15812026, 22136836, 30991570, 43388198, 60743478, 85040869, 119057216, 166680102, 233352143, 326693001, 457370201, 640318281, 896445594, 1255023831, 1757033364, 2459846710, 3443785393, 4821299551, 6749819371, 9449747119, 13229645967, 18521504354, 25930106095, 36302148533],
		&"boss_damage_4": [44000000, 61600000, 86240000, 120736000, 169030400, 236642560, 331299584, 463819418, 649347185, 909086058, 1272720482, 1781808675, 2494532145, 3492345002, 4889283003, 6844996205, 9582994686, 13416192561, 18782669585, 26295737419, 36814032387, 51539645342, 72155503479, 101017704870, 141424786818, 197994701546, 277192582164, 388069615030, 543297461041, 760616445458]}
## Upgrades moved from one resource to another, for the refund: the version that moved them -> [coins, gold], each
## id -> the price of each copy then, in that resource (a key copy 0: its keys come back by themselves). Version 4
## (ticket 119) priced Arena Size in gold. Version 5 (142, the pacing's list) priced it in coins again and Arcs,
## Splitter Split, Payload and Shards in gold, and made Explosion, Splitter and Chain Lightning key nodes of one copy.
## Version 6 (292, the 10-level keys) made Arena Size, Brick Density and Shove key nodes and Frag a coin node.
const MOVED := {
	4: [{&"arena_size": [1000, 5000, 25000]}, {}],
	5: [{&"arcs": [40000, 200000], &"splitter_split": [60000], &"payload": [60000], &"shards": [40000, 160000],
			&"explosion": [80, 272, 925], &"splitter_chance": [25000, 100000, 400000], &"chain_lightning": [0, 1000, 3200]},
		{&"arena_size": [3, 8, 19]}],
	6: [{&"arena_size": [2500, 20000, 160000], &"brick_density": [3000, 9000], &"shove": [900, 7200, 57600, 460800], &"frag": [0]}, {}],
}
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
## The gold balance (Round, VAULTS). A gold upgrade (Upgrade.in_gold) spends it, as the others spend coins.
var gold := 0
## Upgrade id -> ranks owned. Read it with rank().
var ranks: Dictionary[StringName, int] = {}
## The highest level unlocked, counted from 1. It is level_count + 1 once the last level is cleared, so it is
## not always a level: ask is_unlocked and is_cleared, and clamp it before showing it as one.
var unlocked := 1
## Keys granted on top of what the clears paid, counted by keys(): the Admin panel adds and zeroes keys through it.
## ponytail: never saved, as keys are not (the save above), so a restart drops them; save it if the game ever grants keys.
var key_bonus := 0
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
	unlocked = 1
	hints = {}
	coins = 0
	gold = 0
	key_bonus = 0


## Writes the save to `path`.
func save() -> void:
	var data := {"version": VERSION, "coins": coins, "gold": gold, "ranks": ranks, "unlocked": unlocked, "hints": hints}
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


## How many upgrades have a copy owned, so how many web nodes (one per upgrade). A rank set to 0 counts none.
func owned_count() -> int:
	return ranks.values().filter(func(r: int) -> bool: return r > 0).size()


## True if every rank is owned.
func maxed(u: Upgrade) -> bool:
	return rank(u) >= u.max_rank


## The price of the next rank: u.cost(rank(u)). Meaningless once maxed.
func cost(u: Upgrade) -> int:
	return u.cost(rank(u))


## Keys in hand: what the levels cleared paid (level_keys) and key_bonus, less the key price (Upgrade.keys) of each key upgrade
## owned (its first copy's).
## Below 0 only on a save that owns more key nodes than its clears pay for (Admin, or prices raised since).
func keys() -> int:
	var paid := key_bonus
	for i in mini(unlocked - 1, level_count):
		paid += level_keys[i]
	for u: Upgrade in _all().values():
		paid -= u.keys if rank(u) else 0
	return paid


## True once a level has been cleared, so the first key has been paid (or keys were granted, key_bonus). Until then the game says nothing of keys:
## the hub hides the key counter and the key nodes.
func keys_unlocked() -> bool:
	return unlocked > 1 or key_bonus > 0


## True if the next rank exists and the keys (for a key upgrade's first copy) and the coins (gold, in_gold) cover it. Whether the node is
## reachable in the web is the hub's business: the web scene holds the connections, and the hub only offers a
## node whose neighbour is owned.
func can_buy(u: Upgrade) -> bool:
	return not maxed(u) and keys() >= u.key_cost(rank(u)) and (gold if u.in_gold else coins) >= cost(u)


## Buys the next rank if can_buy: takes the coins, or the gold (in_gold) (a key upgrade's first copy takes none: owning it spends its keys), raises
## the rank, saves, and emits coins_changed and rank_changed. Returns false and changes nothing otherwise.
func buy(u: Upgrade) -> bool:
	if not can_buy(u):
		return false
	var price := cost(u)
	ranks[u.id] = rank(u) + 1
	_pay(u, -price)
	save()
	rank_changed.emit(u)
	return true


## Undoes one copy: lowers the rank by one, gives back what that copy cost in its currency (u.cost of the new rank; nothing for a
## key upgrade's first copy, whose keys come back through keys()), saves, and emits coins_changed and rank_changed.
## Needs a copy owned; returns false and changes nothing otherwise. Whether the web still hangs together without
## the node is the hub's question, not this one's.
func undo(u: Upgrade) -> bool:
	if rank(u) == 0:
		return false
	var r := rank(u) - 1
	if r > 0:
		ranks[u.id] = r
	else:
		ranks.erase(u.id)
	_pay(u, u.cost(r))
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
			value += u.total(rank(u), base)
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


## Called once when a round ends, however it ends: adds `earned` coins and `p_gold` gold, and on a level's first clear raises
## `unlocked` to level + 1, emitting level_unlocked if that level exists (level < level_count). Then it saves.
func finish_round(level: int, earned: int, cleared: bool, p_gold := 0) -> void:
	coins += earned
	gold += p_gold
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
	if _num(data.get("gold")):
		gold = maxi(0, int(data.gold))
	if _num(data.get("unlocked")):
		unlocked = maxi(1, int(data.unlocked))
	# THE REFUND RULE, for a save that outlives a change to the web. Whatever was bought and no longer exists is
	# dropped, and what it cost goes back into the coins (the gold, for a gold upgrade): through _refund, at today's prices, for an upgrade that
	# still has a file; at GONE's prices for one that does not; at MOVED's, in the resource it cost, for one bought before it moved to another. A key upgrade's first copy refunds no coins: once it
	# is dropped its keys come back by themselves (keys()). The version 1 step below refunds the same way.
	var saved_ranks: Variant = data.get("ranks")
	if saved_ranks is Dictionary:
		for key: Variant in saved_ranks:
			var r: Variant = saved_ranks[key]
			if not _num(r):
				continue
			var id := StringName(str(key))
			var u := upgrade(id)
			if _refund_moved(id, int(r), version):
				continue
			if u:
				ranks[u.id] = clampi(int(r), 0, u.max_rank)
				_refund(u, ranks[u.id], int(r))  # copies above a max_rank lowered since
			else:
				_refund_at(GONE.get(id, []), int(r), false)
	# ponytail: a version 1 file (or one with no version) is from before the web, when a rank meant no node. Its
	# ranks are dropped and refunded. The next format change adds its step here too.
	if not _num(version) or version < 2:
		for id: StringName in ranks:
			_refund(upgrade(id), 0, ranks[id])
		ranks = {}
	# An upgrade whose node was removed from web.tscn is refunded every copy. A node renamed keeps its copies: they
	# are its upgrade's ranks. An older file's "owned" names no more than the ranks do, and is ignored.
	var sold := web_nodes().values()
	for id: StringName in ranks.keys():
		if id not in sold:
			_refund(upgrade(id), 0, ranks[id])
			ranks.erase(id)
	var saved_hints: Variant = data.get("hints")
	if saved_hints is Dictionary:
		for id: Variant in saved_hints:
			if _num(saved_hints[id]):
				hints[StringName(str(id))] = int(saved_hints[id])


## Adds to the coins (the gold, for a gold upgrade) what copies `from` to `to` - 1 of `u` cost at today's prices
## (Upgrade.cost; a key upgrade's first copy costs none). The one refund path of _load but GONE's and MOVED's.
func _refund(u: Upgrade, from: int, to: int) -> void:
	for r in range(from, to):
		_pay(u, u.cost(r))


## If a version after the file's (`version`, null for none) moved `id` to another resource (MOVED), adds what its
## first `count` copies cost then, in the resource they cost, and returns true: the copies are dropped. The first
## move after the file is the one its copies were bought before.
func _refund_moved(id: StringName, count: int, version: Variant) -> bool:
	for v: int in MOVED:
		if _num(version) and version >= v:
			continue
		for i in 2:
			if MOVED[v][i].has(id):
				_refund_at(MOVED[v][i][id], count, i == 1)
				return true
	return false


## Adds the first `count` of `prices`, the price of each copy then, to the gold if `in_gold`, the coins otherwise:
## GONE's and MOVED's refunds.
func _refund_at(prices: Array, count: int, in_gold: bool) -> void:
	var sum := 0
	for price: int in prices.slice(0, maxi(0, count)):
		sum += price
	if in_gold:
		gold += sum
	else:
		coins += sum


## Adds `n` to the balance `u` is priced in: the gold for a gold upgrade (Upgrade.in_gold), the coins otherwise.
func _pay(u: Upgrade, n: int) -> void:
	if u.in_gold:
		gold += n
	else:
		coins += n


## The nodes owned, in scene order, each once per copy of its upgrade owned: the purchases, as HubWeb.own takes them.
func copies() -> Array[StringName]:
	var web := web_nodes()
	var out: Array[StringName] = []
	for n in web:
		for i in ranks.get(web[n], 0):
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
