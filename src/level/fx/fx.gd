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
##      them: the backdrop grid at 0, bricks and the paddle at 10, balls at 20. Arena and the Fx
##      node themselves stay at z_index 0.
##   6. It gives Hud and Summary a z_index of 100. z_index sorts across the whole canvas layer, not
##      inside a parent, so without this anything in Arena above 0 would draw over the Summary.
##   7. Its root script has the three members a test or a shot drives it with (see play.gd): `round`, `fx` and
##      `start(seed)`. So an effect can be set off on the real screen:
##          var level := Main.show_level(1)
##          level.start(7)
##          level.round.blast(Vector2i(55, 3), 64.0)
## Fx's side of it: its children use z_index 1 to 99 and nothing else: 4 for the combo fire (fire.gd), 5 for
## light pools and the Black hole's rings (under the bricks), 15 for particles and shockwaves, 16 for the Black hole (hole.gd),
## 18 for pop-ups, 19 for the trail and 21 for
## Frag's, which ride over the ball they leave from. So no effect, a flash included, covers the HUD or the Summary,
## and none but Frag's covers a ball. Pop-up text uses UiTheme.numbers() and UiTheme.number_size(), because no
## theme reaches a Node2D's children.
## Fx also calls Main.set_bloom as the combo climbs and reads Settings.reduce_flashing. It never changes the round,
## the HUD or anything else the level screen draws. The HUD's cash-out draws its own effects and asks Fx
## only for a bloom and a shake, through kick(), which the level screen connects to LevelHud.smashed.
##
## WHAT IS IN HERE. One script and five layers, each drawn from a plain list. There is no scene per effect.
##   squares   every particle, in fixed arrays of PARTICLES that are written round and round, so there are
##             never more. What a frame's breaks ask for is thinned evenly to DEBRIS (see _process).
##   shapes    a rectangle that grows and fades: a shockwave, the red bar where a ball left, the plus that
##             flares on a multiplier step
##   marks     the same, but small and many: the flash of a brick a ball hit, and the combo's mark with its
##             doublings. Kept apart, so a run of them never pushes a shockwave out
##   pools     the light under an explosion and a throw of Frag
##   bolts     Chain Lightning's, a zigzag of squares each (_draw_sparks)
##   rails     each cannon shot's beam along its way, from cannon_fired (_draw_sparks)
##   shards    Frag's, read from round.shards every frame, with their ways (_ways), the streaks they leave
##             (_lingers), those stuck where they landed (_stuck) and the landings' crosses (_draw_frag)
##   fragments an explosive brick's in flight, read from round.fragments every frame (_draw_sparks)
##   cinders   Burn's spread: squares arcing from a burning brick that broke to the ones beside it (_draw_sparks)
##   the hole the Black hole's, from the round's hole and its signals (HoleLook, hole.gd): its own layers at 5 and 16
##   pops      "+12" and "+5s"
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
## A freeze, a shake and a flash (a kick on top of the bloom) come with a crit (_on_crit, which also
## swells the ball: Arena draws it at ball_size); an explosion, an arc, Frag's throw and landing and a cannon's shot only shake, and procs share a cap on it (PROC_SHAKE_TOP);
## a lost ball and the last brick of a clear shake, and the clear flashes; a combo milestone does all three (F,
## _mark_milestone), stamping its count behind the bricks. Nothing else freezes the game.
## Reduce flashing drops the light pools, the flashes and the red bar, halves the shake, and draws a hit brick's
## flash no brighter than a brick. Shockwaves, squares, pop-ups and the trail stay.
## A moving level's step lands with a small shake and squares off its bricks' paddle-side faces as its slide ends
## (_land); the glow before it is LevelArena's, timed by the SHIFT_ constants here, and the slide is the rules'.
## A hit on the boss shoves it (LevelArena draws the shove, squash, punch and lit strip from boss_hit, by the BOSS_
## constants here), with big chips and a shake; its kill slows everything here to KILL_PACE as it swells, then it
## explodes, in place of the clear's rings.
## Left without an effect: a wall bounce (the wall is slate, and white is the ball's).

# The combo.
const COMBO_TOP := 160  ## The combo count at which the effects are at their biggest
const COMBO_CURVE := 0.5  ## heat = (share of the way to COMBO_TOP) to this power. Under 1 rises fast, then eases
## The share of set_bloom's range the heat alone reaches. The rest is left to the flashes, so that a crit at the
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
const SPECIAL_RING := 72.0  ## The ring from a new ball, a lost ball, the line crossed
const SPECIAL_TIME := 0.3
const PADDLE_RING := 34.0
const PADDLE_TIME := 0.25
const PADDLE_SPARKS := 5.0
## A ball bouncing off a One-Way booster's face (Round, BOOSTERS; the Valve's bounce): the booster's outline growing
## this many units over VALVE_TIME s, and VALVE_SQUARES squares off the face.
const VALVE_GROW := 18.0
const VALVE_TIME := 0.25
const VALVE_SQUARES := 4.0
## The Shield (docs/art.md, 076's C): the squares its face layer breaks into, thrown back toward the paddle, and the
## seconds a layer that grew back glows twice as wide as it lights (LevelArena draws it from shield_up).
const SHIELD_SQUARES := 6.0
const SHIELD_FLASH := 0.15
const GROW_TIME := 0.5  ## A brick coming into view on a moving level flashes over this

# The explosion (docs/art.md: 073's C, a light blast in blue, since the proc fires often). Sizes are for the base
# blast (a reach of 64 units, Board.BRICK.y) and grow with the reach.
const BLAST_RINGS: Array[float] = [96.0, 160.0]  ## Peak sizes
const BLAST_WIDTHS: Array[float] = [3.0, 2.0]
const BLAST_TIMES: Array[float] = [0.3, 0.45]
const BLAST_OUTER := 0.4  ## The outer shockwave's strength: an unlit echo of the inner one
const BLAST_SPARKS := 14.0  ## They fade with the way they fly: one at the far end of BLAST_THROW shows at BLAST_FAR
const BLAST_SIZE := Vector2(3, 6)
const BLAST_THROW := Vector2(24, 120)
const BLAST_FAR := 0.25
const POOL := 360.0  ## The light pool's width at the base blast. It grows by what the reach grows
const POOL_ALPHA := 0.12  ## at its centre
const POOL_FADE := 0.68  ## The share of its radius at which it has faded to nothing
const POOL_TIME := 0.5
const POOLS := 4
const POOL_SIDES := 16  ## Round: it is light, not a shape. As a square it showed its edges and its diagonals

# Chain Lightning (docs/art.md: 073 round 3's pick). A bolt a jump, centre to centre, drawn as squares on ARC_GRID.
const ARC_WIDTH := 2.0  ## Units as it starts; it thins to nothing (plus ARC_THIN) as it fades, and grows with the heat
const ARC_THIN := 0.5
const ARC_LIFE := 0.3
const ARC_GRID := 2.0
const ARC_KINKS := 3  ## Straight runs a bolt, as 073 counts its kinks; the bends between swing to alternate sides
const ARC_SWING := 16.0  ## Units, at most; at least 0.4 of it
const ARC_FLICKER := 0.035  ## Seconds between re-jags, through the first ARC_FLICKER_UNTIL of its life
const ARC_FLICKER_UNTIL := 0.75
const ARC_FORK := 0.6  ## The chance of a branch at each bend: ARC_FORK_STEPS runs that end in the air
const ARC_FORK_STEPS := 3
const ARC_FORK_RUN := Vector2(5, 12)  ## Units a run
const ARC_FORK_WIDTH := 0.6  ## of the bolt's
const ARC_FORK_ALPHA := 0.8
const ARC_NODE := 8.0  ## A square at each brick struck
const ARC_NODE_TIME := 0.25
const ARC_SHAKE := 0.12  ## A jump
const ARCS := 32  ## The most bolts at once

# Frag (docs/art.md: 225's D, Barrage). Sizes in units; all of it grows with the heat but the throw's pool.
# A shard is a bolt along its way with a square head, a streak behind it and a pool of light under it.
const SHARD := Vector2(18, 4)  ## The bolt's length and width
const SHARD_HEAD := 6.0  ## The square at its front
const SHARD_STREAK := 110.0  ## Its way behind it, tapering to SHARD_TAPER of the bolt's width as it fades
const SHARD_TAPER := 0.3
const SHARD_STREAK_LIT := 0.8  ## The streak's strength at the bolt, a share of the bolt's
const SHARD_SAMPLES := 24  ## Physics ticks of each shard's way kept, more than the streak needs at full heat
const SHARD_LINGER := 0.35  ## Seconds the streak stays, dim and unlit, once the shard is gone
const SHARD_LINGER_WIDTH := 0.7  ## of the bolt's
const SHARD_LINGER_ALPHA := 0.6
const SHARD_POOL := 96.0  ## The pool's width under a shard in flight
const SHARD_POOL_ALPHA := 0.16
# The throw: a sky pip on the ball's corners for each charge it holds, corner marks closing on it from the hit to the
# throw, then on the ball a muzzle ring with a dim echo, a pool of light and a shake.
const PIP := 3.0
const PIP_GAP := 2.0  ## From the ball's edge
const CORNERS: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]  ## The pips', in this order
const ARMS: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]  ## A landing cross's
const WINDUP := Vector2(14, 2)  ## The corner marks' gap from the ball as they start and at the throw
const WINDUP_ARM := 4.0
const WINDUP_WIDTH := 2.0
const THROW_RING := Vector2(16, 88)  ## From and to
const THROW_RING_TIME := 0.26
const THROW_ECHO := 1.4  ## The echo is this much bigger and longer, unlit at THROW_ECHO_LIT
const THROW_ECHO_LIT := 0.5
const THROW_POOL := 180.0
const THROW_POOL_ALPHA := 0.18
const THROW_POOL_TIME := 0.25
const THROW_SHAKE := 0.2
# Where a shard lands: it sticks for SHARD_STUCK s, a ring and a cross of four lines burst from it, chips fly back
# the way it came, a brick that holds swells and flashes a sky edge, and a shake.
const SHARD_STUCK := 0.12
const SHARD_SINK := 4.0  ## Its bolt's centre this far back from where it landed, the head in the brick
const SHARD_RING := Vector2(12, 56)
const SHARD_RING_TIME := 0.22
const SHARD_CROSS := Vector2(4, 26)  ## Its arms' reach from the landing, from and to; each starts at 0.4 of it
const SHARD_CROSS_TIME := 0.18
const SHARD_EDGE_TIME := 0.12
const SHARD_SWELL := 8.0
const SHARD_SWELL_TIME := 0.12
const SHARD_CHIPS := 8
const SHARD_CHIP_SIZE := Vector2(3, 5)
const SHARD_THROW := Vector2(14, 56)
const SHARD_SHAKE := 0.06

