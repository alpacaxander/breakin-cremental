extends RefCounted
## A first player's pass over the hub, the main menu, Settings and the joins between the screens, through the real
## Main with real input events only. The CRT is on, as it is for a new player, so every click lands where the
## curved picture shows the control (_at, as in loop.gd).
##
## The hub: every node's card read on fresh, mid and maxed saves against TABLE and DRAWN below,
## every path out from the seed to a leaf bought and the open set compared with the drawn links, a node owned and
## its copy's price, then undone by a right click (a right drag only pans) and by Backspace, a click with too few coins,
## the level dialog with a locked level tried, and the hub after a real round on level 1 that clears it.
## The menu and Settings by mouse and by keyboard, each setting at once and after a restart.
## The joins: Esc twice from every screen and state, back buttons, double clicks, and how many times each UI cue
## plays.
##
## A double click here is what the OS reports: a second press marked `double_click` (_double_click_at).

## The upgrades, by upgrade id: name, category, ranks (the copies its node holds), "Each rank", first
## cost, growth. Every upgrade's ranks and prices are first values, for 143 and the owner to tune.
const TABLE := {
	&"paddle_speed": ["Paddle Speed", Upgrade.Category.CONTROL, 10, "+50% paddle speed", 5, 6.0],
	&"paddle_size": ["Paddle Size", Upgrade.Category.CONTROL, 10, "+20% paddle length", 30, 6.0],
	&"combo": ["Combo", Upgrade.Category.INCOME, 1, "Turns combos on", 800, 1.0],
	&"combo_window": ["Combo Window", Upgrade.Category.INCOME, 6, "The combo's window is 0.5 s longer", 1000, 8.0],
	&"multiball": ["Multiball", Upgrade.Category.HITS, 6, "One more ball in the opening volley, and a lost one comes back", 225, 4.0],
	&"guide": ["Guide", Upgrade.Category.CONTROL, 4, "+250 guide length. A line shows the launch, and the aim sways steeper", 400, 3.0],
	&"guide_bounces": ["Guide Bounces", Upgrade.Category.CONTROL, 1, "The guide line bounces off walls and bricks", 1200, 1.0],
	&"damage": ["Damage", Upgrade.Category.DAMAGE, 50, "+0.5 damage a hit", 8, 1.15],
	&"damage_percent": ["Damage %", Upgrade.Category.DAMAGE, 50, "+25% damage", 3500, 1.35],
	&"bounty": ["Bounty", Upgrade.Category.INCOME, 5, "+1 coin a brick broken", 700, 8.0],
	&"crit": ["Crit", Upgrade.Category.DAMAGE, 10, "+5% chance a ball's hit crits, for double damage", 2500, 8.0],
	&"crit_damage": ["Crit Damage", Upgrade.Category.DAMAGE, 40, "A crit does +25% damage more", 8000, 1.4],
	&"combo_damage": ["Combo Damage", Upgrade.Category.DAMAGE, 30, "Damage grows by 10% of the combo's multiplier above ×1", 44000, 1.45],
	&"explosion": ["Explosion", Upgrade.Category.PROCS, 4, "10% chance a brick is explosive: it blasts the bricks around it when it breaks", 600000, 3.0],
	&"explosion_size": ["Explosion Size", Upgrade.Category.PROCS, 2, "Blasts reach 2 grid squares further", 540000, 3.0],
	&"explosion_damage": ["Explosion Damage", Upgrade.Category.PROCS, 30, "Blasts do +25% of the hit's damage", 140000, 1.4],
	&"cluster": ["Cluster", Upgrade.Category.PROCS, 1, "Explosive bricks are 2 × 2, blast wider and throw 1 × 1 explosives", 1400000, 1.0],
	&"payload": ["Payload", Upgrade.Category.PROCS, 1, "Explosive bricks are 4 × 4, blast wider still and throw 2 × 2 explosives", 12, 1.0],
	&"chain_lightning": ["Chain Lightning", Upgrade.Category.PROCS, 5, "6% chance a ball's hit arcs to 3 more bricks or grounds in the boss; away from the paddle, its static charge raises the chance", 2000, 5.0],
	&"static": ["Static", Upgrade.Category.PROCS, 5, "Static charge grows 2% a second faster", 1500, 8.0],
	&"capacitor": ["Capacitor", Upgrade.Category.PROCS, 4, "Static charge holds 10% more", 2500, 8.0],
	&"lightning_damage": ["Lightning Damage", Upgrade.Category.PROCS, 30, "Lightning does +50% of the hit's damage", 1200, 1.6],
	&"arcs": ["Arcs", Upgrade.Category.PROCS, 4, "Lightning jumps 2 bricks further", 3, 1.5],
	&"frag": ["Frag", Upgrade.Category.PROCS, 1, "The paddle loads the ball with a charge: its next brick hit throws 3 shards", 2000, 1.0],
	&"magazine": ["Magazine", Upgrade.Category.PROCS, 4, "The paddle loads one charge more", 8000, 8.0],
	&"shards": ["Shards", Upgrade.Category.PROCS, 3, "A frag throws 2 shards more", 6, 1.5],
	&"frag_damage": ["Frag Damage", Upgrade.Category.PROCS, 30, "Shards do +25% of the hit's damage", 1500, 1.4],
	&"burn": ["Burn", Upgrade.Category.PROCS, 1, "While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it", 270000, 1.0],
	&"kindling": ["Kindling", Upgrade.Category.PROCS, 5, "Burn starts 1 combo step sooner", 170000, 3.0],
	&"burn_damage": ["Burn Damage", Upgrade.Category.PROCS, 30, "Burns do +25% of the hit's damage", 44000, 1.4],
	&"ball_speed": ["Ball Speed", Upgrade.Category.HITS, 20, "+10% ball speed", 4500, 6.0],
	&"return_lane": ["Return Lane", Upgrade.Category.CONTROL, 3, "A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed", 900, 10.0],
	&"boss_rush": ["Boss Rush", Upgrade.Category.HITS, 5, "Each of a ball's hits on the boss adds 10 units a second to its speed, for the round", 12000, 8.0],
	&"booster_chance": ["Booster", Upgrade.Category.HITS, 5, "+1% chance a brick is a booster: a ball passes through it and speeds up", 10000, 8.0],
	&"booster_boost": ["Booster Speed", Upgrade.Category.HITS, 5, "A pass through a booster adds 25 units a second more", 15000, 8.0],
	&"booster_charges": ["Booster Charges", Upgrade.Category.HITS, 3, "A booster takes 1 more pass to break", 12000, 8.0],
	&"one_way": ["One-Way", Upgrade.Category.HITS, 3, "Boosters are one-way: a ball coming back bounces off, then the booster opens both ways for a while (0.5 s less a rank after the first)", 2600000, 3.0],
	&"shove": ["Shove", Upgrade.Category.CONTROL, 4, "+2% chance a brick is a shove brick: it pushes the field back a column when it breaks", 1700000, 3.0],
	&"shield": ["Shield", Upgrade.Category.CONTROL, 3, "One more layer behind the paddle that sends back a ball it missed, then grows back", 2500, 8.0],
	&"splitter_chance": ["Splitter", Upgrade.Category.HITS, 4, "4% chance a brick is a splitter: a ball that hits it splits in two (8 balls at most)", 25000, 4.0],
	&"splitter_hits": ["Splitter Health", Upgrade.Category.HITS, 4, "A splitter takes 1 more hit to break", 110000, 3.0],
	&"splitter_split": ["Splitter Split", Upgrade.Category.HITS, 1, "A broken splitter leaves 2 small ones in its place", 5, 1.0],
	&"boss_damage": ["Boss Damage", Upgrade.Category.DAMAGE, 40, "+25% damage to the boss", 250, 1.4],
	&"rampage": ["Rampage", Upgrade.Category.DAMAGE, 40, "+1% damage for every 10 bricks broken in the round", 3000, 1.4],
	&"boss_rampage": ["Boss Damage II", Upgrade.Category.DAMAGE, 30, "+1,000% damage to the boss for every 100 bricks broken in the round", 210000, 1.4],
	&"overtime": ["Overtime", Upgrade.Category.DAMAGE, 30, "+2% damage for every second of the round", 44000000, 1.4],
	&"bulwark": ["Bulwark", Upgrade.Category.DAMAGE, 30, "+10% damage for each Shield layer up", 40000, 1.4],
	&"boss_slow": ["Boss Slow", Upgrade.Category.CONTROL, 5, "A ball's hit on the boss holds the field's cycle 0.1 s longer, once a cycle", 400, 8.0],
	&"execute": ["Execute", Upgrade.Category.DAMAGE, 40, "+20% damage to a brick below half its HP", 8000, 1.4],
	&"opener": ["Opener", Upgrade.Category.DAMAGE, 40, "+25% damage on the first hit on an undamaged brick", 6000, 1.4],
	&"deep_strike": ["Deep Strike", Upgrade.Category.DAMAGE, 40, "+1% damage for each column a brick stands from the pattern's front", 12000, 1.4],
	&"regen": ["Regen", Upgrade.Category.CONTROL, 10, "A shrunk paddle grows back 2% of its length a second faster", 60, 5.0],
	&"recovery": ["Recovery", Upgrade.Category.CONTROL, 5, "A shrunk paddle starts growing back 0.5 s sooner", 100, 6.0],
	&"arena_size": ["Arena Size", Upgrade.Category.INCOME, 4, "+4 rows of arena: every column holds more bricks", 20000, 8.0],
	&"brick_density": ["Brick Density", Upgrade.Category.INCOME, 4, "The level's pattern packs tighter: more bricks a round", 4000000, 3.0],
	&"vault": ["Vault", Upgrade.Category.INCOME, 1, "Now and then a ring of bricks round a core that pays gold", 2000, 1.0],
	&"vault_rate": ["Vault Rate", Upgrade.Category.INCOME, 5, "Vaults come 25% more often", 20000, 8.0],
	&"cannon": ["Cannon", Upgrade.Category.PROCS, 5, "A cannon floats behind the paddle: a paddle hit fires it if it is behind the paddle, for half the ball's damage", 40000, 3.0],
	&"boss_damage_2": ["Boss Damage III", Upgrade.Category.DAMAGE, 30, "+100% damage to the boss", 2100000, 1.4],
	&"paddle_speed_2": ["Paddle Speed II", Upgrade.Category.CONTROL, 10, "+200% paddle speed", 110000, 3.0],
	&"long_field": ["Long Field", Upgrade.Category.INCOME, 5, "The field runs 10% longer before the boss: more bricks a round", 110000, 3.0],
	&"midas": ["Midas", Upgrade.Category.INCOME, 10, "+10% coins a round", 10, 1.5],
	&"cannon_pierce": ["Pierce", Upgrade.Category.PROCS, 3, "A cannon's shot goes through 1 brick more", 110000, 3.0],
	&"frag_damage_2": ["Frag Damage II", Upgrade.Category.PROCS, 30, "Shards do +100% of the hit's damage", 210000, 1.4],
	&"damage_2": ["Damage II", Upgrade.Category.DAMAGE, 40, "+5 damage a hit", 86000, 1.15],
	&"damage_percent_2": ["Damage % II", Upgrade.Category.DAMAGE, 40, "+100% damage", 750000, 1.35],
	&"shield_recharge": ["Shield Recharge", Upgrade.Category.CONTROL, 5, "A Shield layer grows back 1 s sooner", 380000, 3.0],
	&"bounty_2": ["Bounty II", Upgrade.Category.INCOME, 5, "+5 coins a brick broken", 380000, 3.0],
	&"black_hole": ["Black Hole", Upgrade.Category.PROCS, 1, "3 crits in a row open a black hole where the last landed: it eats balls and bricks, then spits the balls out at the back", 750000, 1.0],
	&"crit_damage_2": ["Crit Damage II", Upgrade.Category.DAMAGE, 30, "A crit does +100% damage more", 980000, 1.4],
	&"vault_size": ["Vault Size", Upgrade.Category.INCOME, 3, "A Vault's ring is a brick thicker", 500000, 3.0],
	&"cannon_frag": ["Cannon Frag", Upgrade.Category.PROCS, 1, "The paddle loads a cannon's shot with Frag's charges, as it loads a ball", 980000, 1.0],
	&"mass": ["Mass", Upgrade.Category.PROCS, 1, "A black hole grows twice as much for each ball it eats", 980000, 1.0],
	&"execute_2": ["Execute II", Upgrade.Category.DAMAGE, 30, "+100% damage to a brick below half its HP", 1400000, 1.4],
	&"regen_2": ["Regen II", Upgrade.Category.CONTROL, 10, "A shrunk paddle grows back 10% of its length a second faster", 540000, 3.0],
	&"vault_core": ["Vault Core", Upgrade.Category.INCOME, 4, "A Vault's core pays 1 gold more", 540000, 3.0],
	&"hair_trigger": ["Hair Trigger", Upgrade.Category.PROCS, 1, "2 crits in a row open a black hole", 1100000, 1.0],
	&"accretion": ["Accretion", Upgrade.Category.PROCS, 3, "A black hole grows 3% for each brick it breaks", 8, 1.5],
	&"damage_3": ["Damage III", Upgrade.Category.DAMAGE, 40, "+20 damage a hit", 660000, 1.15],
	&"burn_damage_2": ["Burn Damage II", Upgrade.Category.PROCS, 30, "Burns do +100% of the hit's damage", 2100000, 1.4],
	&"second_wind": ["Second Wind", Upgrade.Category.CONTROL, 3, "Once more a round, the last ball lost comes back", 25, 2.0],
	&"booster_boost_2": ["Booster Speed II", Upgrade.Category.HITS, 5, "A pass through a booster adds 100 units a second more", 1100000, 3.0],
	&"opener_2": ["Opener II", Upgrade.Category.DAMAGE, 30, "+100% damage on the first hit on an undamaged brick", 2700000, 1.4],
	&"lightning_damage_2": ["Lightning Damage II", Upgrade.Category.PROCS, 30, "Lightning does +200% of the hit's damage", 2100000, 1.6],
	&"boss_rush_2": ["Boss Rush II", Upgrade.Category.HITS, 5, "Each of a ball's hits on the boss adds 40 units a second to its speed, for the round", 1100000, 3.0],
	&"damage_percent_3": ["Damage % III", Upgrade.Category.DAMAGE, 30, "+400% damage", 5200000, 1.35],
	&"explosion_damage_2": ["Explosion Damage II", Upgrade.Category.PROCS, 30, "Blasts do +100% of the hit's damage", 5200000, 1.4],
	&"shove_force": ["Shove Force", Upgrade.Category.CONTROL, 3, "A shove brick pushes the field back 1 column more", 2600000, 3.0],
	&"combo_damage_2": ["Combo Damage II", Upgrade.Category.DAMAGE, 30, "Damage grows by 40% of the combo's multiplier above x1", 2700000, 1.45],
	&"gilded": ["Gilded Bricks", Upgrade.Category.INCOME, 5, "+1% chance a brick pays 1 gold when it breaks", 30, 1.5],
	&"damage_4": ["Damage IV", Upgrade.Category.DAMAGE, 40, "+80 damage a hit", 3800000, 1.15],
	&"boss_slow_2": ["Boss Slow II", Upgrade.Category.CONTROL, 5, "A ball's hit on the boss holds the field's cycle 0.5 s longer, once a cycle", 5000000, 3.0],
	&"bounty_3": ["Bounty III", Upgrade.Category.INCOME, 5, "+25 coins a brick broken", 5000000, 3.0],
	&"rebirth": ["Rebirth", Upgrade.Category.PROCS, 1, "Every 3rd brick a black hole breaks becomes a ball, spat out with the rest", 10000000, 1.0],
	&"deep_strike_2": ["Deep Strike II", Upgrade.Category.DAMAGE, 30, "+4% damage for each column a brick stands from the pattern's front", 6800000, 1.4],
	&"paddle_size_2": ["Paddle Size II", Upgrade.Category.CONTROL, 10, "+100% paddle length", 8000000, 3.0],
	&"overkill": ["Overkill", Upgrade.Category.DAMAGE, 4, "25% of the damage past a broken brick's HP goes to the ball's next brick hit", 20, 1.5],
	&"paddle_speed_3": ["Paddle Speed III", Upgrade.Category.CONTROL, 10, "+800% paddle speed", 22000000, 3.0],
	&"paddle_size_3": ["Paddle Size III", Upgrade.Category.CONTROL, 10, "+400% paddle length", 28000000, 3.0],
	&"arena_size_2": ["Arena Size II", Upgrade.Category.INCOME, 1, "+4 rows of arena: every column holds more bricks", 10000000, 1.0],
}
## The web (232 round 7, built by 294: one node per upgrade, four branches off the seed), by web node: its cell (column,
## row; the seed's is (0, 0)) and the node it hangs off, towards the seed. The scene lists the nodes in this order, which is one they can be bought in.
const DRAWN := {
	&"Damage": [Vector2i(0, 0)], &"Multiball": [Vector2i(-6, 0), &"Damage"],
	&"PaddleSpeed": [Vector2i(-6, 2), &"Multiball"], &"PaddleSize": [Vector2i(-6, 4), &"PaddleSpeed"],
	&"Guide": [Vector2i(-8, -2), &"Multiball"], &"BossDamage": [Vector2i(4, 0), &"Damage"],
	&"Frag": [Vector2i(0, 4), &"Damage"], &"Regen": [Vector2i(-8, 2), &"Multiball"],
	&"Recovery": [Vector2i(-10, 4), &"Regen"], &"BossSlow": [Vector2i(-4, 2), &"Multiball"],
	&"ChainLightning": [Vector2i(2, 6), &"Frag"], &"Combo": [Vector2i(0, -4), &"Damage"],
	&"FragDamage": [Vector2i(-2, 6), &"Frag"], &"Magazine": [Vector2i(-2, 8), &"FragDamage"],
	&"GuideBounces": [Vector2i(-10, -4), &"Guide"], &"ComboWindow": [Vector2i(-4, -6), &"Combo"],
	&"Bounty": [Vector2i(0, -6), &"Combo"], &"DamagePercent": [Vector2i(4, -2), &"BossDamage"],
	&"Static": [Vector2i(4, 8), &"ChainLightning"], &"LightningDamage": [Vector2i(2, 10), &"ChainLightning"],
	&"Vault": [Vector2i(-2, -8), &"Bounty"], &"BallSpeed": [Vector2i(6, -4), &"DamagePercent"],
	&"Opener": [Vector2i(4, 2), &"BossDamage"], &"Capacitor": [Vector2i(6, 10), &"Static"],
	&"Arcs": [Vector2i(4, 12), &"LightningDamage"], &"Rampage": [Vector2i(0, -8), &"Bounty"], &"ArenaSize": [Vector2i(2, -8), &"Rampage"],
	&"Crit": [Vector2i(6, 4), &"Opener"], &"Shards": [Vector2i(-4, 8), &"FragDamage"],
	&"Booster": [Vector2i(-6, -8), &"ComboWindow"], &"VaultRate": [Vector2i(-2, -10), &"Vault"],
	&"CritDamage": [Vector2i(10, 4), &"Crit"], &"Execute": [Vector2i(8, -4), &"BallSpeed"],
	&"BoosterSpeed": [Vector2i(-8, -10), &"Booster"], &"Cannon": [Vector2i(0, 10), &"Frag"],
	&"BossRush": [Vector2i(10, -4), &"Execute"], &"SplitterChance": [Vector2i(-2, 12), &"Cannon"],
	&"BoosterCharges": [Vector2i(-6, -10), &"Booster"], &"DeepStrike": [Vector2i(12, 2), &"CritDamage"],
	&"BossDamage2": [Vector2i(12, -2), &"BossRush"], &"SplitterHits": [Vector2i(-4, 14), &"SplitterChance"],
	&"Shield": [Vector2i(-14, 0), &"Multiball"], &"Bulwark": [Vector2i(-14, -2), &"Shield"], &"PaddleSpeed2": [Vector2i(-12, 2), &"Shield"],
	&"LongField": [Vector2i(0, -10), &"ArenaSize"], &"Midas": [Vector2i(-4, -12), &"VaultRate"],
	&"Pierce": [Vector2i(2, 12), &"Cannon"], &"Burn": [Vector2i(4, -6), &"Combo"],
	&"FragDamage2": [Vector2i(-4, 10), &"Magazine"], &"Damage2": [Vector2i(12, 0), &"BossDamage2"],
	&"Kindling": [Vector2i(4, -8), &"Burn"], &"BurnDamage": [Vector2i(6, -8), &"Burn"],
	&"DamagePercent2": [Vector2i(14, 2), &"Damage2"], &"SplitterSplit": [Vector2i(-6, 16), &"SplitterHits"],
	&"ReturnLane": [Vector2i(-16, -2), &"Shield"], &"ShieldRecharge": [Vector2i(-12, -2), &"Shield"],
	&"Bounty2": [Vector2i(2, -10), &"ArenaSize"], &"BlackHole": [Vector2i(0, 14), &"Cannon"],
	&"ComboDamage": [Vector2i(14, -2), &"Damage2"], &"CritDamage2": [Vector2i(16, 2), &"DamagePercent2"],
	&"VaultSize": [Vector2i(-2, -12), &"VaultRate"], &"CannonFrag": [Vector2i(4, 14), &"Pierce"],
	&"Mass": [Vector2i(-2, 16), &"BlackHole"], &"Explosion": [Vector2i(2, 16), &"BlackHole"],
	&"Execute2": [Vector2i(16, -2), &"ComboDamage"], &"ExplosionSize": [Vector2i(4, 18), &"Explosion"],
	&"ExplosionDamage": [Vector2i(2, 18), &"Explosion"], &"Regen2": [Vector2i(-16, 2), &"Shield"],
	&"VaultCore": [Vector2i(-2, -14), &"VaultSize"], &"HairTrigger": [Vector2i(-2, 18), &"BlackHole"],
	&"Cluster": [Vector2i(6, 20), &"ExplosionSize"], &"Accretion": [Vector2i(-4, 18), &"Mass"],
	&"Damage3": [Vector2i(18, 0), &"Execute2"], &"BossDamage3": [Vector2i(18, -2), &"Damage3"],
	&"BurnDamage2": [Vector2i(6, -10), &"BurnDamage"], &"SecondWind": [Vector2i(-18, -4), &"ReturnLane"],
	&"BoosterSpeed2": [Vector2i(-8, -12), &"BoosterSpeed"], &"Opener2": [Vector2i(18, 2), &"Damage3"],
	&"LightningDamage2": [Vector2i(6, 14), &"Arcs"], &"BossRush2": [Vector2i(20, -4), &"BossDamage3"],
	&"Shove": [Vector2i(-20, 0), &"Shield"], &"DamagePercent3": [Vector2i(22, -4), &"BossRush2"],
	&"ExplosionDamage2": [Vector2i(4, 20), &"ExplosionDamage"], &"ShoveForce": [Vector2i(-22, -2), &"Shove"],
	&"OneWay": [Vector2i(-6, -12), &"BoosterCharges"], &"ComboDamage2": [Vector2i(20, 4), &"Opener2"],
	&"Gilded": [Vector2i(-2, -16), &"VaultCore"], &"BrickDensity": [Vector2i(4, -10), &"ArenaSize"],
	&"Damage4": [Vector2i(24, -4), &"DamagePercent3"], &"BossSlow2": [Vector2i(-24, -4), &"ShoveForce"],
	&"Bounty3": [Vector2i(4, -12), &"BrickDensity"], &"Rebirth": [Vector2i(-6, 20), &"Accretion"],
	&"DeepStrike2": [Vector2i(24, 4), &"ComboDamage2"], &"PaddleSize2": [Vector2i(-24, 0), &"Shove"],
	&"Overkill": [Vector2i(26, 2), &"DeepStrike2"], &"Overtime": [Vector2i(26, -2), &"Damage4"],
	&"Payload": [Vector2i(8, 22), &"Cluster"], &"PaddleSpeed3": [Vector2i(-26, -2), &"PaddleSize2"],
	&"PaddleSize3": [Vector2i(-26, 2), &"PaddleSize2"], &"ArenaSize2": [Vector2i(2, -6), &"ArenaSize"],
}
## The category colours (docs/palette.md), by Upgrade.Category: coral, lemon, blue, gold, green.
const HUE := [Palette.DAMAGE, Palette.HITS, Palette.PLAYER, Palette.GOLD, Palette.CONTROL]
const WEB := Rect2(24, 88, 1232, 608)  ## the web view: the whole width under the top bar (mockup 049, round 6)
const SPACE := 0.06  ## Sfx spaces plays of one cue 15 ms apart in real time; wait this long before counting them
const PLAY: int = preload("res://src/level/level.gd").Phase.PLAY
const SUMMARY: int = preload("res://src/level/level.gd").Phase.SUMMARY

