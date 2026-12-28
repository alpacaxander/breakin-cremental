class_name UpgradeIcon
extends RefCounted
## The upgrade web's pixel icons, ported from the approved mockup (upgrade-web-v2.html): a primary glyph for the
## upgrade's mechanic (docs/design/upgrades.md, "Terms": one glyph per mechanic), on a 16-unit grid, and an optional 5 x 5 badge for what it changes, set bottom right
## on a 7 x 7 cut-out at (11, 11) that reaches 2 units past the glyph's square. Rects only: no circles, no fonts.
## ponytail: the mockup's half-tone tail pixel on the ball is dropped; add an alpha per rect if it's missed.

## Primary glyphs: flat [x, y, w, h, x, y, w, h, ...] on a 16 x 16 grid.
const P := {
	&"seed": [3, 3, 10, 1,  3, 12, 10, 1,  3, 4, 1, 8,  12, 4, 1, 8,  6, 6, 4, 4,  7, 1, 2, 2,  7, 13, 2, 2,  1, 7, 2, 2,  13, 7, 2, 2],
	&"paddle": [3, 1, 5, 14,  9, 1, 2, 14],
	&"guide": [1, 10, 4, 4,  5, 7, 3, 3,  9, 4, 3, 3,  13, 2, 2, 2],
	&"ball": [4, 4, 8, 8,  0, 7, 2, 2],
	&"damage": [6, 6, 4, 4,  7, 1, 2, 4,  7, 11, 2, 4,  1, 7, 4, 2,  11, 7, 4, 2,  3, 3, 2, 2,  11, 3, 2, 2,  3, 11, 2, 2,  11, 11, 2, 2],
	&"crit": [3, 3, 10, 10,  0, 0, 2, 2,  14, 1, 2, 2,  0, 14, 2, 2,  7, 0, 2, 1],
	&"blast": [4, 4, 8, 2,  4, 10, 8, 2,  4, 6, 2, 4,  10, 6, 2, 4,  7, 7, 2, 2,  0, 0, 2, 2,  14, 0, 2, 2,  0, 14, 2, 2,  14, 14, 2, 2,  7, 0, 2, 2,  7, 14, 2, 2,  0, 7, 2, 2,  14, 7, 2, 2],
	&"zap": [8, 1, 5, 2,  6, 3, 5, 2,  4, 5, 5, 2,  3, 7, 10, 2,  5, 9, 5, 2,  4, 11, 4, 2,  3, 13, 3, 2],
	&"frag": [6, 6, 4, 4,  1, 1, 3, 2,  2, 3, 2, 1,  12, 1, 3, 2,  12, 3, 2, 1,  1, 13, 3, 2,  2, 12, 2, 1,  12, 13, 3, 2,  12, 12, 2, 1,  7, 0, 2, 3,  7, 13, 2, 3],
	&"burn": [7, 1, 2, 2,  6, 3, 4, 2,  5, 5, 6, 2,  4, 7, 8, 2,  4, 9, 3, 1,  9, 9, 3, 1,  3, 10, 4, 3,  9, 10, 4, 3,  4, 13, 8, 2],  # a stepped flame, its core cut out
	&"booster": [7, 0, 2, 5,  7, 11, 2, 5,  1, 7, 12, 2,  11, 5, 2, 2,  11, 9, 2, 2,  13, 7, 2, 2],
	&"lane": [1, 1, 3, 14,  7, 1, 1, 2,  7, 5, 1, 2,  7, 9, 1, 2,  7, 13, 1, 2,  10, 6, 4, 4],  # the paddle, a dashed lane and a ball
	&"shove": [1, 3, 2, 2,  3, 5, 2, 2,  5, 7, 2, 2,  3, 9, 2, 2,  1, 11, 2, 2,  6, 3, 2, 2,  8, 5, 2, 2,  10, 7, 2, 2,  8, 9, 2, 2,  6, 11, 2, 2,  13, 1, 2, 14],  # the Knockback's: two chevrons into a wall
	&"splitter": [7, 2, 2, 12,  2, 5, 4, 4,  10, 5, 4, 4],  # the cut Splitter's: a brick between two balls
	&"coin": [7, 1, 2, 2,  5, 3, 6, 2,  3, 5, 10, 2,  1, 7, 14, 2,  3, 9, 10, 2,  5, 11, 6, 2,  7, 13, 2, 2],  # the coin: a square turned 45°, stepped
	&"shield": [0, 1, 2, 14,  3, 1, 2, 14,  6, 1, 2, 14,  9, 1, 4, 14,  14, 1, 2, 14],  # three layers behind a paddle
	&"arena": [0, 0, 16, 2,  0, 14, 16, 2,  0, 2, 2, 12,  14, 2, 2, 12,  5, 4, 2, 6,  9, 4, 2, 6],  # the arena's walls round two bricks
	&"vault": [0, 0, 4, 4,  6, 0, 4, 4,  12, 0, 4, 4,  0, 6, 4, 4,  12, 6, 4, 4,  0, 12, 4, 4,  6, 12, 4, 4,  12, 12, 4, 4,  6, 6, 4, 4],  # the Vault: a core in its ring of squares
	&"hole": [0, 0, 16, 2,  0, 14, 16, 2,  0, 2, 2, 12,  14, 2, 2, 12,  4, 4, 8, 1,  4, 11, 8, 1,  4, 5, 1, 6,  11, 5, 1, 6,  7, 7, 2, 2],  # the Black hole: its frame, a ring falling in, the centre
	&"cannon": [0, 5, 5, 6,  6, 5, 5, 6,  11, 5, 5, 2,  11, 9, 5, 2],  # 270's Breech: the block, the barrel and its open bore
	&"combo": [0, 5, 2, 2,  4, 5, 2, 2,  2, 7, 2, 2,  0, 9, 2, 2,  4, 9, 2, 2,  8, 3, 7, 2,  13, 5, 2, 3,  8, 7, 7, 2,  8, 9, 2, 2,  8, 11, 7, 2],
	# Not upgrades: the level dialog's padlock (the dialog cuts its keyhole) and tick, and the card's arrow.
	&"lock": [4, 1, 8, 2,  3, 3, 2, 5,  11, 3, 2, 5,  2, 8, 12, 7],
	&"tick": [1, 6, 2, 4,  3, 8, 2, 4,  5, 10, 2, 4,  7, 8, 2, 4,  9, 6, 2, 4,  11, 4, 2, 4,  13, 2, 2, 4],
	&"arrow": [1, 7, 9, 2,  8, 3, 2, 2,  10, 5, 2, 2,  12, 7, 2, 2,  10, 9, 2, 2,  8, 11, 2, 2],  # the card's value row, now to next
}
## Badges: the same, on a 5 x 5 grid.
const S := {
	&"plus": [2, 0, 1, 5,  0, 2, 5, 1],
	&"fast": [2, 0, 1, 1,  3, 1, 1, 1,  0, 2, 5, 1,  3, 3, 1, 1,  2, 4, 1, 1],
	&"grow": [2, 0, 3, 1,  3, 1, 2, 1,  0, 2, 1, 1,  2, 2, 1, 1,  4, 2, 1, 1,  0, 3, 2, 1,  0, 4, 3, 1],
	&"clock": [0, 0, 5, 1,  0, 4, 5, 1,  0, 1, 1, 3,  4, 1, 1, 3,  2, 1, 1, 2],
	&"pair": [0, 1, 2, 2,  3, 1, 2, 2,  0, 4, 5, 1],
	&"hit": [1, 1, 3, 3,  0, 0, 1, 1,  4, 0, 1, 1,  0, 4, 1, 1,  4, 4, 1, 1],  # the damage glyph, small
	&"hp": [0, 0, 5, 1,  0, 2, 5, 1,  0, 4, 5, 1],  # three bars: more hits
	&"cell": [1, 0, 3, 1,  0, 1, 5, 1,  0, 4, 5, 1,  0, 2, 1, 2,  4, 2, 1, 2,  2, 2, 1, 2],  # a battery, charged
	&"bounce": [0, 1, 1, 1,  1, 2, 1, 1,  2, 3, 1, 1,  3, 2, 1, 1,  4, 1, 1, 1],
}
## Upgrade id -> [primary, badge]. A primary's own id (such as &"seed") draws it with no badge.
const ICON := {
	&"paddle_size": [&"paddle", &"grow"],
	&"paddle_speed": [&"paddle", &"fast"],
	&"multiball": [&"ball", &"plus"],
	&"guide": [&"guide", &"grow"],
	&"guide_bounces": [&"guide", &"bounce"],
	&"combo": [&"combo"],
	&"combo_window": [&"combo", &"clock"],
	&"damage": [&"damage", &"plus"],
	&"damage_percent": [&"damage", &"grow"],
	&"crit": [&"crit", &"plus"],
	&"crit_damage": [&"crit", &"grow"],
	# ponytail: 139's five reuse glyphs and badges as placeholders; their own glyphs come with 141's web mockup
	&"boss_damage": [&"damage", &"hp"],
	&"execute": [&"damage", &"hit"],
	&"opener": [&"damage", &"fast"],
	&"deep_strike": [&"arena", &"hit"],
	&"boss_slow": [&"arena", &"clock"],
	&"combo_damage": [&"combo", &"grow"],
	&"explosion": [&"blast", &"plus"],
	&"explosion_size": [&"blast", &"grow"],
	&"explosion_damage": [&"blast", &"hit"],
	&"cluster": [&"blast", &"pair"],
	&"payload": [&"blast", &"hp"],
	&"chain_lightning": [&"zap", &"plus"],
	&"static": [&"zap", &"fast"],
	&"capacitor": [&"zap", &"cell"],
	&"lightning_damage": [&"zap", &"hit"],
	&"arcs": [&"zap", &"grow"],
	&"frag": [&"frag", &"plus"],
	&"shards": [&"frag", &"grow"],
	&"magazine": [&"frag", &"cell"],
	&"frag_damage": [&"frag", &"hit"],
	&"burn": [&"burn", &"plus"],
	&"kindling": [&"burn", &"fast"],
	&"burn_damage": [&"burn", &"hit"],
	&"ball_speed": [&"booster", &"plus"],
	&"return_lane": [&"lane"],
	&"boss_rush": [&"booster", &"hit"],
	&"booster_chance": [&"booster", &"grow"],  # ponytail: placeholders, as 139's; their own glyphs come with 141's web mockup
	&"booster_boost": [&"booster", &"fast"],
	&"booster_charges": [&"booster", &"cell"],
	&"one_way": [&"booster", &"clock"],
	&"shove": [&"shove", &"plus"],
	&"shield": [&"shield"],
	&"splitter_chance": [&"splitter", &"plus"],
	&"splitter_hits": [&"splitter", &"hp"],
	&"splitter_split": [&"splitter", &"pair"],
	&"bounty": [&"coin", &"plus"],
	&"arena_size": [&"arena", &"grow"],
	&"brick_density": [&"arena", &"plus"],
	&"vault": [&"vault"],
	&"regen": [&"paddle", &"cell"],
	&"recovery": [&"paddle", &"clock"],
	&"black_hole": [&"hole", &"plus"],
	&"hair_trigger": [&"hole", &"fast"],
	&"mass": [&"hole", &"grow"],
	&"accretion": [&"hole", &"hit"],
	&"rebirth": [&"hole", &"pair"],
	&"cannon": [&"cannon", &"plus"],
	&"cannon_pierce": [&"cannon", &"grow"],
	&"cannon_frag": [&"cannon", &"pair"],
	# ponytail: a tier (292) draws its stat's icon; a tier badge, if the web needs one, comes with 294
	&"booster_boost_2": [&"booster", &"fast"],
	&"boss_damage_2": [&"damage", &"hp"],
	&"boss_damage_3": [&"damage", &"hp"],
	&"boss_damage_4": [&"damage", &"hp"],
	&"boss_rush_2": [&"booster", &"hit"],
	&"boss_slow_2": [&"arena", &"clock"],
	&"bounty_2": [&"coin", &"plus"],
	&"bounty_3": [&"coin", &"plus"],
	&"burn_damage_2": [&"burn", &"hit"],
	&"combo_damage_2": [&"combo", &"grow"],
	&"crit_damage_2": [&"crit", &"grow"],
	&"damage_2": [&"damage", &"plus"],
	&"damage_3": [&"damage", &"plus"],
	&"damage_4": [&"damage", &"plus"],
	&"damage_percent_2": [&"damage", &"grow"],
	&"damage_percent_3": [&"damage", &"grow"],
	&"deep_strike_2": [&"arena", &"hit"],
	&"execute_2": [&"damage", &"hit"],
	&"explosion_damage_2": [&"blast", &"hit"],
	&"frag_damage_2": [&"frag", &"hit"],
	&"lightning_damage_2": [&"zap", &"hit"],
	&"opener_2": [&"damage", &"fast"],
	&"paddle_size_2": [&"paddle", &"grow"],
	&"paddle_size_3": [&"paddle", &"grow"],
	&"paddle_speed_2": [&"paddle", &"fast"],
	&"paddle_speed_3": [&"paddle", &"fast"],
	&"regen_2": [&"paddle", &"cell"],
	# ponytail: 293's reuse glyphs and badges as placeholders, as 139's did
	&"overkill": [&"damage", &"pair"],
	&"midas": [&"coin", &"grow"],
	&"gilded": [&"coin", &"hp"],
	&"second_wind": [&"ball", &"plus"],
	&"vault_rate": [&"vault", &"plus"],
	&"vault_size": [&"vault", &"grow"],
	&"vault_core": [&"vault", &"hp"],
	&"long_field": [&"arena", &"pair"],
	&"shield_recharge": [&"shield", &"clock"],
	&"shove_force": [&"shove", &"grow"],
}


static func has(upgrade: StringName) -> bool:
	return ICON.has(upgrade)


## Draws `upgrade`'s glyph into `rect` (its shorter side is 16 units) in `ink`, and its badge, if any, on a `cut`
## square bottom right. The badge reaches 2 units past `rect`, as in the mockup.
static func draw(ci: CanvasItem, upgrade: StringName, rect: Rect2, ink: Color, cut: Color) -> void:
	var pair: Array = ICON.get(upgrade, [upgrade])
	if not P.has(pair[0]):
		return
	var u := minf(rect.size.x, rect.size.y) / 16.0
	_rects(ci, P[pair[0]], rect.position, u, ink)
	if pair.size() > 1:
		ci.draw_rect(Rect2(rect.position + Vector2(11, 11) * u, Vector2(7, 7) * u), cut)
		_rects(ci, S[pair[1]], rect.position + Vector2(12, 12) * u, u, ink)


static func _rects(ci: CanvasItem, r: Array, at: Vector2, u: float, ink: Color) -> void:
	for i in range(0, r.size(), 4):
		ci.draw_rect(Rect2(at + Vector2(r[i], r[i + 1]) * u, Vector2(r[i + 2], r[i + 3]) * u), ink)