# A cannon's shot (279's Rail; docs/art.md, "Cannon"): the beam along its way, thinning and fading; at the muzzle a
# ring with its unlit dim echo, a pool of light and squares along the barrel; where it ends a ring and squares every
# way; squares off each wall it bounced off; and a shake. LevelArena draws the cannon's recoil.
const RAIL_LIFE := 0.4
const RAIL_WIDTH := Vector2(9, 1)  ## As it starts and as it is gone, in units
const RAIL_CORE := 0.3  ## Its hot core's share of its width
const MUZZLE_RING := Vector2(10, 56)
const MUZZLE_RING_TIME := 0.25
const MUZZLE_ECHO := 110.0
const MUZZLE_ECHO_TIME := 0.45
const MUZZLE_ECHO_LIT := 0.45
const MUZZLE_POOL := 130.0
const MUZZLE_POOL_ALPHA := 0.22
const MUZZLE_POOL_TIME := 0.45
const MUZZLE_SPARKS := 10
const MUZZLE_THROW := Vector2(20, 90)
const MUZZLE_SPREAD := 0.55
const RAIL_END_RING := Vector2(14, 80)
const RAIL_END_TIME := 0.3
const RAIL_END_SPARKS := 8
const RAIL_END_THROW := Vector2(16, 66)
const RAIL_WALL_SPARKS := 4
const RAIL_WALL_THROW := Vector2(8, 28)
const RAIL_SPARK_SIZE := Vector2(3, 5)
const RAIL_SPARK_LIFE := 0.35
const RAIL_SHAKE := 0.25

# Burn (docs/art.md: 073's C, smoulder). LevelArena draws the glowing hole edge; Fx a tick and the spread.
const BURN_EDGE := 1.5  ## Units: the orange line round the hole
const BURN_FLICKER := 0.55  ## Its strength flickers between this share and full
const BURN_RATE := 40.0  ## Radians a second
const BURN_SWELL := 2.0  ## A tick swells the brick by this in units over BURN_SWELL_TIME
const BURN_SWELL_TIME := 0.1
const BURN_SPARKS := 3.0  ## and spits these out of its hole, every way
const BURN_SPARK := Vector2(2, 3)
const BURN_THROW := Vector2(10, 26)
const BURN_SPARK_LIFE := 0.35
const BURN_CINDERS := 3  ## Squares a spread sends to each brick beside the one that broke, arcing over
const BURN_CINDER := 3.0  ## Units: their side
const BURN_LIFT := 10.0  ## Units the first arcs up at its highest; each next one BURN_LIFT_STEP more
const BURN_LIFT_STEP := 5.0
const BURN_CINDER_LAG := 0.02  ## The first takes Round.CHAIN_DELAY, landing as the brick catches; each next one this longer

# Chain Lightning's static (docs/art.md, the ball): blue squares a charged ball sheds, more often as it charges.
const STATIC_EVERY := Vector2(0.3, 0.05)  ## Seconds between squares, just charged and at the cap
const STATIC_THROW := Vector2(6, 14)
const STATIC_SIZE := Vector2(2, 2)
const STATIC_LIFE := 0.2

# The ball's trail (docs/art.md): 7 squares at the base speed (Balance.base_speed), more behind a faster ball.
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
const POP_RIM := 6  ## Screen pixels of dark rim around the text (3 on each side), so it reads on a brick of any colour
const POP_JOIN := 0.3  ## A coin pop-up younger than this, in seconds,
const POP_NEAR := 60.0  ## and this near, in screen pixels, takes the next coins: no new pop-up on top of it

# Shake, freeze, flash.
const SHAKE := 8.0  ## Screen pixels at full strength. Strength adds up, and the shake goes with its square
const SHAKE_TIME := 0.4  ## Seconds for full strength to die away
const SHAKE_CALM := 0.5  ## With reduce flashing on
const BREAK_SHAKE := 0.07  ## One break cannot be felt (0.07 squared); many at once can
const BREAK_SHAKE_TOP := 0.3  ## but breaks alone never take the shake past this, and the heat does not grow theirs
const BLAST_SHAKE := 0.25
const PROC_SHAKE_TOP := 0.5  ## Procs alone never take the shake past this, so a cascade hums: they share a cap, as breaks do
const LOST_SHAKE := 0.8
const CLEAR_SHAKE := 1.0
const FREEZE_GAP := 0.4  ## The least time from the end of one freeze to the start of the next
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

# A crit (073's A, Heavy), with no hue of its own: the ball and the brick swell, the chips fly further, and it
# freezes, shakes and flashes. The hole's jump shows the damage.
const CRIT_BALL := 22.0  ## The ball is drawn this big, in units, easing back to its own size over
const CRIT_BALL_TIME := 0.14  ## this many seconds
const CRIT_POP := 14.0  ## The brick swells this much, in place of a hit's HIT_POP, over
const CRIT_POP_TIME := 0.2
const CRIT_SPARKS := 16.0  ## Chips off the face, in place of a hit's HIT_SPARKS
const CRIT_THROW := Vector2(28, 130)
const CRIT_FREEZE := 0.06
const CRIT_SHAKE := 0.35
const CRIT_FLASH := 0.15

const HEARD: Array[StringName] = [&"brick_hit", &"brick_broken", &"crit", &"ball_bounced", &"ball_added", &"ball_lost",
		&"exploded", &"arced", &"frag_spent", &"frag_thrown", &"shard_hit", &"spread", &"shifted", &"combo_changed",
		&"shield_grew", &"crossed", &"cannon_fired", &"ended"]

## A moving level's step (Round, MOVING LEVELS), in three beats. LevelArena draws the first two, Fx the third.
const SHIFT_WARN := 0.4  ## Seconds before a step that the paddle-side faces of the level's bricks start to glow
const SHIFT_EDGE := 3.0  ## That glowing face's width, in units
const SHIFT_GLOW := 8.0  ## Palette.lit's boost on it at the step, up from the brick's own LIT
const SHIFT_PALE := 0.6  ## and how far its colour has gone toward Palette.TEXT: a lit colour is at its full hue already
const SHIFT_SHAKE := 0.5  ## As it lands: the shake raised to at least this (heat does not grow it)
const SHIFT_SPARKS := 3.0  ## and squares off each moved brick's paddle-side face
## A heavy advance's (LevelMove.heavy, 207-4's Shove), in their place: the glow starts HEAVY_WARN s before a step (no sooner
## than the last slide's end), HEAVY_EDGE units wide, HEAVY_PALE toward the primary text; the landing shake at least
## HEAVY_SHAKE (about 4 px), HEAVY_SPARKS squares off each brick's open paddle-side face (a block's front), HEAVY_BOSS off
## the boss's, and a brick coming into view swells HEAVY_POP.
const HEAVY_WARN := 0.6
const HEAVY_EDGE := 5.0
const HEAVY_PALE := 0.85
const HEAVY_SHAKE := 0.7
const HEAVY_SPARKS := 5.0
const HEAVY_BOSS := 16.0
const HEAVY_POP := 10.0
## The look's switches (425, 069's toggles but the slide, by 381-2's ids): the six beats on and every idea off is
## today's look. The game's six beats: the warning glow (LevelArena), the landing shake, squares and arrival swell
## (_land, and a laid ghost turning solid: look), the hit flash on a brick that holds (_on_brick_hit) and the break pop
## (_on_brick_broken). The ideas that change a brick's shape (428): stretch and squash, smear and unfold in (look,
## smear). The ideas that move a brick's picture (PICTURE). Each level sets them to its look as it opens (use_look,
## level.gd's `look`, 436); the preset picker (src/debug/looks.gd) flips them by hand in a debug build.
static var looks: Dictionary[String, bool] = {warn = true, landShake = true, landSquares = true, arrive = true,
		hitFlash = true, breakFx = true, stretch = false, smear = false, unfold = false, wave = false, rows = false,
		windup = false, overshoot = false, stepped = false, shiver = false, bob = false, recoil = false, elastic = false}