var t: Node
var main: Main
var heard: Array[StringName] = []


func run(p_t: Node) -> void:
	t = p_t
	var on_played := func(cue: StringName, _p: AudioStreamPlayer) -> void: heard.append(cue)
	Sfx.played.connect(on_played)
	await _boot()
	await _menu_into_hub()
	for save: String in ["fresh", "mid", "maxed"]:
		await _details(save)
	await _paths()
	await _max_and_poor()
	await _levels()
	await _round_trip()
	await _esc_and_back()
	await _double_clicks()
	await _settings()
	await _restart()
	Engine.time_scale = 1.0
	Sfx.played.disconnect(on_played)
	main.free()


func _boot() -> void:
	if main:
		main.free()
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await t.tree().process_frame


## A fresh save, the menu, Play clicked: level 1's round, one click heard. Then Esc and the pause panel's Upgrades:
## the hub, the seed selected.
func _menu_into_hub() -> void:
	var menu := _screen()
	await _quiet()
	await _click(menu.get_node("%Play"))
	await _heard_settle()
	t.check(_screen().scene_file_path == Main.PLAY and _play().get_child(-1).get("level") == 1 and not _hub().visible,
			"clicking Play opens level 1's round on a fresh save")
	t.check(heard.count(Sfx.CLICK) == 1, "clicking Play clicks once (heard %s)" % [heard])
	_key(KEY_ESCAPE)
	await _frames(2)
	await _click(_play().get_child(-1).find_child("Upgrades", true, false))
	await _frames(2)
	t.check(_hub().is_visible_in_tree(), "Esc, then the pause panel's Upgrades, opens the hub")
	t.check(_hub().selected == _web().seed_node(), "the hub opens with the seed selected, the one thing a new player can buy")
	t.check(_hub().find_children("*", "Label", true, false).all(func(l: Label) -> bool: return not l.is_visible_in_tree() or l.text in ["UPGRADES", "0", "PLAY"]),
			"the hub shows no words but its title, the coins and PLAY: no hints, names or prices")
	for c: Control in _screen().find_children("*", "Control", true, false):
		t.check(c.tooltip_text == "", "%s has no tooltip (main.gd: a tooltip costs a key press)" % c.name)
	var bar := _hub().get_node("Bar") as Control
	t.check(_web().get_global_rect() == WEB, "the web view takes the whole width under the top bar, %s (is %s)" % [WEB, _web().get_global_rect()])
	Progress.coins = 250000  # what the balance bot ends level 3 with
	await _frames(1)
	var play := _hub().get_node("Bar/PlayLevel") as Control
	t.check(bar.get_global_rect().end.x <= 1256.5 and play.get_global_rect().end.x <= 1256.5 and play.get_global_rect().position.x > (_hub().get_node("Bar/Coins") as Control).get_global_rect().end.x,
			"with 250000 coins the top bar still ends at x 1256, PLAY last (PLAY ends at %d)" % play.get_global_rect().end.x)


