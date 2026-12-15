class_name Round
extends RefCounted
## One attempt at a level: the board, the balls, the paddle, the placed items, the combo, the advance and the tally.
## It has no nodes, draws nothing and plays nothing. Screens read its state every frame and connect to its
## signals; effects and sound are built from those two things alone.
##
## The names, types, units, signal payloads and the order of events below are the contract the screens, the
## effects, the sound and the bot are written against.
##
## INPUTS. A round is built from four things and reads nothing else, so the same four inputs and the same
## paddle targets always give the same round:
##   board   the level's bricks (Levels.read(n).board). The round copies it; the caller's board is not changed.
##   layout  the items the player placed, or null for none. Items that do not fit are dropped.
##   stats   a Balance snapshot (Progress.snapshot()). Every number the rules use comes from it.
##   seed    for the round's own random numbers. The level screen picks a new one for every attempt.
## Kinds are looked up by id through Kinds, which is fixed data, not state.
##
## BUILDING, in this order:
##   1. The board is copied, and phase 2 brings in the boss (THE BOSS).
##   2. Special bricks are picked across the whole level (redesign.md, "Placing special bricks"), among every
##      standard level brick (kind &"", not placed, on screen or off, never the boss) and every copy its pattern
##      will make before Board.length, phase 2 included. First, for each BrickKind in Kinds.bricks() order,
##      kind.count(stats) of them are picked at random with `rng`; then each one left rolls each kind's
##      stats.chance(kind.id) in that order, and the first that lands wins. A picked brick's kind is set and its hp
##      becomes special_hp(kind); a copy not made yet keeps its kind in `ahead` and gets it when it is made. The pick
##      depends on the board, the stats and the seed only, never on the layout, so building again with the same
##      seed and an edited layout gives the same special bricks.
##   3. The layout is fitted (Layout.fitted) and applied: a BRICK item becomes a placed brick (Brick.placed,
##      kind = the item's kind id, hp = kind.hp) and a FREE item is an obstacle. `layout` holds the fitted layout
##      afterwards.
##   4. The paddle is centred (paddle.y = board.size().y / 2). One ball is at rest: its centre is at
##      x = paddle.x + stats.launch_gap + stats.ball_size / 2, y = paddle.y, its dir is LEFT, its boost is 1.
##      `queue` is empty: powers come only from caught drops.
## Nothing moves until step() is called. The first step sends the ball straight left into the paddle. Nothing
## placed is in its way: Layout.fits keeps every item out of launch_path().
## A round counts its bricks as it is built: after that, change the board only through hit_brick and restore.
##
## ONE STEP, in this order:
##   1. The paddle takes the length the combo gives it (_reach) and moves toward paddle_target at stats.paddle_speed.
##   2. Each ball, in `balls` order, moves speed_of(ball) * delta along its dir. Movement is swept, so nothing is
##      passed through (a brick a ball pierces is gone through on purpose: see PIERCE). Every contact is resolved where it happens and its signals are emitted then. A ball made
##      during this step (a Splitter) starts moving on the next one. The `waiting` ball rides the paddle instead.
##      Then each ball a Black Hole holds whose time has come is sent out, in the order they were caught, and moves
##      for what is left of the step (BLACK HOLES). Then the shots (SHOTS).
##      Then the drops (see POWERS): each moves stats.drop_speed * delta LEFT; one that overlaps the paddle is
##      caught (its power joins `queue`, then caught is emitted), one wholly past the open side is removed. Then the falling
##      Cannons (SHOTS). Then, while the opening volley has balls to come (launch), its countdown runs and a ball
##      that is due is made at the launch point and ball_added is emitted. Then the release (CATCH) runs the same way: a caught ball that is due
##      leaves and `released` is emitted.
##   3. The combo's window counts down. If it runs out the combo resets (the paddle is back to its size in the next
##      step's 1) and combo_changed(0, 1) is emitted.
##      Less than TIME_SLOP left has run out (TIME_SLOP).
##   4. `clock` goes up by delta. Then each fuse that is due goes off (CHAINS). Then each spawned Black Hole whose time is up goes (BLACK HOLES), and the Valve whose time is up (VALVES). Then a knockback due is done (KNOCKBACK). Then, on a moving level, the level moves if its time has come (see
##      MOVING LEVELS).
##   5. If the level moved in 4 and a level brick now stands past the loss line (THE LOSS LINE), the line is crossed.
##   6. The round ends if the boss died or every level brick is broken (CLEARED), else if the line was crossed in 5 (LINE), else if no ball is left, none is caught or held in a Black Hole, no
##      fuse is burning and no ball of the opening volley is still to come (BALL_LOST). A power in `queue` or a drop
##      still falling does not keep it going (POWERS). But while a Spare Ball
##      is left (int(stats.spare_ball), less those used) one is used instead: a new ball is held on the paddle as at
##      the start of the round (hold()), and its launch brings the opening volley again. It is cleared only if it ended CLEARED. The
##      tally notes the score and whether it cleared, then `ended` is emitted, once; after it step() does nothing. A board with no level bricks ends on its first step.
##
## POWERS. A power brick (the Zap Brick, the Blast Brick, the Valve Brick, the Volley Brick) that breaks makes a drop of its power (drop()): a square
## that moves straight LEFT at stats.drop_speed through bricks, items and balls. One that overlaps the solid part of
## the paddle (paddle.rect) is caught and its power joins the end of `queue`, which has no limit; one wholly past the
## open side is gone, with no signal.
## # ponytail: a per-step overlap test, not swept. A drop moves about 2 units a step against a 12-unit paddle;
## # sweep it if drops ever get fast or steps long.
## launch() with nothing on the paddle's face (face()) and no release running takes the first power off `queue`
## and uses it (AbilityKind.use): Zap and Blast fire a new ball off the face along launch_dir(), carrying the power
## (fire_charge); the Volley fires several plain balls off the face at once, fanned (fire_charge's turn); the Valve
## puts up its wall instead (raise_valve, VALVES). The player never picks which. Neither the queue nor a drop keeps
## the round going (ONE STEP, 6).
##
## MOVING LEVELS. A board with `moves` moves in groups: each LevelMove's bricks (Brick.group is its index) step
## `by` columns toward the paddle (cell + by x LEFT) at `first` s of `clock` and every `every` s after, keeping
## their hp and kind; bricks waiting right of the grid come into view that way. A placed item with collision (a
## BRICK item, broken or not, or a FREE item) that a moving brick would overlap on its way is pushed the same
## columns too, and so is anything a pushed item would overlap on its way, so everything keeps the gap it had to the
## group. Pushed items are copies from then on, so the player's layout never moves. The group's level_cells move
## with its bricks. Then `shifted` is emitted.
## While a ball overlaps the way of anything that would move, a brick of the group would land on another group's
## level brick, or a placed brick it pushes would land on a brick that does not move with it, the group waits for
## the next step, and its step after keeps its time. Once it has waited ADVANCE_WAIT s, balls no longer hold it: it
## goes, carrying the balls and shots in its way its step, as a move back does (KNOCKBACK). Once a brick
## of the group or an item it pushes would leave the grid on the paddle side, that group stops. Groups move in
## Board.moves order when due in the same step.
## # ponytail: a FREE item a group pushes may come to overlap another group's brick; a level's pattern keeps its
## # groups apart (levels.md). Push items along with any group they would meet if one ever does.
## With Board.repeat, the pattern goes on: the level bricks in the last `repeat` columns of the board as
## given (copied before specials are rolled) are copied every `repeat` columns further right, each in its brick's
## group, so a group always has bricks waiting at least its widest step off screen (they are made at build and
## after each of its steps, and counted). With Board.length, no copy is made at or past that column as painted (its
## cell plus the columns its group has moved), so the pattern ends and the board can be wiped; with 0 it goes on for
## ever. A copy is a level brick like any,
## standard even where a special was painted, unless the build picked it to be special (`ahead`).
## The rules move it at once; only the picture slides (LevelArena). next_shift() says when the next move is due.
##
## THE LOSS LINE. A vertical line on the first column boundary at least LOSS_LINE units right of the paddle's face
## (loss_line()), so a level, moving whole columns, brings a brick's paddle-side face onto it: that brick touches the
## line and the round goes on. A level brick whose face is left of it has crossed it, and a level only gets there by
## moving (ONE STEP, 5), so the round ends on the step that would carry a brick past the line. line_gap() says how far
## the nearest level brick is from it. Placed bricks never cross it.
##
## KNOCKBACK. knock_back() (a Knockback Brick going off) puts each group's next move off by the pause at once (from
## now if it was already due), and pushes the field back at the end of the step, after the fuses and before the
## moves (ONE STEP, 4): each group makes a move of -columns, as MOVING LEVELS has it, the boss with group 0, so
## `moved` drops by as many and the pattern's copies and `ahead` keep their places. A move back carries a ball or
## shot in its way the same distance, stopping short of the back wall, where a move forward waits for it.
## Knockbacks in the same step add up, and so does each pause. `shifted` is emitted with -columns.
##
## THE BOSS. A board with boss_hp > 0 has a boss: one level Brick of kind &"boss" with that hp, `boss`, put in
## Board.BOSS cells as it is built, from column Board.length (phase 1's end) and centred in the brick rows; every one
## of its cells holds the same Brick. It moves with group 0 and can be hit wherever a ball reaches it. Each kind of
## damage hurts it as it hurts a brick, once per hit, however many of its cells a blast or a Zap covers (the Zap's
## own cell excluded). The pattern stops Board.MOAT columns short of it (Board.pattern_end), so nothing stands
## beside or behind it. The back wall (back_wall) stays at the grid's edge until the boss's back face is nearer, then
## rides on it, the knockback included; an advance that would move the wall over a ball waits for it, as for a
## brick, a shot it moves over is gone at the wall, and a Black Hole it moves over closes.
## # ponytail: a closing Black Hole that holds a ball still lets it out behind the wall, and the walls' sweep
## # (Collide) brings it back; move the exit in front of the wall if that shows.
## When it breaks, all its cells go, its hit scores 1 point as a dent, it pays Board.boss_pay as a lump sum
## (tally.boss), and the round ends CLEARED at the end of the step.
##
## ABILITIES. A ball fired with a power (fire_charge) carries it in Ball.charge. Its first hit on a level brick (not
## a placed one) lands as usual (ONE BRICK HIT), then the charge is spent (Ball.charge = &"") and the power's fire()
## runs at that brick's cell: Zap calls zap(), Blast calls blast().
##
## PIERCE. A ball has pierce left (Ball.pierce): int(stats.pierce) when it is made (_spawn: the first ball, the
## volley's, a Splitter's, a power's) and again each time it touches the paddle. A ball that meets a level brick (not
## a placed one) whose hp is no more than its pierce left goes through it: `pierced` is emitted, its pierce drops by
## that hp, and the brick takes that many hits (ONE BRICK HIT, Cause.BALL, the ball's dir), so it breaks. The ball
## does not turn: it carries on along its line in the same step, as if the brick had not been there, and the contact
## does not count toward being wedged. A charged ball's ability then goes off at that cell, as after a bounce. Any
## other brick it bounces off as usual, with one hit, keeping its pierce.
##
## GATE BRICKS. A ball or a shot that meets a gate brick (BrickKind.gate: the Booster) goes through it, before PIERCE
## is looked at: the kind's on_ball_hit (on_shot_hit for a shot) runs with the hit, then the brick takes one hit
## (ONE BRICK HIT, Cause.BALL, the ball's dir), and the ball carries on along its line as through a pierced brick,
## keeping its pierce. A charged ball's ability then goes off at that cell, as after a bounce. No ball_bounced is
## emitted. Ball.through keeps the sweep from meeting the brick again on the face it went in by. Broken with no
## ball (a blast, a Zap), a gate brick does nothing. The Guide's line goes through it too.
##
## CATCH. With Catch (stats.catch >= 1), a ball that touches the paddle while `catching` is true (the player's
## hold: the level screen sets it each step, as it passes the paddle's target) does not bounce: it leaves `balls`
## for `caught_balls`, its boost goes back to ball.kept and its pierce fills, as at a bounce, and ball_caught is emitted
## in place of ball_bounced. There is no cap. Caught balls keep the round alive (6) while the clock and the combo
## run on. The face of the paddle holds `waiting` if a ball waits, else the first caught ball, which rides and sways
## as a waiting ball does (face()); the others wait behind it. launch() then fires every caught ball from the face
## along launch_dir(), the first now and the rest stats.multiball_gap s apart, from the same point and the same way
## (the release, as the opening volley); each is announced by `released`. Caught balls go before the power queue:
## a click with a ball on the face sends the ball, and only one with nothing there fires a power (POWERS). A ball
## caught while the release runs waits for the next launch. While a release runs, launch() does nothing. A caught
## ball keeps a power it has not spent.
##
## SHOTS. A Cannon Brick that goes off lets out a Cannon (drop_cannon): a FREE item, in `falling` until it is set up,
## that starts at the brick's centre and moves straight LEFT at stats.drop_speed through everything, in step 2 after
## the drops. Once its centre is CANNON_GAP plus half its length right of the loss line it stops and is set up there,
## unturned, firing RIGHT: it joins `layout` and is solid from then on, with kind.hp hits in `cannon_hp`. One that
## would be set up on a standing Cannon's line (centres less than kind.size.y apart along y) adds its hits to that
## one's instead. One that would be set up over a ball waits there, still falling, until no ball overlaps it, so it
## never sets up on a ball. A falling Cannon does not keep the round alive. A Cannon stays put (PlaceableKind.still): the
## advance and a knockback pass under it.
## A Cannon fires a shot (fire_cannon) every time a ball touches it: a Shot of
## side stats.shot_size, made just inside the bar's firing end and heading along the bar (kind.turn + rot), at the
## ball's base speed, with int(stats.shot_pierce) pierce. `fired` is emitted. A Cannon in `cannon_hp` loses a hit
## each time it fires, and is gone from `layout` as its last one goes. Shots live in `shots`, apart from
## `balls`, and move in step 2 after the balls, in `shots` order; one fired during a step moves from the next. A shot:
##   - pierces a level brick as a ball does (PIERCE: `pierced`, then hp hits with Cause.BALL, each scoring and
##     growing the combo). A brick with more hp than the pierce left takes that many hits instead, with no `pierced`.
##     A shot whose pierce is spent, or that a brick stopped, is gone.
##   - bounces off the top and bottom walls and off placed items, FREE and BRICK, as a ball does (ONE BOUNCE), but
##     with no hit and no ball_bounced: a placed brick takes nothing from it, and a Cannon does not fire.
##   - is gone at the back wall and wholly past the open side. The paddle never touches it, and Catch never catches it.
##   - passing a Booster gives it no speed; with Booster Shot (stats.booster_shot >= 1) it becomes `charged`, and then
##     every brick it hits, pierced or not, and every gate brick it goes through after that one, sets off a shot blast
##     (_shot_blast): each level brick a 32-unit square centred where it hit covers takes one hit with Cause.BLAST.
##     `shot_blasted` comes first.
##   - does not keep the round alive (6), and is gone stats.shot_life s after it was fired.
## Each shot that is gone emits shot_ended once and leaves `shots`.
##
## VALVES. A Valve (a FREE item whose kind is one_way) is a wall that lets things through one way: its pass
## direction is +x turned by kind.turn + rot, the way its chevrons point. The sweep (Collide.sweep) skips it for a
## ball or shot whose dir has a positive dot with that direction (lets()), so they go straight through as if it were
## not there. Anything else bounces off it as off any FREE item (ONE BOUNCE), and a ball that does gets
## stats.valve_kick on its boost (set_boost, as the Rear Paddle's: until it next touches the paddle). valve_bounced is
## emitted on each bounce, a ball's or a shot's, after ball_bounced for a ball, and valve_passed each time a ball or
## shot crosses its long centre line, either way. A ball already inside it is let out (Collide._poly).
## The Valve power (raise_valve) puts one up, `valve`: unturned, passing RIGHT, the full height of the board, its face
## (its right side) on the loss line, so no ball moving left gets past it to the paddle. It stays put
## (PlaceableKind.still) and goes at the first step end stats.valve_duration s after it went up (ONE STEP, 4). One fired
## while a Valve stands adds stats.valve_duration to that one's time instead.
## # ponytail: a ball already between the line and the paddle, moving left, as it goes up can still be lost. Push such
## # balls right of the line if players ever lose one that way.
##
## BLACK HOLES. A Black Hole (a FREE item whose kind is a `hole`, listed in `holes`) is not solid: nothing bounces
## off it. It acts on the balls in `balls` only: never on a shot, a drop, a ball waiting on the paddle or a caught one.
##   Pull. A ball turns toward every Black Hole whose centre is less than stats.black_hole_reach from its centre, as
##   it moves: by stats.black_hole_pull x (1 - distance / reach) radians per unit, never past the hole's bearing.
##   The turn is made at turn points: every PULL_STEP units along the ball's line from where it last turned or
##   bounced, those of them in some hole's reach. Which they are hangs on the line alone, so they fall in the same
##   places at any tick rate (TICK RATE); at each the ball turns for every hole in reach, in `holes` order, each from the ball's
##   way after the one before. A turn changes the direction only, and the minimum angles do not apply to it (the
##   next bounce applies them). The Black Hole that last sent a ball out (Ball.out_of) does not pull it until it is
##   out of that hole's reach. The Guide does not foresee the pull.
##   No orbit. A ball steered toward a point with a turn rate k(r) per unit keeps L - F(r) the same, where L is
##   its distance from the point measured across its way and F(r) is the integral of r k(r): so with r k(r) < 1
##   at every r it can never turn round again at the same distance, and in open space it either reaches the hole or
##   leaves its reach. Here r k(r) is at most black_hole_pull x reach / 4 (0.4 as shipped); keep it under 1.
##   # ponytail: walls and items are not covered: a pull and bounces can in theory pass a ball round a closed loop
##   # that touches nothing breakable, until the field reaches the loss line. Catch repeats, as ONE BOUNCE says, if one shows.
##   Capture. A ball whose centre goes into the hole's square from outside it (a ball that starts inside is let
##   out) is caught there: it leaves `balls` for `holds`, is put at the hole's centre and hole_captured is emitted.
##   Its exits are picked then (`rng`): with stats.wormhole 0 the hole itself; with 1 or more, a random other
##   Black Hole (the hole itself when it is the only one), and one more random Black Hole, the hole itself
##   included, for each wormhole above 1, unless the ball is itself a copy (Ball.copy), which gets the first exit
##   only. Several balls can be held at once, in one hole or several.
##   # ponytail: copies of copies grew the balls without bound (14,000 in a maxed level 2 round), so a copy is never
##   # copied and the count grows by at most wormhole - 1 a capture of a ball that is no copy. Cap balls if that is
##   # still too many.
##   Hold and launch. stats.black_hole_hold s after it was caught, to the exact time within the step, the ball is
##   put at its first exit's centre heading the way it came in (the way it had as its centre reached the square),
##   turned to the minimum angles (_legal), and its boost goes up by stats.black_hole_boost for the rest of the
##   round, capped (add_kept_boost). Each other exit sends a new ball (_spawn: full
##   pierce, no charge, Ball.copy) the same way at the same boost and kept. The ball keeps its pierce and charge.
##   hole_launched is emitted for each, the ball first (copy false), then the copies in exit order; a copy has no
##   ball_added. Each then moves for the rest of the step. A held ball keeps the round alive (ONE STEP, 6).
##   A Black Hole stays put: a moving level passes under it and never pushes it. A ball sent out of one that a brick
##   has come over is let out of the brick (Collide), as any ball that starts inside something.
##   Spawning. spawn_holes() (a Black Hole Brick going off) adds Black Holes to `layout` and `holes` at once, each
##   at a random point (`rng`) with its whole square right of the loss line and inside the grid, and its centre at
##   least `apart` from every hole there; a hole with no such point in SPAWN_TRIES tries is not made. Each goes
##   at the first step end `seconds` after it came (ONE STEP, 4), or later while a ball it holds or will send out is
##   still held. A Black Hole in the layout from the start never goes.
##
## ONE BRICK HIT (hit_brick), in this order:
##   The brick loses 1 hp, unless its kind is unbreakable (PlaceableKind.unbreakable: Refresh), which keeps its hp
##   and so always has hp left.
##   If combos are on (stats.combo_rank >= 1) and the hit is on a level brick or breaks the brick, the combo grows
##   (and the paddle with it, from the next step's 1) and combo_changed is emitted: a hit that leaves a placed brick or a block
##   standing does not grow it. Every point in the combo is paid at the multiplier it has now reached, so a hit
##   that raises it pays the rise on the earlier ones too (Coins.total).
##   If it has hp left: a level brick (not a placed one) scores 1 point (Tally.dent, into the running combo's
##   worth too) and `coins` is updated. Then brick_hit is emitted.
##   If not: it is erased from the board. The tally and `coins` are updated. brick_broken is emitted. Then
##   its kind's on_broken hook runs: at once for Cause.BALL, else later (CHAINS).
##   Hits a blast or a Zap gives go through hit_brick too.
##
## CHAINS. A special brick goes off (its kind's on_broken) whatever broke it. One a ball or a shot broke goes off
## at once. One a blast or a Zap broke is lit instead: a Fuse goes into `fuses` and the brick goes off CHAIN_DELAY s
## of clock after the hit (now()), in step 4, with no ball, so each step of a chain lands that much after the one
## that set it off. Only kinds with an on_broken of their own get one (_goes_off). The break itself pays, grows the
## combo and emits brick_broken at once; only the effect waits. A fuse moves with its brick's group (MOVING LEVELS)
## and keeps the round alive (ONE STEP, 6). It goes off on the first step end at or past its time, so the delay is
## a whole number of steps, the same every run.
##
## ONE BOUNCE. The ball is put exactly on the surface and given its new direction:
##   wall, brick, item   mirrored in the surface (Hit.normal)
##   paddle              RIGHT turned by stats.paddle_max_angle times where it landed, from -1 at the top end to
##                       1 at the bottom end. The angle it came in at does not matter. Its boost goes back to ball.kept (all but what the Rear Paddle gave), and its pierce fills again.
## Then the minimum angles apply (see _legal): a direction closer than stats.min_angle_horizontal to level or
## than stats.min_angle_vertical to upright is turned to that angle, on the side the surface faces. So the dead
## centre of the paddle sends the ball back min_angle_horizontal below level, not along the line it came on.
## Turned like that, a ball can leave straight back along the line it came on. Once is harmless. Twice, with
## whatever it touched in between, can be a ball passed back and forth for ever: in the neck between two
## Bumpers, between one Bumper and a paddle
## that stays put. So every second time a ball is turned straight back (Ball.back) it gets the same angle on
## the other side of the axis instead. That still leaves the surface.
## # ponytail: only straight back is caught. A loop through three surfaces is not: a Bumper in a corner beside
## # the lane, the top wall and a paddle at the end of its travel pass a ball round for ever, and moving the
## # paddle a few units does not break it. Catch repeats in general (the same contacts again with no brick between)
## # if players meet one.
## A bounce never changes the speed.
## One exception to the angles: a ball wedged (WEDGED contacts in a row, each under WEDGE_TRAVEL from the one
## before) leaves along the line between the two surfaces it is caught by. If no legal angle fits in that gap it
## keeps the line's angle until its next bounce. Two ways to get there:
##   - where two surfaces close to a gap narrower than itself. On a board under 12 rows the paddle's face is less
##     than a ball away from the grid, and the paddle, which does not mirror, can send a ball back into the gap
##     between itself and an item every time.
##   - in a slot between two facing surfaces barely wider than itself, where it zigzags a hair at a time. The
##     paddle's end makes one with a wall: it can stop anywhere, so a ball can be caught beside it with a
##     hundredth of a unit to spare. The line between two facing surfaces is the slot's own, the way the ball
##     was going along it, and no legal angle fits, so it slides out flat.
##
## TICK RATE. A ball's line is measured from where it last turned (Ball.from), so its bounces fall in the same
## places whatever the step size: a round with one ball and a paddle that stays put breaks the same bricks in the
## same order at 60, 120 and 240 steps a second. A gate brick's boost holds from the point the ball goes into it,
## inside the step. Two things are still tied to the step: the paddle is where step() last put it when a ball lands on it, and
## with several balls (shots too) each one finishes its whole step before the next starts, so which of two balls
## reaches a brick first can differ within one step.
##   # ponytail: one ball at a time. To make several balls exact, move them all to the next contact in time order.

