class_name Fx
extends Node2D
## Everything that decorates a round and changes nothing in it: particles, shockwaves, light pools, the ball
## trail, coin pop-ups (outside a combo), screen shake, freezes, flashes, and the bloom that climbs with the combo
## (docs/art.md, "Effects"). It is built only from a round's signals and the state it reads from the round.
##
## THE SEAM WITH THE LEVEL SCREEN. The level screen owns everything outside src/level/fx/ and does seven things:
##   1. It has one Fx node, a Node2D with this script, as the last child of its Arena node. Arena sits at
##      LevelArena.ORIGIN with scale Board.zoom(), so Fx and its children draw in round units (see Board). Text is
##      the exception: a pop-up is placed in units but scaled back by 1 / zoom, so it keeps its pixel size.
##   2. It calls watch(round) once, when Play starts, with the round it is about to step, and clear() when that
##      round is thrown away (Retry, leaving the level).
##   3. On a physics tick where `frozen` is true it does not call Round.step.
##   4. Every frame it sets Arena's position to LevelArena.ORIGIN + shake.
##   5. It keeps what it draws inside Arena at these z_index values, so Fx can put its own children between
##      them: the backdrop grid at 0, bricks, placed items and the paddle at 10, balls at 20. Arena and the Fx
##      node themselves stay at z_index 0.
##   6. It gives Hud and Summary a z_index of 100. z_index sorts across the whole canvas layer, not
##      inside a parent, so without this anything in Arena above 0 would draw over the Summary.
##   7. Its root script has the three members a test or a shot drives it with (see play.gd): `round`, `fx` and
##      `start(seed)`. So an effect can be set off on the real screen:
##          var level := Main.show_level(1)
##          level.start(7)
##          level.round.blast(Vector2i(55, 3), 64.0)
## Fx's side of it: its children use z_index 1 to 99 and nothing else: 4 for the combo fire (fire.gd), 5 for
## light pools (under the bricks), 15 for particles and shockwaves, 18 for
## pop-ups and 19 for the trail. So no
## effect, a flash included, covers the HUD or the Summary, and none covers a ball. Pop-up text uses
## UiTheme.numbers() and UiTheme.number_size(), because no theme reaches a Node2D's children.
## Fx also calls Main.set_bloom as the combo climbs, reads Settings.reduce_flashing, and presents the hints' arena
## place (Hints.text(&"arena"), see hint()), which it redraws every frame anyway. It never changes the round,
## the HUD or anything else the level screen draws. The HUD's cash-out (G2) draws its own effects and asks Fx
## only for a bloom and a shake, through kick(), which the level screen connects to LevelHud.smashed.
##
## WHAT IS IN HERE. One script and five layers, each drawn from a plain list. There is no scene per effect.
##   squares   every particle, in fixed arrays of PARTICLES that are written round and round, so there are
##             never more. What a frame's breaks ask for is thinned evenly to DEBRIS (see _process).
##   shapes    a rectangle that grows and fades: a shockwave, an item's pulse, the outline
##             closing on a brick a Refresh brought back, the Zap's bolt, the ring where the paddle caught a drop,
##             the red bar where a ball left, the plus that flares on a multiplier step
##   marks     the same, but small and many: the flash of a brick a ball hit or a
##             Refresh brought back, and the combo's mark with its doublings. Kept apart, so a run of them never
##             pushes a shockwave out
##   pools     the light under an explosion
##   pops      "+12" and "+5s", and the arena's hint ("CATCH IT")
##   stamp     a combo milestone's count, behind the bricks with "COMBO" over it, in screen px (_stamp)
##   the trail is drawn from where each ball was on the last physics ticks.
## Every layer is clipped to the inside of the walls. Which signal sets off what is in the _on_ functions below;
## the numbers are the constants that follow.
## FADES. A lit colour is its palette colour times a strength (see _lit), and a fade lowers the strength, not
## the alpha: the picture shows every over-bright colour at its full hue, so a lit colour at half alpha looks
## the same as at full. Above a strength of 1 a thing glows less and less; under 1 it turns see-through.
## A strength under 1 is not what shows: 2D is blended in linear light (HDR), so over the dark backdrop an alpha a
## shows about √a of the way to its colour (0.15 shows 0.4). The stamp and the HUD's faint combo, which
## are meant to show a given share, are drawn at that share to the power SCREEN_GAMMA.
## `heat` is how far the combo is up its curve, 0 to 1 (heat_of). Squares, shockwaves, the shake (but a break's)
## and the bloom all grow with it, and a ball's hit in a combo gets the combo's mark (_mark), a ring and squares in
## the combo's fire (Palette.fire: gold to red as the heat climbs) that grow with it too. Past the heat's top the
## mark keeps growing by its doublings.
## A freeze, a shake and a flash (a kick on top of the bloom) come with an explosion; a Zap freezes and shakes;
## a lost ball and the last brick of a clear shake, and the clear flashes; a combo milestone does all three (F,
## _mark_milestone), stamping its count behind the bricks. Nothing else freezes the game: a caught
## drop is a reward, not a hit, so it has a ring and squares and no shake.
## Reduce flashing drops the light pools, the flashes and the red bar, halves the shake, and draws the Zap's
## bolt and a hit brick's flash no brighter than a brick. Shockwaves, squares, pop-ups and the trail stay.
## A moving level's step lands with a small shake and squares off its bricks' paddle-side faces (_land); the glow
## before it and the slide are LevelArena's, timed by the SHIFT_ constants here.
## A hit on the boss shoves it (LevelArena draws the shove, squash, punch and lit strip from boss_hit, by the BOSS_
## constants here), with big chips and a shake; its kill slows everything here to KILL_PACE as it swells, then it
## explodes, in place of the clear's rings.
## Left without an effect: a wall bounce (the wall is slate, and white is the ball's), the Shockwave upgrade
## (the ball it throws leaves with a longer trail, as any boosted ball does), and a drop made or missed (the
## arena draws the drop).

# The combo.
const COMBO_TOP := 160  ## The combo count at which the effects are at their biggest
const COMBO_CURVE := 0.5  ## heat = (share of the way to COMBO_TOP) to this power. Under 1 rises fast, then eases
## The share of set_bloom's range the heat alone reaches. The rest is left to the flashes, so that a blast at the
## top of a combo still lights the screen.
const HEAT_BLOOM := 0.7
const BLOOM_RISE := 6.0  ## How fast the bloom follows the heat up, in set_bloom's 0..1 a second
const BLOOM_FALL := 2.0  ## and back down when the combo ends: half a second from the top
const FADE := 2.0  ## A fading thing's strength falls as (what is left of its life) to this power
## To show a share s of the way to its colour on screen, draw at alpha s to this power. Not sRGB's 2.2: the
## backdrop's own light adds to the blend, and 2 matches the red of the fire over it from 0.1 to 1 within 0.03.
const SCREEN_GAMMA := 2.0
const KICK_FALL := 3.0  ## How fast a flash (a kick on top of the bloom) dies away, a second
const MORE_SPARKS := 1.0  ## At full heat a burst has (1 + this) times the squares
const MORE_SIZE := 0.3  ## and a shockwave is (1 + this) times as big, and squares fly that much further
const MORE_SHAKE := 1.0  ## and a shake is (1 + this) times as strong

