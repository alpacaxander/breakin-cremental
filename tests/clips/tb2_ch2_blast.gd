extends "res://tests/clips/tb2_ch1_rung.gd"
## Trailer 169, chapter 2a reworked (plan/187): the loop once on level 2 late, as tb2_ch2_loop, but with Explosion
## and Cluster in the place of Chain Lightning and its nodes (the key spent on Explosion, Cluster bought), so 2 x 2
## explosive bricks go off where arcs jumped; the round ends with a combo running, which cashes out into the
## Summary; the loop buys a Shove copy. The HUD's launch line is hidden: the trailer shows no control hints.
## It prints each blast (its reach: 128 is a 2 x 2's, 64 a 1 x 1 fragment's) and the combo running at the end.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch2_blast

const OUT := [&"ChainLightning", &"Arcs", &"LightningDamage", &"Static", &"Capacitor", &"Shove"]


func _init() -> void:
	seconds = 200.0
	level = 2
	start = 15  # two 2 x 2 blasts by 4 s (a sweep of seeds 1 to 24)
	quiet_breaks = true
	buy = "Shove"
	buys = 1  # its first copy, 900: the shove brick comes in


func record(main: Main) -> void:
	var names: Array = Phases.owned(2, 3).filter(func(n: StringName) -> bool: return n not in OUT)
	Hand.own(names + [&"CritDamage", &"Explosion", &"Cluster"])  # CritDamage: the link to Explosion
	phase = 0  # owned above; the base leaves the copies alone at 0
	_no_hint(main)
	await super.record(main)


## Keeps every HUD's launch line clear, each frame, for the whole clip.
func _no_hint(main: Main) -> void:
	while is_instance_valid(main):
		for hud: Node in main.find_children("*", "", true, false):
			if hud is LevelHud:
				(hud.get("_hint") as CanvasItem).self_modulate.a = 0.0
		await main.get_tree().process_frame


func _log(round: Round) -> void:
	super._log(round)
	round.exploded.connect(func(_p: Vector2, reach: float, bricks: Array[Brick]) -> void:
		if reach > 64.0:
			print("%6.2f blast reach %d, %d bricks" % [_t(), reach, bricks.size()]))
	var paid := [0]  # round.coins as the last combo ended
	round.combo_changed.connect(func(count: int, _m: int) -> void:
		if count == 0:
			paid[0] = round.coins)
	round.ended.connect(func(_why: Round.End) -> void:
		print("%6.2f ends with combo %d x%d running, its cash-out +%d" % [_t(), round.combo.count, round.combo.multiplier, round.coins - paid[0]]))