## Every node pointed at on a save, through the CRT: its card and its face read against the docs.
func _details(save: String) -> void:
	_seed(save)
	await _fresh_hub()
	var web := _web()
	var card: HubCard = _hub().get_node("Card")
	var card_price: UiPrice = card.get_node("%Price")
	t.check(web.nodes().map(func(n: HubNode) -> StringName: return n.name) == DRAWN.keys(), "the web's nodes are DRAWN's, in its order")
	for n in web.nodes():
		var row: Array = TABLE[n.upgrade.id]
		var what := "%s on a %s save" % [n.name, save]
		var drawn: Array = DRAWN.get(StringName(n.name), [null])
		t.check(n.cell == drawn[0], "%s sits at upgrades.md's cell %s (is %s)" % [what, drawn[0], n.cell])
		if web.state(n) == HubNode.State.LOCKED:
			t.check(not n.visible, "%s is locked, so it is hidden" % what)
			continue
		_web().refresh(n)  # the web is taller than the view: bring n into it, as the arrow keys would
		_mouse(n.get_global_rect().get_center())
		await _frames(1)
		t.check(card.visible, "pointing at %s shows its card" % what)
		var u := n.upgrade
		var r := Progress.rank(u)
		t.check((card.get_node("%Name") as Label).text == row[0] and u.title == row[0], "%s: the name is upgrades.md's %s" % [what, row[0]])
		t.check(u.category == row[1] and u.max_rank == row[2], "%s: the category and the copies are the table's" % what)
		# The node, its lit lines and the card's top edge all take Palette.of(meaning()).
		var hue: Color = HUE[row[1]]
		t.check(Palette.of(u.meaning()) == hue and (web.state(n) != HubNode.State.OWNED or n.border() == Palette.lit(hue)),
				"%s: the node's border is in art.md's %s" % [what, hue.to_html(false)])
		t.check((card.get_node("%Text") as Label).text.begins_with(row[3]), "%s: the effect is the table's \"%s\" (reads \"%s\")" % [what, row[3], (card.get_node("%Text") as Label).text])
		var maxed := r == u.max_rank
		var open := web.state(n) in [HubNode.State.AVAILABLE, HubNode.State.OWNED]
		var price: int = 0 if n.keyed and r == 0 else roundi(row[4] * pow(row[5], r - 1 if n.keyed else r))  # a key node's first copy costs its keys
		t.check(card_price.visible == not maxed, "%s: the card shows a price until it is maxed" % what)
		if not maxed:
			t.check(card_price.amount == price and (not n.keyed or r > 0 or card_price.text == UiPrice.keys(u.keys)),
					"%s: the next copy costs %s" % [what, card_price.text])
		var can := open and not maxed and Progress.keys() >= u.key_cost(r) and Progress.coins >= price
		t.check(card_price.dim == not can, "%s: the price is gold only when it can be bought now" % what)
		t.check(card.size.x >= 304 and WEB.grow(-HubCard.INSET + 0.5).encloses(card.get_global_rect())
				and not card.get_global_rect().intersects(n.get_global_rect()),
				"%s: the card is 304 wide or more (a long price widens it, art.md), inside the view and beside the node (%s)" % [what, card.get_global_rect()])