## What hit a brick.
enum Cause {
	BALL,
	BLAST,  ## An explosion
	ZAP,  ## A Zap (zap())
}

## Why the round ended.
enum End {
	LINE,  ## A level brick crossed the loss line (THE LOSS LINE)
	BALL_LOST,  ## The last ball left through the open side
	CLEARED,  ## The boss died, or on a board with no boss, every brick that counts is broken: the level is cleared
}

## A special brick a blast or a Zap broke, waiting to go off (CHAINS).
class Fuse:
	extends RefCounted
	var cell: Vector2i
	var brick: Brick  ## As it broke, with hp 0
	var cause: Cause
	var dir: Vector2
	var at: float  ## The clock it goes off at


## A ball a Black Hole holds (BLACK HOLES).
class Hold:
	extends RefCounted
	var ball: Ball
	var entry: Layout.Item  ## The Black Hole it went into
	## Where it comes out: the ball from the first, a Wormhole copy from each other. Picked as it is caught.
	var exits: Array[Layout.Item] = []
	var dir: Vector2  ## The way it came in, which it leaves along (before the minimum angles)
	var until: float  ## The clock it leaves at

## The most contacts one ball resolves in one step, so that no step can run for ever.
# ponytail: a ball in a slot just too wide to count as wedged (WEDGE_TRAVEL) can need more at a huge step (the
# bot at 10 steps a second with a 3x boost) and then loses the rest of that step. Raise it, or shorten the step,
# if that shows up.
const MAX_CONTACTS := 256
## This many contacts in a row that barely move a ball mean it is wedged (see ONE BOUNCE and _move). A corner
## between two bricks takes 2.
const WEDGED := 8
## Units. A contact closer than this to the one before barely moved the ball (WEDGED). A slot wide enough that
## its bounces are further apart lets a ball out in at most a few dozen contacts a step.
const WEDGE_TRAVEL := 0.5
## Seconds left on a countdown (the combo window, the volley, a hold) that count as none: a step such as 1/120 s
## is not an exact number, so counting down by it ends a hair off 0, and a hair above 0 would be one more whole step
## at some rates and not at others. Far above what rounding leaves behind (3e-9 after
## two minutes at 10000 steps a second, 1e-11 in a real round) and far below any step.
const TIME_SLOP := 1e-6
## Units from the paddle's face to the loss line at least (THE LOSS LINE): 4 brick widths, the same on every level.
const LOSS_LINE := 64.0
## Without the Guide the launch sways at most this many degrees above or below level: a 90 degree spread. With
## it, the sway goes as steep as the minimum angles allow (see launch_dir).
const LAUNCH_ANGLE := 45.0
## Cannon shots in flight at most (fire_cannon).
const MAX_SHOTS := 64
## Units: the side of Booster Shot's blast square (SHOTS).
const SHOT_BLAST := 32.0
## Units between the loss line and the paddle-side end of a Cannon a Cannon Brick set up (SHOTS).
const CANNON_GAP := 4.0
## Units a ball moves between the turns a Black Hole's pull makes (BLACK HOLES).
const PULL_STEP := 4.0
## Random points tried for each spawned Black Hole before it is left out (BLACK HOLES).
const SPAWN_TRIES := 20
## Seconds a special brick a blast or a Zap broke waits to go off (CHAINS).
const CHAIN_DELAY := 0.15
## Seconds a moving level's step waits for balls in its way before it carries them instead (MOVING LEVELS).
const ADVANCE_WAIT := 2.0