## The ideas that change a brick's shape (428), by 381-2's numbers, only in the picture: a ball meets the brick where
## the rules have it. Stretch and squash: a sliding brick is longer along its way by its speed over STRETCH_SPEED (at
## most STRETCH_TOP more) and thinner across by STRETCH_THIN of that, its leading face kept; as it lands it is SQUASH
## shorter along and longer across, easing back over SQUASH_TIME. Smear: a sliding brick trails its unlit colour at
## SMEAR_ALPHA, as long as it goes in SMEAR_TIME s. Unfold in: a brick coming into view, or one the boss lays, is
## folded behind the back wall or the boss's face until its centre is past it, then grows out of it over UNFOLD_TIME s.
const STRETCH_SPEED := 128.0
const STRETCH_TOP := 0.5
const STRETCH_THIN := 0.4
const SQUASH := Vector2(0.3, 0.07)
const SQUASH_TIME := 0.16
const SMEAR_TIME := 0.15
const SMEAR_ALPHA := 0.6
const UNFOLD_TIME := 0.25
## 069's ideas that move a brick's picture (427), by 381-2's numbers, in units and seconds of the round's clock. They
## move only where a brick is drawn (picture()), never where the rules have it, and only along its own last move, so
## a ball meets the face the rules have, never more than that move from the one drawn. The boss has none: its hits and
## the back wall riding on it are its own (LevelArena._boss).
##   wave       column wave: a move starts WAVE_LAG s later a column back from the field's front
##   rows       row cascade: and ROW_LAG s later a brick row down from the top. Each still lands on time, as the rules
##              do, catching up: the whole field's spread is scaled into LAG_SHARE of the level's slide, and none starts
##              later than LAG_SHARE into its own (an Invaders squadron's tick). None lags on a field that creeps
##   windup     wind-up: at rest, LEAN.x units away from the paddle over the LEAN.y s before a move toward it (a step
##              its warning counts down to, or one the rules have begun and it waits on), and back over its first
##              LEAN.y s; LEAN.x for each LEAN.y s it has stood still at the most, so a body that never rests barely leans
##   overshoot  overshoot: OVERSHOOT.x units on past its place and back over OVERSHOOT.y s as it lands
##   stepped    stepped slide: the slide drawn in STEPS hard frames, the last as it lands
##   shiver     shiver: up to SHIVER units either way, whole ones, through its warning (warning())
##   bob        idle bob: a BOB.x unit wave, BOB.y half turns a second, rolling down the field by BOB_SKEW a column
##              and a brick row
##   recoil     hit recoil: a ball's hit that holds springs it off the ball and back over RECOIL.y s, at most about
##              2 / 3 of RECOIL.x units
##   elastic    elastic shove: a move away from the paddle springs ELASTIC.x past and wobbles home over ELASTIC.y s
const PICTURE: Array[String] = ["wave", "rows", "windup", "overshoot", "stepped", "shiver", "bob", "recoil", "elastic"]
enum Idea { WAVE = 1, ROWS = 2, WINDUP = 4, OVERSHOOT = 8, STEPPED = 16, SHIVER = 32, BOB = 64, RECOIL = 128, ELASTIC = 256 }  ## PICTURE's bits, in its order
const WAVE_LAG := 0.008
const ROW_LAG := 0.022
const LAG_SHARE := 0.5
const LEAN := Vector2(3.0, 0.15)
const LEAN_SLOP := 0.05  ## How near a move must start to when its lean was due for the move to bring it back
const OVERSHOOT := Vector2(3.0, 0.2)
const STEPS := 3.0
const SHIVER := 1.5
const BOB := Vector2(1.2, 1.2)
const BOB_SKEW := Vector2(0.45, 0.35)
const RECOIL := Vector2(4.5, 0.22)
const ELASTIC := Vector2(6.0, 0.6)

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
	var life := 0.3
	var age := 0.0  ## Below 0 it has not started


class Pop:
	var at: Vector2  ## The middle of the text's baseline as it starts, in units
	var text: String
	var colour: Color  ## The stamp's; a coin pop-up is always Palette.COINS
	var coins := 0
	var age := 0.0


## A bolt of Chain Lightning: its zigzag and its branches, re-jagged while it flickers.
class Bolt:
	var from: Vector2
	var to: Vector2
	var runs: Array[PackedVector2Array] = []  ## The zigzag first, then each branch
	var age := 0.0
	var jagged := 0.0  ## Its age at the last re-jag


## Burn's spread from a burning brick that broke to one beside it: BURN_CINDERS squares, the i-th arcing
## BURN_LIFT + BURN_LIFT_STEP * i over the straight line and landing CHAIN_DELAY + BURN_CINDER_LAG * i on.
class Cinder:
	var from: Vector2
	var to: Vector2
	var age := 0.0


## What a shard of Frag leaves (225's D): its streak, lingering once it is gone (`way`, newest first), or the shard
## itself stuck where it landed (`way` that one point, `dir` its way).
class Trace:
	var way: PackedVector2Array
	var dir: Vector2
	var life := SHARD_LINGER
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
## Seconds since a layer of the Shield last grew back; INF before one.
var shield_up := INF
## The share of its HP the boss had lost before that hit: the lit strip's inner edge.
var boss_was := 0.0
var _boss_lost := 0.0  ## The share the boss had lost after the last hit Fx saw: the next one's boss_was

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
## What this frame's breaks and hits ask for: [area, colour, dir, how many, throw]. Dealt out in _process.
var _asked: Array[Array] = []
var _asked_n := 0.0

var _shapes: Array[Shape] = []
var _marks: Array[Shape] = []  ## The small ones, kept apart so that a run of them never pushes a shockwave out
var _pools: Array[Shape] = []
var _pops: Array[Pop] = []
var _bolts: Array[Bolt] = []
var _cinders: Array[Cinder] = []
## Where each shard in flight was on the last ticks, newest first.
var _ways: Dictionary[Round.Shard, PackedVector2Array] = {}
var _lingers: Array[Trace] = []
var _stuck: Array[Trace] = []
var _crosses: Array[Shape] = []  ## A landing's cross of four lines, its size its arms' reach
var _rails: Array[Trace] = []  ## Each cannon shot's beam, its way from the muzzle (Round.cannon_fired)
var _windups: Dictionary[int, float] = {}  ## The round's clock as each ball spent one, until its throw
var _paid: Pop  ## The pop-up this frame's coins add up in
var _paths: Dictionary[int, PackedVector2Array] = {}  ## Where each ball was on the last ticks, newest first
var _static: Dictionary[int, float] = {}  ## Seconds to each charged ball's next static square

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
var _milestone := 0  ## A milestone the combo reached this frame, or 0
var _stamp: Pop = null  ## The count stamped behind the bricks, while it fades; `at` is the arena's middle
static var _label_font: FontVariation = null  ## "COMBO" over the stamp: Silkscreen, spaced out
var _landing: Dictionary[Brick, Vector2] = {}  ## A moving level's waves on their way in: each brick, the round's clock it lands at and 1 for one that comes into view (_land)
var _landing_at := INF  ## and the soonest of those clocks
var pictured := false  ## One of PICTURE is on, so LevelArena draws the bricks every frame
var _ideas := 0  ## PICTURE's switches on, as Idea bits: read once a frame, as picture() runs for every brick
var _wound: Dictionary[Brick, Vector2] = {}  ## Each brick leaning back at rest (windup): the round's clock it came to rest at, and its picture's next move is due at
var _recoils: Dictionary[Brick, Vector3] = {}  ## Each brick a ball hit (recoil): the way off the ball, and the round's clock
var _front := 0.0  ## The field's front (wave): the top left square of its frontmost brick as last drawn, in units
var _front_next := INF
var _lag_k := 0.0  ## The share of WAVE_LAG and ROW_LAG the level's slide leaves room for (LAG_SHARE)
var _ghosts: Dictionary[Brick, bool] = {}  ## The laid ghosts look() saw, each swelling as it turns solid
var _folded: Dictionary[Brick, bool] = {}  ## With unfold on, the bricks look() saw folded behind their face
var _unfolds: Dictionary[Brick, float] = {}  ## and the round's clock each came past it at, while it unfolds
var _knock_from := 0.0  ## The boss's knock as its last hit came: a hit in a shove rises from there
var _kill := INF  ## Seconds since the boss died; INF while it lives
var _kill_rect: Rect2  ## Where it stood, cut to the grid
var _crit := false  ## The hit about to arrive is a crit's: its picture is _on_crit's, not a hit's
var _swells: Dictionary[int, float] = {}  ## Seconds since each ball's last crit, while it swells (ball_size)

var _fire := ComboFire.new()  ## The combo's fire from BLAZING (fire.gd): its two grids at 4, its sparks with ours
var _ground := _layer(4, func() -> void: ComboFire.draw(_ground, _fire.ground))
var _flames := _layer(4, func() -> void: ComboFire.draw(_flames, _fire.flames))
var _under := _layer(5, _draw_pools)
var _sparks := _layer(15, _draw_sparks)
var _tails := _layer(19, _draw_trail)
var _text := _layer(18, _draw_pops)
var _over := _layer(21, _draw_frag)  ## Frag's: thrown from the ball, they ride over it
var _hole := HoleLook.new(self)  ## The Black hole's (hole.gd): its rings under the bricks, the rest over them
var _pit := _layer(5, func() -> void: _hole.draw_under(_pit))
var _holes := _layer(16, func() -> void: _hole.draw(_holes))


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
	_hole.watch(round)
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
	_marks.clear()
	_pools.clear()
	_pops.clear()
	_bolts.clear()
	_cinders.clear()
	_ways.clear()
	_lingers.clear()
	_stuck.clear()
	_crosses.clear()
	_rails.clear()
	_windups.clear()
	_paid = null
	_paths.clear()
	_static.clear()
	_fire.stop()
	_hole.clear()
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
	_wound.clear()
	_recoils.clear()
	_front_next = INF
	_ghosts.clear()
	_folded.clear()
	_unfolds.clear()
	boss_hit = INF
	shield_up = INF
	boss_was = 0.0
	_boss_lost = 0.0
	_knock_from = 0.0
	_crit = false
	_swells.clear()
	_kill = INF
	Main.set_bloom(0.0)
	_redraw()


## Sets every switch in `looks`: on if `on` names it, off if not; an id `on` names that `looks` lacks is ignored.
static func use_look(on: PackedStringArray) -> void:
	for id in looks:
		looks[id] = id in on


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


## The side to draw `ball` at, in units: its own, or after a crit from CRIT_BALL back to it, easing out.
func ball_size(ball: Ball) -> float:
	if not _swells.has(ball.id):
		return ball.size
	return lerpf(CRIT_BALL, ball.size, 1.0 - pow(1.0 - _swells[ball.id] / CRIT_BALL_TIME, 3.0))


