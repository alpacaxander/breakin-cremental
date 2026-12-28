class_name Upgrade
extends Resource
## One upgrade: one node of the upgrade web, which holds all its copies. Each is a .tres in data/upgrades/, and its
## file name is its id. It changes one stat (see Progress.stat). Where the node sits and what it connects to is in
## the hub's web scene, not here.
## The demo's are listed in docs/design/upgrades.md.

## What it grows (docs/design/upgrades.md, "Categories"): its colour on the web. Its glyph names its mechanic.
enum Category { DAMAGE, HITS, PROCS, INCOME, CONTROL }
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
## Its copies are paid in gold (Progress.gold), not coins. Apart from the category: a gold node is marked on the web
## (HubNode), not coloured.
@export var in_gold := false
## What one rank does, for the node's card: "+10% ball speed".
@export_multiline var text: String
## The price of rank 1, in coins (or gold, in_gold); a key upgrade's rank 1 costs keys, so its first_cost is rank 2's.
@export var first_cost: int
## A key upgrade: its first copy costs this many keys and no coins, its later copies coins (each purchase one
## resource); 0 for any other. A level's first clear pays its scene's `keys` (Progress.keys). Its node is the key
## node (HubNode.keyed), behind a coin node, its gate (upgrades.md, "Keys").
@export var keys := 0
## Each rank costs this many times the one before.
@export var growth := 1.8
## The number of ranks it has.
@export var max_rank := 1
## The stat it changes: a Balance property (&"paddle_speed").
@export var stat: StringName
## What each rank adds to the stat.
@export var amount: float
## What rank 1 adds instead of `amount`, if not 0: a key node's unlock (Chain Lightning's 6%, then +1.5% a rank).
@export var first_amount: float
## If true, `amount` is a share of the stat's base value: 0.2 adds 20% of the base per rank.
@export var percent: bool
## How the card shows the total. A percent upgrade's total shows as a share of the stat's base.
@export var shows: Shows


## The coins (or gold, in_gold) the next rank costs for someone who owns `owned` ranks: first_cost * growth ^ owned, rounded to a
## whole coin. Paddle Size (30, 6) costs 30, 180, 1080 ... A key upgrade's first copy costs 0 (it costs keys,
## key_cost) and its next first_cost * growth ^ (owned - 1).
func cost(owned: int) -> int:
	if keys:
		return 0 if owned == 0 else roundi(first_cost * pow(growth, owned - 1))
	return roundi(first_cost * pow(growth, owned))


## The keys the next rank costs for someone who owns `owned` ranks: `keys` for the first copy, 0 after it.
func key_cost(owned: int) -> int:
	return keys if owned == 0 else 0


## What `ranks` copies add to its stat, whose base value is `base`: rank 1 adds first_amount if set, every other amount.
func total(ranks: int, base: float) -> float:
	var sum := amount * ranks + (first_amount - amount if first_amount and ranks > 0 else 0.0)
	return sum * base if percent else sum


## The Palette meaning of its category: Palette.of(upgrade.meaning()) is the node's lit colour.
## Procs take the player's blue, as their effects on the field do; Income takes the gold the Vaults pay.
func meaning() -> StringName:
	return [&"damage", &"hits", &"player", &"income", &"control"][category]