## A brick took a hit and is still there. `hp_left` is its hp after the hit; board.brick(cell) is the brick.
## A level brick's hit has already scored its point: `coins` includes it.
signal brick_hit(cell: Vector2i, hp_left: int, cause: Cause)

## A brick broke. It is already off the board.
##   brick  the brick that broke, with hp 0. Its kind and placed flag are as they were, so
##          Palette.brick(brick) is the colour it had (its kind's).
##   dir    a unit vector for the debris: the ball's direction of travel as it hit (BALL), away from the
##          blast's centre (BLAST), or along the row away from the zapped brick, LEFT or RIGHT (ZAP).
##   coins  what this break added to `coins`. 0 for a placed brick.
## combo.count and combo.multiplier already include this break. For a BALL the ball has already bounced: it
## is on the brick's face (ball.pos) with its new dir. A ball that pierced it is on the face it went in by, its dir
## unchanged.
signal brick_broken(cell: Vector2i, brick: Brick, cause: Cause, dir: Vector2, coins: int)

## A ball goes through the level brick at `cell` on its pierce (PIERCE). Emitted before the brick's hits land, so it
## is still on the board with the hp the ball is about to deal; ball.pierce is already spent.
signal pierced(ball: Ball, cell: Vector2i)

## A ball bounced off a wall, the paddle or a free-form placed item. Not emitted for bricks: those give brick_hit
## or brick_broken. ball.dir is the new direction. For an ITEM, the item's on_ball_hit hook has already run.
signal ball_bounced(ball: Ball, hit: Hit)

## The paddle caught a ball (CATCH) where it touched: ball.pos is there. It is already out of `balls` and last in
## `caught_balls`. Emitted in place of ball_bounced.
signal ball_caught(ball: Ball)

## A ball left the paddle: a caught ball in a release (CATCH), or a power's ball (fire_charge). It is in `balls`,
## on the face with its launch dir.
signal released(ball: Ball)

## A ball was made during play (a Splitter). It is already in `balls`. The ball a round starts with is not
## announced, and a power's ball is announced by `released`.
signal ball_added(ball: Ball)

## A power brick made a drop (drop()). It is already in `drops`.
signal dropped(drop: Drop)

## The paddle caught a drop. It is already out of `drops`, and its power is already last in `queue`.
signal caught(drop: Drop)

## A ball left through the open side. It is already out of `balls`; ball.pos is where it left.
signal ball_lost(ball: Ball)

## An explosion went off. Emitted before its hits land, so every brick in `cells` is still on the board.
##   pos    the centre of the blast's brick cell (blast()), in units
##   reach  how far the blast reaches out from that cell's edges, in units
##   cells  every brick cell the blast is about to hit, by column from the paddle side and then down
signal exploded(pos: Vector2, reach: float, cells: Array[Vector2i])

## A Zap went off (zap()). Emitted before its hits land, so every brick in `cells` is still on the board.
##   cell   the brick the charged ball hit
##   cells  every brick the Zap is about to hit, from the paddle side to the back wall
signal zapped(cell: Vector2i, cells: Array[Vector2i])

## Broken bricks came back (restore: Refresh). Emitted after they are on the board, and only if one came.
##   cell   where they were brought back from: the Refresh block's brick cell
##   cells  every brick that came back, in the order they were asked for, nearest first
signal restored(cell: Vector2i, cells: Array[Vector2i])

## A group of a moving level moved `columns` columns toward the paddle, with what it pushed (see MOVING LEVELS).
## `cells`: where every brick that moved now is, level and pushed placed bricks, off-grid ones too; `items`: the
## pushed FREE items (the round's new copies). The arena slides them in from `columns` back (LevelArena,
## Fx.SHIFT_SLIDE). Bricks a repeating pattern makes are not in it: they are made off screen.
signal shifted(cells: Array[Vector2i], items: Array[Layout.Item], columns: int)

## The combo grew, or it reset (count 0, multiplier 1). Not emitted while combos are off.
signal combo_changed(count: int, multiplier: int)

## A Cannon (`item`) fired `shot` (SHOTS). It is already in `shots`, inside the bar's firing end.
signal fired(item: Layout.Item, shot: Shot)

## A shot is gone (SHOTS). It is already out of `shots`. `out`: it left through the open side or ran out of
## stats.shot_life, so nothing marks where it ended; otherwise it ended in a brick or at the back wall, at shot.pos.
signal shot_ended(shot: Shot, out: bool)

## A charged shot hit a brick (SHOTS, Booster Shot). Emitted before its hits land.
##   pos    the centre of the blast: where the shot met the brick
##   cells  every level brick the blast is about to hit
signal shot_blasted(pos: Vector2, cells: Array[Vector2i])
## A ball or shot bounced off a Valve (VALVES).
signal valve_bounced(item: Layout.Item, ball: Ball, hit: Hit)
## A ball or shot crossed a Valve's long centre line (VALVES).
signal valve_passed(item: Layout.Item, ball: Ball)
## A Black Hole caught a ball: it is out of `balls` and in `holds`, at the hole's centre (BLACK HOLES).
signal hole_captured(item: Layout.Item, ball: Ball)
## A ball left a Black Hole: `entry` is the one it went into, `exit` the one it leaves from. `copy` is a Wormhole's new
## ball, already in `balls` (it has no ball_added); else the held ball, back in `balls`.
signal hole_launched(ball: Ball, entry: Layout.Item, exit: Layout.Item, copy: bool)

## The round is over. Emitted once.
signal ended(reason: End)

var board: Board
## The items that fitted. Its FREE items are the obstacles in play, in the order they are tested.
var layout: Layout
var stats: Balance
var rng := RandomNumberGenerator.new()
## Every ball in play, and the one `waiting` on the paddle. Empty once the last ball is lost.
var balls: Array[Ball] = []
## The ball riding the paddle until launch(): the first one while `held`. Null for none. It is
## in `balls`, but it does not move on its own, bounce or get thrown.
var waiting: Ball
## The powers caught and not yet used, first caught first (POWERS): AbilityKind ids. launch() uses the first.
var queue: Array[StringName] = []
## Balls the paddle caught (CATCH), first caught first. They are not in `balls`.
var caught_balls: Array[Ball] = []
## The player is holding the catch (CATCH): the level screen and the bot set it before each step.
var catching := false
## Every Cannon shot in flight (see SHOTS), oldest first.
var shots: Array[Shot] = []
## Cannons a Cannon Brick let out, still falling (SHOTS), oldest first. They are not in `layout` yet.
var falling: Array[Layout.Item] = []
## The hits left on each Cannon a Cannon Brick set up (SHOTS). A Cannon placed in the layout is not in it and never
## wears out.
var cannon_hp: Dictionary[Layout.Item, int] = {}
## Every drop in flight (see POWERS), oldest first.
var drops: Array[Drop] = []
## Special bricks waiting to go off (CHAINS), oldest first.
var fuses: Array[Fuse] = []
var paddle := Paddle.new()
var combo := Combo.new()
var tally := Tally.new()
## Seconds of play. 0 until the first step of play.
var clock := 0.0
## What the tally pays so far: Coins.total(tally, stats). The HUD shows this during Play, and it is what the
## round pays when it ends, however it ends.
var coins := 0
## True once `ended` has been emitted.
var over := false
## Why it ended. Only meaningful when `over` is true.
var reason: End
## True while the first ball sits on the paddle waiting for launch() (see hold()): play has not started. The same as
## `waiting` being set, the one ball that waits there.
var held: bool:
	get: return waiting != null
