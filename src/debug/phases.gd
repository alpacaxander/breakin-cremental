class_name Phases
## Each level's three stages (docs/design.md, "Progression": almost unbeatable, beatable with skill, easy) as the
## copies owned when the stage starts, each a web node's name (a name twice is two copies, as HubWeb.own takes
## them), with `unlocked` at the level. docs/design/upgrades.md ("Mechanics by
## level") says what each holds. The Admin panel's presets and the balance bot's `phase=` key both read this.
##
## A stage owns the copies of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new copies, by hand for 142's web: "Mechanics by level" in upgrades.md, roughly
## by price within a stage. What is bought after a level's first clear (the next level's key node) goes to the next
## level's stage 1.
# ponytail: a guess, not measured. 143 cuts it again from the bot's paths (137); `bot sample level=N phase=S`
# measures each stage.
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Damage", &"Damage", &"BallSpeed", &"PaddleSize", &"Damage", &"PaddleSpeed", &"Damage",
			&"Regen", &"BallSpeed", &"Damage", &"Recovery"],
		[&"Damage", &"Damage", &"PaddleSize", &"BossDamage", &"Damage", &"BossSlow", &"BossDamage", &"Damage"],
	],
	2: [
		[&"Combo", &"DamagePercent", &"ReturnLane", &"ComboWindow", &"ChainLightning", &"Multiball"],
		[&"Fracture", &"Shove", &"LightningDamage", &"Static", &"DamagePercent", &"Damage", &"BossDamage",
			&"ArenaSize", &"Capacitor", &"Vault"],
		[&"Damage", &"DamagePercent", &"BossDamage", &"LightningDamage", &"Arcs", &"Multiball"],
	],
	3: [
		[&"SplitterChance", &"SplitterHits", &"Crit", &"Shield", &"Opener", &"BossRush", &"DamagePercent", &"Damage"],
		[&"Execute", &"Booster", &"CritDamage", &"DeepStrike", &"BoosterSpeed", &"Burn", &"BurnDamage", &"Kindling",
			&"FaultLines", &"DamagePercent", &"Damage", &"BossDamage"],
		[&"ComboDamage", &"SplitterSplit", &"CritDamage", &"Execute", &"Crit", &"DeepStrike", &"BossRush", &"DamagePercent"],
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