# Squares.
const PARTICLES := 600  ## The most squares alive at once
const DEBRIS := 240.0  ## The most squares one frame's breaks and hits may add, shared evenly between them
const DRAG := 7.0  ## How fast a square slows, a second. It lands its whole throw in about 3 / DRAG seconds
const LIFE := 0.55  ## Seconds a square lasts, at most
const SPREAD := 0.9  ## Radians to each side of the direction a break throws its squares in
const RIM := 1.0  ## The dark rim around a square, in units
const BREAK_SPARKS := 8.0
const BREAK_SIZE := Vector2(3, 5)  ## Smallest and biggest square, in units
const BREAK_THROW := Vector2(14, 80)  ## Nearest and farthest a square lands, in units
const HIT_SPARKS := 6.0  ## A brick that was hit and held: chips off the face the ball hit
const HIT_THROW := Vector2(14, 60)
const SPECIAL_SPARKS := 2.0  ## A special or placed brick throws this many times a plain brick's squares
const BREAK_POP := 8.0  ## A brick a ball broke is filled once more, growing by this as it goes, in units
const BREAK_POP_TIME := 0.08  ## Short: any longer and the brick still looks whole
const HIT_POP := 6.0  ## The same for a brick that held: its flash
const HIT_POP_TIME := 0.15
# The combo's mark on a ball's hit in a combo, in the combo's fire (Palette.fire): a ring and squares. Each pair is
# the value as the combo starts and at COMBO_TOP.
const HOT_RING := Vector2(40, 120)  ## The ring's size
const HOT_WIDTH := Vector2(2, 5)  ## and its line
const HOT_SPARKS := 10.0  ## Squares at COMBO_TOP
const HOT_THROW := 1.6  ## They fly this many times as far as the brick's own, out into the open
const HOT_TIME := 0.35
const HOT_HOLD := 0.6  ## A hit the brick holds: its mark's ring, line and squares are this share of a break's
## From a combo of DOUBLING, the mark has one more ring per doubling of the count: 1 at 40, 2 at 80, 3 at 160...
## So the mark keeps growing past COMBO_TOP, where the heat stops.
const DOUBLING := 40
const DOUBLING_GAP := 24.0  ## Each ring is this much bigger than the one inside it, in units
const DOUBLING_WIDTH := 2.0
const DOUBLING_TIME := 0.06  ## Ring i lasts HOT_TIME + i times this
# A multiplier step: a plus of the combo's fire from the brick, over FLARE_TIME. Each pair is from and to.
const FLARE_ARM := Vector2(16, 300)  ## From the centre to the end of the row's arm, in units
const FLARE_TALL := 0.6  ## The column's arm is this share of the row's
const FLARE_WIDTH := Vector2(6, 2)
const FLARE_CORE := 24.0  ## A square at the centre, shrinking to nothing
const FLARE_TIME := 0.35
# The milestone stamp: at a combo of MILESTONES, then every MILESTONE_EVERY after the last, the arena marks it.
const MILESTONES: Array[int] = [10, 25, 50, 100, 150]
const MILESTONE_EVERY := 100
const MILESTONE_FREEZE := 0.08  ## Seconds, through _freeze, so FREEZE_GAP still applies
const MILESTONE_KICK := 1.0  ## The bloom kicked to the top (a flash: reduce flashing has none)
const MILESTONE_SHAKE := 0.7  ## The shake raised to at least this, whatever breaks have done (BREAK_SHAKE_TOP)
const STAMP_SIZE := 360  ## The count stamped behind the bricks, in screen px (UiTheme.number_size)
const STAMP_LABEL := 32  ## "COMBO" over it, Silkscreen, in screen px
const STAMP_SPACING := 8  ## between its letters, in screen px
const STAMP_DIGITS := 140.0  ## The digits' baseline under the arena's middle, in screen px: the pair sits centred
const STAMP_ABOVE := 116.0  ## and "COMBO"'s baseline over it
## In the text colour of fire, unlit: full on screen through the freeze, then √(1 - u) / (1 + STAMP_EASE × u) of
## the way to it, u the share of the rest of STAMP_TIME gone: it falls fast as it lands, then recedes slowly.
const STAMP_EASE := 2.25
const STAMP_TIME := 1.0
const STAMP_FROM := 1.5  ## It shrinks from this times its size to its size
const STAMP_LAND := 0.12  ## over this many seconds
const MILESTONE_FLASH := 0.12  ## The inside of the arena flashes fire at this alpha
const MILESTONE_FLASH_TIME := 0.25
const MILESTONE_RING := Vector2(16, 2200)  ## A shockwave of fire from the ball, from and to, in units: it crosses the arena
const MILESTONE_RING_WIDTH := 2.0
const MILESTONE_RING_TIME := 0.75

# Shapes.
const SHAPES := 48  ## The most shapes at once, and the most marks
const RING_START := 0.35  ## A shockwave starts at this share of its peak size
const RING_BOOST := 8.0  ## Palette.lit's boost for outlines: a thin line shows no halo at the 4 of a filled shape
const SPECIAL_RING := 72.0  ## The ring from a gold brick, a new ball, a lost ball, the line crossed
const SPECIAL_TIME := 0.3
const ITEM_RING := 18.0  ## A placed item's outline grows by this when a ball bounces off it
const ITEM_TIME := 0.25
const ITEM_SPARKS := 4.0
const BOOST_SPARKS := 8.0  ## More of them off an item while the ball is boosted
const BOLT := 10.0  ## The Zap's bolt along the stretch of row it reached: this thick at first, in units
const BOLT_TIME := 0.3
const CATCH_RING := 48.0  ## The ring where the paddle caught a drop
const CATCH_SPARKS := 6.0  ## and its squares, thrown out into the open
const PADDLE_RING := 34.0
const PADDLE_SPARKS := 5.0
const MUZZLE_RING := Vector2(8, 32)  ## A Cannon's ring at its muzzle as it fires, from and to, in units
const MUZZLE_TIME := 0.15
const MUZZLE_SPARKS := 3.0  ## thrown down range
const SHOT_RING := Vector2(8, 24)  ## Where a shot ends, in a brick or at the back wall
const SHOT_RING_TIME := 0.2
const SHOT_SPARKS := 3.0  ## thrown back the way it came
const SHOT_BLAST := Vector2(16, 32)  ## Booster Shot's square: its border from and to, in units
const SHOT_BLAST_GROW := 0.08  ## The border's life: it has reached its full size by then
const SHOT_BLAST_TIME := 0.25  ## The fill's: the square is gone by then
const SHOT_BLAST_FILL := 0.25  ## The fill's alpha
const HOLD_RING := Vector2(34.0, 12.0)  ## A ball caught (Catch): a ring closing from this size to this onto it
const HOLD_TIME := 0.15
const CAPTURE_RING := Vector2(72.0, 24.0)  ## A Black Hole's capture: a ring closing from this size onto its frame
const SWALLOW_RING := 24.0  ## and as the ball leaves another hole, the entry's ring closing from this to nothing
const HOLE_SPARKS := 8.0  ## Squares thrown along the ball's way as a Black Hole sends it out
const GROW_TIME := 0.5  ## Bricks brought back (Refresh): outlines and the bricks flashing

# The explosion (docs/art.md). Sizes are for the base blast (a reach of one square) and grow with the reach.
const BLAST_RINGS: Array[float] = [96.0, 160.0]  ## Peak sizes
const BLAST_WIDTHS: Array[float] = [3.0, 2.0]
const BLAST_TIMES: Array[float] = [0.3, 0.45]
const BLAST_OUTER := 0.4  ## The outer shockwave's strength: an unlit echo of the inner one
const BLAST_SPARKS := 24.0
const BLAST_SIZE := Vector2(3, 6)
const BLAST_THROW := Vector2(24, 120)
const POOL := 360.0  ## The light pool's width at the base blast. It grows by what the reach grows
const POOL_ALPHA := 0.24  ## at its centre
const POOL_FADE := 0.68  ## The share of its radius at which it has faded to nothing
const POOL_TIME := 0.5
const POOLS := 4
const POOL_SIDES := 16  ## Round: it is light, not a shape. As a square it showed its edges and its diagonals

# The ball's trail (docs/art.md): 7 squares at the base speed, and more behind a boosted ball.
const TRAIL := 7
const TRAIL_GAP := 13.0
const TRAIL_SIZE := Vector2(11, 5)  ## From the first square to the last
const TRAIL_ALPHA := Vector2(0.44, 0.08)
const TRAIL_SAMPLES := 24  ## Physics ticks of path kept for each ball; 20 cover the trail at any speed

# Pop-ups (docs/art.md).
const POPS := 6
const POP_SIZE := 36  ## Through UiTheme.number_size it is 37 px, the one size near it the pixel font has
## A coin pop-up's strength: the newest (lit), the one before it, and the rest. Older ones dim; they do not shrink.
const POP_STRENGTHS: Array[float] = [Palette.LIT, 0.6, 0.35]
const POP_TIME := 0.9
const POP_RISE := 40.0  ## Screen pixels
const POP_ABOVE := 6.0  ## Screen pixels between the brick and its pop-up
const POP_TALL := 20.0  ## Screen pixels from a pop-up's baseline to the top of its digits
const POP_RIM := 6  ## Screen pixels of dark rim around the text (3 on each side), so it reads on a brick of any colour
const POP_JOIN := 0.3  ## A coin pop-up younger than this, in seconds,
const POP_NEAR := 60.0  ## and this near, in screen pixels, takes the next coins: no new pop-up on top of it
const HINT_GAP := 10.0  ## Screen pixels between the arena's hint and the drop, power or ball it is about

# Shake, freeze, flash.
const SHAKE := 8.0  ## Screen pixels at full strength. Strength adds up, and the shake goes with its square
const SHAKE_TIME := 0.4  ## Seconds for full strength to die away
const SHAKE_CALM := 0.5  ## With reduce flashing on
const BREAK_SHAKE := 0.07  ## One break cannot be felt (0.07 squared); many at once can
const BREAK_SHAKE_TOP := 0.3  ## but breaks alone never take the shake past this, and the heat does not grow theirs
const BLAST_SHAKE := 0.55
const ZAP_SHAKE := 0.4
const LOST_SHAKE := 0.8
const CLEAR_SHAKE := 1.0
const BLAST_FREEZE := 0.05  ## Seconds
const ZAP_FREEZE := 0.035
const FREEZE_GAP := 0.4  ## The least time from the end of one freeze to the start of the next
const BLAST_FLASH := 0.3  ## Added to the bloom, in set_bloom's 0..1
const STEP_FLASH := 0.15  ## The multiplier went up
const CLEAR_FLASH := 0.6

# The ball lost and the level cleared.
const LOST_BAR := 10.0  ## The red bar down the open side, in units
const LOST_TIME := 0.4
const LOST_SPARKS := 12
const CLEAR_RINGS: Array[float] = [300.0, 600.0, 900.0]  ## They cross the arena
const CLEAR_TIME := 0.6
const CLEAR_GAP := 0.07  ## Seconds between its rings
const CLEAR_SPARKS := 40