## The boss (THE BOSS): null on a board with no boss. It stays set once it has broken, with hp 0.
var boss: Brick
## Every cell that held a level brick (not a placed one) once the round was built or a repeating pattern made one,
## as keys, each with its brick's group (Brick.group). Only these can have a brick brought back (restore), and it
## comes back in that group. On a moving level they move with their group.
var level_cells: Dictionary[Vector2i, int] = {}
## A moving level: how many columns each group (Board.moves) has stepped so far. The backdrop's motif follows it.
var moved: Array[int] = []
## The special kinds picked for pattern copies not made yet, by the cell each is painted at (BUILDING 2).
var ahead: Dictionary[Vector2i, StringName] = {}
## Seconds a ball has waited on the paddle, from a random start: launch_dir() sways with it.
var sway := 0.0

# The FREE items as the sweep sees them (Collide.Solid), in layout order.
# ponytail: grown for a ball of stats.ball_size. Every ball is that size; if one ever is not, grow per size.
var _solids: Array[Collide.Solid] = []
# The same, grown for a shot (stats.shot_size).
var _shot_solids: Array[Collide.Solid] = []
## The Valves (VALVES), which are in _solids too.
var _valves: Array[Layout.Item] = []
## The Valve the power put up, or null, and the clock it goes at (VALVES).
var valve: Layout.Item
var valve_until := 0.0
## The Black Holes, in layout order, and the balls they hold now, in the order they were caught (BLACK HOLES).
var holes: Array[Layout.Item] = []
var holds: Array[Hold] = []
# Each spawned Black Hole and the clock it goes at (BLACK HOLES).
var _hole_until: Dictionary[Layout.Item, float] = {}
# Level bricks still to break: board.remaining(), kept as a count because walking 512 bricks every step makes a
# round ten times slower.
# ponytail: so a brick put on or taken off round.board by hand is not seen. Count again there if that is needed.
var _left := 0
var _next_id := 0
var _next_drop := 0
# The opening volley (launch): balls still to come, seconds to the next, and the line they all start on.
var _volley := 0
var _volley_wait := 0.0
var _volley_from: Vector2
var _volley_dir: Vector2
var _spared := 0  # Spare Balls used (ONE STEP, 6)
# The release (CATCH): caught balls still to go, seconds to the next, and the line
var _release := 0
var _release_wait := 0.0
var _release_from: Vector2
var _release_dir: Vector2
# A moving level: for each group (Board.moves), the clock its next move is due at (INF for never).
var _shift_at: Array[float] = []
# Columns of knockback due at the end of the step (KNOCKBACK).
var _knock := 0
# A repeating pattern (Board.repeat): for each brick it copies, [the cell its next copy goes to, the brick].
var _seeds: Array[Array] = []
# The clock at the end of the step being run: a ball caught in a Black Hole is let go to the exact time from it.
var _end_clock := 0.0
# How far into the step being run the move under way has got, in seconds (now()); 0 between steps.
var _into := 0.0


func _init(p_board: Board, p_layout: Layout, p_stats: Balance, p_seed: int) -> void:
	board = p_board.copy()
	stats = p_stats
	rng.seed = p_seed
	for move in board.moves:
		_shift_at.append(move.first)
		moved.append(0)
	if board.repeat > 0:
		var last := -1  # the rightmost level brick's column
		for cell in board.bricks:
			last = maxi(last, cell.x)
		for cell in board.bricks:
			if cell.x > last - board.repeat and not board.bricks[cell].placed:
				var seed := board.bricks[cell].copy()
				seed.kind = &""  # a copy is a standard brick, even of a painted special (Checkerboard's gold)
				_seeds.append([cell + Vector2i(board.repeat, 0), seed])
		_repeat(-1)  # before the roll and the layout, as if painted: _left and level_cells are counted again below
	if board.boss_hp > 0:
		boss = Brick.new(board.boss_hp, &"boss")
		boss.group = 0 if board.moves else -1
		var top := (board.rows / 2 - Board.BOSS.y) / 2
		for x in Board.BOSS.x:
			for y in Board.BOSS.y:
				board.bricks[Vector2i(board.length + x, top + y)] = boss
	_roll_specials()
	layout = (p_layout if p_layout else Layout.new()).fitted(board, stats)
	for item in layout.items:
		if item.kind.placement == PlaceableKind.Placement.BRICK:
			board.bricks[item.cell] = _placed(item.kind)
		elif item.kind.hole:
			holes.append(item)
	_collect()
	_left = board.remaining()
	for cell in board.bricks:
		if not board.bricks[cell].placed:
			level_cells[cell] = board.bricks[cell].group
	paddle.length = stats.paddle_size
	paddle.thickness = stats.paddle_thickness
	paddle.x = paddle_face(board, stats)
	paddle.y = board.size().y * 0.5
	_spawn(ball_start(board, stats), Vector2.LEFT, 1.0)


## The x of the paddle's face on a board. Round and Layout.fits both place things from it.
static func paddle_face(p_board: Board, p_stats: Balance) -> float:
	return -p_board.lane() + p_stats.paddle_inset + p_stats.paddle_thickness


## The x of the loss line on a board (THE LOSS LINE): the column boundary LOSS_LINE to LOSS_LINE + 16 units right of
## the paddle's face.
static func loss_line(p_board: Board, p_stats: Balance) -> float:
	return ceilf((paddle_face(p_board, p_stats) + LOSS_LINE) / Board.BRICK.x) * Board.BRICK.x


## Units from the loss line to the paddle-side face of the nearest level brick, below 0 once one has crossed it;
## INF with none. The arena glows the line from it.
func line_gap() -> float:
	var x := INF
	for cell in board.bricks:
		if not board.bricks[cell].placed:
			x = minf(x, board.cell_rect(cell).position.x)
	return x - loss_line(board, stats)


## The back wall's x (THE BOSS): the grid's edge, or the boss's back face moved `by` units along x, if that is nearer.
## A broken boss keeps its place, so the wall stays.
func back_wall(by := 0.0) -> float:
	if not boss:
		return board.size().x
	return minf(board.size().x, boss_rect().end.x + by)


## The boss's rectangle in units, off the grid too: where it stands, or stood when it broke (Fx draws its kill there).
func boss_rect() -> Rect2:
	var top := (board.rows / 2 - Board.BOSS.y) / 2
	var corner := Vector2i(board.length - (moved[0] if moved else 0), top)
	return Rect2(board.cell_rect(corner).position, Vector2(Board.BOSS) * Board.BRICK)


## The centre of the ball at rest, before the first step.
static func ball_start(p_board: Board, p_stats: Balance) -> Vector2:
	return Vector2(paddle_face(p_board, p_stats) + p_stats.launch_gap + p_stats.ball_size * 0.5, p_board.size().y * 0.5)


## Everything the first ball covers before it touches the paddle: its square at rest and the strip that square
## crosses on its way straight left to the paddle's face. Layout.fits keeps placed items out of it, so the launch
## always reaches the paddle (docs/design/physics.md, "Start position").
static func launch_path(p_board: Board, p_stats: Balance) -> Rect2:
	return Rect2(paddle_face(p_board, p_stats), (p_board.size().y - p_stats.ball_size) * 0.5, p_stats.launch_gap + p_stats.ball_size, p_stats.ball_size)


## Puts the first ball on the paddle's face, where it rides with the paddle until launch(). While it is held,
## step() moves the paddle and nothing else: no clock, no combo. The level screen holds every round it builds;
## the bot holds and launches at once.
# ponytail: opt-in, so the rules tests' ball at rest (launch_gap, launch_path) still works. Once nothing
# builds an unheld round, make it the constructor's default and drop launch_gap and launch_path.
## The sway starts at a random point (rng), so the bot, which launches at once, still launches every way.
func hold() -> void:
	if balls.is_empty():
		return
	waiting = balls[0]
	sway = rng.randf() * stats.launch_sway
	_glue()


## Sends the ball on the paddle's face (face()) off along launch_dir(). The held ball starts the opening volley:
## int(stats.multiball) more balls, the first stats.multiball_gap s later and then one every multiball_gap s,
## each from where it left and the same way, announced by ball_added (ONE STEP, 2). Caught balls start a release
## (CATCH). With nothing on the face it uses the first power in `queue` instead (POWERS). Does nothing while a
## release runs, or with nothing to send (can_launch()).
func launch() -> void:
	if not can_launch():
		return
	var ball := face()
	if ball == null:
		(Kinds.of(queue.pop_front()) as AbilityKind).use(self)
		return
	var dir := launch_dir()
	var was_held := held
	if was_held:
		_volley = int(stats.multiball)
		_volley_wait = stats.multiball_gap
		_volley_from = ball.pos
		_volley_dir = dir
	else:
		caught_balls.pop_front()
		balls.append(ball)
		_release = caught_balls.size()
	_release_wait = stats.multiball_gap
	_release_from = ball.pos
	_release_dir = dir
	waiting = null
	ball.put(ball.pos, dir)
	if not was_held:  # a caught ball
		released.emit(ball)


## The ball launch() would send now: `waiting`, else the first caught ball (CATCH). Null for none, and while a
## release runs.
func face() -> Ball:
	if _release > 0:
		return null
	if waiting:
		return waiting
	return caught_balls[0] if caught_balls else null


## Whether launch() would do something now: a ball on the face, or a power queued and no release running.
func can_launch() -> bool:
	return face() != null or (_release == 0 and not queue.is_empty())


## Fires a new ball off the paddle's face along launch_dir(), carrying the power `id` (Ball.charge; ABILITIES; &""
## for a plain ball), and emits released. Zap and Blast are used this way (AbilityKind.use). `turn` degrees turn its
## way off launch_dir(), kept to the minimum angles (_legal): the Volley fans its balls so.
func fire_charge(id: StringName, turn := 0.0) -> Ball:
	var dir := launch_dir()
	if turn:
		dir = _legal(dir.rotated(deg_to_rad(turn)))
	var ball := _spawn(_face_point(stats.ball_size), dir, 1.0)
	ball.charge = id
	released.emit(ball)
	return ball


## Makes a drop of the power `power` (an AbilityKind id) at the centre of brick cell `cell`, adds it to `drops` and
## emits dropped. A power brick calls this as it breaks.
func drop(cell: Vector2i, power: StringName) -> Drop:
	var d := Drop.new()
	d.id = _next_drop
	_next_drop += 1
	d.power = power
	d.size = stats.drop_size
	d.pos = board.cell_rect(cell).get_center()
	drops.append(d)
	dropped.emit(d)
	return d


## Where the waiting ball would leave if launched now. It sways from the highest angle to the lowest and back once
## every stats.launch_sway seconds, slowing at each end. The highest is LAUNCH_ANGLE, or with the Guide
## (stats.guide > 0) as steep as the minimum angles allow. Without the Guide the minimum angles then apply, so the
## aim skips the few degrees around level; with it the line shows a flat launch, so every angle between is allowed.
func launch_dir() -> Vector2:
	var top := 90.0 - stats.min_angle_vertical if stats.guide > 0.0 else LAUNCH_ANGLE
	var dir := Vector2.RIGHT.rotated(deg_to_rad(top * sin(TAU * sway / stats.launch_sway)))
	return dir if stats.guide > 0.0 else _legal(dir, Vector2.RIGHT)


