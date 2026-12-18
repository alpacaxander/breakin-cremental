class_name Phases
## Each level's three phases (docs/design.md, "Progression": the bricks are too tough, the boss is reached, the
## boss is beaten) as the copies owned when the phase starts, each a web node's name (a name twice is two copies,
## as HubWeb.own takes them), with `unlocked` at the level. The Admin panel's presets and the balance bot's
## `phase=` key both read this.
##
## A stage owns the copies of every stage before it and its own ADDS, which are in a buying order: each is on offer
## once the ones before it are owned, and a key node only while the levels cleared pay for it (contracts.gd checks
## both through the presets).

## Level -> its three stages' new copies: the bot's default strategy, best value (tests/balance.gd, THE PATHS), cut
## at the phase changes of its path in 143's final `bot paths` run. What is bought after a level's first clear
## (the next level's key node) goes to the next level's stage 1; a stage that started on the same round as the one
## before it adds nothing.
# ponytail: copied from that run's JSON once. Cut it again from the next run after a balance pass (145).
const ADDS := {
	1: [
		[],
		[&"PaddleSpeed", &"Damage", &"Damage", &"Damage", &"BallSpeed", &"PaddleSize", &"Damage", &"Damage",
			&"Damage", &"Regen", &"PaddleSpeed", &"Damage", &"Damage", &"PaddleSize", &"Damage", &"Recovery",
			&"Damage", &"Damage", &"BallSpeed", &"Regen", &"PaddleSpeed", &"Damage", &"Damage", &"Damage"],
		[&"Recovery", &"Damage", &"BossDamage", &"DamagePercent", &"Damage", &"ReturnLane", &"BossSlow",
			&"Damage", &"BossDamage", &"DamagePercent", &"BallSpeed", &"Damage"],
	],
	2: [
		[&"BossDamage", &"BossDamage", &"Damage", &"DamagePercent", &"BossDamage", &"Multiball"],
		[],
		[&"PaddleSize", &"PaddleSpeed", &"Damage", &"DamagePercent", &"Shove", &"Fracture", &"BossDamage",
			&"Combo", &"DamagePercent", &"BossDamage", &"DamagePercent", &"Damage", &"ComboWindow", &"Regen",
			&"Damage", &"Damage", &"BossDamage", &"ArenaSize", &"Vault", &"DamagePercent", &"ChainLightning",
			&"DamagePercent", &"Recovery", &"LightningDamage", &"Static", &"LightningDamage", &"LightningDamage",
			&"Capacitor", &"BossSlow", &"Damage", &"BossDamage", &"LightningDamage", &"BallSpeed", &"Damage",
			&"Crit", &"Shield", &"DamagePercent", &"BossDamage", &"Damage", &"LightningDamage", &"ReturnLane",
			&"Opener", &"ComboWindow", &"PaddleSpeed", &"PaddleSize", &"BossDamage", &"Damage", &"DamagePercent",
			&"Regen", &"Multiball", &"CritDamage", &"Execute", &"BossRush"],
	],
	3: [
		[&"LightningDamage", &"Opener", &"Damage", &"Booster", &"DamagePercent", &"BossDamage", &"CritDamage",
			&"Execute", &"LightningDamage", &"Opener", &"Fracture", &"Shove", &"DeepStrike"],
		[&"BoosterSpeed", &"Damage", &"DamagePercent", &"BossDamage", &"CritDamage", &"Execute",
			&"LightningDamage", &"Static", &"Damage", &"Opener", &"DeepStrike", &"DamagePercent", &"BossDamage",
			&"Burn", &"Damage", &"Recovery", &"CritDamage", &"Execute", &"LightningDamage", &"Opener",
			&"ArenaSize", &"Capacitor", &"DeepStrike", &"DamagePercent", &"Kindling", &"BurnDamage", &"BossSlow",
			&"BallSpeed", &"Damage", &"BossDamage", &"FaultLines", &"CritDamage", &"Explosion",
			&"ExplosionDamage", &"Arcs", &"Execute", &"LightningDamage", &"Opener", &"DeepStrike",
			&"PaddleSpeed", &"DamagePercent", &"BurnDamage", &"Damage", &"Regen", &"PaddleSize", &"BossDamage",
			&"Crit", &"Shield", &"ExplosionSize", &"ExplosionDamage", &"CritDamage", &"Execute",
			&"LightningDamage", &"DamagePercent", &"Opener", &"Damage", &"DeepStrike", &"BurnDamage"],
		[],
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