## How stretched to draw `ball`, 0 to 1, along its way: nearing the Black hole or just fired from its exit (HoleLook).
func ball_stretch(ball: Ball) -> float:
	return _hole.stretch(ball)


func _physics_process(delta: float) -> void:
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
		if ball.static_charge <= 0.0 or _round.stats.lightning_chance <= 0.0:
			_static.erase(ball.id)
			continue
		var wait: float = _static.get(ball.id, 0.0) - delta
		if wait <= 0.0:
			_square(ball.rect(), Palette.PLAYER, Vector2.ZERO, STATIC_THROW, STATIC_SIZE, SPREAD, STATIC_LIFE)
			wait += lerpf(STATIC_EVERY.x, STATIC_EVERY.y, ball.static_charge / _round.stats.static_cap)
		_static[ball.id] = wait
	var ways: Dictionary[Round.Shard, PackedVector2Array] = {}
	for shard in _round.shards:
		var way: PackedVector2Array = _ways.get(shard, PackedVector2Array())
		_ways.erase(shard)
		way.insert(0, shard.pos)
		if way.size() > SHARD_SAMPLES:
			way.resize(SHARD_SAMPLES)
		ways[shard] = way
	for way in _ways.values():  # what is left is gone: its streak lingers
		var trace := Trace.new()
		trace.way = way
		_add(_lingers, trace)
	_ways = ways


func _process(delta: float) -> void:
	if _round == null and not _alone:
		return
	if _kill < KILL_SLOW:  # the kill's slow motion, then its explosion
		_kill += delta
		if _kill >= KILL_SLOW:
			_explode()
		delta *= KILL_PACE
	boss_hit += delta
	shield_up += delta
	for id in _swells.keys():
		_swells[id] += delta
		if _swells[id] >= CRIT_BALL_TIME:
			_swells.erase(id)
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
	_ideas = 0
	for i in PICTURE.size():
		if looks[PICTURE[i]]:
			_ideas |= 1 << i
	pictured = _ideas != 0
	if _round and pictured:
		_front = _front_next if _front_next < INF else _front
		_front_next = INF
		var spread := _spread(Vector2(_round.back_wall(), _round.board.size().y))
		_lag_k = 0.0 if _round.board.creeps() or spread <= 0.0 else minf(_round.board.slide_time() * LAG_SHARE / spread, 1.0)
	_fire.process(delta, heat)
	_hole.process()

	# A big blast breaks a hundred bricks in one step, so what the frame asked for is dealt out
	# here: every break gets the same share of DEBRIS, and a row that broke at once sparkles evenly along its length.
	var share := minf(1.0, DEBRIS / maxf(_asked_n, 1.0))
	var owed := randf()
	for ask in _asked:
		owed += ask[3] * share
		while owed >= 1.0:
			owed -= 1.0
			_square(ask[0], ask[1], ask[2], ask[4], BREAK_SIZE)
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
	for list: Array in [_marks, _shapes, _pools, _crosses, _lingers, _stuck, _rails]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age >= list[i].life:
				list.remove_at(i)
	for i in range(_pops.size() - 1, -1, -1):
		_pops[i].age += delta
		if _pops[i].age >= POP_TIME:
			_pops.remove_at(i)
	for i in range(_bolts.size() - 1, -1, -1):
		var bolt := _bolts[i]
		bolt.age += delta
		if bolt.age >= ARC_LIFE:
			_bolts.remove_at(i)
		elif not Settings.reduce_flashing and bolt.age - bolt.jagged > ARC_FLICKER and bolt.age < ARC_LIFE * ARC_FLICKER_UNTIL:
			bolt.jagged = bolt.age
			_jag(bolt)
	for i in range(_cinders.size() - 1, -1, -1):
		_cinders[i].age += delta
		if _cinders[i].age >= Round.CHAIN_DELAY + BURN_CINDER_LAG * (BURN_CINDERS - 1):
			_cinders.remove_at(i)
	_redraw()


# --- What sets off what. ---

func _on_brick_hit(brick: Brick, hp_left: float, cause: Round.Cause) -> void:
	var crit := _crit
	_crit = false
	var rect := _drawn(brick).grow(-1.0)
	_last = rect.get_center()
	if brick.booster and cause == Round.Cause.BALL:  # a pass: LevelArena widens its chevrons, no chips and no flash
		return
	var colour := Palette.brick(brick)
	var ball := _nearest(rect) if cause == Round.Cause.BALL else null
	var boss := brick == _round.boss
	if ball and not boss and looks.recoil:
		var off := ball.pos.direction_to(rect.get_center())
		_recoils[brick] = Vector3(off.x, off.y, _round.clock)
	if boss:  # its shove starts (LevelArena draws it), on every kind of hit
		boss_was = _boss_lost
		_boss_lost = 1.0 - hp_left / _round.boss.max_hp
		_knock_from = boss_knock()
		boss_hit = 0.0
		_boss_hit(rect, ball)
	if ball == null:  # a proc, which has its own picture: a few chips, every way (a shard's are _on_shard_hit's)
		if cause == Round.Cause.BURN:  # 073's Burn C: a tick swells the brick in orange and spits sparks out of its hole
			if not boss:
				_pulse(rect, Palette.BURN, BURN_SWELL, BURN_SWELL_TIME)
			for i in int(BURN_SPARKS * (1.0 + MORE_SPARKS * heat)):
				_square(Rect2(rect.get_center(), Vector2.ZERO), Palette.BURN, Vector2.ZERO, BURN_THROW, BURN_SPARK, SPREAD, BURN_SPARK_LIFE)
		elif cause != Round.Cause.SHARD and looks.hitFlash:
			_ask(rect, colour, Vector2.ZERO, HIT_SPARKS * 0.5, HIT_THROW)
		return
	# The ball is on the face it hit. The chips fly off that face, out into the open where they are seen (on
	# the brick they would be squares of its own colour), and the brick flashes.
	var at := ball.pos.clamp(rect.position, rect.end)
	if not boss and not crit and looks.hitFlash:  # the boss's are _boss_hit's, and its flash LevelArena's; a crit's are _on_crit's
		_ask(Rect2(at, Vector2.ZERO), colour, at.direction_to(ball.pos), HIT_SPARKS, HIT_THROW)
		_pulse(rect, colour, HIT_POP, HIT_POP_TIME)
	# A hit that holds grows the combo as a break does, so it has the combo's mark too, smaller, its squares off
	# the face that was hit.
	if heat > 0.0:
		_mark(Rect2(at, Vector2.ZERO), at.direction_to(ball.pos), HOT_HOLD)


func _on_brick_broken(brick: Brick, cause: Round.Cause, dir: Vector2, coins: int) -> void:
	_hole.broken(brick, cause)
	_crit = false  # a crit that breaks the brick has its own picture and the break's too
	var rect := _drawn(brick).grow(-1.0)
	_wound.erase(brick)
	_recoils.erase(brick)
	if brick == _round.boss:  # its kill (C): the hit's chips and shake, then slow motion as it swells, and it explodes
		_boss_hit(rect, _nearest(rect) if cause == Round.Cause.BALL else null)
		_kill = 0.0
		_kill_rect = _round.boss_rect().intersection(_round.board.grid())  # the part in view
		return
	var colour := Palette.brick(brick)
	_last = rect.get_center()
	# A calm shake: a break's does not grow with the heat, and breaks alone stop at BREAK_SHAKE_TOP. Not through
	# _shake, which grows with the heat: a stream of breaks at full heat soon pinned the shake at its top.
	if _strength < BREAK_SHAKE_TOP:
		_strength = minf(_strength + BREAK_SHAKE, BREAK_SHAKE_TOP)
	# A ball's squares fly back out with it, ahead of the ball as it leaves: it came through open space, so they
	# are seen. Thrown on the way the ball was going they fly over a wall of bricks of their own colour.
	var by_ball := cause == Round.Cause.BALL
	if looks.breakFx:
		_ask(rect, colour, -dir if by_ball else dir,
				BREAK_SPARKS * (1.0 + MORE_SPARKS * heat), BREAK_THROW * (1.0 + MORE_SIZE * heat))
		if by_ball:  # the brick flashes as it goes; not for a blast: it has a shockwave, and the hole it leaves is the picture
			_pulse(rect, colour, BREAK_POP, BREAK_POP_TIME)
	if by_ball:
		_fire.ignite(_last)
	if by_ball and heat > 0.0:
		_mark(rect, -dir, 1.0)
	# A brick hit in a combo has none: the combo's coins arrive at its end, in the HUD's cash-out.
	if coins > 0 and _round.combo.count == 0:
		# ponytail: one pop-up for everything a frame pays, where its first brick broke, so a blast reads "+12"
		# and not twelve "+1". Two balls that break bricks far apart in the same frame share it; give each
		# cause its own if that is ever seen.
		if _paid == null:
			_paid = _pop(Vector2(_last.x, rect.position.y - POP_ABOVE * _px))
		_paid.coins += coins
		_paid.text = "+%d" % _paid.coins


## A ball's hit is a crit (073's A, Heavy): the ball swells (ball_size), the brick swells and throws CRIT_SPARKS
## chips off the face, and the game freezes, shakes and flashes. Its brick_hit or brick_broken comes next.
func _on_crit(ball: Ball, brick: Brick) -> void:
	_crit = true
	_swells[ball.id] = 0.0
	var rect := _drawn(brick).grow(-1.0)
	var at := ball.pos.clamp(rect.position, rect.end)
	_ask(Rect2(at, Vector2.ZERO), Palette.brick(brick), at.direction_to(ball.pos), CRIT_SPARKS, CRIT_THROW)
	if brick != _round.boss:  # the boss's swell is its shove (LevelArena)
		_pulse(rect, Palette.brick(brick), CRIT_POP, CRIT_POP_TIME)
	_freeze(CRIT_FREEZE)
	_shake(CRIT_SHAKE)
	_flash(CRIT_FLASH)