## The Guide: the waiting ball's way if launched now, as the ball's centre where it starts, at each bounce and
## where the line ends. The line is stats.guide units long, bounces included. Without stats.guide_bounces it ends
## at the first thing the ball would touch; with it, it ends at the paddle or the open side, where the way depends
## on the player. Empty with no Guide or no ball on the face (face()).
## It is the way with nothing else changing: no blast, Shockwave, Splitter, pierce or brick brought back is foreseen.
## It goes through a gate brick (GATE BRICKS).
func guide() -> PackedVector2Array:
	var points := PackedVector2Array()
	var ball := face()
	if ball == null or stats.guide <= 0.0:
		return points
	var ghost := Ball.new()
	ghost.size = ball.size
	ghost.put(ball.pos, launch_dir())
	points.append(ghost.pos)
	var left := stats.guide
	for i in MAX_CONTACTS:
		var hit := Collide.sweep(self, ghost, left)
		if _gate_brick(hit):  # GATE BRICKS: on through it, with no point
			_go_in(ghost, hit)
			left -= hit.travel
			continue
		var go := hit.travel if hit else left
		if ghost.dir.x < 0.0:  # the open side, as in _move
			go = minf(go, maxf((-board.lane() - ghost.size * 0.5 - ghost.from.x) / ghost.dir.x - ghost.gone, 0.0))
		points.append(ghost.from + ghost.dir * (ghost.gone + go))
		left -= go
		if hit == null or go < hit.travel or left <= 0.0 or stats.guide_bounces < 1.0 or hit.surface == Hit.Surface.PADDLE:
			break
		ghost.pos = hit.point
		_turn(ghost, hit)
	return points


# Puts the ball on the face (`waiting`, else the first caught one) on the paddle. The next ball of a release waits
# where the release leaves from.
# ponytail: so it stays there if the paddle moves in the multiball_gap before it goes, which is the line it goes on.
func _glue() -> void:
	var ball := waiting if waiting else (caught_balls[0] if caught_balls else null)
	if ball == null:
		return
	if waiting == null and _release > 0:
		ball.put(_release_from, Vector2.RIGHT)
		return
	ball.put(_face_point(ball.size), Vector2.RIGHT)


# Where a ball of `size` sits on the paddle's face: the paddle's centre can reach a wall; the ball stays clear of it.
func _face_point(size: float) -> Vector2:
	var half := size * 0.5
	return Vector2(paddle.x + half, clampf(paddle.y, half, board.size().y - half))


## Advances the round by `delta` seconds. The level screen calls this from _physics_process; to freeze the game
## it skips the call. `paddle_target` is where the paddle's centre should go along y, in units: the mouse's y, or
## -INF / INF while a key is held, or paddle.y to stay.
func step(delta: float, paddle_target: float) -> void:
	if over:
		return
	move_paddle(delta, paddle_target)
	sway += delta  # always: a power fires along it too
	var shifted := false
	if not held:
		_end_clock = clock + delta
		var flying := shots.duplicate()  # before the balls: a shot fired this step moves from the next
		for ball in balls.duplicate():  # a copy: a Splitter adds to `balls` and a lost ball leaves it
			if ball != waiting:
				_move(ball, delta)
		for hold: Hold in holds.duplicate():  # BLACK HOLES: one due is let go and moves for the rest of the step
			if hold.until <= _end_clock + TIME_SLOP:
				_let_go(hold)
		for shot: Shot in flying:
			shot.age += delta
			# ponytail: a cap on its life, so a shot bounced between walls and items for ever still goes; it ends
			# at either end of the board first in every layout seen. Drop it if shots ever need to linger.
			if shot.age > stats.shot_life:
				_end_shot(shot, true)
			else:
				_move(shot, delta)
		_move_drops(delta)
		_move_cannons(delta)
		if _volley > 0:
			_volley_wait -= delta
			if _volley_wait < TIME_SLOP:
				_volley -= 1
				_volley_wait += stats.multiball_gap
				# ponytail: not add_ball, whose _legal would bend a flat Guide launch; the first ball was not bent.
				ball_added.emit(_spawn(_volley_from, _volley_dir, 1.0))
		if _release > 0:
			_release_wait -= delta
			if _release_wait < TIME_SLOP:
				_release -= 1
				_release_wait += stats.multiball_gap
				var ball: Ball = caught_balls.pop_front()
				balls.append(ball)
				ball.put(_release_from, _release_dir)
				released.emit(ball)
		if combo.tick(delta):
			combo_changed.emit(0, 1)
		_into = 0.0
		clock += delta
		for fuse: Fuse in fuses.duplicate():  # one lit as another goes off is due CHAIN_DELAY from now
			if fuse.at <= clock + TIME_SLOP:
				fuses.erase(fuse)
				Kinds.of(fuse.brick.kind).on_broken(self, fuse.cell, fuse.brick, fuse.cause, fuse.dir, null)
		for item: Layout.Item in _hole_until.keys():
			if _hole_until[item] <= clock + TIME_SLOP and not holds.any(func(h: Hold) -> bool: return h.entry == item or item in h.exits):
				_hole_until.erase(item)
				holes.erase(item)
				layout.items.erase(item)
		if valve and valve_until <= clock + TIME_SLOP:
			layout.items.erase(valve)
			valve = null
			_collect()
		if _knock > 0:
			for g in _shift_at.size():
				_shift(g, -_knock)
			_knock = 0
		for g in _shift_at.size():
			if _shift_at[g] <= clock + TIME_SLOP and _shift(g, board.moves[g].by):
				_shift_at[g] += board.moves[g].every
				shifted = true
	if _left == 0 or (boss and boss.hp <= 0):
		_end(End.CLEARED)
	elif shifted and line_gap() < 0.0:
		_end(End.LINE)
	elif balls.is_empty() and caught_balls.is_empty() and holds.is_empty() and fuses.is_empty() and _volley == 0:
		if _spared < int(stats.spare_ball):
			_spared += 1
			_spawn(Vector2.ZERO, Vector2.RIGHT, 1.0)
			hold()
		else:
			_end(End.BALL_LOST)


# The drops' part of a step (see POWERS).
func _move_drops(delta: float) -> void:
	var catcher := paddle.rect(board.size().y)
	for d in drops.duplicate():  # a copy: a drop caught or gone leaves `drops`
		d.pos.x -= stats.drop_speed * delta
		if d.rect().intersects(catcher):
			drops.erase(d)
			queue.append(d.power)
			caught.emit(d)
		elif d.pos.x + d.size * 0.5 <= -board.lane():
			drops.erase(d)


# The falling Cannons' part of a step: each one there is set up, or adds its hits to the one on its line, or waits
# while a ball is where it would stand (SHOTS).
func _move_cannons(delta: float) -> void:
	if falling.is_empty():
		return
	var line := loss_line(board, stats) + CANNON_GAP
	for item in falling.duplicate():  # a copy: one set up leaves `falling`
		var at: float = line + item.kind.size.x * 0.5
		item.pos.x = maxf(item.pos.x - stats.drop_speed * delta, at)
		if item.pos.x > at:
			continue
		var standing: Array = cannon_hp.keys().filter(func(c: Layout.Item) -> bool: return absf(c.pos.y - item.pos.y) < item.kind.size.y)
		if standing:
			falling.erase(item)
			cannon_hp[standing[0]] += item.kind.hp
		elif not balls.any(func(b: Ball) -> bool: return Collide.overlap(item.outline(), Collide.box(b.rect().grow(Collide.SKIN)))):
			falling.erase(item)
			layout.add(item)
			cannon_hp[item] = item.kind.hp
			_collect()


## Lets a Cannon of `kind` out of the brick cell `cell` (SHOTS). A Cannon Brick calls this as it goes off.
func drop_cannon(cell: Vector2i, kind: PlaceableKind) -> void:
	var item := Layout.Item.new()
	item.kind = kind
	item.pos = board.cell_rect(cell).get_center()
	falling.append(item)


# Rebuilds the sweep's FREE items (_solids, _shot_solids) and the Valves from `layout`, after its items change.
func _collect() -> void:
	_solids.clear()
	_shot_solids.clear()
	_valves.clear()
	for item in layout.items:
		if item.kind.placement == PlaceableKind.Placement.FREE and not item.kind.hole:
			_solids.append(Collide.solid(item, stats.ball_size))
			_shot_solids.append(Collide.solid(item, stats.shot_size))
			if item.kind.one_way:
				_valves.append(item)


## Step 1 of step() alone: the paddle takes its length (_reach) and moves toward `paddle_target` at stats.paddle_speed,
## and nothing else moves.
func move_paddle(delta: float, paddle_target: float) -> void:
	_reach()
	# Only the centre stays on the board: half the paddle can go past a wall, so the edges are easy to aim at.
	paddle.y = clampf(move_toward(paddle.y, paddle_target, stats.paddle_speed * delta), 0.0, board.size().y)
	_glue()


## Sets paddle.length from the combo (Combo Reach): stats.paddle_size, Paddle Size included, plus
## stats.combo_reach of it for every point of the running combo. It counts on paddle_size, so it does not compound.
## The upgrade has no ceiling, but the arena does: past twice the board's height the paddle covers the lane wherever
## its centre is, so it stops there. It runs in step 1 with the move, never mid-step, so where the grown ends land on a
## ball it is the paddle moving onto it (Collide) and the ball is let out.
func _reach() -> void:
	paddle.length = minf(stats.paddle_size * (1.0 + stats.combo_reach * combo.count), board.size().y * 2.0)


## True if the Rear Paddle is on (stats.rear_paddle > 0) and `y` is within it. It is not a solid of its own: it is
## the stretch of back wall facing the paddle, so it follows paddle.y and has paddle.length.
# ponytail: a wall stretch, not a body; give it its own collision if it ever moves on its own or sticks out.
func on_rear_paddle(y: float) -> bool:
	return stats.rear_paddle > 0.0 and absf(y - paddle.y) <= paddle.length * 0.5


## A ball's speed in units per second: stats.ball_speed * ball.boost.
func speed_of(ball: Ball) -> float:
	return stats.ball_speed * ball.boost


## Gives the brick at `cell` one hit, as described at the top. Does nothing if the cell is empty.
## `dir` is passed on to brick_broken. `ball` is the ball that hit it, or null when the cause is not a ball.
## Hooks call this; the order of several calls is the order they were made in.
func hit_brick(cell: Vector2i, cause: Cause, dir: Vector2, ball: Ball = null) -> void:
	var brick := board.brick(cell)
	if brick == null:
		return
	var hit_kind := Kinds.of(brick.kind)
	if not (hit_kind is PlaceableKind and (hit_kind as PlaceableKind).unbreakable):
		brick.hp -= 1
	if stats.combo_rank >= 1.0 and (brick.hp <= 0 or not brick.placed):  # a level brick's hit, or any break
		combo.add(stats)
		combo_changed.emit(combo.count, combo.multiplier)
	if brick.hp > 0:
		if not brick.placed:
			tally.dent(combo)
			coins = Coins.total(tally, stats)
		brick_hit.emit(cell, brick.hp, cause)
		if hit_kind:
			hit_kind.on_hit(self, cell, brick, cause, dir, ball)
		return
	if brick == boss:
		for c in board.bricks.keys():
			if board.bricks[c] == boss:
				board.bricks.erase(c)
				_left -= 1
		tally.dent(combo)
		tally.boss = board.boss_pay
	else:
		board.bricks.erase(cell)
		if not brick.placed:
			_left -= 1
		tally.add(brick, combo)
	var paid := Coins.total(tally, stats) - coins
	coins += paid
	brick_broken.emit(cell, brick, cause, dir, paid)
	var kind := Kinds.of(brick.kind)
	if kind and cause != Cause.BALL and _goes_off(kind):
		var fuse := Fuse.new()
		fuse.cell = cell
		fuse.brick = brick
		fuse.cause = cause
		fuse.dir = dir
		fuse.at = now() + CHAIN_DELAY
		fuses.append(fuse)
	elif kind:
		kind.on_broken(self, cell, brick, cause, dir, ball)


