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
## at the phase changes of its path in 164's last `bot paths` run (8 seeds). What is bought after a level's first clear
## (the next level's key node) goes to the next level's phase 1; a phase that started on the same round as the one
## before it adds nothing.
# ponytail: copied from that run's JSON once. Cut it again from the next run after a balance pass.
const ADDS := {
	1: [
		[],
		[&"Damage", &"PaddleSpeed", &"Damage", &"Damage", &"Damage", &"Damage", &"PaddleSize", &"Damage", &"Damage",
			&"Damage", &"Damage", &"Damage", &"PaddleSpeed", &"Regen", &"Damage", &"Damage", &"Damage", &"Damage",
			&"PaddleSize", &"Damage", &"Recovery", &"PaddleSpeed", &"Regen", &"Damage", &"Damage", &"Damage",
			&"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"BossDamage", &"Damage",
			&"Damage"],
		[&"BossSlow", &"Damage", &"BossDamage", &"Guide", &"Multiball", &"Damage", &"Recovery", &"Damage", &"BossDamage"],
	],
	2: [
		[&"Damage"],
		[&"Damage", &"Combo", &"Shove", &"Damage", &"BossDamage", &"PaddleSpeed", &"Damage", &"ComboWindow",
			&"ReturnLane", &"ChainLightning", &"PaddleSize", &"Damage", &"Damage", &"LightningDamage",
			&"BossDamage", &"Guide", &"Static", &"Damage", &"GuideBounces", &"BossDamage", &"Damage", &"Damage",
			&"Regen", &"Shield", &"Multiball", &"LightningDamage"],
		[&"Damage", &"BossSlow", &"Capacitor", &"BossDamage", &"Recovery", &"Damage", &"LightningDamage", &"Damage",
			&"Damage", &"DamagePercent", &"Bounty"],
	],
	3: [
		[&"ArenaSize", &"Vault"],
		[&"Crit", &"BossDamage", &"Opener", &"Damage", &"LightningDamage", &"Guide", &"BossDamage", &"BallSpeed",
			&"Damage", &"BossRush", &"Arcs", &"CritDamage", &"Execute", &"Explosion", &"Booster", &"Damage",
			&"Opener", &"DamagePercent", &"LightningDamage", &"Bounty", &"Damage", &"BossDamage", &"Arcs",
			&"CritDamage", &"Damage", &"DeepStrike", &"Execute", &"DamagePercent", &"BoosterCharges",
			&"PaddleSpeed", &"LightningDamage", &"Opener", &"PaddleSize", &"Arcs", &"Damage", &"Shove", &"Regen",
			&"Damage", &"BossDamage", &"ComboWindow", &"Arcs", &"BoosterSpeed", &"CritDamage", &"ReturnLane",
			&"DeepStrike", &"Execute"],
		[&"DamagePercent", &"Opener", &"Burn", &"LightningDamage", &"OneWay", &"Multiball", &"BossDamage", &"Guide",
			&"CritDamage", &"Execute", &"Opener", &"DamagePercent", &"DeepStrike", &"Static", &"Kindling",
			&"ExplosionDamage", &"BurnDamage", &"LightningDamage", &"BossDamage", &"CritDamage", &"Execute",
			&"DamagePercent", &"Opener", &"DeepStrike"],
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
