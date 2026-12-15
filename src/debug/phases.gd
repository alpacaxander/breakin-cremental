class_name Phases
## Each level's three stages (docs/design.md, "Progression": almost unbeatable, beatable with skill, easy) as the
## web nodes owned when the stage starts, with `unlocked` at the level. docs/design/upgrades.md ("Mechanics by
## level") says what each holds. The Admin panel's presets and the balance bot's `phases` mode both read this.
##
## A stage owns the nodes of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new nodes. Stage 1 is arrival: the level before's band with its key option, when it has
## one (none since the Black Hole went, ticket 081). Stage 2 adds some of the level's new mechanics, stage 3 most of
## the rest of its band.
# ponytail: picked by hand from the web, not measured. `bot phases` measures them; move nodes between stages if a
# stage plays wrong.
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Combo"],
		[&"PaddleSize", &"SpareBall"],
	],
	2: [
		[&"ComboWindow"],
		[&"Guide", &"Multiball"],
		[&"PaddleSize2", &"PaddleSpeed2", &"RearPaddle", &"PaddleSize3", &"SpareBall2", &"Guide2", &"GuideBounces",
				&"ComboWindow2"],
	],
	3: [
		[],
		[&"PaddleSize4", &"Multiball2", &"Pierce", &"Catch"],
		[&"Guide3", &"RearPaddle2", &"SpareBall3", &"Pierce2", &"PaddleSize5"],
	],
}


## The nodes owned when a level's stage (1 to 3) starts, in buying order.
static func owned(level: int, stage: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for l: int in ADDS:
		for s in ADDS[l].size():
			if l < level or (l == level and s < stage):
				out.append_array(ADDS[l][s])
	return out