# True if the kind's script has an on_broken of its own (CHAINS): the method list holds each script's own first,
# then its bases', so an override shows up twice.
static func _goes_off(kind: Kind) -> bool:
	return kind.get_script().get_script_method_list().filter(func(m: Dictionary) -> bool: return m.name == &"on_broken").size() > 1


## An explosion from the brick cell `cell`, reaching `reach` units out from the cell's edges on every side, so
## the blast is the rectangle board.cell_rect(cell).grow(reach). A brick is hit if its cell rectangle overlaps
## that rectangle; touching edges do not count. At a reach of 64 that is 4 columns to each side and 1 brick row
## above and below; every 32 more adds 2 columns, and brick rows are added whole as soon as the blast enters them.
## Emits `exploded`, then hits each of those bricks stats.explosion_damage times with Cause.BLAST. `cell` itself
## may be empty (the brick a charged ball hit may be gone); if it still stands, it is in the blast too.
## If stats.shockwave is 1 or more, every ball whose centre is inside the blast is thrown, after the hits: its dir
## points straight away from the blast's centre (then the minimum angles apply) and its boost is multiplied by
## stats.shockwave_boost. The whole rise lasts the round (add_kept_boost), even the part on a Rear Paddle's boost.
func blast(cell: Vector2i, reach: float) -> void:
	var area := board.cell_rect(cell).grow(reach)
	var centre := area.get_center()
	var cells := board.bricks_in(area)
	exploded.emit(centre, reach, cells)
	for c in cells:
		var away := board.cell_rect(c).get_center() - centre
		for i in int(stats.explosion_damage):
			hit_brick(c, Cause.BLAST, away.normalized() if away else Vector2.RIGHT)
	if stats.shockwave >= 1.0:
		for ball in balls:
			if ball != waiting and area.has_point(ball.pos):
				if ball.pos != centre:
					ball.put(ball.pos, _legal((ball.pos - centre).normalized()))
				add_kept_boost(ball, ball.boost * (stats.shockwave_boost - 1.0))


## A Zap from the brick cell `cell` (the brick a charged ball hit): every other brick in its brick row within
## stats.zap_range columns takes stats.zap_damage hits with Cause.ZAP, from the paddle side to the back wall, each
## one's hits landing before the next brick's. Emits `zapped` first, with those cells.
func zap(cell: Vector2i) -> void:
	var reach := int(stats.zap_range)
	var own := board.brick(cell)  # never itself, and the boss once (Board.bricks_in)
	var row := board.cell_rect(Vector2i(cell.x - reach, cell.y)).merge(board.cell_rect(Vector2i(cell.x + reach, cell.y)))
	var cells: Array[Vector2i] = board.bricks_in(row).filter(func(c: Vector2i) -> bool: return board.brick(c) != own)
	zapped.emit(cell, cells)
	for c in cells:
		for i in int(stats.zap_damage):
			hit_brick(c, Cause.ZAP, Vector2.LEFT if c.x < cell.x else Vector2.RIGHT)


## Brings broken level bricks back (Refresh). Each of `cells` that can take one (restorable()) gets a standard
## 1 HP level brick: no kind, not placed, whatever was there before. It scores and counts toward a clear like any
## level brick. Emits restored(cell, those cells) if any came back, and returns them. `cell` is the block they
## came back from.
func restore(cell: Vector2i, cells: Array[Vector2i]) -> Array[Vector2i]:
	var back: Array[Vector2i] = []
	for c in cells:
		if restorable(c):
			board.bricks[c] = Brick.new()
			board.bricks[c].group = level_cells[c]
			_left += 1
			back.append(c)
	if not back.is_empty():
		restored.emit(cell, back)
	return back


## A moving level's step for group `g` (MOVING LEVELS), `columns` toward the paddle, or with fewer than 0 away
## from it (KNOCKBACK). Returns false, changing nothing, if it has to wait or has stopped.
# ponytail: tests every item against every moving shape until nothing more is pushed, O(items^2 x bricks) once
# a move; index the shapes by cell if a level ever moves hundreds of bricks past many items.
# ponytail: a move back may push an item past the back wall; stop it there if a level ever has items in the field.
func _shift(g: int, columns: int) -> bool:
	var step := Vector2i(-columns, 0)
	var by := Vector2(step) * Board.BRICK.x
	var carry := columns < 0 or clock - _shift_at[g] >= ADVANCE_WAIT  # a move back, or a step that has waited long enough
	var moving: Array[PackedVector2Array] = []  # everything that moves, over the whole way it goes
	for cell in board.bricks:
		var brick := board.bricks[cell]
		if not brick.placed and brick.group == g:
			var under := board.brick(cell + step)
			if under and not under.placed and under.group != g:
				return false  # another group's brick is in the way
			moving.append(Collide.box(board.cell_rect(cell).merge(board.cell_rect(cell + step))))
	var wall := back_wall()
	var wall_to := minf(wall, back_wall(by.x)) if boss and boss.group == g else wall
	if wall_to < wall:  # the back wall riding on the boss sweeps the whole height
		moving.append(Collide.box(Rect2(wall_to, 0.0, wall - wall_to, board.size().y)))
	var pushed: Array[Layout.Item] = []
	var more := true
	while more:
		more = false
		for item in layout.items:
			if item in pushed or item.kind.still:  # a Black Hole, a Cannon or the Valve stays put (BLACK HOLES, SHOTS, VALVES)
				continue
			var shape := item.outline() if item.kind.placement == PlaceableKind.Placement.FREE else Collide.box(board.cell_rect(item.cell))
			if moving.any(func(s: PackedVector2Array) -> bool: return Collide.overlap(shape, s)):
				pushed.append(item)
				var way := Geometry2D.convex_hull(shape + Transform2D(0.0, by) * shape)
				way.remove_at(way.size() - 1)  # the hull repeats its first point last
				moving.append(way)
				more = true
	for shape in moving:
		for point in shape:
			if point.x < -Collide.SKIN:
				_shift_at[g] = INF  # the group has reached the paddle lane
				return false
		for ball in balls:
			if not carry and Collide.overlap(shape, Collide.box(ball.rect())):
				return false
	var moved_cells: Dictionary[Vector2i, bool] = {}  # the old cells of pushed BRICK items
	for item in pushed:
		if item.kind.placement == PlaceableKind.Placement.BRICK:
			moved_cells[item.cell] = true
	for cell in moved_cells:
		var under := board.brick(cell + step)
		if under and not moved_cells.has(cell + step) and (under.placed or under.group != g):
			return false  # it would land on a brick that stays
	var moved_items: Array[Layout.Item] = []
	for i in layout.items.size():
		var item := layout.items[i]
		if item not in pushed:
			continue
		var copy := Layout.Item.new()  # the round's items are the player's layout's own (Layout.fitted)
		copy.kind = item.kind
		copy.rot = item.rot
		copy.pos = item.pos + by if item.kind.placement == PlaceableKind.Placement.FREE else item.pos
		copy.cell = item.cell if item.kind.placement == PlaceableKind.Placement.FREE else item.cell + step
		if item.kind.placement == PlaceableKind.Placement.FREE:
			moved_items.append(copy)
		layout.items[i] = copy
	var bricks: Dictionary[Vector2i, Brick] = {}
	var landed: Array[Vector2i] = []  # where every brick that moved is now
	for cell in board.bricks:  # what stays first, so what moves is never written over by it
		var brick := board.bricks[cell]
		if (brick.placed or brick.group != g) and not moved_cells.has(cell):
			bricks[cell] = brick
	for cell in board.bricks:
		var brick := board.bricks[cell]
		if (not brick.placed and brick.group == g) or moved_cells.has(cell):
			landed.append(cell + step)
			bricks[cell + step] = brick
	board.bricks = bricks
	for fuse in fuses:
		if not fuse.brick.placed and fuse.brick.group == g:
			fuse.cell += step
	var cells: Dictionary[Vector2i, int] = {}
	for cell in level_cells:
		if level_cells[cell] != g:
			cells[cell] = level_cells[cell]
	for cell in level_cells:
		if level_cells[cell] == g:
			cells[cell + step] = g
	level_cells = cells
	_collect()
	for seed in _seeds:
		if seed[1].group == g:
			seed[0] += step
	if carry:  # carries what is in its way
		for list: Array in [balls, shots]:
			for ball: Ball in list:
				var box := Collide.box(ball.rect())
				if moving.any(func(s: PackedVector2Array) -> bool: return Collide.overlap(box, s)):
					var move := minf(by.x, board.size().x - ball.size * 0.5 - ball.pos.x)  # never through the back wall
					ball.pos.x += move
					ball.from.x += move
					for k in ball.through.size():
						ball.through[k] += step
	moved[g] += columns
	for item: Layout.Item in _hole_until:  # a Black Hole the back wall has moved over closes (THE BOSS)
		if item.pos.x > wall_to:
			_hole_until[item] = minf(_hole_until[item], clock)
	_repeat(g)
	shifted.emit(landed, moved_items, columns)
	return true


## A repeating pattern's part (Board.repeat, MOVING LEVELS): every copy of group `g` (-1: every group) whose cell is
## less than the widest step right of the grid is made, as a level brick, and counted.
func _repeat(g: int) -> void:
	var reach := board.cols
	for move in board.moves:
		reach = maxi(reach, board.cols + move.by)
	var end := board.pattern_end()
	for seed in _seeds:
		var brick: Brick = seed[1]
		if g != -1 and brick.group != g:
			continue
		var painted: int = moved[brick.group] if brick.group >= 0 else 0  # seed[0] plus this is its column as painted
		while seed[0].x < reach and (board.length == 0 or seed[0].x + painted < end):
			if not board.bricks.has(seed[0]):  # never into the boss
				var copy := brick.copy()
				var kind: StringName = ahead.get(seed[0] + Vector2i(painted, 0), &"")
				if kind:
					copy.kind = kind
					copy.hp = special_hp(Kinds.of(kind))
					copy.max_hp = copy.hp
				board.bricks[seed[0]] = copy
				level_cells[seed[0]] = brick.group
				_left += 1
			seed[0] += Vector2i(board.repeat, 0)


## The clock the next move of group `g` (Board.moves) is due at, or with -1 the soonest of any group: in the past
## while it waits for a ball, INF once it has stopped, for a group there is not, or on a level that stands still.
func next_shift(g := -1) -> float:
	if g == -1:
		return _shift_at.min() if _shift_at else INF
	return _shift_at[g] if g >= 0 and g < _shift_at.size() else INF


## Spawns `count` Black Holes of `kind` for `seconds` each, `apart` units from every hole there (BLACK HOLES).
func spawn_holes(kind: PlaceableKind, count: int, seconds: float, apart: float) -> void:
	var left := loss_line(board, stats)
	var area := Rect2(left, 0.0, back_wall() - left, board.size().y).grow(-kind.size.x * 0.5)
	for i in count:
		for attempt in SPAWN_TRIES:
			var at := area.position + Vector2(rng.randf(), rng.randf()) * area.size
			if holes.all(func(h: Layout.Item) -> bool: return h.pos.distance_to(at) >= apart):
				var item := Layout.Item.new()
				item.kind = kind
				item.pos = at
				layout.add(item)
				holes.append(item)
				_hole_until[item] = clock + seconds
				break


