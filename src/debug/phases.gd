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
## at the phase changes of its path in 178's last `bot paths` run (best value, 11 seeds). What is bought after a level's first clear
## (the next level's key node) goes to the next level's phase 1; a phase that started on the same round as the one
## before it adds nothing.
# ponytail: copied from that run's JSON once. Cut it again from the next run after a balance pass.
const ADDS := {
	1: [
		[],
		[&"Damage", &"PaddleSpeed", &"Damage", &"Damage", &"Damage", &"Damage", &"PaddleSize", &"Damage", &"Damage",
			&"Damage", &"Damage", &"Damage", &"PaddleSpeed", &"Regen", &"PaddleSize", &"Recovery", &"PaddleSpeed",
			&"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Damage", &"Regen", &"Damage", &"Damage",
			&"Damage", &"Damage", &"Damage", &"Damage", &"BossSlow", &"Damage", &"Damage", &"BossDamage", &"Damage",
			&"Damage", &"Damage", &"BossDamage", &"Guide", &"Multiball"],
		[&"Damage", &"Combo", &"Damage", &"BossDamage", &"Damage"],
	],
	2: [
		[&"Shove", &"Recovery", &"Damage"],
		[&"ComboWindow", &"BossDamage", &"ChainLightning", &"Damage", &"Damage", &"ReturnLane", &"PaddleSpeed",
			&"PaddleSize", &"Damage", &"BossDamage", &"Damage", &"Guide", &"GuideBounces", &"Multiball", &"Regen",
			&"LightningDamage", &"Damage", &"BossDamage", &"Static", &"LightningDamage", &"Shield"],
		[&"Capacitor", &"LightningDamage", &"Damage", &"Damage", &"Damage", &"BossSlow", &"BossDamage", &"Recovery",
			&"Damage", &"Damage", &"LightningDamage", &"BossDamage", &"Damage", &"DamagePercent", &"Bounty",
			&"ArenaSize", &"Vault", &"Crit"],
	],
	3: [
		[&"BrickDensity", &"Damage", &"Opener"],
		[&"Execute", &"Arcs", &"Guide", &"BossDamage", &"Damage", &"CritDamage", &"Explosion", &"Opener",
			&"DamagePercent", &"Damage", &"BallSpeed", &"Booster", &"Arcs", &"BossRush", &"LightningDamage", &"Damage",
			&"BossDamage", &"Bounty", &"Arcs", &"Multiball", &"CritDamage", &"Execute", &"Damage", &"LightningDamage",
			&"Arcs", &"Opener", &"DeepStrike", &"BoosterCharges", &"DamagePercent", &"PaddleSpeed", &"PaddleSize"],
		[&"Regen", &"BoosterSpeed", &"Shove", &"Damage", &"BossDamage", &"Opener", &"ComboWindow", &"Damage",
			&"CritDamage", &"BrickDensity", &"DamagePercent", &"Execute", &"DeepStrike", &"ReturnLane"],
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