const HEARD: Array[StringName] = [&"brick_hit", &"brick_broken", &"pierced", &"ball_bounced", &"ball_added", &"ball_lost",
		&"caught", &"ball_caught", &"released", &"exploded", &"zapped", &"restored", &"shifted", &"combo_changed",
		&"fired", &"shot_ended", &"shot_blasted", &"valve_bounced", &"hole_captured", &"hole_launched", &"ended"]

## A moving level's step (Round, MOVING LEVELS), in three beats. LevelArena draws the first two, Fx the third.
const SHIFT_WARN := 0.4  ## Seconds before a step that the paddle-side faces of the level's bricks start to glow
const SHIFT_EDGE := 3.0  ## That glowing face's width, in units
const SHIFT_GLOW := 8.0  ## Palette.lit's boost on it at the step, up from the brick's own LIT
const SHIFT_PALE := 0.6  ## and how far its colour has gone toward Palette.TEXT: a lit colour is at its full hue already
const SHIFT_SLIDE := 0.12  ## Seconds the picture takes to catch up with the move, easing out. It lags the rules
const SHIFT_SHAKE := 0.5  ## As it lands: the shake raised to at least this (heat does not grow it)
const SHIFT_SPARKS := 3.0  ## and squares off each moved brick's paddle-side face

## The boss (plan/062: variant A of mockup 058's hits, variant C's kill). LevelArena draws the hit from boss_hit.
const BOSS_KNOCK := 8.0  ## A hit knocks it this many units back over BOSS_RISE s, the back wall with it,
const BOSS_RISE := 0.03
const BOSS_BACK := 0.2  ## and it springs home by this many seconds after the hit
const BOSS_SQUASH := 10.0  ## Its face is pushed in this many units at the hit, its back held, back over
const BOSS_SQUASH_TIME := 0.12  ## this many seconds
const BOSS_PUNCH := 3.0  ## Its hole is drawn this many units wider at the hit, closing over
const BOSS_PUNCH_TIME := 0.1  ## this many seconds
const BOSS_SWELL := 3.0  ## Its flash: drawn this many units bigger and brighter, both fading over
const BOSS_FLASH_TIME := 0.15  ## this many seconds
const BOSS_STRIP_TIME := 0.2  ## The strip the hit took off the hole's edge lights, fading over this,
const BOSS_STRIP_PALE := 0.6  ## its colour this far toward Palette.TEXT
const BOSS_CHIPS := 10  ## A ball's hit throws this many squares off the face, every hit, never thinned
const BOSS_CHIP_SIZE := Vector2(4, 7)
const BOSS_THROW := Vector2(40, 120)
const BOSS_SPREAD := 0.8
const BOSS_SHAKE := 0.3  ## A hit raises the shake to at least this, grown by the heat: a stream holds it, never adds up
const BOSS_NEAR := 0.1  ## At this share of its HP or less it trembles a screen pixel each way,
const BOSS_TREMBLE := 30.0  ## this many times a second
const KILL_SLOW := 0.7  ## The kill: seconds of slow motion, everything here at KILL_PACE, as the boss swells
const KILL_PACE := 0.2
const KILL_SWELL := 14.0  ## by this many units at front and back, its frame thickening to KILL_FRAME units and lighting,
const KILL_FRAME := 12.0
const KILL_PALE := 0.7  ## its colour this far toward Palette.TEXT. Then it explodes:
const KILL_RING := 96.0  ## two shockwaves in its colour from this size
const KILL_RINGS: Array[float] = [200.0, 360.0]
const KILL_RING_TIMES: Array[float] = [0.5, 0.7]
const KILL_SPARKS := 40
const KILL_THROW := Vector2(60, 220)
const KILL_SIZE := Vector2(3, 7)
const KILL_SHAKE := 1.0
## Seconds from the kill to the end of its explosion. The Summary waits for it, and for the drop (LevelHud.boss_end).
const KILL_END := KILL_SLOW + 0.7


class Shape:
	var at: Vector2  ## The centre, in units
	var from: Vector2  ## Its size as it starts
	var to: Vector2  ## and at its peak, as it is gone
	var colour: Color  ## A palette colour
	var boost := RING_BOOST  ## Its strength as it starts (see _lit)
	var width := 0.0  ## The outline's width; 0 fills it
	var turn := 0.0
	var life := 0.3
	var age := 0.0  ## Below 0 it has not started


class Pop:
	var at: Vector2  ## The middle of the text's baseline as it starts, in units
	var text: String
	var colour: Color  ## The stamp's; a coin pop-up is always Palette.COINS
	var coins := 0
	var age := 0.0


## True while the game should stand still: during the brief freeze on a big hit, which Fx counts down itself,
## or because someone set it (a test holds the round still with it). Fx never writes it but in clear().
var frozen := false:
	get:
		return frozen or _hold > 0.0
## How far to move the Arena this frame, in screen pixels (screen shake). Zero when nothing shakes.
var shake := Vector2.ZERO
## How far the combo is up its curve, 0 to 1.
var heat := 0.0
## Seconds since the last hit on the boss, on this script's clock (slowed in the kill); INF before one.
var boss_hit := INF
## The share of its HP the boss had lost before that hit: the lit strip's inner edge.
var boss_was := 0.0

var _round: Round
var _alone := false  ## Decorating the main menu's background, which has no round (alone())
var _px := 1.0  ## Units per screen pixel: 1 / zoom
var _field: Rect2  ## Inside the walls, in units

var _pos := PackedVector2Array()
var _vel := PackedVector2Array()
var _size := PackedFloat32Array()
var _age := PackedFloat32Array()
var _life := PackedFloat32Array()
var _col := PackedColorArray()  ## Palette colours, in linear light
var _next := 0
var _live := 0
## What this frame's breaks and hits ask for: [area, colour, dir, how many, throw, spread]. Dealt out in _process.
var _asked: Array[Array] = []
var _asked_n := 0.0

var _shapes: Array[Shape] = []
var _marks: Array[Shape] = []  ## The small ones, kept apart so that a run of them never pushes a shockwave out
var _pools: Array[Shape] = []
var _pops: Array[Pop] = []
var _paid: Pop  ## The pop-up this frame's coins add up in
var _paths: Dictionary[int, PackedVector2Array] = {}  ## Where each ball was on the last ticks, newest first
var _swallow: Shape  ## The last launch's swallow ring, taken back if a copy leaves the same hole
var _swallow_at: Layout.Item

var _strength := 0.0  ## The shake's, 0 to 1
var _hold := 0.0  ## Seconds of freeze left
var _rest := 0.0  ## Seconds until the next freeze may start
var _glow := 0.0  ## The bloom that follows the heat
var _kick := 0.0  ## The flash on top of it
var _sent := 0.0  ## What Main.set_bloom last got
var _multiplier := 1
var _count := 0  ## The combo count
var _stepped := false  ## The multiplier went up this frame
var _last := Vector2.ZERO  ## The centre of the brick hit or broken last
## Cell -> the far face (a Rect2 with no width or no height) of a brick a ball is going through on its pierce,
## from `pierced` until the brick breaks a moment later: its hits draw nothing, its break is a punch through.
var _pierced := {}
var _milestone := 0  ## A milestone the combo reached this frame, or 0
var _stamp: Pop = null  ## The count stamped behind the bricks, while it fades; `at` is the arena's middle
static var _label_font: FontVariation = null  ## "COMBO" over the stamp: Silkscreen, spaced out
var _landing: Dictionary[Vector2i, bool] = {}  ## A moving level's step on its way in: where its bricks now are, true for one that came into view (_land)
var _landing_at := INF  ## and the round's clock it lands at
var _knock_from := 0.0  ## The boss's knock as its last hit came: a hit in a shove rises from there
var _kill := INF  ## Seconds since the boss died; INF while it lives
var _kill_rect: Rect2  ## Where it stood, cut to the grid

var _fire := ComboFire.new()  ## The combo's fire from BLAZING (fire.gd): its two grids at 4, its sparks with ours
var _ground := _layer(4, func() -> void: ComboFire.draw(_ground, _fire.ground))
var _flames := _layer(4, func() -> void: ComboFire.draw(_flames, _fire.flames))
var _under := _layer(5, _draw_pools)
var _sparks := _layer(15, _draw_sparks)
var _tails := _layer(19, _draw_trail)
var _text := _layer(18, _draw_pops)


func _init() -> void:
	_pos.resize(PARTICLES)
	_vel.resize(PARTICLES)
	_size.resize(PARTICLES)
	_age.resize(PARTICLES)
	_life.resize(PARTICLES)
	_col.resize(PARTICLES)
	_ground.material = _fire.ground_material
	_flames.material = _fire.flame_material


## Starts decorating `round`: connects to its signals and reads its balls, board and combo from then on.
func watch(round: Round) -> void:
	clear()
	_round = round
	_px = 1.0 / round.board.zoom()
	_field = round.board.field()
	_text.scale = Vector2.ONE * _px  # text is not zoomed: the pop-up layer draws in screen pixels
	_fire.start(_field)
	for sig in HEARD:
		round.connect(sig, Callable(self, "_on_" + sig))


## Decorates a round it does not watch: the main menu's background (src/menu/main_menu.gd), a round at zoom 1
## with `field` inside its walls. The menu sets off the pictures itself, through the same pieces a round's hits call.
func alone(field: Rect2) -> void:
	_alone = true
	_field = field