## Pushes the field back `columns` columns at the end of the step and pauses the advance `pause` s from now (KNOCKBACK).
func knock_back(columns: int, pause: float) -> void:
	_knock += columns
	for g in _shift_at.size():
		_shift_at[g] = maxf(_shift_at[g], clock) + pause


## True if a level brick can be brought back to `cell`: it held one once the round was built (level_cells), it
## is empty now, and no ball, no solid item and no Black Hole overlaps it (touching does not count). An item can be there only on
## a moving level, pushed onto a broken brick's cell.
func restorable(cell: Vector2i) -> bool:
	if board.bricks.has(cell) or not level_cells.has(cell):
		return false
	var rect := board.cell_rect(cell)
	var box := Collide.box(rect)
	return not _ball_over(rect) and not _solids.any(func(s: Collide.Solid) -> bool: return Collide.overlap(s.item.outline(), box)) \
			and not holes.any(func(h: Layout.Item) -> bool: return Collide.overlap(h.outline(), box))


# A placed brick of `kind` as the round builds it.
func _placed(kind: PlaceableKind) -> Brick:
	var brick := Brick.new(kind.hp, kind.id)
	brick.placed = true
	return brick


# True if a ball overlaps `rect` (touching does not count).
func _ball_over(rect: Rect2) -> bool:
	for ball in balls:
		if rect.intersects(Rect2(ball.pos - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size)):
			return true
	return false


## Up to `count` cells a brick can be brought back to (restorable()), nearest `cell` first by the distance
## between cell centres; a tie goes to the lower column, then the lower row. Refresh brings these back.
func broken_near(cell: Vector2i, count: int) -> Array[Vector2i]:
	var centre := board.cell_rect(cell).get_center()
	var away := func(c: Vector2i) -> float: return board.cell_rect(c).get_center().distance_squared_to(centre)
	var cells: Array[Vector2i] = []
	cells.assign(level_cells.keys().filter(restorable))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return away.call(a) < away.call(b) or (away.call(a) == away.call(b) and a < b))
	return cells.slice(0, count)


## Adds a ball at `pos` moving along `dir`, turned to the minimum angles (_legal), and emits ball_added. A wide
## split fans a ball past them.
func add_ball(pos: Vector2, dir: Vector2, boost := 1.0) -> Ball:
	var ball := _spawn(pos, _legal(dir), boost)
	ball_added.emit(ball)
	return ball


## Sets a ball's boost, kept between 1 and stats.boost_cap. The Rear Paddle calls
## set_boost(ball, ball.boost + its amount); the paddle resets it to ball.kept.
func set_boost(ball: Ball, boost: float) -> void:
	ball.boost = clampf(boost, 1.0, maxf(stats.boost_cap, 1.0))


## Adds to a ball's boost for the rest of the round: the same amount goes into ball.kept, so the paddle leaves it
## alone. Every boost but the Rear Paddle's comes through here (Booster, Shockwave, Black Hole). Both are capped,
## so at the cap it is the Rear Paddle's part that is cut.
func add_kept_boost(ball: Ball, add: float) -> void:
	set_boost(ball, ball.boost + add)
	ball.kept = clampf(ball.kept + add, 1.0, maxf(stats.boost_cap, 1.0))


func _spawn(pos: Vector2, dir: Vector2, boost: float) -> Ball:
	var ball := Ball.new()
	ball.id = _next_id
	_next_id += 1
	ball.size = stats.ball_size
	ball.pierce = int(stats.pierce)
	ball.put(pos, dir)
	set_boost(ball, boost)
	balls.append(ball)
	return ball


func _roll_specials() -> void:
	var pool: Array[Vector2i] = []  # bricks by their cell, copies by the cell they are painted at: the same at build
	for cell: Vector2i in board.bricks:
		if board.bricks[cell].plain():
			pool.append(cell)
	if board.length > 0:  # ponytail: an endless pattern (tests' boards only) picks among the bricks it was built with
		var end := board.pattern_end()
		for seed in _seeds:
			var cell: Vector2i = seed[0]
			while cell.x < end:
				if not board.bricks.has(cell):
					pool.append(cell)
				cell.x += board.repeat
	pool.sort()  # so the pick depends on where the bricks are, not on the order the level listed them in
	for kind in Kinds.bricks():
		for i in mini(kind.count(stats), pool.size()):
			make_special(pool.pop_at(rng.randi_range(0, pool.size() - 1)), kind)
	for cell in pool:
		for kind in Kinds.bricks():
			var chance := stats.chance(kind.id)
			if chance > 0.0 and rng.randf() < chance:
				make_special(cell, kind)
				break


## Makes the brick at `cell` a special brick of `kind`, with special_hp(kind). At build (BUILDING 2) a cell with no
## brick yet is a pattern copy, which takes the kind when it is made (`ahead`). Splitter Spread calls it in play on
## a standing brick; the break that set it off already redraws the board, so it emits nothing.
func make_special(cell: Vector2i, kind: BrickKind) -> void:
	var brick := board.brick(cell)
	if brick:
		brick.kind = kind.id
		brick.hp = special_hp(kind)
		brick.max_hp = brick.hp
	else:
		ahead[cell] = kind.id


## The HP a brick has once it becomes `kind`: kind.hp plus Balance.health (Splitter Health).
func special_hp(kind: BrickKind) -> int:
	return kind.hp + stats.health(kind.id)


## Moves one ball for `time` seconds, resolving every contact on the way.
func _move(ball: Ball, time: float) -> void:
	if ball.pos != ball.from + ball.dir * ball.gone:  # someone set pos or dir by hand
		ball.put(ball.pos, ball.dir)
	var still := 0  # contacts in a row that did not move the ball
	var last := Vector2.ZERO  # the normal of the contact before
	for i in MAX_CONTACTS:
		_into = _end_clock - clock - time
		var speed := speed_of(ball)
		var reach := speed * time
		var hit := Collide.sweep(self, ball, reach)
		# BLACK HOLES: the next turn point in a hole's reach, the point the ball leaves the reach of the hole that sent
		# it out, or the point it is caught at, whichever comes first.
		var cut := INF
		var into: Layout.Item = null
		var leaves := false
		if not holes.is_empty() and not (ball is Shot):
			var far := stats.black_hole_reach
			if ball.out_of and ball.pos.distance_to(ball.out_of.pos) >= far:
				ball.out_of = null  # out of its reach (a bounce can leave the ball there)
			for item in holes:
				var t := (item.pos - ball.from).dot(ball.dir)  # where the line passes closest to the hole
				var h2 := far * far - (item.pos - ball.from).length_squared() + t * t
				if h2 <= 0.0:
					continue
				var h := sqrt(h2)  # the line is in reach from t - h to t + h
				if item == ball.out_of:
					if t + h - ball.gone < cut:
						cut = maxf(t + h - ball.gone, 0.0)
						leaves = true
					continue
				var at := maxf(floorf(ball.gone / PULL_STEP) + 1.0, ceilf((t - h) / PULL_STEP)) * PULL_STEP
				if at < t + h and at - ball.gone < cut:
					cut = at - ball.gone
					leaves = false
			for item in holes:
				if ball.pos.distance_to(item.pos) > reach + item.size().length():
					continue
				var half := item.size() * 0.5
				var e := Collide._slab(item.pos.x - half.x, item.pos.y - half.y, item.pos.x + half.x, item.pos.y + half.y,
						ball.from, ball.dir, ball.gone) - ball.gone
				if e <= cut and e != INF:  # caught before a turn point at the same spot
					cut = e
					into = item
		# The open side: the ball is lost once all of it is past the line.
		if ball.dir.x < 0.0:
			var out := (-board.lane() - ball.size * 0.5 - ball.from.x) / ball.dir.x - ball.gone
			if out <= reach and (hit == null or out < hit.travel) and out <= cut:
				ball.gone += maxf(out, 0.0)
				ball.pos = ball.from + ball.dir * ball.gone
				if ball is Shot:
					_end_shot(ball, true)
					return
				balls.erase(ball)
				ball_lost.emit(ball)
				return
		var was := ball.pos
		if cut <= reach and (hit == null or cut < hit.travel):
			ball.gone += cut
			ball.pos = ball.from + ball.dir * ball.gone
			time = maxf(time - cut / speed, 0.0)
			_cross(ball, was)
			if into:
				_capture(ball, into, time)
				return
			if leaves:
				ball.out_of = null
				continue
			_pull(ball)
			continue
		if hit == null:
			ball.gone += reach
			ball.pos = ball.from + ball.dir * ball.gone
			_cross(ball, was)
			return
		time = maxf(time - hit.travel / speed, 0.0)
		_into = _end_clock - clock - time
		ball.pos = hit.point
		_cross(ball, was)
		if _pass(ball, hit):
			continue
		if _pierce(ball, hit):
			if ball is Shot and ball.pierce <= 0:  # spent, on this brick or by it (a brick it could not pierce)
				_end_shot(ball, false)
				return
			continue
		if ball is Shot and hit.surface == Hit.Surface.WALL and hit.normal == Vector2.LEFT:  # the back wall
			_end_shot(ball, false)
			return
		if hit.surface == Hit.Surface.PADDLE and catching and stats.catch >= 1.0:
			_catch(ball)
			return
		_bounce(ball, hit)
		# Wedged: the ball is where two surfaces close to a gap narrower than itself, and each sends it back into
		# the other (the paddle does not mirror, so its bounces can shrink toward that point for ever), or in a
		# slot between two facing surfaces barely wider than itself. It leaves along the line between the two,
		# turned to a legal angle if that still leaves both.
		still = still + 1 if hit.travel < WEDGE_TRAVEL else 0
		var between := hit.normal + last
		if between.is_zero_approx():  # facing surfaces: along the slot, the way the ball goes
			between = ball.dir.slide(hit.normal)
		if still >= WEDGED and not between.is_zero_approx():
			between = between.normalized()
			var nudged := _legal(between)
			ball.put(ball.pos, nudged if nudged.dot(hit.normal) > 0.0 and nudged.dot(last) > 0.0 else between)
			still = 0
		last = hit.normal


## Emits valve_passed for every Valve whose long centre line the ball crossed going from `was` to ball.pos (VALVES).
func _cross(ball: Ball, was: Vector2) -> void:
	for item in _valves:
		var half := Vector2(0.0, item.size().y * 0.5).rotated(deg_to_rad(item.kind.turn + item.rot))
		if Geometry2D.segment_intersects_segment(was, ball.pos, item.pos - half, item.pos + half) != null:
			valve_passed.emit(item, ball)


func _bounce(ball: Ball, hit: Hit) -> void:
	var was := _turn(ball, hit)
	if ball is Shot:  # SHOTS: a wall or a placed item, with no hit and no ball_bounced
		if hit.surface == Hit.Surface.ITEM:
			hit.item.kind.on_shot_hit(self, ball, hit)
		return
	match hit.surface:
		Hit.Surface.BRICK:
			_strike(ball, hit.cell, was)
		Hit.Surface.ITEM:
			hit.item.kind.on_ball_hit(self, ball, hit)
			ball_bounced.emit(ball, hit)
		_:
			if hit.surface == Hit.Surface.WALL and hit.normal == Vector2.LEFT and on_rear_paddle(ball.pos.y):
				set_boost(ball, ball.boost + stats.rear_paddle)
			ball_bounced.emit(ball, hit)


## Goes through the brick `hit` met if it is a gate brick (GATE BRICKS). Returns false, changing nothing, if not.
func _pass(ball: Ball, hit: Hit) -> bool:
	var kind := _gate_brick(hit)
	if kind == null:
		return false
	_go_in(ball, hit)
	var blasts: bool = ball is Shot and ball.charged  # charged by an earlier gate: this one blasts too (SHOTS)
	if ball is Shot:
		kind.on_shot_hit(self, ball, hit)
	else:
		kind.on_ball_hit(self, ball, hit)
	_strike(ball, hit.cell, ball.dir)
	if blasts:
		_shot_blast(hit.point, ball.dir)
	return true