## A blast went off (073's Explosion C): no freeze and no flash, since the proc fires often, and a shake under
## PROC_SHAKE_TOP. Each gets its whole picture; PARTICLES caps their squares however many there are.
func _on_exploded(pos: Vector2, reach: float, bricks: Array[Brick]) -> void:
	var grow := reach / Board.BRICK.y * (1.0 + MORE_SIZE * heat)
	_ring(pos, BLAST_RINGS[0] * grow, BLAST_WIDTHS[0], Palette.PLAYER, BLAST_TIMES[0])
	_ring(pos, BLAST_RINGS[1] * grow, BLAST_WIDTHS[1], Palette.PLAYER_DIM, BLAST_TIMES[1]).boost = BLAST_OUTER
	_light(pos, POOL + 2.0 * (reach - Board.BRICK.y), POOL_ALPHA, POOL_TIME)
	_shake(BLAST_SHAKE, PROC_SHAKE_TOP)
	# Two thirds blue, a third in the colours of the bricks it is about to hit, dimmer the further they fly.
	var board := _round.board
	for i in int(BLAST_SPARKS * (1.0 + MORE_SPARKS * heat)):
		var colour := Palette.PLAYER if i % 3 != 0 or bricks.is_empty() else Palette.brick(bricks.pick_random())
		var way := randf_range(BLAST_THROW.x, BLAST_THROW.y)
		_square(Rect2(pos, Vector2.ZERO), colour.darkened((1.0 - BLAST_FAR) * way / BLAST_THROW.y), Vector2.ZERO, Vector2.ONE * way * grow, BLAST_SIZE)


## An arc jumped (073 round 3's Chain Lightning): a bolt from `from` to `to`, a node at the brick struck (and at
## the brick hit, on its first jump), and a shake under PROC_SHAKE_TOP.
func _on_arced(from: Vector2, to: Vector2, first: bool) -> void:
	var bolt := Bolt.new()
	bolt.from = from
	bolt.to = to
	_jag(bolt)
	_bolts.append(bolt)
	if _bolts.size() > ARCS:
		_bolts.pop_front()
	for at: Vector2 in ([from, to] if first else [to]):
		_shape(_marks, at, Vector2.ONE * ARC_NODE, Vector2.ONE * ARC_NODE, Palette.PLAYER, 0.0, ARC_NODE_TIME).boost = 1.0 if Settings.reduce_flashing else RING_BOOST
	_shake(ARC_SHAKE, PROC_SHAKE_TOP)


## A hit spent `ball`'s Frag charge: its corner marks (_draw_frag) close on it from now till the throw.
func _on_frag_spent(ball: Ball) -> void:
	_windups[ball.id] = _round.clock


## Frag's shards left `ball` (225's D): a muzzle ring with its dim echo, a pool of light and a shake under
## PROC_SHAKE_TOP, on the ball. Its corner marks (_draw_frag) end here.
func _on_frag_thrown(ball: Ball) -> void:
	_windups.erase(ball.id)
	var pos := ball.pos
	var grow := 1.0 + MORE_SIZE * heat
	var from := Vector2.ONE * THROW_RING.x
	_shape(_shapes, pos, from, Vector2.ONE * THROW_RING.y * grow, Palette.PLAYER, 3.0, THROW_RING_TIME)
	_shape(_shapes, pos, from, Vector2.ONE * THROW_RING.y * THROW_ECHO * grow, Palette.PLAYER_DIM, 2.0, THROW_RING_TIME * THROW_ECHO).boost = THROW_ECHO_LIT
	_light(pos, THROW_POOL, THROW_POOL_ALPHA, THROW_POOL_TIME)
	_shake(THROW_SHAKE, PROC_SHAKE_TOP)


## A cannon fired (279's Rail): its beam along `way` (_draw_sparks), a ring, its echo, a pool and squares at the
## muzzle, squares off each wall it bounced off, a ring and squares where it ended, and a shake under PROC_SHAKE_TOP.
func _on_cannon_fired(cannon: Round.Cannon, way: PackedVector2Array) -> void:
	var rail := Trace.new()
	rail.way = way
	rail.life = RAIL_LIFE
	_add(_rails, rail)
	var at := way[0]
	var aim := Vector2.from_angle(cannon.angle)
	_shape(_shapes, at, Vector2.ONE * MUZZLE_RING.x, Vector2.ONE * MUZZLE_RING.y, Palette.PLAYER, 3.0, MUZZLE_RING_TIME)
	_shape(_shapes, at, Vector2.ONE * MUZZLE_RING.x, Vector2.ONE * MUZZLE_ECHO, Palette.PLAYER_DIM, 2.0, MUZZLE_ECHO_TIME).boost = MUZZLE_ECHO_LIT
	_light(at, MUZZLE_POOL, MUZZLE_POOL_ALPHA, MUZZLE_POOL_TIME)
	for i in MUZZLE_SPARKS:
		_square(Rect2(at, Vector2.ZERO), Palette.PLAYER, aim, MUZZLE_THROW, RAIL_SPARK_SIZE, MUZZLE_SPREAD, RAIL_SPARK_LIFE)
	for k in range(1, way.size() - 1):
		for i in RAIL_WALL_SPARKS:
			_square(Rect2(way[k], Vector2.ZERO), Palette.PLAYER, (way[k + 1] - way[k]).normalized(), RAIL_WALL_THROW, RAIL_SPARK_SIZE, MUZZLE_SPREAD, RAIL_SPARK_LIFE)
	var end := way[way.size() - 1]
	_shape(_shapes, end, Vector2.ONE * RAIL_END_RING.x, Vector2.ONE * RAIL_END_RING.y, Palette.PLAYER, 3.0, RAIL_END_TIME)
	for i in RAIL_END_SPARKS:
		_square(Rect2(end, Vector2.ZERO), Palette.PLAYER, Vector2.ZERO, RAIL_END_THROW, RAIL_SPARK_SIZE, SPREAD, RAIL_SPARK_LIFE)
	_shake(RAIL_SHAKE, PROC_SHAKE_TOP)


## A shard struck a brick (225's D): it sticks there a moment, a ring and a cross burst from it, SHARD_CHIPS blue
## squares fly back the way it came, and a shake under PROC_SHAKE_TOP; a brick that held throws its chips that way
## too, swells and flashes a sky edge (the boss's swell is its shove, LevelArena's).
func _on_shard_hit(brick: Brick, pos: Vector2, dir: Vector2) -> void:
	var grow := 1.0 + MORE_SIZE * heat
	var at := Rect2(pos, Vector2.ZERO)
	for i in SHARD_CHIPS:
		_square(at, Palette.PLAYER, -dir, SHARD_THROW * grow, SHARD_CHIP_SIZE)
	var stuck := Trace.new()
	stuck.way = PackedVector2Array([pos])
	stuck.dir = dir
	stuck.life = SHARD_STUCK
	_add(_stuck, stuck)
	_shape(_shapes, pos, Vector2.ONE * SHARD_RING.x, Vector2.ONE * SHARD_RING.y * grow, Palette.PLAYER, 2.0, SHARD_RING_TIME)
	var peak := SHARD_CROSS.x + (SHARD_CROSS.y - SHARD_CROSS.x) * grow
	_shape(_crosses, pos, Vector2.ONE * SHARD_CROSS.x, Vector2.ONE * peak, Palette.PLAYER, 2.0, SHARD_CROSS_TIME)
	_shake(SHARD_SHAKE, PROC_SHAKE_TOP)
	if not _round.board.holds(brick):  # it broke: _on_brick_broken has its picture
		return
	var colour := Palette.brick(brick)
	_ask(at, colour, -dir, HIT_SPARKS * 0.5, HIT_THROW)
	if brick != _round.boss:
		var rect := _drawn(brick).grow(-1.0)
		_pulse(rect, colour, SHARD_SWELL, SHARD_SWELL_TIME)
		_shape(_marks, rect.get_center(), rect.size, rect.size, Palette.PLAYER, 2.0, SHARD_EDGE_TIME).boost = Palette.LIT if Settings.reduce_flashing else RING_BOOST


## A burning brick broke (073's Burn C): BURN_CINDERS orange squares arc from it to each brick in `cells`, the first
## landing as that brick catches.
func _on_spread(brick: Brick, bricks: Array[Brick]) -> void:
	var from := brick.place(_round.clock).get_center()
	for b in bricks:
		var cinder := Cinder.new()
		cinder.from = from
		cinder.to = Board.point(b, from)
		_cinders.append(cinder)


## A bolt's zigzag, new: ARC_KINKS runs whose bends swing to alternate sides, and a branch at each bend at ARC_FORK.
func _jag(bolt: Bolt) -> void:
	var way := bolt.to - bolt.from
	var side := way.orthogonal().normalized()
	var line := PackedVector2Array([bolt.from])
	for i in range(1, ARC_KINKS):
		line.append(bolt.from + way * i / ARC_KINKS + side * (1 if i % 2 else -1) * ARC_SWING * randf_range(0.4, 1.0))
	line.append(bolt.to)
	bolt.runs = [line]
	for i in range(1, line.size() - 1):
		if randf() >= ARC_FORK:
			continue
		var heading := (line[i] - line[i - 1]).angle() + (-1 if randf() < 0.5 else 1) * randf_range(0.5, 1.1)
		var fork := PackedVector2Array([line[i]])
		for k in ARC_FORK_STEPS:
			fork.append(fork[k] + Vector2.from_angle(heading + randf_range(-0.7, 0.7)) * randf_range(ARC_FORK_RUN.x, ARC_FORK_RUN.y))
		bolt.runs.append(fork)


