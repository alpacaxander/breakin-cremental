class_name Upgrade
extends Resource
## One upgrade: one node of the upgrade web, which holds all its copies. Each is a .tres in data/upgrades/, and its
## file name is its id. It changes one stat (see Progress.stat). Where the node sits and what it connects to is in
## the hub's web scene, not here.
## The demo's are listed in docs/design/upgrades.md.

## GOLD is priced in gold (in_gold); every other category in coins.
enum Category { DAMAGE, SPEED, PROCS, SURVIVAL, GOLD }
## How the card reads the upgrade's total (HubCard.value): no value row (an on switch), a count, a share, a
## multiplier or seconds.
enum Shows { NONE, COUNT, PERCENT, TIMES, SECONDS }

## The file name: data/upgrades/<id>.tres gives &"<id>". The save stores ranks by it. An upgrade made in code,
## in a test, has no file and sets its id by hand.
var id: StringName:
	get:
		return id if id else StringName(resource_path.get_file().get_basename())
## The name on the node's card: "Paddle Speed".
@export var title: String
@export var category: Category
## What one rank does, for the node's card: "+10% ball speed".
@export_multiline var text: String
## The price of rank 1; for a key upgrade, of rank 2, its first copy paid for in coins (0 if it has one copy).
@export var first_cost: int
## A key upgrade (a key option): its first copy costs this many keys and no coins, and any copies after it cost
## coins as any upgrade's do; 0 for any other. A level's first clear pays its scene's
## `keys` (Progress.keys). It belongs to the first level the keys paid before it cover (upgrades.md). Its node is
## the key node (HubNode.keyed).
@export var keys := 0
## Each rank costs this many times the one before.
@export var growth := 1.8
## The number of ranks it has.
@export var max_rank := 1
## The stat it changes: a Balance property (&"paddle_speed").
@export var stat: StringName
## What each rank adds to the stat.
@export var amount: float
## If true, `amount` is a share of the stat's base value: 0.2 adds 20% of the base per rank.
@export var percent: bool
## How the card shows the total. A percent upgrade's total shows as a share of the stat's base.
@export var shows: Shows


## The coins (or gold, in_gold) the next rank costs for someone who owns `owned` ranks: first_cost * growth ^ owned, rounded to a
## whole coin. Paddle Size (20, 3.8) costs 20, 76, 289 ... A key upgrade's first copy costs 0 and the ladder
## starts on its second: one of 2 keys at (3000, 2.5) costs 2 keys, then 3000, 7500.
func cost(owned: int) -> int:
	if keys:
		return 0 if owned == 0 else roundi(first_cost * pow(growth, owned - 1))
	return roundi(first_cost * pow(growth, owned))


## The keys the next rank costs for someone who owns `owned` ranks: `keys` for the first copy, 0 after it.
func key_cost(owned: int) -> int:
	return keys if owned == 0 else 0


## What one copy adds to its stat, whose base value is `base`.
func per_copy(base: float) -> float:
	return amount * base if percent else amount


## The Palette meaning of its category: Palette.of(upgrade.meaning()) is the node's lit colour.
## Procs take the player's blue, as their effects on the field do.
func meaning() -> StringName:
	return [&"damage", &"speed", &"player", &"survival", &"gold"][category]


## True if its copies are paid in gold (Progress.gold), not coins: its category is GOLD.
func in_gold() -> bool:
	return category == Category.GOLD