# Takes the ball (or the Guide's ghost) into the gate brick `hit` met, on along its line (GATE BRICKS).
func _go_in(ball: Ball, hit: Hit) -> void:
	ball.gone += hit.travel
	ball.pos = ball.from + ball.dir * ball.gone
	ball.through.append(hit.cell)


# The kind of the gate brick `hit` met (GATE BRICKS), or null if it met something else.
func _gate_brick(hit: Hit) -> BrickKind:
	var brick := board.brick(hit.cell) if hit and hit.surface == Hit.Surface.BRICK else null
	return Kinds.of(brick.kind) as BrickKind if brick and Kinds.gate(brick.kind) else null


# `hits` hits of the ball's on the brick at `cell`, coming along `dir`; a charged ball's ability then goes off
# there if it is a level brick (ABILITIES). The charge is read before the hits land.
func _strike(ball: Ball, cell: Vector2i, dir: Vector2, hits := 1) -> void:
	var charged := ball.charge != &"" and not board.brick(cell).placed
	for i in hits:
		hit_brick(cell, Cause.BALL, dir, ball)
	if charged:
		_fire(ball, cell, dir)


## Goes through the brick `hit` met if the ball's pierce covers it (PIERCE). Returns false, changing nothing, if not.
## A shot (SHOTS) takes any level brick: one its pierce does not cover takes the pierce left as hits and keeps the
## shot on its face, with no `pierced`. A charged shot's blast follows the hits.
func _pierce(ball: Ball, hit: Hit) -> bool:
	var brick := board.brick(hit.cell) if hit.surface == Hit.Surface.BRICK else null
	if brick == null or brick.placed or (brick.hp > ball.pierce and not (ball is Shot)):
		return false
	var hits := mini(brick.hp, ball.pierce)
	ball.pierce -= hits
	if hits == brick.hp:
		ball.gone += hit.travel  # on along the same line, so the step size still does not matter (TICK RATE)
		ball.pos = ball.from + ball.dir * ball.gone
		pierced.emit(ball, hit.cell)
	_strike(ball, hit.cell, ball.dir, hits)
	if ball is Shot and ball.charged:
		_shot_blast(hit.point, ball.dir)
	return true


## Fires a Cannon (SHOTS): a shot from just inside the firing end of `item`, along it. One a Cannon Brick set up
## loses a hit, and is gone with its last. Kinds call this.
# ponytail: at most MAX_SHOTS in flight, so a crowd of balls on a Cannon cannot make shots without end; a shot past
# it is not made (the Cannon still loses its hit). Raise it if a round ever needs more.
func fire_cannon(item: Layout.Item) -> void:
	if cannon_hp.has(item):
		cannon_hp[item] -= 1
		if cannon_hp[item] <= 0:
			cannon_hp.erase(item)
			layout.items.erase(item)
			_collect()
	if shots.size() >= MAX_SHOTS:
		return
	var dir := Vector2.RIGHT.rotated(deg_to_rad(item.kind.turn + item.rot))
	var shot := Shot.new()
	shot.id = _next_id
	_next_id += 1
	shot.size = stats.shot_size
	shot.pierce = int(stats.shot_pierce)
	shot.put(item.pos + dir * (item.kind.size.x - stats.shot_size) * 0.5, dir)
	shots.append(shot)
	fired.emit(item, shot)


## True if the Valve `item` lets something moving along `dir` through: it goes the Valve's way (VALVES).
func lets(item: Layout.Item, dir: Vector2) -> bool:
	return dir.dot(Vector2.RIGHT.rotated(deg_to_rad(item.kind.turn + item.rot))) > 0.0


## The clock to the point of the step being run (TICK RATE): `clock` between steps.
func now() -> float:
	return clock + _into


## A ball or shot bounced off the Valve `item` (the kind's hooks, which give a ball its kick first) (VALVES).
func bounce_valve(item: Layout.Item, ball: Ball, hit: Hit) -> void:
	valve_bounced.emit(item, ball, hit)


## Puts up a Valve of `kind` on the loss line for stats.valve_duration s, or adds that to the one standing (VALVES).
## The Valve power calls this.
func raise_valve(kind: PlaceableKind) -> void:
	if valve:
		valve_until += stats.valve_duration
		return
	valve = Layout.Item.new()
	valve.kind = kind
	valve.grow = board.size().y - kind.size.y
	valve.pos = Vector2(loss_line(board, stats) - kind.size.x * 0.5, board.size().y * 0.5)
	valve_until = clock + stats.valve_duration
	layout.add(valve)
	_collect()


func _end_shot(shot: Shot, out: bool) -> void:
	shots.erase(shot)
	shot_ended.emit(shot, out)


# Booster Shot's blast at `point` (SHOTS): one hit on each level brick in a SHOT_BLAST square centred there.
func _shot_blast(point: Vector2, dir: Vector2) -> void:
	var cells := board.bricks_in(Rect2(point - Vector2.ONE * SHOT_BLAST * 0.5, Vector2.ONE * SHOT_BLAST))
	cells.assign(cells.filter(func(c: Vector2i) -> bool: return not board.brick(c).placed))
	shot_blasted.emit(point, cells)
	for c in cells:
		hit_brick(c, Cause.BLAST, dir)


## The paddle catches a ball that touched it (CATCH).
func _catch(ball: Ball) -> void:
	balls.erase(ball)
	set_boost(ball, ball.kept)
	ball.pierce = int(stats.pierce)
	caught_balls.append(ball)
	ball_caught.emit(ball)


# A turn point (BLACK HOLES): the ball turns toward each Black Hole in reach, in `holes` order, and starts its line
# again here, turned or not, so the next turn point is PULL_STEP on whatever the step size.
func _pull(ball: Ball) -> void:
	var dir := ball.dir
	for item in holes:
		var to := item.pos - ball.pos
		var r := to.length()
		if item == ball.out_of or r >= stats.black_hole_reach or r == 0.0:
			continue
		var most := stats.black_hole_pull * (1.0 - r / stats.black_hole_reach) * PULL_STEP
		dir = dir.rotated(clampf(dir.angle_to(to), -most, most))
	ball.put(ball.pos, dir.normalized())


# A Black Hole caught a ball `time` s before the end of the step (BLACK HOLES).
func _capture(ball: Ball, item: Layout.Item, time: float) -> void:
	balls.erase(ball)
	var hold := Hold.new()
	hold.ball = ball
	hold.entry = item
	hold.dir = ball.dir
	hold.until = _end_clock - time + stats.black_hole_hold
	var others := holes.filter(func(h: Layout.Item) -> bool: return h != item)
	var wormhole := int(stats.wormhole)
	hold.exits.append(item if wormhole < 1 or others.is_empty() else others[rng.randi_range(0, others.size() - 1)])
	for k in 0 if ball.copy else wormhole - 1:
		hold.exits.append(holes[rng.randi_range(0, holes.size() - 1)])
	ball.put(item.pos, ball.dir)
	ball.out_of = null
	holds.append(hold)
	hole_captured.emit(item, ball)


# A held ball's time has come (BLACK HOLES): it and any Wormhole copies leave their exits and move for the rest of
# the step.
func _let_go(hold: Hold) -> void:
	holds.erase(hold)
	var ball := hold.ball
	var dir := _legal(hold.dir)
	add_kept_boost(ball, stats.black_hole_boost)
	ball.put(hold.exits[0].pos, dir)
	ball.out_of = hold.exits[0]
	balls.append(ball)
	hole_launched.emit(ball, hold.entry, hold.exits[0], false)
	var gone: Array[Ball] = [ball]
	for exit in hold.exits.slice(1):
		var copy := _spawn(exit.pos, dir, ball.boost)
		copy.kept = ball.kept
		copy.copy = true
		copy.out_of = exit
		hole_launched.emit(copy, hold.entry, exit, true)
		gone.append(copy)
	for b in gone:
		if balls.has(b):  # not already lost or caught again by an earlier one's move
			_move(b, maxf(_end_clock - hold.until, 0.0))


## Spends a charged ball's charge: its ability goes off at `cell` (ABILITIES).
func _fire(ball: Ball, cell: Vector2i, dir: Vector2) -> void:
	var kind := Kinds.of(ball.charge) as AbilityKind
	ball.charge = &""
	if kind:
		kind.fire(self, cell, dir, ball)


## A bounce's new direction (ONE BOUNCE), put on the ball; the paddle also resets its boost and
## fills its pierce again. Returns the direction it had. The Guide turns its ghost ball with this too.
func _turn(ball: Ball, hit: Hit) -> Vector2:
	var was := ball.dir
	var n := hit.normal
	if hit.surface == Hit.Surface.PADDLE:
		var where := clampf((ball.pos.y - paddle.y) / (paddle.length * 0.5), -1.0, 1.0)
		ball.put(ball.pos, _legal(Vector2.RIGHT.rotated(deg_to_rad(where * stats.paddle_max_angle)), Vector2.RIGHT))
		set_boost(ball, ball.kept)
		ball.pierce = int(stats.pierce)
	elif was.dot(n) < 0.0:
		# Along an axis the mirror is an exact change of sign; off a turned face it is rounded, so it is made a
		# unit vector again or the speed would creep.
		var mirror := was.bounce(n) if n.x == 0.0 or n.y == 0.0 else was.bounce(n).normalized()
		var out := _legal(mirror, n)
		# Turned straight back the way it came (see ONE BOUNCE): every second time, to the other side instead.
		# The turn was across the axis the direction is nearer to, so that is the part that changes sign.
		if out != mirror and out.is_equal_approx(-was):
			if ball.back:
				out *= Vector2(-1.0, 1.0) if absf(out.y) > absf(out.x) else Vector2(1.0, -1.0)
			ball.back = not ball.back
		ball.put(ball.pos, out)
	else:
		ball.put(ball.pos, was)
	return was


## The minimum angles (docs/design/physics.md): `dir`, turned if it has to be so that it is at least
## stats.min_angle_horizontal from level and stats.min_angle_vertical from upright. A direction that is already
## fine comes back untouched, so a bounce off a wall or a brick is an exact mirror.
## `n` is the normal of the surface the ball is leaving, or ZERO for a throw. The turn goes to the side that
## normal points to. That is always away from the surface, and it never turns a ball back into a narrowing gap
## it was on its way out of, which turning to the nearest side can do for ever. What it can do is turn a ball
## straight back the way it came; _bounce sees to that.
func _legal(dir: Vector2, n := Vector2.ZERO) -> Vector2:
	var angle := atan2(absf(dir.y), absf(dir.x))  # from level: 0 to a quarter turn
	var low := deg_to_rad(stats.min_angle_horizontal)
	var high := PI * 0.5 - deg_to_rad(stats.min_angle_vertical)
	if angle >= low and angle <= high:
		return dir
	var side := dir.sign()
	if angle > high and n.x != 0.0:
		side.x = signf(n.x)
	if angle < low and n.y != 0.0:
		side.y = signf(n.y)
	# Dead level or dead upright, off a surface that does not say: toward the board, and down.
	if side.x == 0.0:
		side.x = 1.0
	if side.y == 0.0:
		side.y = 1.0
	angle = clampf(angle, low, high)
	return Vector2(cos(angle), sin(angle)) * side


func _end(why: End) -> void:
	over = true
	reason = why
	tally.score = Coins.points(tally, stats)
	tally.cleared = why == End.CLEARED
	ended.emit(why)
