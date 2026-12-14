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
	&"rear": [6, 1, 2, 14,  9, 1, 4, 14,  14, 1, 1, 14],
	&"ball": [4, 4, 8, 8,  0, 7, 2, 2],
	&"guide": [1, 10, 4, 4,  5, 7, 3, 3,  9, 4, 3, 3,  13, 2, 2, 2],
	&"combo": [0, 5, 2, 2,  4, 5, 2, 2,  2, 7, 2, 2,  0, 9, 2, 2,  4, 9, 2, 2,  8, 3, 7, 2,  13, 5, 2, 3,  8, 7, 7, 2,  8, 9, 2, 2,  8, 11, 7, 2],
	&"booster": [7, 0, 2, 5,  7, 11, 2, 5,  1, 7, 12, 2,  11, 5, 2, 2,  11, 9, 2, 2,  13, 7, 2, 2],
	&"splitter": [7, 2, 2, 12,  2, 5, 4, 4,  10, 5, 4, 4],
	&"tough": [5, 1, 6, 3,  5, 5, 6, 3,  5, 9, 6, 6],
	&"gold": [5, 1, 6, 1,  5, 2, 1, 4,  10, 2, 1, 4,  7, 3, 2, 2,  5, 6, 6, 9],
	&"knockback": [1, 3, 2, 2,  3, 5, 2, 2,  5, 7, 2, 2,  3, 9, 2, 2,  1, 11, 2, 2,  6, 3, 2, 2,  8, 5, 2, 2,  10, 7, 2, 2,  8, 9, 2, 2,  6, 11, 2, 2,  13, 1, 2, 14],
	&"power": [1, 3, 12, 1,  1, 10, 12, 1,  1, 4, 1, 6,  12, 4, 1, 6,  13, 5, 2, 4,  3, 5, 2, 4,  6, 5, 2, 4,  9, 5, 2, 4],
	&"zap": [8, 1, 5, 2,  6, 3, 5, 2,  4, 5, 5, 2,  3, 7, 10, 2,  5, 9, 5, 2,  4, 11, 4, 2,  3, 13, 3, 2],
	&"pierce": [3, 1, 3, 5,  3, 10, 3, 5,  8, 1, 3, 5,  8, 10, 3, 5,  0, 7, 12, 2,  12, 6, 4, 4],
	&"catch": [1, 1, 3, 14,  4, 1, 5, 2,  4, 13, 5, 2,  5, 6, 4, 4],
	&"cannon": [0, 5, 10, 4,  11, 6, 2, 2,  14, 6, 2, 2,  3, 9, 4, 3,  1, 12, 8, 2],
	&"black_hole": [13, 1, 2, 10,  1, 1, 12, 2,  1, 3, 2, 12,  3, 13, 8, 2,  9, 4, 2, 9,  4, 4, 5, 2,  4, 6, 2, 5,  6, 9, 2, 2],
	&"valve": [9, 0, 2, 16,  1, 1, 2, 3,  3, 3, 2, 3,  5, 5, 2, 3,  6, 7, 2, 2,  5, 8, 2, 3,  3, 10, 2, 3,  1, 12, 2, 3,  11, 7, 4, 2],
	&"volley": [1, 3, 2, 10,  6, 4, 2, 2,  6, 7, 2, 2,  6, 10, 2, 2,  11, 0, 4, 4,  11, 6, 4, 4,  11, 12, 4, 4],
	&"multiply": [0, 6, 4, 4,  4, 4, 2, 2,  6, 2, 2, 2,  8, 0, 2, 2,  4, 10, 2, 2,  6, 12, 2, 2,  8, 14, 2, 2,  11, 0, 4, 4,  11, 12, 4, 4],
	# Not upgrades: the level dialog's padlock (the dialog cuts its keyhole) and tick.
	&"lock": [4, 1, 8, 2,  3, 3, 2, 5,  11, 3, 2, 5,  2, 8, 12, 7],
	&"tick": [1, 6, 2, 4,  3, 8, 2, 4,  5, 10, 2, 4,  7, 8, 2, 4,  9, 6, 2, 4,  11, 4, 2, 4,  13, 2, 2, 4],
	&"blast": [4, 4, 8, 2,  4, 10, 8, 2,  4, 6, 2, 4,  10, 6, 2, 4,  7, 7, 2, 2,  0, 0, 2, 2,  14, 0, 2, 2,  0, 14, 2, 2,  14, 14, 2, 2,  7, 0, 2, 2,  7, 14, 2, 2,  0, 7, 2, 2,  14, 7, 2, 2],
}
## Badges: the same, on a 5 x 5 grid.
const S := {
	&"plus": [2, 0, 1, 5,  0, 2, 5, 1],
	&"fast": [2, 0, 1, 1,  3, 1, 1, 1,  0, 2, 5, 1,  3, 3, 1, 1,  2, 4, 1, 1],
	&"grow": [2, 0, 3, 1,  3, 1, 2, 1,  0, 2, 1, 1,  2, 2, 1, 1,  4, 2, 1, 1,  0, 3, 2, 1,  0, 4, 3, 1],
	&"clock": [0, 0, 5, 1,  0, 4, 5, 1,  0, 1, 1, 3,  4, 1, 1, 3,  2, 1, 1, 2],
	&"hp": [0, 0, 5, 1,  0, 2, 5, 1,  0, 4, 5, 1],
	&"damage": [1, 1, 1, 1,  3, 1, 1, 1,  2, 2, 1, 1,  1, 3, 1, 1,  3, 3, 1, 1],
	&"bounce": [0, 1, 1, 1,  1, 2, 1, 1,  2, 3, 1, 1,  3, 2, 1, 1,  4, 1, 1, 1],
	&"loop": [1, 0, 4, 1,  0, 1, 1, 3,  4, 1, 1, 3,  0, 4, 4, 1],
	&"freeze": [0, 0, 2, 5,  3, 0, 2, 5],
	&"pierce": [1, 0, 1, 5,  0, 2, 5, 1,  3, 1, 1, 1,  3, 3, 1, 1],
	&"pair": [0, 1, 2, 2,  3, 1, 2, 2,  0, 4, 5, 1],
	&"warp": [0, 0, 2, 2,  3, 3, 2, 2],
	&"burst": [0, 0, 1, 1,  4, 0, 1, 1,  0, 4, 1, 1,  4, 4, 1, 1,  1, 1, 3, 1,  1, 3, 3, 1,  1, 2, 1, 1,  3, 2, 1, 1],
}
## Upgrade id -> [primary, badge]. A primary's own id (such as &"seed") draws it with no badge.
const ICON := {
	&"paddle_size": [&"paddle", &"grow"],
	&"paddle_speed": [&"paddle", &"fast"],
	&"rear_paddle": [&"rear", &"fast"],
	&"multiball": [&"ball", &"plus"],
	&"guide": [&"guide", &"grow"],
	&"guide_bounces": [&"guide", &"bounce"],
	&"combo": [&"combo"],
	&"combo_window": [&"combo", &"clock"],
	&"combo_reach": [&"combo", &"grow"],
	&"spare_ball": [&"ball", &"loop"],
	&"pierce": [&"pierce", &"plus"],
	&"catch": [&"catch"],
	&"booster": [&"booster", &"plus"],
	&"booster_speed": [&"booster", &"fast"],
	&"cannon": [&"cannon"],
	&"cannon_pierce": [&"cannon", &"pierce"],
	&"booster_shot": [&"cannon", &"burst"],
	&"valve": [&"valve"],
	&"valve_duration": [&"valve", &"clock"],
	&"valve_kick": [&"valve", &"fast"],
	&"black_hole": [&"black_hole", &"plus"],
	&"black_hole_speed": [&"black_hole", &"fast"],
	&"wormhole": [&"black_hole", &"warp"],
	&"splitter": [&"splitter", &"plus"],
	&"splitter_health": [&"splitter", &"hp"],
	&"splitter_spread": [&"splitter", &"grow"],
	&"tough_brick": [&"tough", &"plus"],
	&"gold_brick": [&"gold", &"plus"],
	&"knockback_brick": [&"knockback", &"plus"],
	&"knockback_distance": [&"knockback", &"grow"],
	&"knockback_freeze": [&"knockback", &"freeze"],
	&"power_brick": [&"power", &"plus"],
	&"zap": [&"zap"],
	&"zap_range": [&"zap", &"grow"],
	&"zap_damage": [&"zap", &"damage"],
	&"blast": [&"blast"],
	&"volley": [&"volley"],
	&"multiply": [&"multiply"],
	&"blast_size": [&"blast", &"grow"],
	&"explosion_damage": [&"blast", &"damage"],
	&"shockwave": [&"blast", &"fast"],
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