## Forgets the round and removes every effect on screen. Also puts `frozen`, `shake` and the bloom back to rest.
func clear() -> void:
	if _round:
		for sig in HEARD:
			_round.disconnect(sig, Callable(self, "_on_" + sig))
	_round = null
	_age.fill(0.0)
	_life.fill(0.0)
	_live = 0
	_asked.clear()
	_asked_n = 0.0
	_shapes.clear()
	_pierced.clear()
	_marks.clear()
	_pools.clear()
	_pops.clear()
	_paid = null
	_paths.clear()
	_fire.stop()
	frozen = false
	shake = Vector2.ZERO
	heat = 0.0
	_strength = 0.0
	_hold = 0.0
	_rest = 0.0
	_glow = 0.0
	_kick = 0.0
	_milestone = 0
	_stamp = null
	_sent = 0.0
	_multiplier = 1
	_count = 0
	_stepped = false
	_landing.clear()
	_landing_at = INF
	boss_hit = INF
	boss_was = 0.0
	_knock_from = 0.0
	_kill = INF
	Main.set_bloom(0.0)
	_redraw()


## How far up the curve a combo of `count` is, 0 to 1.
static func heat_of(count: int) -> float:
	return pow(clampf((count - 1.0) / (COMBO_TOP - 1.0), 0.0, 1.0), COMBO_CURVE)


## The alpha the milestone stamp is drawn at, `age` seconds after the milestone (see STAMP_EASE).
static func stamp_alpha(age: float) -> float:
	var u := clampf((age - MILESTONE_FREEZE) / (STAMP_TIME - MILESTONE_FREEZE), 0.0, 1.0)
	return pow(sqrt(1.0 - u) / (1.0 + STAMP_EASE * u), SCREEN_GAMMA)


## Whether the arena marks a combo reaching `count`: MILESTONES, then every MILESTONE_EVERY after the last.
static func milestone(count: int) -> bool:
	var last := MILESTONES[-1]
	return count in MILESTONES or (count > last and (count - last) % MILESTONE_EVERY == 0)


## How many times a combo of `count` has doubled from DOUBLING: 0 under it, 1 at 40, 2 at 80, 3 at 160, 4 at 320.
static func doublings(count: int) -> int:
	var n := 0
	@warning_ignore("integer_division")
	var times := count / DOUBLING
	while times > 0:
		n += 1
		times >>= 1
	return n


## How many squares are on screen.
func squares() -> int:
	return _live


## How far back the boss is knocked now, in units: up to BOSS_KNOCK, then springing home.
func boss_knock() -> float:
	if boss_hit < BOSS_RISE:
		return lerpf(_knock_from, BOSS_KNOCK, boss_hit / BOSS_RISE)
	var u := (boss_hit - BOSS_RISE) / (BOSS_BACK - BOSS_RISE)
	return BOSS_KNOCK * (1.0 - u) * (1.0 - u) if u < 1.0 else 0.0


func _physics_process(_delta: float) -> void:
	if _round == null:
		return
	# Every tick, a frozen one too: the trail is what the ball left behind, so it catches up with a ball that
	# stands still. Level steps the round before this runs, so path[1] is where Arena draws the ball from.
	for ball in _round.balls:
		var path: PackedVector2Array = _paths.get(ball.id, PackedVector2Array())
		path.insert(0, ball.pos)
		if path.size() > TRAIL_SAMPLES:
			path.resize(TRAIL_SAMPLES)
		_paths[ball.id] = path


func _process(delta: float) -> void:
	if _round == null and not _alone:
		return
	if _kill < KILL_SLOW:  # the kill's slow motion, then its explosion
		_kill += delta
		if _kill >= KILL_SLOW:
			_explode()
		delta *= KILL_PACE
	boss_hit += delta
	_rest = maxf(_rest - delta, 0.0)
	_hold = maxf(_hold - delta, 0.0)
	if _strength > 0.0:  # `shake` is only written while a shake of our own runs: a test sets it by hand
		_strength = maxf(_strength - delta / SHAKE_TIME, 0.0)
		var reach := SHAKE * _strength * _strength * (SHAKE_CALM if Settings.reduce_flashing else 1.0)
		shake = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * reach).round()  # whole pixels: text stays sharp
	_glow = move_toward(_glow, heat, (BLOOM_RISE if heat > _glow else BLOOM_FALL) * delta)
	_kick = move_toward(_kick, 0.0, KICK_FALL * delta)
	var bloom := minf(_glow * HEAT_BLOOM + _kick, 1.0)
	if bloom != _sent:
		_sent = bloom
		Main.set_bloom(bloom)
	if _stepped:
		_stepped = false
		_flare(_last)
		_flash(STEP_FLASH)
	if _stamp:
		_stamp.age += delta
		if _stamp.age >= STAMP_TIME:
			_stamp = null
	if _milestone > 0:
		_mark_milestone(_milestone)
		_milestone = 0
	if _round and _landing_at <= _round.clock:
		_land()
	_fire.process(delta, heat)

	# A Zap breaks a row of bricks in one step and a big blast a hundred, so what the frame asked for is dealt out
	# here: every break gets the same share of DEBRIS, and a row that broke at once sparkles evenly along its length.
	var share := minf(1.0, DEBRIS / maxf(_asked_n, 1.0))
	var owed := randf()
	for ask in _asked:
		owed += ask[3] * share
		while owed >= 1.0:
			owed -= 1.0
			_square(ask[0], ask[1], ask[2], ask[4], BREAK_SIZE, ask[5])
	_asked.clear()
	_asked_n = 0.0
	_paid = null

	if _live > 0:
		_live = 0
		var keep := exp(-DRAG * delta)
		var moved := (1.0 - keep) / DRAG
		for i in PARTICLES:
			var age := _age[i]
			if age < _life[i]:
				age += delta
				_age[i] = age
				_pos[i] += _vel[i] * moved
				_vel[i] *= keep
				if age < _life[i]:
					_live += 1
	for list: Array[Shape] in [_marks, _shapes, _pools]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age >= list[i].life:
				list.remove_at(i)
	for i in range(_pops.size() - 1, -1, -1):
		_pops[i].age += delta
		if _pops[i].age >= POP_TIME:
			_pops.remove_at(i)
	_redraw()


# --- What sets off what. ---

func _on_brick_hit(cell: Vector2i, hp_left: int, cause: Round.Cause) -> void:
	if _pierced.has(cell):  # one picture for the whole pierce, at the break
		return
	var rect := _round.board.cell_rect(cell).grow(-1.0)
	_last = rect.get_center()
	var colour := Palette.brick(_round.board.brick(cell))
	var ball := _nearest(rect.get_center()) if cause == Round.Cause.BALL else null
	var boss := _round.board.brick(cell) == _round.boss
	if boss:  # its shove starts (LevelArena draws it), on every kind of hit
		boss_was = 1.0 - float(hp_left + 1) / _round.boss.max_hp
		_knock_from = boss_knock()
		boss_hit = 0.0
		_boss_hit(rect, ball)
	if ball == null:  # a blast or a Zap, which has its own picture: a few chips, every way
		_ask(rect, colour, Vector2.ZERO, HIT_SPARKS * 0.5, HIT_THROW)
		return
	# The ball is on the face it hit. The chips fly off that face, out into the open where they are seen (on
	# the brick they would be squares of its own colour), and the brick flashes.
	var at := ball.pos.clamp(rect.position, rect.end)
	if not boss:  # the boss's are _boss_hit's, and its flash LevelArena's
		_ask(Rect2(at, Vector2.ZERO), colour, at.direction_to(ball.pos), HIT_SPARKS, HIT_THROW)
		_pulse(rect, colour, HIT_POP, HIT_POP_TIME)
	# A hit that holds grows the combo as a break does, so it has the combo's mark too, smaller, its squares off
	# the face that was hit. Not on a placed brick: its hits do not grow the combo.
	if _round.board.brick(cell).placed:
		return
	if heat > 0.0:
		_mark(Rect2(at, Vector2.ZERO), at.direction_to(ball.pos), HOT_HOLD)


