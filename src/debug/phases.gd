class_name Phases
## Each level's three phases (docs/design.md, "Progression": the bricks are too tough, the boss is reached, the
## boss is beaten) as the copies owned when the phase starts, each a web node's name (a name twice is two copies,
## as HubWeb.own takes them), with `unlocked` at the level, for every bot strategy, each with its key order
## (tests/balance.gd, KEY_ORDER; a proc personality takes its own first). The Admin panel's presets and the balance
## bot's `phase=` key both read this.
##
## FILE is made by `tests/run.sh bot presets` (tests/balance.gd, THE PRESETS): the path of each strategy, cut at its phase changes, so each preset is a save a player could reach. Run it again after a balance pass.
## A path's copies are in a buying order: each is on offer once the ones before it are owned, and a key node only
## while the levels cleared pay for it (contracts.gd checks every path).

const FILE := "res://src/debug/phases.json"
## Strategy name ("best value", "save up", "<category> first", "cheapest") -> key order (the key upgrades' ids, as
## "a,b,c,d") -> {bought: the node names bought in order, cuts: for each level its three phases, then [after the
## last clear], each the count of `bought` owned as it starts, or null where the path never got there}. A phase
## that starts on the same round as the one before adds nothing. The first strategy (best value) and its order are
## the defaults.
static var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))


## The copies owned when a level's phase (1 to 3) starts, in buying order, on the path of the first strategy whose
## name holds `strategy`, in the first key order that begins with `keys`. A level past the last is after its clear.
static func owned(level: int, phase: int, strategy := "", keys := "") -> Array[StringName]:
	var path := path(strategy, keys)
	var cuts: Array = path.cuts[mini(level, path.cuts.size()) - 1]
	var cut: Variant = cuts[mini(phase, cuts.size()) - 1]
	var out: Array[StringName] = []
	if cut == null:
		push_error("the %s path, keys %s, never reaches level %d phase %d" % [strategy, keys, level, phase])
	else:
		out.assign(path.bought.slice(0, int(cut)).map(func(n: String) -> StringName: return StringName(n)))
	return out


## The path of the first strategy whose name holds `strategy`, in the first key order that begins with `keys`:
## {bought, cuts} (FILE).
static func path(strategy := "", keys := "") -> Dictionary:
	var s: String = table.keys().filter(func(k: String) -> bool: return not strategy or strategy in k).front()
	return table[s][table[s].keys().filter(func(k: String) -> bool: return k.begins_with(keys)).front()]
