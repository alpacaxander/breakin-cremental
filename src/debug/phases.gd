class_name Phases
## Each level's three phases (docs/design.md, "Progression": the bricks are too tough, the boss is reached, the
## boss is beaten) as the copies owned when the phase starts, each a web node's name (a name twice is two copies,
## as HubWeb.own takes them), with `unlocked` at the level. The Admin panel's presets and the balance bot's
## `phase=` key both read this.
##
## A phase owns the copies of every phase before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three phases' new copies: the bot's default strategy, best value (tests/balance.gd, THE PATHS), cut
## at the phase changes of its path in 145's final `bot paths` run. What is bought after a level's first clear
## (the next level's key node) goes to the next level's phase 1; a phase that started on the same round as the one
## before it adds nothing.
# ponytail: copied from that run's JSON once. Cut it again from the next run after a balance pass.
# 152 put a Guide before the first Multiball, which now hangs off it; 161 moved both to level 1's late phase 2. 149 made Damage the seed and took level 1's
# Ball Speed and Damage % copies out, as their prices now hold them to level 2's phases 2 and 3.
const ADDS := {
	1: [
		[],
		[&"Damage", &"PaddleSpeed", &"Damage", &"Damage", &"Damage", &"PaddleSize", &"PaddleSpeed", &"Damage",
			&"Regen", &"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Recovery", &"PaddleSpeed", &"PaddleSize",
			&"Damage", &"Damage", &"Damage", &"Damage", &"BossDamage", &"Damage", &"Regen", &"BossDamage", &"Damage",
			&"Guide", &"Multiball"],
		[&"BossSlow", &"PaddleSize", &"Damage", &"Recovery", &"BossDamage", &"Regen",
			&"BossDamage", &"Damage", &"BossDamage", &"Damage"],
	],
	2: [
		[&"PaddleSpeed"],
		[&"Damage", &"DamagePercent", &"BossDamage", &"ReturnLane", &"Damage",
			&"DamagePercent", &"DamagePercent", &"Damage", &"BossDamage", &"Damage", &"BossDamage"],
		[&"Damage", &"Bounty", &"DamagePercent", &"Shove", &"BossSlow", &"BallSpeed", &"Recovery", &"BossDamage",
			&"DamagePercent", &"DamagePercent", &"Damage", &"Damage", &"BossDamage", &"PaddleSize", &"Regen", &"Combo",
			&"ComboWindow", &"ChainLightning", &"ArenaSize", &"DamagePercent", &"Damage", &"LightningDamage", &"Static",
			&"LightningDamage", &"PaddleSpeed", &"Capacitor", &"LightningDamage", &"Damage", &"BossDamage", &"Vault",
			&"DamagePercent", &"BossDamage", &"LightningDamage", &"DamagePercent", &"ReturnLane", &"LightningDamage",
			&"Damage", &"BossDamage"],
	],
	3: [
		[&"DamagePercent", &"ComboWindow", &"Multiball", &"Damage", &"BossDamage"],
		[&"Shield", &"Crit", &"LightningDamage", &"Damage", &"Recovery", &"Opener", &"DamagePercent", &"BallSpeed",
			&"LightningDamage", &"BossSlow", &"Damage", &"BossDamage", &"Bounty", &"Shove", &"Arcs", &"CritDamage",
			&"Execute", &"BossRush", &"DamagePercent", &"Damage", &"Regen", &"Opener", &"PaddleSpeed", &"PaddleSize",
			&"Booster", &"Static", &"BossDamage", &"Damage", &"DamagePercent", &"LightningDamage", &"CritDamage",
			&"Execute", &"DeepStrike", &"Opener", &"BossDamage", &"LightningDamage", &"Damage", &"Capacitor",
			&"BoosterSpeed", &"DamagePercent", &"ArenaSize", &"Opener", &"DeepStrike", &"Execute", &"Burn", &"Damage",
			&"CritDamage", &"DamagePercent", &"BossDamage"],
		[&"Opener", &"DeepStrike", &"LightningDamage", &"Kindling", &"BurnDamage", &"Damage", &"CritDamage",
			&"Execute", &"BossDamage", &"LightningDamage", &"DamagePercent", &"CritDamage", &"Execute",
			&"Explosion", &"Damage", &"Arcs", &"ComboWindow", &"ExplosionDamage", &"DeepStrike", &"Opener", &"Recovery",
			&"BurnDamage", &"BossDamage", &"DamagePercent", &"ReturnLane", &"LightningDamage", &"BallSpeed",
			&"ExplosionDamage", &"Shield", &"ExplosionSize", &"Multiball", &"Crit", &"Damage", &"CritDamage", &"Execute",
			&"DeepStrike", &"Opener", &"Regen", &"BossSlow", &"Arcs", &"BurnDamage", &"ComboDamage", &"Cluster",
			&"DamagePercent", &"BossDamage", &"LightningDamage", &"Damage", &"PaddleSpeed", &"Bounty", &"PaddleSize",
			&"ExplosionDamage", &"CritDamage", &"Execute", &"Shove", &"DeepStrike", &"Opener", &"BossRush"],
	],
}


## The copies owned when a level's phase (1 to 3) starts, in buying order.
static func owned(level: int, phase: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for l: int in ADDS:
		for s in ADDS[l].size():
			if l < level or (l == level and s < phase):
				out.append_array(ADDS[l][s])
	return out
