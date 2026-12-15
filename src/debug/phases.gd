class_name Phases
## Each level's three stages (docs/design.md, "Progression": almost unbeatable, beatable with skill, easy) as the
## web nodes owned when the stage starts, with `unlocked` at the level. docs/design/upgrades.md ("Mechanics by
## level") says what each holds. The Admin panel's presets and the balance bot's `phases` mode both read this.
##
## A stage owns the nodes of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new nodes. Stage 1 is arrival: the level before's band with its key option (level 2's
## band and the Black Hole on level 3; level 2 has none since the powers went, ticket 080). Stage 2 adds some of the
## level's new mechanics, stage 3 most of the rest of its band.
# ponytail: picked by hand from the web, not measured. `bot phases` measures them; move nodes between stages if a
# stage plays wrong.
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Combo", &"Booster"],
		[&"PaddleSize", &"SpareBall"],
	],
	2: [
		[&"ComboWindow"],
		[&"Booster2", &"Splitter", &"KnockbackBrick", &"Guide", &"Multiball"],
		[&"PaddleSize2", &"PaddleSpeed2", &"Splitter2", &"RearPaddle", &"PaddleSize3", &"SpareBall2",
				&"Guide2", &"GuideBounces", &"BoosterSpeed", &"SplitterHealth", &"ComboWindow2", &"Splitter3",
				&"KnockbackFreeze", &"KnockbackBrick2"],
	],
	3: [
		[&"BlackHole", &"KnockbackDistance"],
		[&"BlackHole2", &"PaddleSize4", &"Multiball2", &"ToughBrick", &"Pierce", &"GoldBrick", &"Wormhole",
				&"SplitterSpread", &"Catch"],
		[&"Guide3", &"Splitter4", &"BlackHole3", &"BlackHoleSpeed", &"RearPaddle2", &"BoosterSpeed2",
				&"Cannon", &"SplitterHealth2", &"ToughBrick2", &"KnockbackFreeze2", &"SpareBall3",
				&"CannonPierce", &"BlackHoleSpeed2", &"Pierce2", &"GoldBrick2", &"SplitterSpread2", &"PaddleSize5",
				&"Wormhole2", &"BoosterShot", &"KnockbackDistance2"],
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