func _on_brick_broken(cell: Vector2i, brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void:
	var rect := _round.board.cell_rect(cell).grow(-1.0)
	if brick == _round.boss:  # its kill (C): the hit's chips and shake, then slow motion as it swells, and it explodes
		_boss_hit(rect, _nearest(rect.get_center()) if cause == Round.Cause.BALL else null)
		_kill = 0.0
		_kill_rect = _round.boss_rect().intersection(_round.board.grid())  # the part in view
		return
	var colour := Palette.brick(brick)
	_last = rect.get_center()
	var kind := Kinds.of(brick.kind)
	# A ball's squares fly back out with it, ahead of the ball as it leaves: it came through open space, so they
	# are seen. Thrown on the way the ball was going they fly over a wall of bricks of their own colour.
	var by_ball := cause == Round.Cause.BALL
	# A pierce's fly on through, out of the far face, in half the spread: a punch through.
	var through := _pierced.has(cell)
	var from: Rect2 = _pierced.get(cell, rect)
	_pierced.erase(cell)
	_ask(from, colour, dir if through or not by_ball else -dir,
			BREAK_SPARKS * (SPECIAL_SPARKS if kind else 1.0) * (1.0 + MORE_SPARKS * heat), BREAK_THROW * (1.0 + MORE_SIZE * heat),
			SPREAD * (0.5 if through else 1.0))
	# A calm shake: a break's does not grow with the heat, and breaks alone stop at BREAK_SHAKE_TOP. Not through
	# _shake, which grows with the heat: a stream of breaks at full heat soon pinned the shake at its top.
	if _strength < BREAK_SHAKE_TOP:
		_strength = minf(_strength + BREAK_SHAKE, BREAK_SHAKE_TOP)
	if by_ball:
		# The brick flashes as it goes. Not for a blast or a Zap: they have a shockwave or a bolt, and the hole
		# they leave is the picture.
		_pulse(rect, colour, BREAK_POP, BREAK_POP_TIME)
	if by_ball:
		_fire.ignite(_last)
	if by_ball and heat > 0.0:
		_mark(from, dir if through else -dir, 1.0)
	# A brick worth more than one (gold) rings as it pays. A power brick's drop is the
	# arena's to draw.
	if kind is BrickKind and (kind as BrickKind).worth > 1:
		_ring(_last, SPECIAL_RING, 2.0, colour, SPECIAL_TIME)
	# A brick hit in a combo has none: the combo's coins arrive at its end, in the HUD's cash-out (G2).
	if coins > 0 and _round.combo.count == 0:
		# ponytail: one pop-up for everything a frame pays, where its first brick broke, so a blast reads "+12"
		# and not twelve "+1". Two balls that break bricks far apart in the same frame share it; give each
		# cause its own if that is ever seen.
		if _paid == null:
			_paid = _pop(Vector2(_last.x, rect.position.y - POP_ABOVE * _px))
		_paid.coins += coins
		_paid.text = "+%d" % _paid.coins


## A ball is going through the brick at `cell` on its pierce. It is still on the board; the ball is on the face it
## went in by, so the far face is the opposite one.
func _on_pierced(ball: Ball, cell: Vector2i) -> void:
	var rect := _round.board.cell_rect(cell).grow(-1.0)
	var off := (ball.pos - rect.get_center()) / rect.size
	if absf(off.x) > absf(off.y):
		_pierced[cell] = Rect2(rect.position.x + (0.0 if off.x > 0.0 else rect.size.x), rect.position.y, 0.0, rect.size.y)
	else:
		_pierced[cell] = Rect2(rect.position.x, rect.position.y + (0.0 if off.y > 0.0 else rect.size.y), rect.size.x, 0.0)


## A Blast went off. Only a charged ball sets one off and nothing chains, so the blasts of one frame are one per
## charged ball, in different places: a handful at most (a round has no more charges than power bricks), and each
## gets its whole picture. PARTICLES caps their squares however many there are.
func _on_exploded(pos: Vector2, reach: float, cells: Array[Vector2i]) -> void:
	var grow := reach / Board.BRICK.y * (1.0 + MORE_SIZE * heat)
	_ring(pos, BLAST_RINGS[0] * grow, BLAST_WIDTHS[0], Palette.ABILITY, BLAST_TIMES[0])
	_ring(pos, BLAST_RINGS[1] * grow, BLAST_WIDTHS[1], Palette.ABILITY_DIM, BLAST_TIMES[1]).boost = BLAST_OUTER
	if not Settings.reduce_flashing:
		_shape(_pools, pos, Vector2.ZERO, Vector2.ONE * (POOL + 2.0 * (reach - Board.BRICK.y)), Palette.ABILITY, 0.0, POOL_TIME)
		if _pools.size() > POOLS:
			_pools.pop_front()
	_flash(BLAST_FLASH)
	_shake(BLAST_SHAKE)
	_freeze(BLAST_FREEZE)
	# Two thirds lemon, a third in the colours of the bricks it is about to hit.
	var board := _round.board
	for i in int(BLAST_SPARKS * (1.0 + MORE_SPARKS * heat)):
		var colour := Palette.ABILITY if i % 3 != 0 or cells.is_empty() else Palette.brick(board.brick(cells.pick_random()))
		_square(Rect2(pos, Vector2.ZERO), colour, Vector2.ZERO, BLAST_THROW * grow, BLAST_SIZE)


## A Zap went off: a lemon bolt along the stretch of row it reached, from the furthest brick it is about to hit
## on one side of the hit brick to the furthest on the other, thinning out. With reduce flashing it is unlit: a
## lit bar across the board is a flash. The bricks' own squares come from brick_broken, along the row.
func _on_zapped(cell: Vector2i, cells: Array[Vector2i]) -> void:
	var left := cell.x
	var right := cell.x
	for c in cells:
		left = mini(left, c.x)
		right = maxi(right, c.x)
	var row := _round.board.cell_rect(Vector2i(left, cell.y)).merge(_round.board.cell_rect(Vector2i(right, cell.y)))
	_shape(_shapes, row.get_center(), Vector2(row.size.x, BOLT), Vector2(row.size.x, 1.0), Palette.ABILITY, 0.0, BOLT_TIME).boost = \
			1.0 if Settings.reduce_flashing else Palette.LIT
	_shake(ZAP_SHAKE)
	_freeze(ZAP_FREEZE)


## The paddle caught a drop: a lemon ring where it landed and a few lemon squares thrown out into the open.
## No shake and no freeze: it is a reward, not a hit.
func _on_caught(drop: Drop) -> void:
	_ring(drop.pos, CATCH_RING, 2.0, Palette.ABILITY, SPECIAL_TIME)
	_ask(Rect2(drop.pos, Vector2.ZERO), Palette.ABILITY, Vector2.RIGHT, CATCH_SPARKS, HIT_THROW)


## Bricks brought back (Refresh): an outline closing in on each, in the Placeables blue, as it flashes in, and the
## block that brought them flashing too.
func _on_restored(cell: Vector2i, cells: Array[Vector2i]) -> void:
	_pulse(_round.board.cell_rect(cell).grow(-1.0), Palette.PLACEABLE, HIT_POP, GROW_TIME)
	for c in cells:
		var rect := _round.board.cell_rect(c).grow(-1.0)
		_shape(_shapes, rect.get_center(), rect.size + Vector2.ONE * HIT_POP * 2.0, rect.size, Palette.PLACEABLE, 2.0, GROW_TIME)
		_pulse(rect, Palette.brick(_round.board.brick(c)), HIT_POP, GROW_TIME)


## A moving level stepped. The arena slides it in over SHIFT_SLIDE (by the round's clock, so a freeze holds it);
## it lands then, in _land.
func _on_shifted(cells: Array[Vector2i], _items: Array[Layout.Item], columns: int) -> void:
	for cell in cells:  # added to: groups that move in the same step land together
		_landing[cell] = cell.x + columns >= _round.board.cols
	_landing_at = _round.clock + SHIFT_SLIDE


## The thump of a moving level landing: a small shake, squares off the paddle-side face of every moved brick still
## standing, in its colour, and a flash on each brick that has just come into view.
# ponytail: a pushed free-form item lands with no effect of its own; give it its bounce pulse if it reads dead.
func _land() -> void:
	_landing_at = INF
	_strength = maxf(_strength, SHIFT_SHAKE)
	var board := _round.board
	for cell in _landing:
		var brick := board.brick(cell)
		if brick == null or not board.has_cell(cell):
			continue
		var rect := board.cell_rect(cell).grow(-1.0)
		_ask(Rect2(rect.position, Vector2(0.0, rect.size.y)), Palette.brick(brick), Vector2.LEFT, SHIFT_SPARKS, HIT_THROW)
		if _landing[cell] and not brick.placed:
			_pulse(rect, Palette.brick(brick), HIT_POP, GROW_TIME)
	_landing.clear()


func _on_ball_bounced(ball: Ball, hit: Hit) -> void:
	match hit.surface:
		Hit.Surface.PADDLE:
			_paddle_hit(hit.point - hit.normal * ball.size * 0.5, ball.dir)
		Hit.Surface.ITEM:
			if not hit.item.kind.one_way:  # a Valve's, a shot's too, is valve_bounced's
				_item_hit(ball, hit)
	# A wall bounce shows nothing: the wall is slate and the ball's own colour is the ball's alone.


## A ball bounced off a placed item: the item's own outline, growing (a diamond off the Bumper, the Valve's whole
## wall), and squares off where it hit.
func _item_hit(ball: Ball, hit: Hit) -> void:
	var kind := hit.item.kind
	var colour := Palette.of(kind.colour)
	var size := hit.item.size()
	_shape(_shapes, hit.item.pos, size, size + Vector2.ONE * ITEM_RING, colour, 2.0, ITEM_TIME, 0.0,
			deg_to_rad(kind.turn + hit.item.rot))
	_ask(Rect2(hit.point - hit.normal * ball.size * 0.5, Vector2.ZERO), colour, ball.dir,
			BOOST_SPARKS * ball.boost if ball.boost > 1.0 else ITEM_SPARKS, BREAK_THROW)


## A ball or a shot bounced off a Valve's face: the item's bounce.
func _on_valve_bounced(_item: Layout.Item, ball: Ball, hit: Hit) -> void:
	_item_hit(ball, hit)


func _paddle_hit(at: Vector2, dir: Vector2) -> void:
	_ring(at, PADDLE_RING, 2.0, Palette.PLAYER, ITEM_TIME)
	_ask(Rect2(at, Vector2.ZERO), Palette.PLAYER, dir, PADDLE_SPARKS, HIT_THROW * 1.5)


## The paddle caught a ball (Catch): a ring closing onto it, in place of the paddle hit. Its trail ends there.
func _on_ball_caught(ball: Ball) -> void:
	_paths.erase(ball.id)
	_shape(_shapes, ball.pos, Vector2.ONE * HOLD_RING.x, Vector2.ONE * HOLD_RING.y, Palette.PLAYER, 2.0, HOLD_TIME)


## A caught ball or a power's ball left the face: the paddle hit, from the face.
func _on_released(ball: Ball) -> void:
	_paddle_hit(ball.pos - Vector2(ball.size * 0.5, 0.0), ball.dir)


## A Splitter made a ball, or the Multiball volley sent one.
func _on_ball_added(ball: Ball) -> void:
	_ring(ball.pos, SPECIAL_RING, 2.0, Palette.PLACEABLE, SPECIAL_TIME)


## A Black Hole caught a ball: a ring closing onto its frame. The ball's trail ends there.
func _on_hole_captured(item: Layout.Item, ball: Ball) -> void:
	_paths.erase(ball.id)
	_shape(_shapes, item.pos, Vector2.ONE * CAPTURE_RING.x, Vector2.ONE * CAPTURE_RING.y, Palette.of(item.kind.colour), 2.0, HOLD_TIME)


## A Black Hole sent a ball, or a copy of it (Wormhole), out of `exit`: the item's outline grows and squares fly along
## the ball's way; an entry that is no exit swallows it with a closing ring; a copy also gets the new ball's ring.
func _on_hole_launched(ball: Ball, entry: Layout.Item, exit: Layout.Item, copy: bool) -> void:
	_paths.erase(ball.id)  # its trail starts again at the exit
	var colour := Palette.of(exit.kind.colour)
	var size := exit.size()
	_shape(_shapes, exit.pos, size, size + Vector2.ONE * ITEM_RING, colour, 2.0, ITEM_TIME)
	_ask(Rect2(exit.pos, Vector2.ZERO), colour, ball.dir, HOLE_SPARKS, BREAK_THROW)
	if not copy:
		_swallow = _shape(_shapes, entry.pos, Vector2.ONE * SWALLOW_RING, Vector2.ZERO, colour, 2.0, HOLD_TIME) if exit != entry else null
		_swallow_at = entry
		return
	if exit == _swallow_at and _swallow:  # the entry is an exit after all
		_shapes.erase(_swallow)
		_swallow = null
	_ring(ball.pos, SPECIAL_RING, 2.0, colour, SPECIAL_TIME)


func _on_ball_lost(ball: Ball) -> void:
	_paths.erase(ball.id)
	# The ball is past the open side, outside the field, so its mark goes on the edge it left through.
	var at := Vector2(_field.position.x, ball.pos.y)
	_ring(at, SPECIAL_RING, 2.0, Palette.DANGER, SPECIAL_TIME)
	for i in LOST_SPARKS:
		_square(Rect2(at, Vector2.ZERO), Palette.DANGER, Vector2.RIGHT, BREAK_THROW * 1.5, BREAK_SIZE)
	if not Settings.reduce_flashing:  # the bar runs the height of the screen: a flash
		var bar := Vector2(LOST_BAR, _field.size.y)
		_shape(_shapes, Vector2(_field.position.x + LOST_BAR * 0.5, _field.get_center().y), bar, bar, Palette.DANGER, 0.0, LOST_TIME).boost = Palette.LIT
	_shake(LOST_SHAKE)


## A Cannon fired: a ring at its muzzle and squares down range. The arena kicks the bar. No shake: it fires on
## every touch.
func _on_fired(item: Layout.Item, shot: Shot) -> void:
	var muzzle := item.pos + shot.dir * item.kind.size.x * 0.5
	_shape(_shapes, muzzle, Vector2.ONE * MUZZLE_RING.x, Vector2.ONE * MUZZLE_RING.y, Palette.PLACEABLE, 2.0, MUZZLE_TIME)
	_ask(Rect2(muzzle, Vector2.ZERO), Palette.PLACEABLE, shot.dir, MUZZLE_SPARKS, HIT_THROW)


## A shot ended. In a brick or at the back wall a ring and squares thrown back the way it came; `out` (the open
## side, or its lifetime) shows nothing.
func _on_shot_ended(shot: Shot, out: bool) -> void:
	if out:
		return
	_shape(_shapes, shot.pos, Vector2.ONE * SHOT_RING.x, Vector2.ONE * SHOT_RING.y, Palette.PLACEABLE, 2.0, SHOT_RING_TIME)
	_ask(Rect2(shot.pos, Vector2.ZERO), Palette.PLACEABLE, -shot.dir, SHOT_SPARKS, HIT_THROW)


## Booster Shot went off at `pos`: a blue square, its border growing to full size and holding, over a faint fill.
## The bricks' own hits and breaks show a blast's picture (brick_hit, brick_broken).
func _on_shot_blasted(pos: Vector2, _cells: Array[Vector2i]) -> void:
	var full := Vector2.ONE * SHOT_BLAST.y
	_shape(_shapes, pos, Vector2.ONE * SHOT_BLAST.x, full, Palette.PLACEABLE, 2.0, SHOT_BLAST_GROW)
	_shape(_shapes, pos, full, full, Palette.PLACEABLE, 2.0, SHOT_BLAST_TIME - SHOT_BLAST_GROW, SHOT_BLAST_GROW)
	_shape(_shapes, pos, full, full, Palette.PLACEABLE, 0.0, SHOT_BLAST_TIME).boost = SHOT_BLAST_FILL


func _on_combo_changed(count: int, multiplier: int) -> void:
	heat = heat_of(count)
	if count == _count + 1 and milestone(count):  # the combo grows one at a time: a jump is a test setting it
		_milestone = count
	_count = count
	_stepped = _stepped or multiplier > _multiplier
	_multiplier = multiplier


func _on_ended(reason: Round.End) -> void:
	heat = 0.0  # the combo is over with the round, and the bloom comes down before the Summary shows
	match reason:
		Round.End.LINE:  # the field reached the line: every ball stops in a ring of danger red
			for ball in _round.balls:
				_ring(ball.pos, SPECIAL_RING, 2.0, Palette.DANGER, SPECIAL_TIME)
				for i in LOST_SPARKS:
					_square(Rect2(ball.pos, Vector2.ZERO), Palette.DANGER, Vector2.ZERO, BREAK_THROW, BREAK_SIZE)
		Round.End.CLEARED when _kill == INF:  # a boss's kill is the clear's picture, in place of this
			for i in CLEAR_RINGS.size():
				_ring(_last, CLEAR_RINGS[i], 3.0, Palette.PLAYER, CLEAR_TIME, i * CLEAR_GAP)
			for i in CLEAR_SPARKS:
				_square(Rect2(_last, Vector2.ZERO), Palette.PLAYER, Vector2.ZERO, BLAST_THROW * 1.5, BLAST_SIZE)
			_flash(CLEAR_FLASH)
			_shake(CLEAR_SHAKE)


# --- The pieces. ---

func _shake(strength: float) -> void:
	_strength = minf(_strength + strength * (1.0 + MORE_SHAKE * heat), 1.0)


## Stands the game still for `seconds`, unless a freeze is running or one ended less than FREEZE_GAP ago.
func _freeze(seconds: float) -> void:
	if _rest > 0.0:
		return
	_hold = seconds
	_rest = seconds + FREEZE_GAP


## The combo reached a milestone (F): a freeze, the bloom kicked to the top, a big shake, the count stamped
## behind the bricks, the arena flashing fire and a shockwave from the ball across it. Reduce flashing drops the
## kick and the flash, and halves the shake as it does every shake.
func _mark_milestone(count: int) -> void:
	_freeze(MILESTONE_FREEZE)
	_flash(MILESTONE_KICK)
	_strength = maxf(_strength, MILESTONE_SHAKE)
	_stamp = Pop.new()
	_stamp.at = _field.get_center()
	_stamp.text = str(count)
	_stamp.colour = Palette.fire_text(heat)
	if not Settings.reduce_flashing:
		_shape(_shapes, _field.get_center(), _field.size, _field.size, Palette.fire(heat), 0.0, MILESTONE_FLASH_TIME).boost = MILESTONE_FLASH
	var ball := _nearest(_last)
	_shape(_shapes, ball.pos if ball else _last, Vector2.ONE * MILESTONE_RING.x, Vector2.ONE * MILESTONE_RING.y, Palette.fire(heat),
			MILESTONE_RING_WIDTH, MILESTONE_RING_TIME)


## The bloom to at least `bloom` (a flash, so none under reduce flashing) and the shake to at least `shake_to`:
## the HUD's cash-out as its numbers smash together (LevelHud.smashed, which the level screen connects here).
func kick(bloom: float, shake_to: float) -> void:
	_flash(bloom - _glow * HEAT_BLOOM)
	_strength = maxf(_strength, shake_to)


## A flash: `amount` on top of the bloom, dying away at once. Reduce flashing has none.
func _flash(amount: float) -> void:
	if not Settings.reduce_flashing:
		_kick = maxf(_kick, amount)


## Asks for `n` squares from somewhere in `area`, thrown along `dir` (ZERO: every way) to land between throw.x
## and throw.y units out. _process deals them out, fewer of each when the frame asks for more than DEBRIS.
func _ask(area: Rect2, colour: Color, dir: Vector2, n: float, throw: Vector2, spread := SPREAD) -> void:
	_asked.append([area, colour, dir, n, throw, spread])
	_asked_n += n


## One square in `colour` (a palette colour), now. It takes the place of the oldest when PARTICLES are out.
func _square(area: Rect2, colour: Color, dir: Vector2, throw: Vector2, size: Vector2, spread := SPREAD) -> void:
	var i := _next
	_next = (i + 1) % PARTICLES
	var way := dir.rotated(randf_range(-spread, spread)) if dir else Vector2.from_angle(randf() * TAU)
	_pos[i] = area.position + area.size * Vector2(randf(), randf())
	_vel[i] = way * randf_range(throw.x, throw.y) * DRAG  # slowing by DRAG a second, it travels speed / DRAG
	_size[i] = randf_range(size.x, size.y)
	_col[i] = colour.srgb_to_linear()
	if _age[i] >= _life[i]:  # the place was free
		_live += 1
	_age[i] = 0.0
	_life[i] = LIFE * randf_range(0.6, 1.0)


## A rectangle in `colour` (a palette colour), added to `list` (_shapes, _marks or _pools), that grows from `from`
## to `to` and fades over `life`. It starts at RING_BOOST; set `boost` on what comes back for another strength.
func _shape(list: Array[Shape], at: Vector2, from: Vector2, to: Vector2, colour: Color, width: float, life: float, delay := 0.0, turn := 0.0) -> Shape:
	var shape := Shape.new()
	shape.at = at
	shape.from = from
	shape.to = to
	shape.colour = colour
	shape.width = width
	shape.life = life
	shape.age = -delay
	shape.turn = turn
	list.append(shape)
	if list.size() > SHAPES:
		list.pop_front()
	return shape


## The combo's mark on a ball's hit in a combo, at the brick (_last), in its fire and growing with the heat: what
## makes one hit at a combo of 40 plainly bigger than one at 1, on a full wall of bricks too. A ring, squares from
## `area` thrown along `dir`, and a ring more round it for each doubling of the count. `share` is 1 for a break
## and HOT_HOLD for a hit the brick holds. Fire shows on every brick colour; a ring in the brick's own was lost on
## a wall of it. The rings share the SHAPES of _marks, so on a burst at a combo of 640 (six a hit) the oldest
## marks go.
func _mark(area: Rect2, dir: Vector2, share: float) -> void:
	var fire := Palette.fire(heat)
	var size := lerpf(HOT_RING.x, HOT_RING.y, heat) * share
	_shape(_marks, _last, Vector2.ONE * size * RING_START, Vector2.ONE * size, fire, lerpf(HOT_WIDTH.x, HOT_WIDTH.y, heat) * share, HOT_TIME)
	_ask(area, fire, dir, HOT_SPARKS * heat * share, BREAK_THROW * HOT_THROW)
	for i in range(1, doublings(_count) + 1):
		var ring := Vector2.ONE * (size + DOUBLING_GAP * i)
		_shape(_marks, _last, ring * RING_START, ring, fire, DOUBLING_WIDTH, HOT_TIME + DOUBLING_TIME * i)


## A multiplier step: a plus of the combo's fire from `at`, its arms shooting out along the row and the column as
## they thin, round a square that shrinks to nothing. A shape nothing else draws: the special ring means only
## special things.
# Three filled shapes from _shapes, so it eases out and fades as every shape does (a square ease, and brightness
# then alpha), not the mockup's cubic ease and straight fade: the owner kept the game's curve for every shape
# (docs/combo-effects.md).
func _flare(at: Vector2) -> void:
	var fire := Palette.fire(heat)
	var arm := FLARE_ARM * 2.0
	_shape(_shapes, at, Vector2(arm.x, FLARE_WIDTH.x), Vector2(arm.y, FLARE_WIDTH.y), fire, 0.0, FLARE_TIME)
	_shape(_shapes, at, Vector2(FLARE_WIDTH.x, arm.x * FLARE_TALL), Vector2(FLARE_WIDTH.y, arm.y * FLARE_TALL), fire, 0.0, FLARE_TIME)
	_shape(_shapes, at, Vector2.ONE * FLARE_CORE, Vector2.ZERO, fire, 0.0, FLARE_TIME)


## A hit on the boss in `rect`, the cell hit, its killing hit too: the shake raised to BOSS_SHAKE, and a ball's
## (`ball`, on the face it hit) throws BOSS_CHIPS off that face.
func _boss_hit(rect: Rect2, ball: Ball) -> void:
	_strength = maxf(_strength, minf(BOSS_SHAKE * (1.0 + MORE_SHAKE * heat), 1.0))
	if ball:
		var at := ball.pos.clamp(rect.position, rect.end)
		for i in BOSS_CHIPS:
			_square(Rect2(at, Vector2.ZERO), Palette.brick(_round.boss), at.direction_to(ball.pos), BOSS_THROW, BOSS_CHIP_SIZE, BOSS_SPREAD)


## The end of the kill's slow motion: the boss explodes where it stood, in its colour.
func _explode() -> void:
	var at := _kill_rect.get_center()
	var colour := Palette.brick(_round.boss)
	for i in KILL_RINGS.size():
		_shape(_shapes, at, Vector2.ONE * KILL_RING, Vector2.ONE * KILL_RINGS[i], colour, 3.0, KILL_RING_TIMES[i])
	for i in KILL_SPARKS:
		_square(Rect2(at, Vector2.ZERO), colour, Vector2.ZERO, KILL_THROW, KILL_SIZE)
	_flash(CLEAR_FLASH)
	_shake(KILL_SHAKE)


## A square shockwave in `colour` that grows to `size`.
func _ring(at: Vector2, size: float, width: float, colour: Color, life: float, delay := 0.0) -> Shape:
	return _shape(_shapes, at, Vector2.ONE * size * RING_START, Vector2.ONE * size, colour, width, life, delay)


## The flash of a brick a ball has just hit: the brick filled once more, swelling by `grow` as it fades. With
## reduce flashing it is no brighter than the brick.
func _pulse(rect: Rect2, colour: Color, grow: float, life: float) -> void:
	_shape(_marks, rect.get_center(), rect.size, rect.size + Vector2.ONE * grow, colour, 0.0, life).boost = Palette.LIT if Settings.reduce_flashing else RING_BOOST


## The ball nearest to `point`, or null when there is none. Round.brick_hit does not say which ball it was, but
## that ball is on the brick's face as the signal arrives. A Cannon's shot counts as a ball.
func _nearest(point: Vector2) -> Ball:
	var best: Ball = null
	for ball: Ball in _round.balls + _round.shots:
		if best == null or ball.pos.distance_squared_to(point) < best.pos.distance_squared_to(point):
			best = ball
	return best


## `colour` (a palette colour) at `strength` times its palette value: lit while that is over 1, see-through
## under it. Every fade goes through here (see FADES at the top).
static func _lit(colour: Color, strength: float) -> Color:
	return Color(Palette.lit(colour, maxf(strength, 1.0)), minf(strength, 1.0))


## A coin pop-up whose text starts with its baseline at `at`, kept where its whole rise stays inside the arena. One
## that started close by a moment ago is handed back instead, to add to: a run of breaks side by side counts up in
## one place and does not pile its numbers on each other.
func _pop(at: Vector2) -> Pop:
	var size := _round.board.size()
	at = Vector2(clampf(at.x, 40.0 * _px, size.x - 40.0 * _px), clampf(at.y, (POP_RISE + 40.0) * _px, size.y))
	for near in _pops:
		if near.age < POP_JOIN and near.at.distance_to(at) < POP_NEAR * _px:
			return near
	var pop := Pop.new()
	pop.at = at
	_pops.append(pop)
	if _pops.size() > POPS:
		_pops.pop_front()
	return pop


func _layer(z: int, draws: Callable) -> Node2D:
	var layer := Node2D.new()
	layer.z_index = z
	layer.draw.connect(_clip.bind(layer))
	layer.draw.connect(draws)
	add_child(layer)
	return layer


## Nothing shows outside the walls: a big shockwave or a thrown square would cross into the HUD's space.
## Every draw, as a Control with clip_contents does it: the server forgets the clip when an item is cleared.
func _clip(layer: Node2D) -> void:
	var k := 1.0 / layer.scale.x  # the pop-up layer is in screen pixels
	RenderingServer.canvas_item_set_custom_rect(layer.get_canvas_item(), true, Rect2(_field.position * k, _field.size * k))
	RenderingServer.canvas_item_set_clip(layer.get_canvas_item(), true)


func _redraw() -> void:
	for layer: Node2D in [_ground, _flames, _under, _sparks, _tails, _text]:
		layer.queue_redraw()


# --- Drawing. ---

func _draw_pools() -> void:
	if _stamp:  # at the back, under the bricks and every other thing here, in screen px about the arena's middle
		var land := STAMP_FROM + (1.0 - STAMP_FROM) * minf(_stamp.age / STAMP_LAND, 1.0)
		var colour := _lit(_stamp.colour, stamp_alpha(_stamp.age))
		var font := UiTheme.numbers()
		var size := UiTheme.number_size(STAMP_SIZE)
		if _label_font == null:
			_label_font = FontVariation.new()
			_label_font.base_font = UiTheme.SILKSCREEN
			_label_font.spacing_glyph = STAMP_SPACING
		_under.draw_set_transform(_stamp.at, 0.0, Vector2.ONE * _px * land)
		var wide := font.get_string_size(_stamp.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		_under.draw_string(font, Vector2(-wide * 0.5, STAMP_DIGITS), _stamp.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)
		wide = _label_font.get_string_size("COMBO", HORIZONTAL_ALIGNMENT_LEFT, -1, STAMP_LABEL).x - STAMP_SPACING  # no space after the O
		_under.draw_string(_label_font, Vector2(-wide * 0.5, -STAMP_ABOVE), "COMBO", HORIZONTAL_ALIGNMENT_LEFT, -1, STAMP_LABEL, colour)
		_under.draw_set_transform(Vector2.ZERO)
	for pool in _pools:
		# Light falls off with the square of the way out, so it is drawn in two bands: to a quarter at half way,
		# then to nothing. One straight ramp reads as a flat disc with an edge.
		var fade := 1.0 - pool.age / pool.life
		var centre := Color(pool.colour, POOL_ALPHA * fade * fade)
		var half := Color(pool.colour, centre.a * 0.25)
		var rim := Color(pool.colour, 0.0)
		var reach := pool.to.x * 0.5 * POOL_FADE
		for i in POOL_SIDES:
			var a := Vector2.from_angle(i * TAU / POOL_SIDES) * reach
			var b := Vector2.from_angle((i + 1) * TAU / POOL_SIDES) * reach
			_under.draw_primitive(PackedVector2Array([pool.at, pool.at + a * 0.5, pool.at + b * 0.5]), PackedColorArray([centre, half, half]), PackedVector2Array())
			_under.draw_primitive(PackedVector2Array([pool.at + a * 0.5, pool.at + a, pool.at + b, pool.at + b * 0.5]), PackedColorArray([half, rim, rim, half]), PackedVector2Array())


func _draw_sparks() -> void:
	for shape: Shape in _marks + _shapes:
		if shape.age < 0.0:
			continue
		var t := shape.age / shape.life
		var size := shape.from.lerp(shape.to, 1.0 - (1.0 - t) * (1.0 - t))  # fast out, then easing
		var colour := _lit(shape.colour, shape.boost * pow(1.0 - t, FADE))
		_sparks.draw_set_transform(shape.at, shape.turn)
		if shape.width > 0.0:
			_sparks.draw_rect(Rect2(-size * 0.5, size), colour, false, shape.width)
		else:
			_sparks.draw_rect(Rect2(-size * 0.5, size), colour)
	_sparks.draw_set_transform(Vector2.ZERO)
	if _kill < KILL_SLOW:  # the dead boss swelling, its frame thickening and lighting, before it explodes
		var u := _kill / KILL_SLOW
		var width := lerpf(_px, KILL_FRAME, u)
		var boost := Palette.LIT if Settings.reduce_flashing else lerpf(Palette.LIT, RING_BOOST, u)
		var side := KILL_SWELL * u - 1.0 - width * 0.5  # it swells sideways; its top and bottom press on the walls
		_sparks.draw_rect(_kill_rect.grow_individual(side, -1.0 - width * 0.5, side, -1.0 - width * 0.5),
				Palette.lit(Palette.brick(_round.boss).lerp(Palette.TEXT, KILL_PALE * u), boost), false, width)
	_fire.draw_embers(_sparks)
	if _live == 0:
		return
	for i in PARTICLES:
		var age := _age[i]
		var life := _life[i]
		if age < life:
			var side := Vector2(_size[i], _size[i])
			var square := Rect2(_pos[i] - side * 0.5, side)
			# _lit, written out: this runs for every square. _col is already in linear light.
			var strength := Palette.LIT * pow(1.0 - age / life, FADE)
			var colour := (_col[i] * maxf(strength, 1.0)).linear_to_srgb()
			colour.a = minf(strength, 1.0)
			# A dark rim: a brick's squares fly over bricks of their own colour.
			_sparks.draw_rect(square.grow(RIM), Color(Palette.BASE, colour.a))
			_sparks.draw_rect(square, colour)


func _draw_trail() -> void:
	if _round == null:
		return
	var between := Engine.get_physics_interpolation_fraction()
	for ball in _round.balls:
		var path: PackedVector2Array = _paths.get(ball.id, PackedVector2Array())
		if path.size() < 2:
			continue
		# The trail lasts a fixed time, so a boosted ball's is longer: the same squares at the same gap, more of them.
		var count := roundi(TRAIL * ball.boost)
		var at := path[1].lerp(path[0], between)  # where Arena draws the ball
		var next := 1
		var gap := TRAIL_GAP
		var drawn := 0
		while drawn < count and next < path.size():
			var left := at.distance_to(path[next])
			if left < gap:
				gap -= left
				at = path[next]
				next += 1
				continue
			at = at.move_toward(path[next], gap)
			gap = TRAIL_GAP
			var t := drawn / (count - 1.0)
			var side := Vector2.ONE * lerpf(TRAIL_SIZE.x, TRAIL_SIZE.y, t)
			_tails.draw_rect(Rect2(at - side * 0.5, side), Color(Palette.BALL, lerpf(TRAIL_ALPHA.x, TRAIL_ALPHA.y, t)))
			drawn += 1


func _draw_pops() -> void:
	var font := UiTheme.numbers()
	var size := UiTheme.number_size(POP_SIZE)
	var newer := _pops.size()  # pop-ups after this one: they age each other
	for pop in _pops:  # oldest first, so the newest is on top
		newer -= 1
		var t := pop.age / POP_TIME
		var rise := POP_RISE * (1.0 - (1.0 - t) * (1.0 - t))
		var width := font.get_string_size(pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		# The layer is in screen pixels (see watch), and the text sits on whole ones, so the pixel font stays sharp.
		var at := (pop.at / _px - Vector2(width * 0.5, rise)).round()
		var colour := _lit(Palette.COINS, POP_STRENGTHS[mini(newer, POP_STRENGTHS.size() - 1)] * (1.0 - t * t))
		# A dark rim: on level 3 a pop-up is always over bricks.
		_text.draw_string_outline(font, at, pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, POP_RIM, Color(Palette.BASE, colour.a))
		_text.draw_string(font, at, pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)
	var label := hint()
	if label:
		_text.draw_string_outline(font, label[1], label[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, POP_RIM, Palette.BASE)
		_text.draw_string(font, label[1], label[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, _lit(Palette.ABILITY, Palette.LIT))


## The arena's hint (Hints, place &"arena") as it is drawn now: [text, where its baseline starts], in the pop-up
## layer's screen pixels from the board's corner, or [] when none shows. A pop-up's text that holds still and
## stays lit, in the lemon of what it is about. "catch" (O6) rides above its drop while the drop falls, and is
## gone once it is caught or past the paddle. "fire" (O7) sits above the queue's next power behind the paddle, from
## the paddle's face out, and names that power. Under
## the thing when there is no room above. Screen pixels and inside the walls, as the pop-ups are, so it reads at
## every zoom. It neither moves of itself nor blinks, so reduce flashing leaves it be. "release" (Catch) sits as
## "fire" does, by the caught ball on the face.
func hint() -> Array:
	var text := Hints.text(&"arena")
	if _round == null or text == "":
		return []
	var shown := Hints.showing(&"arena")
	var fire := shown != &"catch"  # "fire" and "release" start right of what they are about
	var drop: Drop = Hints.context(&"arena").get("drop")
	var on: Rect2  # what it is about, in units
	var face := _round.face()
	if shown == &"fire" and not _round.queue.is_empty():
		var kind := Kinds.of(_round.queue[0])
		text = text.format({"ability": kind.title.to_upper()})
		on = LevelArena.queue_slot(_round, 0, _round.paddle.y)
		on.end.x = _round.paddle.x  # out from the paddle's face, clear of it
	elif shown == &"release" and face and not _round.held:
		on = Rect2(face.pos - Vector2.ONE * face.size * 0.5, Vector2.ONE * face.size)
	elif not fire and drop in _round.drops:
		on = drop.rect()
	else:
		return []
	var box := Rect2(on.position / _px, on.size / _px)
	var field := Rect2(_field.position / _px, _field.size / _px).grow(-POP_RIM)
	var width := UiTheme.numbers().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.number_size(POP_SIZE)).x
	var at := Vector2(box.end.x + HINT_GAP if fire else box.get_center().x - width * 0.5, box.position.y - HINT_GAP)
	if at.y - POP_TALL < field.position.y:
		at.y = box.end.y + HINT_GAP + POP_TALL
	return [text, Vector2(clampf(at.x, field.position.x, field.end.x - width), at.y).round()]
