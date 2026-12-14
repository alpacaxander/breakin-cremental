class_name Palette
## Every colour in the game, copied from docs/palette.md. No other file may contain a colour value:
## tests/cases/layers.gd fails on a colour literal anywhere else, scenes and resources included. So a scene never
## sets a colour property in the inspector; its script assigns one of these in _ready.
##
## A colour here is the palette value, which is what an unlit thing shows. A lit thing (anything that should
## glow) is drawn in `lit(colour)`. See lit() for the rule.

# Neutrals. Slate never glows: every one of these is under the bloom threshold.
const BASE := Color("0e071b")  ## Background
const PANEL := Color("1a1932")  ## Backdrop grid, panel fill
const WALL := Color("2a2f4e")  ## Walls, disabled buttons, the web view's frame and dots
const BORDER := Color("424c6e")  ## Panel borders, locked nodes, unlit connections, empty rank pips
const PADDLE := Color("657392")  ## Paddle body
const TEXT_DIM := Color("92a1b9")  ## Secondary text
const TEXT := Color("c7cfdd")  ## Primary text
const CLEAR := Color(0, 0, 0, 0)  ## No fill

# Meanings: one hue per meaning, lit and dim. Dim is for inactive states (a locked node, an empty slot).
const BALL := Color("ffffff")  ## The ball and its trail, and nothing else
const PLAYER := Color("0cf1ff")  ## Cyan: paddle stripe, cursor, selection, buttons, Arena upgrade nodes
const PLAYER_DIM := Color("134c4c")
const PLACEABLE := Color("0098dc")  ## Blue: every placeable, the tray, Placeables upgrade nodes
const PLACEABLE_DIM := Color("00396d")
const COINS := Color("ffc825")  ## Gold: coin counter, pop-ups, gold bricks, prices, and the cool end of HEAT
const COINS_DIM := Color("8a4836")
const TIME := Color("99e65f")  ## Green: timer, hourglass bricks
const TIME_DIM := Color("1e6f50")
const ABILITY := Color("ffeb57")  ## Lemon: abilities (Zap, Blast) and their effects, Power Bricks, drops, Abilities upgrade nodes
const ABILITY_DIM := Color("bf6f4a")  ## Rust-tan: Endesga 64 has no darker lemon readable under TEXT
const DANGER := Color("ff0040")  ## Red: low-timer warning, ball-lost flash, "can't afford". Never for numbers
const DANGER_DIM := Color("891e2b")
const BRICKS := Color("ca52c9")  ## Magenta: Bricks upgrade nodes. Same value as a 1 HP brick
const BRICKS_DIM := Color("622461")

## Combo heat: the combo's fire, which every combo effect, its bar and its numbers take. It runs from gold (shared
## with coins at its cool end) through amber and orange to red as heat (Fx.heat_of) goes from 0 to 1, a stop at
## every third. Use fire(), never a stop by itself.
const HEAT: Array[Color] = [COINS, Color("ffa214"), Color("ed7614"), Color("ea323c")]
## The numbers' fire runs HEAT_TEXT_LAG behind the rest and stops at HEAT_TEXT, between amber and orange, well short
## of red (about 4.7:1 against the background, under the 7:1 text needs). Both were fitted to the mockup, whose fake
## glow washed its ×N toward yellow, so the plain palette colour at the same heat read warmer: with them the ×N's
## core green in the HUD shots (combos of 3, 12, 30, 80, 160) lands within a few of the mockup's. See fire_text().
const HEAT_TEXT_LAG := 0.2
const HEAT_TEXT := 0.44

## Plain brick colour by hits left: HP[0] is 1 HP, HP[3] is 4 and up. Use hp() to index it.
## No step may be a pale colour. Lit, a colour shows at the full brightness of its hue, so a pale one shows
## almost white, and rows of it outshine the ball (the top step was fdd2ed once). tests/shots/contracts.gd
## measures it.
const HP: Array[Color] = [Color("ca52c9"), Color("db3ffd"), Color("f389f5"), Color("7a09fa")]

## The meaning names a kind's `colour` and Upgrade.meaning() use, each with its lit and dim colour.
const MEANINGS: Dictionary = {
	&"player": [PLAYER, PLAYER_DIM],
	&"placeable": [PLACEABLE, PLACEABLE_DIM],
	&"coins": [COINS, COINS_DIM],
	&"time": [TIME, TIME_DIM],
	&"ability": [ABILITY, ABILITY_DIM],
	&"danger": [DANGER, DANGER_DIM],
	&"bricks": [BRICKS, BRICKS_DIM],
}

