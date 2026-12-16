class_name Phases
## Each level's three stages (docs/design.md, "Progression": almost unbeatable, beatable with skill, easy) as the
## copies owned when the stage starts, each a web node's name (a name twice is two copies, as HubWeb.own takes
## them), with `unlocked` at the level. docs/design/upgrades.md ("Mechanics by
## level") says what each holds. The Admin panel's presets and the balance bot's `phases` mode both read this.
##
## A stage owns the copies of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new copies: the bot's campaign's purchases (`tests/run.sh bot campaign skill=average`,
## cheapest first), cut where its stages table says each stage starts. Stage 1 starts on the level's first round,
## stage 2 on the round its good player first clears 10%, stage 3 on the round its clumsy one first clears half.
## What is bought after a level's first clear (the next level's key option) goes to the next level's stage 1.
# ponytail: one campaign on base 0, before 096 measured anything. Level 3's stages never end in it (even maxed, its
# good player clears 5%), so its stages 2 and 3 are its rounds 1-2 and 3-6, the last of which maxes everything.
# Cut it again from a new campaign once the numbers change; `bot phases` measures each stage.
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Combo", &"Damage", &"Damage", &"BallSpeed", &"PaddleSize", &"Damage", &"SpareBall",
			&"ComboWindow", &"BallSpeed", &"Crit", &"PaddleSize", &"Explosion"],
		[&"Damage", &"BallSpeed", &"PaddleSpeed", &"Crit", &"Damage", &"Explosion", &"BallSpeed", &"PaddleSize",
			&"Regen", &"SpareBall", &"DamagePercent", &"Damage", &"Multiball"],
	],
	2: [
		[],
		[&"ReturnLane", &"ChainLightning", &"ExplosionDamage", &"Crit", &"ComboWindow", &"BallSpeed", &"Recovery",
			&"Damage", &"Explosion", &"ChainLightning", &"PaddleSize", &"DamagePercent", &"Multiball", &"Regen",
			&"BossRush", &"BallSpeed", &"Crit", &"Damage", &"ExplosionDamage", &"Static", &"LightningDamage", &"Shove",
			&"CritDamage", &"Multiball", &"Shield", &"Capacitor", &"DamagePercent", &"ChainLightning", &"BallSpeed",
			&"SpareBall", &"ReturnLane", &"Recovery", &"PaddleSize", &"Damage", &"Crit", &"BossRush",
			&"ExplosionDamage", &"Static", &"LightningDamage", &"DamagePercent", &"BallSpeed", &"Damage"],
		[&"Shove", &"CritDamage", &"Capacitor", &"Crit", &"Shield"],
	],
	3: [
		[&"Frag", &"FragDamage"],
		[&"BossRush", &"DamagePercent", &"SplitterChance", &"ExplosionSize", &"SplitterHits", &"Magazine",
			&"ReturnLane", &"ExplosionDamage", &"Static", &"LightningDamage", &"CritDamage", &"Arcs", &"Shards",
			&"Capacitor", &"Shove", &"Burn", &"BurnDamage"],
		[&"Kindling", &"SplitterSplit", &"DamagePercent", &"Shield", &"FragDamage", &"Magazine", &"SplitterChance",
			&"ComboDamage", &"SplitterHits", &"BurnDamage", &"LightningDamage", &"ExplosionSize", &"Kindling",
			&"CritDamage", &"Shards", &"DamagePercent", &"Arcs", &"Magazine", &"ComboDamage", &"FragDamage",
			&"BurnDamage", &"SplitterChance"],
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