## Every path out from the seed to a leaf (a node nothing hangs off), bought node by node with clicks, each node
## by the first one it hangs off: after each buy the open nodes are exactly the unbought ones with a bought
## neighbour on the drawn web, and each first copy costs the table's first price (a key node's, its keys; a gold node's, in gold).
func _paths() -> void:
	var hung := []
	for k: StringName in DRAWN:
		hung.append_array(DRAWN[k].slice(1))
	for leaf: StringName in DRAWN:
		if leaf in hung:
			continue
		var path: Array[StringName] = [leaf]
		while DRAWN[path[0]].size() > 1:
			path.push_front(DRAWN[path[0]][1])
		_seed("fresh")
		Progress.coins = 1000000000000
		Progress.gold = 9999
		Progress.unlocked = Progress.level_count + 1  # every level cleared: 3 keys, enough for a path's key nodes (two at most)
		await _fresh_hub()
		for step: StringName in path:
			var n: HubNode = _web().get_node(String(step))
			_web().refresh(n)
			var before := Progress.gold if n.upgrade.in_gold else Progress.coins
			var price := 0 if n.upgrade.keys else roundi(TABLE[n.upgrade.id][4])  # a key upgrade's first copy costs its keys
			await _click(n)
			t.check(Progress.rank(n.upgrade) == 1 and before - (Progress.gold if n.upgrade.in_gold else Progress.coins) == price,
					"on the path to %s, a click on %s buys its first copy for %d" % [leaf, step, price])
			var want: Array[String] = []
			var owned := Progress.copies()
			for m in _web().nodes():
				var id := StringName(m.name)
				if id not in owned and _docs_neighbours(id).any(func(o: StringName) -> bool: return o in owned):
					want.append(m.name)
			var have: Array[String] = []
			for m in _web().nodes():
				if _web().state(m) == HubNode.State.AVAILABLE:
					have.append(m.name)
			want.sort()
			have.sort()
			t.check(have == want, "after buying %s on the path to %s, open are %s (open: %s)" % [step, leaf, want, have])