## A moving level's wave stepped. It slides onto its squares (Round, SLIDES; by the round's clock, so a freeze holds
## it) and lands as its slide ends, in _land; a field that creeps (LevelMove.creeps) never lands.
func _on_shifted(bricks: Array[Brick], columns: int) -> void:
	if _round.board.creeps():
		return
	for b in bricks:
		var lands := b.slid_at + b.slid_for
		_landing[b] = Vector2(lands, 1.0 if b.at.x + columns >= _round.board.cols else 0.0)
		_landing_at = minf(_landing_at, _landing[b].x)  # as stored, a float32, so _land finds it due


## The thump of a moving level's waves landing, each as its slide ends: a small shake, squares off the paddle-side
## face of every moved brick still standing, in its colour, and a flash on each brick that has just come into view.
func _land() -> void:
	_landing_at = INF
	var board := _round.board
	var heavy := board.heavy()
	if looks.landShake:
		_strength = maxf(_strength, HEAVY_SHAKE if heavy else SHIFT_SHAKE)
	for brick: Brick in _landing.keys():
		var due: Vector2 = _landing[brick]
		if due.x > _round.clock:
			_landing_at = minf(_landing_at, due.x)
			continue
		_landing.erase(brick)
		if not board.holds(brick) or not board.in_view(brick):
			continue
		var rect := brick.rect().intersection(board.grid()).grow(-1.0)
		var sparks := SHIFT_SPARKS
		if heavy:  # only a face open to the paddle: a block's front. ponytail: by its top square, exact on Blocks' columns
			sparks = HEAVY_BOSS if brick == _round.boss else 0.0 if board.squares.has(brick.at + Vector2i.LEFT) else HEAVY_SPARKS
		if looks.landSquares:
			_ask(Rect2(rect.position, Vector2(0.0, rect.size.y)), Palette.brick(brick), Vector2.LEFT, sparks, HIT_THROW)
		if due.y > 0.0:
			_arrive(brick)


## The arrival swell (looks.arrive) on `brick`, in view, as it comes into view or a laid ghost turns solid: filled once
## more in its colour, swelling as it fades.
func _arrive(brick: Brick) -> void:
	var board := _round.board
	if looks.arrive and board.in_view(brick):
		_pulse(brick.rect().intersection(board.grid()).grow(-1.0), Palette.brick(brick), HEAVY_POP if board.heavy() else HIT_POP, GROW_TIME)


## Where LevelArena draws `brick` (but the boss or a loose crate's) that the rules have at `rect` (Brick.place), uncut,
## by the ideas that change a brick's shape (stretch and squash, unfold in): empty while it is folded behind its face.
## It also sees each laid ghost (Brick.ghost) turn solid, and swells it (_arrive). With no
## round watched (clear), `rect` as it is.
func look(brick: Brick, rect: Rect2) -> Rect2:
	if _round == null:
		return rect
	if brick.ghost:
		_ghosts[brick] = true
	elif not _ghosts.is_empty() and _ghosts.erase(brick):
		_arrive(brick)
	var centre := rect.get_center().x
	if looks.stretch:
		rect = _stretch(brick, rect)
	if not looks.unfold:
		return rect
	var face := _face(brick)
	if centre >= face:
		_folded[brick] = true
		return Rect2()
	if _folded.erase(brick):
		_unfolds[brick] = _round.clock
	var u: float = (_round.clock - _unfolds.get(brick, -INF)) / UNFOLD_TIME
	if u >= 1.0:
		_unfolds.erase(brick)
		return rect
	rect.end.x = minf(rect.end.x, face)  # it grows out of its face from the part already past it
	var w := rect.size.x * (1.0 - pow(1.0 - u, 3.0))
	return Rect2(rect.end.x - w, rect.position.y, w, rect.size.y)


## The trail LevelArena draws behind `brick`, drawn at `drawn`, as it slides (smear), cut at its face; empty if none.
## ponytail: SMEAR_TIME's slide long from its first frame, not grown from rest, so a field that never stands still
## trails steadily; grow it from rest if a slide from rest should start bare, as on 381-2.
func smear(brick: Brick, drawn: Rect2) -> Rect2:
	if _round == null or not looks.smear or not drawn.has_area() or _sliding(brick) < 0.0 or _landed(brick) >= 0.0:
		return Rect2()
	var way := -brick.slid / brick.slid_for
	var length := way.length() * SMEAR_TIME
	var trail := Rect2(drawn.end.x if way.x < 0.0 else drawn.position.x - length, drawn.position.y, length, drawn.size.y)
	if absf(way.y) > absf(way.x):
		trail = Rect2(drawn.position.x, drawn.end.y if way.y < 0.0 else drawn.position.y - length, drawn.size.x, length)
	return trail.intersection(Rect2(0.0, 0.0, _face(brick), _round.board.size().y))


## The x past which `brick` is out of view: the back wall, or the boss's face for a ghost it lays.
func _face(brick: Brick) -> float:
	var face := _round.board.size().x
	return minf(face, _round.boss.place(_round.clock).position.x) if brick.ghost else face


## Seconds since `brick`'s last slide (Brick.slide) began, negative before it starts or with none.
func _sliding(brick: Brick) -> float:
	if brick.slid_for <= 0.0 or brick.slid == Vector2.ZERO:
		return -1.0
	return Brick.tick(_round.clock) - brick.slid_at


## Seconds since `brick`'s last slide ended, negative while it slides. A slide counts as going on for a TICK past its
## end: a field that never stands still (Scatter's and Jostle's creep, Invaders' squadrons) moves on within one, so
## it is never seen to land.
func _landed(brick: Brick) -> float:
	return _sliding(brick) - brick.slid_for - Brick.TICK


# `rect` long along `brick`'s way as it slides, squashed as it lands (stretch and squash), its leading face kept.
func _stretch(brick: Brick, rect: Rect2) -> Rect2:
	var since := _landed(brick)
	if _sliding(brick) < 0.0 or since >= SQUASH_TIME:
		return rect
	var way := -brick.slid / brick.slid_for
	var along := 1.0 + minf(STRETCH_TOP, way.length() / STRETCH_SPEED)
	var across := 1.0 - STRETCH_THIN * (along - 1.0)
	if since >= 0.0:
		var q := pow(1.0 - since / SQUASH_TIME, 2.0)
		along = 1.0 - SQUASH.x * q
		across = 1.0 + SQUASH.y * q
	var x := absf(way.x) >= absf(way.y)
	var size := rect.size * (Vector2(along, across) if x else Vector2(across, along))
	var at := rect.position + (rect.size - size) * 0.5  # across, it keeps its centre
	if x:
		at.x = rect.position.x if way.x < 0.0 else rect.end.x - size.x
	else:
		at.y = rect.position.y if way.y < 0.0 else rect.end.y - size.y
	return Rect2(at, size)


## How far from where `round`'s rules have `brick` its next step's warning has come, 0 to 1: over SHIFT_WARN s (on a
## heavy level HEAVY_WARN, no longer than a body stands still), held while it waits; 0 on a field that creeps.
## LevelArena's glow and the shiver go by it.
static func warning(round: Round, brick: Brick) -> float:
	if round.board.creeps():
		return 0.0
	var a := round.board.advance
	var warn := minf(HEAVY_WARN, a.every - a.slide_time()) if round.board.heavy() else SHIFT_WARN
	return clampf(1.0 - round.step_in(brick) / warn, 0.0, 1.0)


## How far from where the rules have `brick` it is drawn, by the ideas that move its picture (PICTURE), in units:
## LevelArena draws it there, and the flashes and squares on it follow (_drawn). Zero for the boss.
func picture(brick: Brick) -> Vector2:
	if not pictured or _round == null or brick == _round.boss:
		return Vector2.ZERO
	var now := _round.clock
	var at := Vector2(brick.at) * Board.SQUARE  # its top left square, on its squares
	var off := Vector2.ZERO
	if _ideas & Idea.BOB:
		off.y = BOB.x * sin(now * PI * BOB.y - at.x / Board.BRICK.x * BOB_SKEW.x - at.y / Board.BRICK.y * BOB_SKEW.y)
	if _ideas & Idea.RECOIL and _recoils.has(brick):
		var r := _recoils[brick]
		var k := (now - r.z) / RECOIL.y
		if k < 1.0:
			off += Vector2(r.x, r.y) * RECOIL.x * sin(k * PI * 2.5) * (1.0 - k) * (1.0 - k)
		else:
			_recoils.erase(brick)
	if _ideas & Idea.SHIVER:
		var warn := warning(_round, brick)
		if warn > 0.0 and warn < 1.0:
			off.x += roundf(randf_range(-1.0, 1.0) * warn * SHIVER)
	if brick.loose() or not _ideas & ~(Idea.SHIVER | Idea.BOB | Idea.RECOIL):
		return off  # a loose crate's bodies never step (Round, JOSTLE)
	return off + _moved(brick, at)