## A level's tint (levels/level.gd `tint`), by name: [the level screen's background, Setup's cell lines (unused
## since Setup went, ticket 031), the backdrop's light (its vignette and motif), its specks (the dust, the clusters, and the walls)]. Violet is the
## neutrals above. The others are darks picked in the backdrop mixer, not Endesga 64 (docs/palette.md).
const TINTS: Dictionary = {
	&"violet": [BASE, PANEL, WALL, WALL],
	&"sea": [Color("050f1c"), Color("0c2131"), Color("0c2e44"), Color("123448")],
	&"rust": [Color("120909"), Color("22120f"), Color("391f21"), Color("44261f")],
}

# Boosts for lit(). They were measured in the render spike at glow_intensity 0.06.
const LIT := 4.0  ## Shapes and big numbers: bricks, placeables, bars, the paddle stripe, text of 36 px and up
const LIT_BALL := 12.0  ## The ball and its trail. The strongest halo on screen; nothing else may use it
const LIT_TEXT := 8.0  ## Lit text under 36 px, which shows no halo at 4. Anything from 8 to 16 works
const LIT_FILL := 2.0  ## A lit fill with dark text on it (the primary button). At 4 the text washes out


## The colour to draw a lit thing in: `c` multiplied in linear light, so it lands over the bloom threshold and
## glows. The result has channels above 1 and works wherever a Color goes (ColorRect.color, draw_rect,
## StyleBoxFlat colours, a font colour override, modulate).
##
## Anything not passed through here keeps its palette value and does not glow. On screen a lit colour shows as
## the full-brightness version of its hue: exact for cyan, gold, lemon, red and white, brighter than the hex for
## the others (HP 1 shows as ff6afe, blue as 00b1ff, green as aaff6a).
static func lit(c: Color, boost := LIT) -> Color:
	var l := c.srgb_to_linear() * boost
	l.a = c.a
	return l.linear_to_srgb()


## A level's tint by name (see TINTS); an unknown name gives violet.
static func tint(name: StringName) -> Array:
	return TINTS.get(name, TINTS[&"violet"])


## The lit colour of a meaning, by name (see MEANINGS). An unknown name gives TEXT.
static func of(meaning: StringName) -> Color:
	return MEANINGS[meaning][0] if MEANINGS.has(meaning) else TEXT


## The dim colour of a meaning, by name. An unknown name gives BORDER.
static func dim(meaning: StringName) -> Color:
	return MEANINGS[meaning][1] if MEANINGS.has(meaning) else BORDER


## The combo's fire at `heat` (0 to 1, as Fx.heat_of gives it): a palette colour blended between the two HEAT
## stops around it, held at `top` and above. Light it as any palette colour: lit(fire(heat)).
# ponytail: blended in sRGB, as the mockup does. If the blends muddy against abilities or danger, snap to the stop.
static func fire(heat: float, top := 1.0) -> Color:
	var at := clampf(minf(heat, top), 0.0, 1.0) * (HEAT.size() - 1)
	var i := mini(int(at), HEAT.size() - 2)
	return HEAT[i].lerp(HEAT[i + 1], at - i)


## The fire of the combo's numbers and words: fire() HEAT_TEXT_LAG behind, held at HEAT_TEXT. Gold to a combo of
## about 7, then warming, held between amber and orange from about 66 up.
static func fire_text(heat: float) -> Color:
	return fire(heat - HEAT_TEXT_LAG, HEAT_TEXT)


## The colour of a plain brick with `hits_left` HP. 0 or less gives the 1 HP colour, 4 and up share the top step.
static func hp(hits_left: int) -> Color:
	return HP[clampi(hits_left, 1, HP.size()) - 1]


## The palette colour of a brick: its kind's meaning if it has a kind with one (a special brick, a Splitter), else
## its HP step, as for the tough brick, whose kind has no colour. The board, the thumbnail, the legend and the
## break particles all use this, so they always agree.
static func brick(b: Brick) -> Color:
	var kind := Kinds.of(b.kind)
	return of(kind.colour) if kind and kind.colour else hp(b.hp)


## The palette colour a kind is listed in (a swatch in the Summary's list): its meaning, or for a brick
## kind with none (the tough brick), the HP step it starts at.
static func kind(k: Kind) -> Color:
	return hp((k as BrickKind).hp) if k is BrickKind and not k.colour else of(k.colour)


## The colour to draw a brick in on the board: lit(brick(b)). Every brick is lit at the same boost, so the HP
## steps differ on screen by hue, not by brightness (1 HP shows as ff6afe, 2 as dd40ff, 3 as fd8fff, 4 as
## 7d09ff). This is the one place to change if 1 HP bricks should be drawn dimmer or unlit.
static func lit_brick(b: Brick) -> Color:
	return lit(brick(b))