## The seed bought with clicks, a click with too few coins, undo by right click and by Backspace, and the cues of each.
func _max_and_poor() -> void:
	_seed("fresh")
	await _fresh_hub()
	var seed := _web().seed_node()
	var card: HubCard = _hub().get_node("Card")
	Progress.coins = 1
	await _quiet()
	await _click(seed)
	await _heard_settle()
	t.check(Progress.coins == 1 and Progress.rank(seed.upgrade) == 0, "a click with 1 coin on an 8-coin node buys nothing")
	t.check(heard == [Sfx.CANT_AFFORD], "it plays can't afford once and nothing else (heard %s)" % [heard])
	t.check(card.visible and (card.get_node("%Price") as UiPrice).dim, "the card under the pointer shows the price in grey")
	Progress.coins = 200
	await _quiet()
	await _click(seed)
	await _heard_settle()
	t.check(heard == [Sfx.BUY] and Progress.coins == 192, "buying the seed costs 8 and plays the buy cue once and nothing else (heard %s)" % [heard])
	t.check(_web().state(seed) == HubNode.State.OWNED and (card.get_node("%Price") as UiPrice).amount == 9,
			"once bought it is owned, and its card asks 9, its second copy's price")
	# A right click on it undoes it, through the CRT as the player sees it; a right drag that ends there too only pans.
	var pan := _web().pan
	await _quiet()
	await _right_click_at(seed.get_global_rect().get_center(), Vector2(40, 0))
	await _heard_settle()
	t.check(_web().owns(seed) and heard.is_empty() and _web().pan != pan, "a right drag from the seed pans and undoes nothing (heard %s)" % [heard])
	await _quiet()
	await _right_click_at(seed.get_global_rect().get_center())
	await _heard_settle()
	t.check(not _web().owns(seed) and Progress.coins == 200 and heard == [Sfx.PLACE_ITEM] and _hub().selected == seed,
			"a right click on the seed undoes it: the 8 come back, place item plays once and nothing else (heard %s)" % [heard])
	t.check((card.get_node("%Price") as UiPrice).amount == 8, "and its price falls back to 8")
	await _click(seed)
	await _quiet()
	_key(KEY_BACKSPACE)
	await _heard_settle()
	t.check(not _web().owns(seed) and Progress.coins == 200 and heard == [Sfx.PLACE_ITEM], "bought again, Backspace undoes it too (heard %s)" % [heard])
	await _quiet()
	await _click(seed)  # the seed again, so its neighbours show
	await _quiet()
	await _click(_web().get_node("Damage"))
	await _heard_settle()
	t.check(heard == [Sfx.BUY], "a click on a node on offer plays the buy cue once and no click (heard %s)" % [heard])