# picture()'s part along the rules' last move of `brick` (Brick.slid), its top left square at `at`: where on it the
# picture is, less where the rules have it.
func _moved(brick: Brick, at: Vector2) -> Vector2:
	var now := _round.clock
	if not brick.ghost:
		_front_next = minf(_front_next, at.x)
	var s := brick.slid_at
	var d := brick.slid_for
	var lag := _lag(brick, at)
	var starts := s + lag  # the picture's move starts here and lands as the rules' does
	var from := at + brick.slid
	var p := clampf((Brick.tick(now) - starts) / (d - lag), 0.0, 1.0) if d > 0.0 else 1.0
	if _ideas & Idea.STEPPED:
		p = floorf(p * STEPS + 1e-6) / STEPS
	var off := from.lerp(at, p) - at - brick.slide(now)
	var way := -brick.slid.normalized()
	var since := now - s - d  # since it landed; below 0 while it slides
	if _ideas & Idea.OVERSHOOT and d > 0.0 and way.x <= 0.5 and since >= 0.0 and since < OVERSHOOT.y:
		off += way * OVERSHOOT.x * sin(PI * since / OVERSHOOT.y)
	if _ideas & Idea.ELASTIC and way.x > 0.5 and since >= 0.0 and since < ELASTIC.y:
		var k := since / ELASTIC.y
		off += way * ELASTIC.x * sin(k * 3.0 * PI) * (1.0 - k)
	if _ideas & Idea.WINDUP:
		var rest := s  # the round's clock it came to rest at before the move it leans for, and that move's picture starts at
		var due := starts
		var step := _round.step_in(brick)
		if since >= 0.0 and step < INF and not _round.board.creeps():  # at rest: the step its warning counts down to
			rest = s + d
			due = now + step + lag
			if due - now < LEAN.y:
				_wound[brick] = Vector2(rest, due)
		elif now < starts + LEAN.y and absf(_wound.get(brick, Vector2(0.0, -INF)).y - starts) < LEAN_SLOP:  # the step it leaned for
			rest = _wound[brick].x
			due = _wound[brick].y
		elif way.x >= -0.5 or now >= starts + LEAN.y:  # a move it did not lean for leans only if toward the paddle
			due = INF
		var w := minf(LEAN.y, due - rest)
		if due < INF and w > 0.0:
			off.x += LEAN.x * w / LEAN.y * (pow(clampf(1.0 - (due - now) / w, 0.0, 1.0), 2.0) if now < due else maxf(1.0 - (now - due) / LEAN.y, 0.0))
	return off


## Seconds into its slide `brick`'s picture starts its move (wave, rows), its top left square at `at`: LAG_SHARE of
## the slide at the most.
func _lag(brick: Brick, at: Vector2) -> float:
	return minf(_spread(at) * _lag_k, brick.slid_for * LAG_SHARE)


# The column wave's and row cascade's lag for a brick whose top left square is at `at`, before _lag_k scales it.
func _spread(at: Vector2) -> float:
	return (maxf(at.x - _front, 0.0) / Board.BRICK.x * WAVE_LAG if _ideas & Idea.WAVE else 0.0) \
			+ (at.y / Board.BRICK.y * ROW_LAG if _ideas & Idea.ROWS else 0.0)


## Where `brick` is drawn: its place, moved by picture().
func _drawn(brick: Brick) -> Rect2:
	var r := brick.place(_round.clock)
	r.position += picture(brick)
	return r


func _on_ball_bounced(ball: Ball, hit: Hit) -> void:
	if hit.surface == Hit.Surface.PADDLE:
		_paddle_hit(hit.point - hit.normal * ball.size * 0.5, ball.dir)
	elif hit.surface == Hit.Surface.SHIELD:  # the face layer breaks; the ball leaves with the paddle hit's ring
		var face := hit.point.x - ball.size * 0.5
		_ask(Rect2(face - Round.SHIELD_STRIP, _field.position.y, Round.SHIELD_STRIP, _field.size.y), Palette.PLAYER, Vector2.RIGHT, SHIELD_SQUARES, HIT_THROW)
		_ring(Vector2(face, hit.point.y), PADDLE_RING, 2.0, Palette.PLAYER, PADDLE_TIME)
	elif hit.surface == Hit.Surface.BOOSTER:  # a One-Way booster's face (Round, BOOSTERS)
		var rect := hit.brick.place(_round.clock).grow(-1.0)
		_shape(_shapes, rect.get_center(), rect.size, rect.size + Vector2.ONE * VALVE_GROW, Palette.BOOSTER, 2.0, VALVE_TIME).boost = Palette.LIT if Settings.reduce_flashing else RING_BOOST
		_ask(Rect2(hit.point - hit.normal * ball.size * 0.5, Vector2.ZERO), Palette.BOOSTER, hit.normal, VALVE_SQUARES, HIT_THROW)
	# A wall bounce shows nothing: the wall is slate and the ball's own colour is the ball's alone.


func _on_shield_grew() -> void:
	shield_up = 0.0


## Level bricks crossed the loss line (Round, THE LOSS LINE): each goes in danger-red squares, and the paddle,
## shorter now, takes a ring of it, as a lost ball's.
func _on_crossed(bricks: Array[Brick]) -> void:
	for brick in bricks:
		_ask(brick.place(_round.clock).grow(-1.0), Palette.DANGER, Vector2.LEFT, BREAK_SPARKS, BREAK_THROW)
	_ring(Vector2(_round.paddle.x, _round.paddle.y), SPECIAL_RING, 2.0, Palette.DANGER, SPECIAL_TIME)
	_shake(LOST_SHAKE)


func _paddle_hit(at: Vector2, dir: Vector2) -> void:
	_ring(at, PADDLE_RING, 2.0, Palette.PLAYER, PADDLE_TIME)
	_ask(Rect2(at, Vector2.ZERO), Palette.PLAYER, dir, PADDLE_SPARKS, HIT_THROW * 1.5)


## The Multiball volley sent a ball, or add_ball made one.
func _on_ball_added(ball: Ball) -> void:
	_ring(ball.pos, SPECIAL_RING, 2.0, Palette.PLAYER, SPECIAL_TIME)


func _on_ball_lost(ball: Ball) -> void:
	_paths.erase(ball.id)
	_static.erase(ball.id)
	_windups.erase(ball.id)
	# The ball is past the open side, outside the field, so its mark goes on the edge it left through.
	var at := Vector2(_field.position.x, ball.pos.y)
	_ring(at, SPECIAL_RING, 2.0, Palette.DANGER, SPECIAL_TIME)
	for i in LOST_SPARKS:
		_square(Rect2(at, Vector2.ZERO), Palette.DANGER, Vector2.RIGHT, BREAK_THROW * 1.5, BREAK_SIZE)
	if not Settings.reduce_flashing:  # the bar runs the height of the screen: a flash
		var bar := Vector2(LOST_BAR, _field.size.y)
		_shape(_shapes, Vector2(_field.position.x + LOST_BAR * 0.5, _field.get_center().y), bar, bar, Palette.DANGER, 0.0, LOST_TIME).boost = Palette.LIT
	_shake(LOST_SHAKE)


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
		Round.End.LINE:  # the boss reached the line: every ball stops in a ring of danger red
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

## Grows the shake, more with the heat, but never past `top`: procs pass PROC_SHAKE_TOP, so a cascade hums.
func _shake(strength: float, top := 1.0) -> void:
	if _strength < top:
		_strength = minf(_strength + strength * (1.0 + MORE_SHAKE * heat), top)


## Stands the game still for `seconds`, unless a freeze is running or one ended less than FREEZE_GAP ago.
func _freeze(seconds: float) -> void:
	if _rest > 0.0:
		return
	_hold = seconds
	_rest = seconds + FREEZE_GAP


## The combo reached a milestone: a freeze, the bloom kicked to the top, a big shake, the count stamped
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
	var ball := _nearest(Rect2(_last, Vector2.ZERO))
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
func _ask(area: Rect2, colour: Color, dir: Vector2, n: float, throw: Vector2) -> void:
	_asked.append([area, colour, dir, n, throw])
	_asked_n += n


## One square in `colour` (a palette colour), now. It takes the place of the oldest when PARTICLES are out.
func _square(area: Rect2, colour: Color, dir: Vector2, throw: Vector2, size: Vector2, spread := SPREAD, life := LIFE) -> void:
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
	_life[i] = life * randf_range(0.6, 1.0)


## A shard's `trace`, added to `list` (_lingers or _stuck), the oldest dropped past SHAPES.
static func _add(list: Array[Trace], trace: Trace) -> void:
	list.append(trace)
	if list.size() > SHAPES:
		list.pop_front()


## A light pool `width` wide at `at`, `alpha` at its centre, fading over `life`; none with reduce flashing, and the
## oldest dropped past POOLS.
func _light(at: Vector2, width: float, alpha: float, life: float) -> void:
	if Settings.reduce_flashing:
		return
	_shape(_pools, at, Vector2.ZERO, Vector2.ONE * width, Palette.PLAYER, 0.0, life).boost = alpha
	if _pools.size() > POOLS:
		_pools.pop_front()


## A rectangle in `colour` (a palette colour), added to `list` (_shapes, _marks, _pools or _crosses), that grows
## from `from` to `to` and fades over `life`. It starts at RING_BOOST; set `boost` on what comes back for another
## strength.
func _shape(list: Array[Shape], at: Vector2, from: Vector2, to: Vector2, colour: Color, width: float, life: float, delay := 0.0) -> Shape:
	var shape := Shape.new()
	shape.at = at
	shape.from = from
	shape.to = to
	shape.colour = colour
	shape.width = width
	shape.life = life
	shape.age = -delay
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
# then alpha), not the mockup's cubic ease and straight fade: the owner kept the game's curve for every shape.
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


## The ball nearest to `area`, or null when there is none. Round.brick_hit does not say which ball it was, but
## that ball is on the brick's face as the signal arrives.
func _nearest(area: Rect2) -> Ball:
	var best: Ball = null
	for ball: Ball in _round.balls:
		if best == null or _off(ball, area) < _off(best, area):
			best = ball
	return best


static func _off(ball: Ball, area: Rect2) -> float:
	return ball.pos.distance_squared_to(ball.pos.clamp(area.position, area.end))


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
	for layer: Node2D in [_ground, _flames, _under, _sparks, _tails, _text, _over, _pit, _holes]:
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
	for pool in _pools:  # its boost is its alpha at the centre
		var fade := 1.0 - pool.age / pool.life
		_pool(pool.at, pool.to.x, pool.boost * fade * fade, pool.colour)
	if _round and not Settings.reduce_flashing:
		for shard: Round.Shard in _round.shards:
			_pool(shard.pos, SHARD_POOL * (1.0 + MORE_SIZE * heat), SHARD_POOL_ALPHA, Palette.PLAYER)


