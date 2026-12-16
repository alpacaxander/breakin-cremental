class_name Phases
## Each level's three stages (docs/design.md, "Progression": almost unbeatable, beatable with skill, easy) as the
## copies owned when the stage starts, each a web node's name (a name twice is two copies, as HubWeb.own takes
## them), with `unlocked` at the level. docs/design/upgrades.md ("Mechanics by
## level") says what each holds. The Admin panel's presets and the balance bot's `phases` mode both read this.
##
## A stage owns the copies of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new copies. Stage 1 is arrival: the level before's band with its key option, when it has
## one (none since the Black Hole went, ticket 081). Stage 2 adds some of the level's new mechanics, stage 3 most of
## the rest of its band.
# ponytail: picked by hand from the web, not measured, and the old web's until ticket 095 picks the ball build's.
# `bot phases` measures them; move copies between stages if a stage plays wrong.
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Combo"],
		[&"PaddleSize", &"BallSpeed", &"SpareBall"],
	],
	2: [
		[&"ComboWindow"],
		[&"Explosion", &"DamagePercent", &"Multiball"],
		[&"PaddleSpeed", &"PaddleSize", &"PaddleSize", &"SpareBall", &"ComboWindow"],
	],
	3: [
		[],
		[&"PaddleSize", &"Multiball"],
		[&"SpareBall", &"PaddleSize"],
	],
}


## The copies owned when a level's stage (1 to 3) starts, in buying order.
static func owned(level: int, stage: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for l: int in ADDS:
		for s in ADDS[l].size():
			if l < level or (l == level and s < stage):
				out.append_array(ADDS[l][s])
	return out