## The level dialog on a fresh save: PLAY opens it, level 1 alone can be picked, and Esc closes it.
func _levels() -> void:
	_seed("fresh")
	await _fresh_hub()
	var levels: LevelDialog = _hub().get_node("Levels")
	await _quiet()
	await _click(_hub().get_node("Bar/PlayLevel"))
	await _heard_settle()
	t.check(levels.visible and levels.level == 1 and heard == [Sfx.CLICK], "PLAY opens the dialog with level 1 picked, and clicks once (heard %s)" % [heard])
	t.check(levels.find_children("*", "Label", true, false).is_empty(), "the dialog has no title, names, key line or hints")
	for n in range(2, Progress.level_count + 1):
		t.check(not (levels.find_child("Level%d" % n, true, false) as Control).visible, "level %d, locked, has no card" % n)
	_key(KEY_ESCAPE)
	await _frames(1)
	t.check(not levels.visible and _hub().is_visible_in_tree(), "Esc closes the dialog and stays on the hub")


## Level 1 played for real from the hub, every brick broken by the rules, the Summary, Upgrades: the hub then shows
## the round's coins, level 2 picked, level 1 cleared, and the seed affordable.
func _round_trip() -> void:
	_seed("fresh")
	await _fresh_hub()
	var hub := _hub()
	await _click(hub.get_node("Bar/PlayLevel"))
	await _click(hub.get_node("Levels").find_child("Go", true, false))
	var level := _play().get_child(-1) as Control
	t.check(level != hub and level.get("level") == 1 and level.get("phase") == PLAY, "Play Level starts level 1's round")
	var round: Round = level.round
	for b in round.board.bricks.duplicate():
		while round.board.holds(b):
			round.hit_brick(b, Round.Cause.BALL, Vector2.RIGHT)
	await _summary_ready(level)
	t.check(round.reason == Round.End.CLEARED and Progress.unlocked == 2, "breaking every brick clears level 1 and unlocks level 2")
	var texts := _labels(level.get_node("Summary"))
	t.check(texts.has("LEVEL CLEARED"), "the Summary says LEVEL CLEARED")
	var earned := round.coins
	await _quiet()
	await _click(level.get_node("Summary").find_child("Upgrades", true, false))
	await _heard_settle()
	t.check(heard == [Sfx.CLICK], "Upgrades clicks once (heard %s)" % [heard])
	t.check(hub.is_visible_in_tree() and not is_instance_valid(level), "Upgrades goes back to the hub")
	var levels: LevelDialog = hub.get_node("Levels")
	t.check((hub.get_node("Bar/Coins") as UiPrice).amount == earned and Progress.coins == earned and earned >= 5, "the hub shows the %d coins the round paid" % earned)
	t.check(levels.level == 2 and Progress.is_unlocked(2) and Progress.is_cleared(1), "the new level 2 is picked and playable, and level 1 cleared")
	t.check(_web().buyable(_web().seed_node()), "the seed can be bought now")
	await _click(hub.get_node("Bar/PlayLevel"))
	await _click(levels.find_child("Level1", true, false))
	t.check(levels.level == 1, "a click on level 1 picks it")
	_key(KEY_ESCAPE)
	await _frames(1)