## A light pool `width` wide at `at`, `alpha` at its centre. Light falls off with the square of the way out, so it is
## drawn in two bands: to a quarter at half way, then to nothing. One straight ramp reads as a flat disc with an edge.
func _pool(at: Vector2, width: float, alpha: float, colour: Color) -> void:
	var centre := Color(colour, alpha)
	var half := Color(colour, alpha * 0.25)
	var rim := Color(colour, 0.0)
	var reach := width * 0.5 * POOL_FADE
	for i in POOL_SIDES:
		var a := Vector2.from_angle(i * TAU / POOL_SIDES) * reach
		var b := Vector2.from_angle((i + 1) * TAU / POOL_SIDES) * reach
		_under.draw_primitive(PackedVector2Array([at, at + a * 0.5, at + b * 0.5]), PackedColorArray([centre, half, half]), PackedVector2Array())
		_under.draw_primitive(PackedVector2Array([at + a * 0.5, at + a, at + b, at + b * 0.5]), PackedColorArray([half, rim, rim, half]), PackedVector2Array())


func _draw_sparks() -> void:
	for shape: Shape in _marks + _shapes:
		if shape.age < 0.0:
			continue
		var t := shape.age / shape.life
		var size := shape.from.lerp(shape.to, 1.0 - (1.0 - t) * (1.0 - t))  # fast out, then easing
		var colour := _lit(shape.colour, shape.boost * pow(1.0 - t, FADE))
		_sparks.draw_set_transform(shape.at)
		if shape.width > 0.0:
			_sparks.draw_rect(Rect2(-size * 0.5, size), colour, false, shape.width)
		else:
			_sparks.draw_rect(Rect2(-size * 0.5, size), colour)
	_sparks.draw_set_transform(Vector2.ZERO)
	for rail in _rails:  # a cannon's beam, thinning as it fades, its hot core paler; unlit with reduce flashing
		var u := rail.age / rail.life
		var width := lerpf(RAIL_WIDTH.x, RAIL_WIDTH.y, u)
		var strength := (1.0 if Settings.reduce_flashing else RING_BOOST) * (1.0 - u)
		_sparks.draw_polyline(rail.way, _lit(Palette.PLAYER, strength), width)
		_sparks.draw_polyline(rail.way, _lit(Palette.PLAYER.lerp(Palette.TEXT, SHIFT_PALE), strength), maxf(1.0, width * RAIL_CORE))
	for bolt in _bolts:  # thinning as it fades, its branches thinner and dimmer; unlit with reduce flashing
		var u := bolt.age / ARC_LIFE
		var width := (ARC_WIDTH * (1.0 - u) + ARC_THIN) * (1.0 + MORE_SIZE * heat)
		var strength := (1.0 if Settings.reduce_flashing else RING_BOOST) * (1.0 - u * u)
		for r in bolt.runs.size():
			_pixel_run(bolt.runs[r], width * (ARC_FORK_WIDTH if r else 1.0), _lit(Palette.PLAYER, strength * (ARC_FORK_ALPHA if r else 1.0)))
	var cinder_lit := Palette.lit(Palette.BURN)
	for cinder in _cinders:  # arcing up and over to the brick beside
		for i in BURN_CINDERS:
			var u := cinder.age / (Round.CHAIN_DELAY + BURN_CINDER_LAG * i)
			if u < 1.0:
				var at := cinder.from.lerp(cinder.to, u) + Vector2.UP * sin(u * PI) * (BURN_LIFT + BURN_LIFT_STEP * i)
				_sparks.draw_rect(Rect2(at - Vector2.ONE * BURN_CINDER * 0.5, Vector2.ONE * BURN_CINDER), cinder_lit)
	if _round:
		for f: Round.Fragment in _round.fragments:  # an explosive brick's, flying to where it goes off, rimmed to show over bricks
			var at := f.to.lerp(f.from, clampf((f.at - _round.clock) / Round.FRAGMENT_FLY, 0.0, 1.0))
			var side := Vector2.ONE * (Board.SQUARE * f.size - 2.0)
			var square := Rect2(at - side * 0.5, side)
			_sparks.draw_rect(square.grow(RIM), Palette.BASE)
			_sparks.draw_rect(square, Palette.lit(Palette.EXPLOSIVE))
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


## Frag's, over the balls (225's D): the streaks that linger, each shard's streak and bolt, the shards stuck where
## they landed, the landings' crosses, and on each ball a pip a charge and its corner marks till the throw. Unlit
## with reduce flashing.
func _draw_frag() -> void:
	if _round == null:
		return
	var boost := 1.0 if Settings.reduce_flashing else RING_BOOST
	var grow := 1.0 + MORE_SIZE * heat
	var length := SHARD_STREAK * grow
	for trace in _lingers:
		_streak(trace.way, length, SHARD.y * SHARD_LINGER_WIDTH * grow, Palette.PLAYER_DIM, SHARD_LINGER_ALPHA * (1.0 - trace.age / trace.life))
	var lit := _lit(Palette.PLAYER, boost)
	for shard: Round.Shard in _round.shards:
		_streak(_ways.get(shard, PackedVector2Array()), length, SHARD.y * grow, Palette.PLAYER, boost * SHARD_STREAK_LIT)
		_bolt(shard.pos, shard.dir, grow, lit)
	for trace in _stuck:
		var u := trace.age / trace.life
		_bolt(trace.way[0] - trace.dir * SHARD_SINK, trace.dir, grow, _lit(Palette.PLAYER, boost * (1.0 - u * u)))
	for cross in _crosses:
		var t := cross.age / cross.life
		var reach := lerpf(cross.from.x, cross.to.x, 1.0 - (1.0 - t) * (1.0 - t))
		var colour := _lit(cross.colour, cross.boost * pow(1.0 - t, FADE))
		for arm in ARMS:
			_over.draw_line(cross.at + arm * reach * 0.4, cross.at + arm * reach, colour, cross.width)
	for ball in _round.balls:
		var at := _drawn_at(ball)
		var half := ball_size(ball) * 0.5
		# ponytail: four corners show four charges at most; a fifth (Magazine) shows only once one is spent.
		for k in mini(ball.frag_charges, CORNERS.size()):
			_over.draw_rect(Rect2(at + CORNERS[k] * (half + PIP_GAP) - Vector2.ONE * PIP * 0.5, Vector2.ONE * PIP), lit)
		if _windups.has(ball.id):
			var u := clampf((_round.clock - _windups[ball.id]) / Round.SHARD_WAIT, 0.0, 1.0)
			var gap := lerpf(WINDUP.x, WINDUP.y, 1.0 - (1.0 - u) * (1.0 - u))
			var colour := _lit(Palette.PLAYER, boost * (0.5 + 0.5 * u))
			for c in CORNERS:
				var p := at + c * (half + gap)
				_over.draw_polyline(PackedVector2Array([p - Vector2(0.0, c.y * WINDUP_ARM), p, p - Vector2(c.x * WINDUP_ARM, 0.0)]), colour, WINDUP_WIDTH)


## A shard's streak along `way`, newest first, for up to `length` units: `width` at its head, tapering to SHARD_TAPER
## of it, and fading from `strength` (see _lit) to nothing.
func _streak(way: PackedVector2Array, length: float, width: float, colour: Color, strength: float) -> void:
	var gone := 0.0
	for i in range(1, way.size()):
		if gone >= length:
			return
		var u := gone / length
		_over.draw_line(way[i - 1], way[i], _lit(colour, strength * (1.0 - u)), width * (1.0 - u * (1.0 - SHARD_TAPER)))
		gone += way[i - 1].distance_to(way[i])


## A shard's bolt at `at` along `dir`: SHARD centred there, with its square head at the front.
func _bolt(at: Vector2, dir: Vector2, grow: float, colour: Color) -> void:
	var size := SHARD * grow
	var head := Vector2.ONE * SHARD_HEAD * grow
	_over.draw_set_transform(at, dir.angle())
	_over.draw_rect(Rect2(-size * 0.5, size), colour)
	_over.draw_rect(Rect2(Vector2(size.x * 0.5, 0.0) - head * 0.5, head), colour)
	_over.draw_set_transform(Vector2.ZERO)


## A bolt's run of `width` drawn as squares (073's pixel): a side of the width plus a unit, a side apart, each
## snapped to ARC_GRID.
func _pixel_run(run: PackedVector2Array, width: float, colour: Color) -> void:
	var side := maxf(ARC_GRID, roundf(width + 1.0))
	for i in range(1, run.size()):
		var steps := maxi(1, ceili(run[i - 1].distance_to(run[i]) / side))
		for k in steps:
			var at := (run[i - 1].lerp(run[i], float(k) / steps) / ARC_GRID).round() * ARC_GRID
			_sparks.draw_rect(Rect2(at - Vector2.ONE * side * 0.5, Vector2.ONE * side), colour)


## Where Arena draws `ball`: between its last two ticks (_paths), or where it is before it has two.
func _drawn_at(ball: Ball) -> Vector2:
	var path: PackedVector2Array = _paths.get(ball.id, PackedVector2Array())
	return path[1].lerp(path[0], Engine.get_physics_interpolation_fraction()) if path.size() > 1 else ball.pos


func _draw_trail() -> void:
	if _round == null:
		return
	for ball in _round.balls:
		var path: PackedVector2Array = _paths.get(ball.id, PackedVector2Array())
		if path.size() < 2:
			continue
		# The trail lasts a fixed time, so a faster ball's is longer: the same squares at the same gap, more of them.
		var count := roundi(TRAIL * _round.speed_of(ball) / _round.stats.base_speed)
		var at := _drawn_at(ball)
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