## Esc twice in one frame from every screen and state, and each back button.
func _esc_and_back() -> void:
	_seed("fresh")
	# Settings: one step to the menu, and the menu ignores the second.
	Main.show_settings()
	await _frames(2)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "Esc twice in Settings ends on the main menu")
	# The hub.
	Main.show_hub()
	await _frames(2)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "Esc twice in the hub ends on the main menu")
	# Play: Esc pauses and Esc resumes, so two leave it playing.
	var level := Main.show_level(1)
	await _frames(2)
	level.start(1)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(is_instance_valid(level) and level.is_visible_in_tree() and level.get("phase") == PLAY and not level.paused, "Esc twice during Play pauses and resumes it, and goes nowhere")
	# The Summary, before and after its panel shows.
	level.round._end(Round.End.LINE)
	await _frames(3)
	t.check(level.get("phase") == SUMMARY, "the round ends on the line")
	_key(KEY_ESCAPE)
	await _frames(1)
	t.check(_hub().is_visible_in_tree(), "Esc in the Summary, before its panel shows, goes to the hub")
	level = Main.show_level(1)
	await _frames(2)
	level.start(1)
	level.round._end(Round.End.LINE)
	await _summary_ready(level)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "two Esc in the Summary go hub, then menu")
	# Back buttons, each double-clicked where it is. They share a spot on every screen, so the second press would
	# land on the next screen's back button if main.gd did not drop it; two separate clicks go back twice.
	for where: String in ["settings", "hub", "summary"]:
		var back: Control
		var to := Main.MENU
		match where:
			"settings":
				Main.show_settings()
				await _frames(2)
				back = _screen().get_node("Bar/Back")
			"hub":
				Main.show_hub()
				await _frames(2)
				back = _hub().get_node("Bar/Back")
			"summary":
				level = Main.show_level(1)
				await _frames(2)
				level.start(1)
				level.round._end(Round.End.LINE)
				await _summary_ready(level)
				back = level.get_node("Summary/Back")
				to = Main.PLAY
		t.check(back.get_global_rect().position.is_equal_approx(UiTopBar.BACK), "the back button in %s is where every screen has it (%s)" % [where, back.get_global_rect().position])
		var at := back.get_global_rect().get_center()
		await _quiet()
		await _double_click_at(at)
		await _heard_settle()
		t.check(_screen().scene_file_path == to and (to == Main.MENU or _hub().is_visible_in_tree()), "the back button in %s, double-clicked, goes one step back" % where)
		t.check(heard.count(Sfx.CLICK) == 1, "the back button in %s clicks once (heard %s)" % [where, heard])
		Main.show_menu()
		await _frames(1)


## A double click on a button that changes the screen must not press what the next screen has under the cursor.
func _double_clicks() -> void:
	_seed("fresh")
	# PLAY in the top bar, double-clicked: the dialog opens, and the second press, on the dim, leaves it open.
	await _fresh_hub()
	var levels: LevelDialog = _hub().get_node("Levels")
	await _double_click_at((_hub().get_node("Bar/PlayLevel") as Control).get_global_rect().get_center())
	t.check(levels.visible, "a double click on PLAY opens the level dialog and leaves it open")
	# The dialog's PLAY, double-clicked: the arena is under it, where a click launches the ball.
	var at := (levels.find_child("Go", true, false) as Control).get_global_rect().get_center()
	await _double_click_at(at)
	var level := _play().get_child(-1) as Control
	t.check(level != _hub() and level.get("phase") == PLAY and level.round.held,
			"a double click on the dialog's PLAY opens the level; the second click must not launch the ball")
	await _click_at(at)
	t.check(not level.round.held, "a click after that launches it")
	level.round._end(Round.End.LINE)
	await _summary_ready(level)
	# Upgrades on the Summary, double-clicked: the web is under it.
	var seed := _web().seed_node()
	await _double_click_at((level.get_node("Summary").find_child("Upgrades", true, false) as Control).get_global_rect().get_center())
	t.check(_hub().is_visible_in_tree() and _hub().selected == seed, "a double click on Upgrades opens the hub and selects nothing new")
	Main.show_menu()
	await _frames(2)
	# Play on the menu, double-clicked: the level, and the second click launches nothing there.
	at = (_screen().get_node("%Play") as Control).get_global_rect().get_center()
	await _double_click_at(at)
	level = _play().get_child(-1) as Control if _screen() is Play else null
	t.check(level != null and level != _hub() and level.get("phase") == PLAY and level.round.held,
			"a double click on Play opens the level, its ball still on the paddle")
	Main.show_hub()
	await _frames(2)
	t.check(_hub().selected == _web().seed_node(), "the hub still has the seed selected (selected %s)" % _hub().selected.name)
	HubWeb.own_first(DRAWN.size())  # every node owned, so whichever is under the pointer is shown
	Progress.rank_changed.emit(_web().seed_node().upgrade)
	var combo := _web().get_node("Combo") as HubNode
	_web().move(at - combo.get_global_rect().get_center())  # a node under the pointer, wherever the layout puts them
	await _double_click_at(at)
	t.check(_hub().selected == combo, "a double click that starts in the hub is not dropped: the node under it is selected")
	Progress.ranks.clear()
	Progress.rank_changed.emit(_web().seed_node().upgrade)


## Settings by keyboard and by mouse: focus can't leave the screen, each control applies at once and clicks once.
func _settings() -> void:
	Main.show_menu()
	await _frames(2)
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	await _frames(2)
	var settings := _screen()
	t.check(settings.scene_file_path == Main.SETTINGS, "Down, Enter opens Settings")
	var cursor: Control = settings.get_node("Cursor")
	# Walk the focus with the arrows: it never lands where the cursor is off screen or hidden.
	for key: Key in [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN]:
		_key(key)
		await _frames(1)
		var owner := settings.get_viewport().gui_get_focus_owner()
		t.check(owner != null and settings.is_ancestor_of(owner), "after %s focus is still on a Settings control" % OS.get_keycode_string(key))
		t.check(cursor.visible and cursor.get_global_rect().position.x >= 0.0,
				"after %s the focus cursor shows on screen beside %s (at x %d)" %[OS.get_keycode_string(key), owner.name if owner else "nothing", cursor.get_global_rect().position.x])
	var crt: CheckBox = settings.get_node("%Crt")
	var calm: CheckBox = settings.get_node("%Calm")
	var music: HSlider = settings.get_node("%Music")
	var shader := main.crt.material as ShaderMaterial
	await _quiet()
	await _click(crt)
	await _heard_settle()
	t.check(not Settings.crt and shader.get_shader_parameter("enabled") == false, "a click on the CRT toggle turns the picture flat at once")
	t.check(heard == [Sfx.CLICK], "the toggle clicks once (heard %s)" % [heard])
	await _click(calm)
	t.check(Settings.reduce_flashing and is_equal_approx(main.env.glow_intensity, Main.GLOW), "a click on Reduce flashing turns it on; the glow at rest is unchanged")
	var track := music.get_global_rect()
	await _click_at(Vector2(track.position.x + 2, track.get_center().y))
	t.check(Settings.music_volume <= 0.05 and AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_MUSIC)) <= 0.05,
			"a click at the left end of the music track turns the music down on its bus (%.2f)" % Settings.music_volume)
	t.check((music.get_parent().get_node("Value") as Label).text == "%d%%" % roundi(Settings.music_volume * 100), "the percentage follows")
	await _click_at(Vector2(track.end.x - 2, track.get_center().y))
	t.check(Settings.music_volume >= 0.95, "a click at the right end turns it full up")
	await _click_at(track.get_center())
	var sound: HSlider = settings.get_node("%Sound")
	sound.grab_focus()
	_key(KEY_LEFT)
	t.check(is_equal_approx(Settings.sound_volume, 0.45) and is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_SOUND)), 0.45), "Left on Sound lowers the sound bus a step at once")


## A restart: a new Main on the same files keeps every setting, on the picture, the buses and the controls.
func _restart() -> void:
	var music := Settings.music_volume
	main.free()
	main = null
	Settings.use(Settings.path)
	await _boot()
	var shader := main.crt.material as ShaderMaterial
	t.check(not Settings.crt and shader.get_shader_parameter("enabled") == false, "after a restart the CRT is still off on the picture")
	t.check(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_MUSIC)), music)
			and is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_SOUND)), 0.45), "and the buses keep their volumes")
	Main.show_settings()
	await _frames(2)
	var s := _screen()
	t.check(not (s.get_node("%Crt") as CheckBox).button_pressed and (s.get_node("%Calm") as CheckBox).button_pressed
			and is_equal_approx((s.get_node("%Music") as HSlider).value, music), "and Settings shows them")
	Settings.crt = true


# --- Helpers ---------------------------------------------------------------------------------------------------

func _seed(save: String) -> void:
	Progress.use(Progress.path)
	Progress.reset()
	if save == "fresh":
		Progress.save()
		return
	var top := save == "maxed"
	Progress.coins = 99999 if top else 250
	Progress.unlocked = Levels.count() + 1 if top else 2
	HubWeb.own_first(DRAWN.size() if top else ceili(DRAWN.size() / 2.0), top)
	Progress.save()


## A new hub on the save as it is: back to the menu, then Play.
func _fresh_hub() -> void:
	Main.show_menu()
	await _frames(1)
	Main.show_hub()
	await _frames(2)


## Waits, at ten times the speed, for the round to end, the Summary's buttons to show and its tally to stop
## ticking: a check that counts cues after this must not hear a tally tick among them.
func _summary_ready(level: Control) -> void:
	Engine.time_scale = 10.0
	var started := Time.get_ticks_msec()
	while level.get("phase") != SUMMARY and Time.get_ticks_msec() - started < 5000:
		await t.tree().physics_frame
	while Time.get_ticks_msec() - started < 8000:
		var b := level.get_node("Summary").find_child("Upgrades", true, false) as Control
		if b and b.is_visible_in_tree() and not (level.get_node("Summary")._tween as Tween).is_running():
			break
		await t.tree().process_frame
	Engine.time_scale = 1.0
	await _frames(1)


func _screen() -> Node:
	return main.screen.get_child(main.screen.get_child_count() - 1)


func _play() -> Play:
	return _screen() as Play


func _hub() -> Control:
	return _screen().get_node("Hub")


func _web() -> HubWeb:
	return _hub().get_node("Web")



func _labels(under: Node) -> Array:
	return under.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _docs_neighbours(id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in DRAWN:
		if k == id:
			out.append_array(DRAWN[k].slice(1))
		elif id in DRAWN[k].slice(1):
			out.append(k)
	return out


func _frames(n: int) -> void:
	for i in n:
		await t.tree().process_frame


## Lets cues already queued go out, then forgets them.
func _quiet() -> void:
	await t.tree().create_timer(SPACE).timeout
	heard.clear()


func _heard_settle() -> void:
	await t.tree().create_timer(SPACE).timeout


## The window point the CRT shows the game's point `target` under: the inverse of Main's warp.
func _at(target: Vector2) -> Vector2:
	var p := target
	for i in 8:
		p += target - main._warp(p)
	return p


func _click(control: Control) -> void:
	await _click_at(control.get_global_rect().get_center())


## A left click at the game's point `at`, as the player sees it: a move there, a press and a release a frame apart.
## `second` makes it the second click of a double click.
func _click_at(at: Vector2, second := false) -> void:
	_mouse(at)
	for pressed: bool in [true, false]:
		_mouse(at, MOUSE_BUTTON_LEFT, pressed, second and pressed)
		await t.tree().process_frame


## Two clicks at `at` as the OS reports a double click: it marks the second press `double_click`.
func _double_click_at(at: Vector2) -> void:
	await _click_at(at)
	await _click_at(at, true)


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false, double := false) -> void:
	var event: InputEventMouse
	if button == MOUSE_BUTTON_NONE:
		event = InputEventMouseMotion.new()
	else:
		var click := InputEventMouseButton.new()
		click.button_index = button
		click.pressed = pressed
		click.double_click = double
		event = click
	event.position = _at(at)
	event.global_position = event.position
	t.get_viewport().push_input(event, true)


func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


## A right click at the game's point `at`: a move there and a press, then with `drag` a move by that much with the
## right button held, and the release where the pointer ends.
func _right_click_at(at: Vector2, drag := Vector2.ZERO) -> void:
	_mouse(at)
	_mouse(at, MOUSE_BUTTON_RIGHT, true)
	await t.tree().process_frame
	if drag:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_RIGHT
		move.position = _at(at + drag)
		move.global_position = move.position
		move.relative = move.position - _at(at)
		t.get_viewport().push_input(move, true)
		await t.tree().process_frame
	_mouse(at + drag, MOUSE_BUTTON_RIGHT, false)
	await t.tree().process_frame
