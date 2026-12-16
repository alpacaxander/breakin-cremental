class_name Round
extends RefCounted
## One attempt at a level: the board, the balls, the paddle, the combo, the advance and the tally.
## It has no nodes, draws nothing and plays nothing. Screens read its state every frame and connect to its
## signals; effects and sound are built from those two things alone.
##
## The names, types, units, signal payloads and the order of events below are the contract the screens, the
## effects, the sound and the bot are written against.
##
## INPUTS. A round is built from three things and reads nothing else, so the same three inputs and the same
## paddle targets always give the same round:
##   board   the level's bricks (Levels.read(n).board). The round copies it; the caller's board is not changed.
##   stats   a Balance snapshot (Progress.snapshot()). Every number the rules use comes from it.
##   seed    for the round's own random numbers. The level screen picks a new one for every attempt.
##
## BUILDING, in this order:
##   1. The board is copied and grows int(stats.arena_rows) rows (Board.grow, Arena Size), its level bricks take their
##      column's HP (BRICK HP) and roll to be explosive (PROCS AND CHAINS) or a splitter (SPLITTERS), the Vaults come
##      in (VAULTS), and phase 2 brings in the boss (THE BOSS).
##   2. The paddle is centred (paddle.y = board.size().y / 2). One ball is at rest: its centre is at
##      x = paddle.x + stats.launch_gap + stats.ball_size / 2, y = paddle.y, its dir is LEFT, its boost is 1.
##      Every layer of the Shield is up (THE SHIELD).
## Nothing moves until step() is called. The first step sends the ball straight left into the paddle.
##
## ONE STEP, in this order:
##   1. The paddle moves toward paddle_target at stats.paddle_speed.
##   2. Each shard of Frag in flight moves (_fly; PROCS AND CHAINS): one thrown during this step starts on the next.
##      Each ball, in `balls` order, moves speed_of(ball) * delta along its dir, stepping down at the Return Lane's
##      edge (speed_of). Movement is swept, so nothing is passed through. Every contact is resolved where it happens
##      and its signals are emitted then. A ball made during this step starts moving on the next one. The `waiting` ball rides the paddle instead.
##      Then, while the opening volley has balls to come (launch), its countdown runs and a ball
##      that is due is made at the launch point and ball_added is emitted.
##   3. The combo's window counts down. If it runs out the combo resets and combo_changed(0, 1) is emitted.
##      Less than TIME_SLOP left has run out (TIME_SLOP).
##   4. `clock` goes up by delta, the Shield's layer growing back grows by it (THE SHIELD), and the paddle grows back
##      (THE PADDLE'S HP). Then every proc of a chain due by now goes off (PROCS AND CHAINS). Then a knockback due is done (KNOCKBACK). Then, on a moving level, the level moves if its time has come (see
##      MOVING LEVELS). Then the boss throws if its time has come (THE BOSS).
##   5. If the level moved in 4, the level bricks now past the loss line break and the paddle shrinks (THE LOSS LINE).
##   6. The round ends if the boss died or every level brick is broken (CLEARED), else if the boss crossed the line in 4 (LINE), else if no ball is left and no ball
##      of the opening volley is still to come and no chain is still to land or shard in flight (BALL_LOST). It is cleared only if it ended CLEARED. The
##      tally notes the score and whether it cleared, then `ended` is emitted, once; after it step() does nothing. A board with no level bricks ends on its first step.
##
## MOVING LEVELS. A board with `moves` moves in groups: each LevelMove's bricks (Brick.group is its index) step
## `by` columns toward the paddle (cell + by x LEFT) at `first` s of `clock` and every `every` s after, keeping
## their hp; bricks waiting right of the grid come into view that way. Then `shifted` is emitted.
## While a ball overlaps the way of anything that would move or a brick of the group would land on another group's
## level brick, the group waits for the next step, and its step after keeps its time. Once it has waited ADVANCE_WAIT s, balls no longer hold it: it
## goes, carrying the balls in its way its step, as a move back does (KNOCKBACK). Once a brick
## of the group would leave the grid on the paddle side, that group stops. Groups move in
## Board.moves order when due in the same step.
## With Board.repeat, the pattern goes on: the level bricks in the last `repeat` columns of the board as
## given are copied every `repeat` columns further right, each in its brick's
## group, so a group always has bricks waiting at least its widest step off screen (they are made at build and
## after each of its steps, and counted). With Board.length, no copy is made at or past that column as painted (its
## cell plus the columns its group has moved), so the pattern ends and the board can be wiped; with 0 it goes on for
## ever. A copy is a level brick like any.
## The rules move it at once; only the picture slides (LevelArena). next_shift() says when the next move is due.
##
## THE LOSS LINE. A vertical line on the first column boundary at least LOSS_LINE units right of the paddle's face,
## and never on or left of the grid's edge, where no brick goes (loss_line()), so a level, moving whole columns,
## brings a brick's paddle-side face onto it: that brick touches the line and the round goes on. A brick whose face is
## left of it has crossed it, and a level only gets there by
## moving (ONE STEP, 5). A step that carries level bricks across breaks them (_cross): they pay nothing, count as no
## break and set nothing off, and the paddle loses CROSS_TAKE of its full length once, however many crossed; then
## `crossed` is emitted. The field goes on. A step that carries the boss across ends the round (LINE). line_gap()
## says how far the nearest brick, the boss included, is from it.
##
## THE PADDLE'S HP. paddle.length is its HP: stats.paddle_size at the start, and the most it has. A crossing takes
## CROSS_TAKE of stats.paddle_size off it, to PADDLE_FLOOR at least. While it is short, paddle_rest counts the
## seconds of play since the last crossing, and from stats.paddle_regen_delay on it grows back stats.paddle_regen
## of stats.paddle_size a second, to its full length.
##
## KNOCKBACK (Shove). A level brick that is neither explosive nor a splitter rolls stats.shove as it is made (_make;
## one rng draw, none for a chance of 0) to be a shove brick, a thrown one too. A shove brick's break, whatever broke
## it (ONE BRICK HIT), pushes the field back a column at the end of the step, before the moves
## (ONE STEP, 4): each group makes a move of -columns, as MOVING LEVELS has it, the boss with group 0, so `moved` drops
## by as many and the pattern's copies keep their places. A move back carries a ball in its way the same distance,
## stopping short of the back wall, where a move forward waits for it. The beat keeps its time.
## Shoves in the same step add up. `shifted` is emitted with -columns.
##
## BRICK HP. Each level brick's HP is its painted HP times its column's (as painted), for a pattern from the
## leftmost level brick's column to the last before Board.pattern_end() (on a board with no length, the rightmost
## brick's): Board.front_hp at the first, Board.back_hp at the last and past it, the same factor each column between,
## rounded to a whole number (docs/design/bricks.md, "Brick HP"). The pattern's copies take their own column's. A
## board with front_hp and back_hp 1 keeps its painted HP.
##
## THE SHIELD (docs/design/physics.md). shield_layers() layers, all up as the round starts; `shield` counts those
## up. They stand behind the paddle: layer i (0 the backmost) is a strip SHIELD_STRIP wide whose
## paddle-side face is shield_face(i), and the frontmost one up is the face. A ball moving left that reaches the
## face bounces off it as off a wall (Hit.Surface.SHIELD), and the face layer breaks: `shield` drops by 1 before
## ball_bounced. A ball moving right, or one already past the face, goes on. While fewer than all are up, the next
## one grows back: shield_charge counts the seconds of play it has grown, and at stats.shield_recharge it is up,
## shield_charge goes back to 0 and shield_grew is emitted. A break does not set back the one growing.
## The paddle only meets balls not moving right, so a ball the Shield sent back passes through it from behind.
##
## THE BOSS. A board with boss_hp > 0 has a boss: one level Brick with that hp, `boss`, put in
## Board.boss_size() cells as it is built, from column Board.length (phase 1's end) across every brick row; every one
## of its cells holds the same Brick. It moves with group 0 and can be hit wherever a ball reaches it. Each kind of
## damage hurts it as it hurts a brick, once per hit, however many of its cells a blast covers. The pattern stops Board.MOAT columns short of it (Board.pattern_end), so nothing stands
## beside or behind it. The back wall (back_wall) stays at the grid's edge until the boss's back face is nearer, then
## rides on it, the knockback included; an advance that would move the wall over a ball waits for it, as for a
## brick.
## When it breaks, all its cells go, its HP pays nothing, it pays Board.boss_pay as a lump sum
## (tally.boss), and the round ends CLEARED at the end of the step.
## While it lives it throws bricks (_throw_bricks), on a board with Board.repeat: at THROW_EVERY s of `clock` and every
## THROW_EVERY s after, THROW_FAST s once it is below THROW_RAGE of its HP, last in ONE STEP's 4. A throw is the next
## THROW_COLUMNS columns of the pattern that hold bricks, carried on from the moat and wrapping round the pattern's
## `repeat` columns, landed side by side in the columns just in front of the moat, which stays clear. A thrown brick
## is a level brick in the boss's group with the pattern's back HP (BRICK HP) and its roll to be explosive, but its HP
## pays nothing (Brick.thrown), so stalling the boss to farm them earns no coins. None lands off the grid, on a brick,
## on a ball or nearer the loss line than THROW_CLEAR columns, so a throw never crosses it. `thrown` is emitted with
## where they landed, if any did.
##
## SPLITTERS (docs/design/bricks.md, "Splitters"). A level brick that did not roll explosive rolls stats.splitter_chance
## (one rng draw, none for a chance of 0) as it is made (_make): a splitter has int(stats.splitter_hits) HP, each hit
## takes 1 whatever its damage, and each HP taken pays its column's HP over its hits (Brick.worth). After a ball's hit
## on one, and the procs that hit rolls, the ball splits (_split), while fewer than MAX_BALLS are in play: a new ball at
## its boost, with no static and no Frag charges, goes on the way the ball came in, out of the cell's far side, or
## from beside the ball if there is no room there. A proc's hit that breaks one, and
## leaves nothing, lets a new ball out of its cell's centre along the hit; one that only dents it splits nothing.
## With stats.splitter_split a splitter is made as a Fracture brick is (FRACTURE), with one break whatever
## stats.fault_lines: once its hits are gone it breaks into two small splitters, its halves, each with half its hits
## (a hit still takes at most 1, so a half of a 1-hit splitter takes 1 hit and pays half a hit's worth). A small one
## splits a ball as any splitter does, and leaves nothing when it breaks.
##
## FRACTURE (docs/design/bricks.md, "Fracture bricks"). A level brick that is none of the other kinds rolls
## stats.fracture (one rng draw, none for a chance of 0) as it is made (_make), last: a Fracture brick has its
## column's HP as a plain one does, held by one piece (Brick.pieces, its place Brick.span) of the whole cell, with
## Brick.fracture breaks left, 1, or 2 with stats.fault_lines. Once a piece's HP is gone it breaks (_fracture) into
## its top and bottom halves, each a piece with half its HP, full, if it has a break left, and else leaves the cell.
## Each HP taken off a piece pays as off any brick, so each break pays the brick's HP again. The cell keeps one Brick,
## whose hp is its pieces' added up; a piece's break is a brick_hit, and only the last one's is a brick_broken, so it
## counts as one break and sets off its burn's spread only then. A ball's hit takes the piece it struck, a proc's the
## top one (_piece): a blast, an arc and a burn tick hit the cell once, as any brick. Board.brick_rects is what
## stands: the sweep and bricks_in go by its pieces.
##
## VAULTS (docs/design/bricks.md, "Vaults"). With stats.vault, as the round is built, each column of the pattern
## (BRICK HP's, front to last) rolls it (one rng draw a column), and one that comes up tries a Vault there (_vault):
## its core in the next column at a random quarter of a brick row (one draw), the 8 squares round it, and 0 to
## VAULT_MORE more touching those (one draw, then one a square), each a 1 HP square of a quarter of a brick cell
## (Board.part), on cells the pattern and the other Vaults leave empty, so it never takes a level brick's place. If the
## 3 x 3 does not fit there is no Vault; a square more that does not fit is left out. Its squares are pieces of the
## cells they fall in (Brick.pieces, as FRACTURE's, with no breaks), one level Brick a cell, in group 0 on a moving
## level: the sweep goes by them, a ball's hit takes the square it struck and a proc's the cell's core first (its
## first piece), so a blast, an arc, a shard or a burn reaches the core through the ring. The ring's squares are
## level bricks of 1 HP. The core (Brick.core) pays 1 gold (tally.gold) as it breaks, whatever broke it; its hits
## score nothing and leave the combo alone: it neither grows nor restarts, and no combo_changed.
##
## ONE BRICK HIT (hit_brick), in this order:
##   The brick loses the hit's damage, at most the HP it has left: that is the HP taken. A splitter loses 1 (SPLITTERS);
##   a broken Fracture brick's or Splitter Split splitter's piece loses it, and may break (FRACTURE).
##   A Vault's core skips the next two steps, and pays its gold if it broke (VAULTS).
##   If combos are on (stats.combo_rank >= 1), the combo grows and combo_changed is emitted. Every point in the combo is paid at the multiplier it has now reached, so a hit
##   that raises it pays the rise on the earlier ones too (Coins.total).
##   Every point of HP taken off a level brick scores Brick.worth points, 1 but on a splitter (Tally, into the running
##   combo's worth too); the boss's scores none, nor a thrown brick's (THE BOSS). If it has HP left, `coins` is updated.
##   Then brick_hit is emitted.
##   If not: it is erased from the board. The tally and `coins` are
##   updated. A shove brick pushes the field back (KNOCKBACK).
##   brick_broken is emitted.
##   Hits a blast gives go through hit_brick too.
##
## A BALL'S HIT deals ball_damage(), which reads the combo as it stands before the hit. With stats.crit_chance > 0
## it rolls a crit (rng): a crit deals stats.crit_damage times that, and `crit` is emitted just before its hit_brick.
## After its hit_brick, an explosive brick it broke blasts and it rolls the other procs (PROCS AND CHAINS).
##
## PROCS AND CHAINS (docs/design/bricks.md, "Procs" and "Chains"). Each proc deals its share of the damage of the
## ball's hit that started its chain (the base), its crit included: no decay.
##   Explosion        Each level brick rolls stats.explosion_chance over its size squared (one rng draw a
##                    brick, none for a chance of 0, never the boss): the painted ones as the round is built, each
##                    copy of a repeating pattern as it is made (_make), so the share of the field that is explosive
##                    is the same at every size. One that comes up holds an explosive brick (_cut): a square of
##                    explosive_size() grid squares a side (1, 2 or 4: Cluster, Payload), the brick its back
##                    column, at a random height in its brick row (one draw), cut out of it and of the plain level
##                    bricks of its group beside it toward the paddle, which keep what is left as shorter pieces
##                    (Brick.pieces, as FRACTURE's, with no breaks). Where those are not all plain bricks it is the
##                    biggest size that fits. It is one Brick (Brick.size), a piece of every cell it covers and
##                    their first, so a proc's hit on one takes it first, as a Vault's core; its HP is theirs by
##                    area, a quarter of a brick's a square. An explosive brick that breaks, whatever broke it, goes
##                    off (_detonate) at its centre for base * stats.explosion_damage: at once if a ball's hit broke
##                    it, CHAIN_DELAY s later if a proc's did (_hit). Going off is a blast (explode) reaching
##                    reach_of(stats.explosion_reach, size) and then, past 1 x 1, FRAGMENTS fragments of half its
##                    size (`fragments`), FRAGMENTS_APART degrees apart from a random turn (one draw), each turned
##                    up to FRAGMENT_TURN more and landing FRAGMENT_GO times half its thrower's size out (one draw
##                    each), on the grid. Each flies FRAGMENT_FLY s through everything and goes off where it lands
##                    as an explosive brick of its size does, its own fragments and all. A blast's hit that breaks
##                    an explosive brick sets it off for the same damage.
## A ball's hit then rolls the other procs (_roll), in this order, one rng draw each, and none for a chance of 0:
##   Chain Lightning  with Chain Lightning owned (lightning_chance > 0), lightning_chance plus the ball's static
##                    charge (Ball.static_charge: it grows stats.static_growth a second in _move, up to
##                    stats.static_cap, and a paddle bounce puts it back to 0): an arc of int(stats.arc_jumps)
##                    jumps (_arc), the first CHAIN_DELAY s after the hit and each next one CHAIN_DELAY s after the
##                    last. A jump goes from the brick the arc
##                    struck last (at first the brick hit) to a random brick on the grid ARC_REACH from it, centre to
##                    centre, that the arc has not struck, and gives it a proc hit of base * stats.lightning_damage
##                    with Cause.ARC; with none in reach the arc ends. `arced` comes first.
##   Frag             no draw: a ball with Frag charges left (Ball.frag_charges: the paddle's face and launch() load
##                    int(stats.frag_charges), a load filling it up) spends one on the hit, break or not, and
##                    CHAIN_DELAY s later int(stats.frag_shards) shards (_frag) leave the brick cell's centre,
##                    SHARD_FAN degrees apart about the way the hit was going, each turned up to SHARD_TURN at random
##                    (one rng draw a shard), into `shards`. A shard is a point that flies SHARD_SPEED for up to
##                    SHARD_REACH units (_fly), off the top and bottom walls and through balls and the paddle, and is
##                    gone at the back wall or the open side; the first brick it meets other than the one that threw
##                    it takes a proc hit of base * stats.frag_damage with Cause.SHARD along its way, then
##                    `shard_hit`.
##   Burn             no draw: with Burn owned (stats.burn > 0) and the combo's multiplier at stats.burn_threshold or
##                    more after the hit, the brick hit, if it held and is not burning, catches (_ignite; `caught`):
##                    Brick.burn holds the base, and BURN_TICKS ticks follow, BURN_GAP s apart, the first BURN_GAP s
##                    after it catches. Each is a proc hit of base * stats.burn_damage * BURN_SHARE with Cause.BURN
##                    (_tick); after the last the brick stops burning and can catch again. A burning brick that
##                    breaks, whatever broke it, spreads (_spread; `spread`): each brick in view sharing an edge
##                    with its cell catches CHAIN_DELAY s later, whatever the combo, burning for the same base.
## A proc's hit is a hit_brick like any (it pays and grows the combo), with its proc's Cause. It rolls nothing; it
## only sets off an explosive brick it breaks and spreads a burning one's fire. What a proc's hit sets off is due
## CHAIN_DELAY s of `clock` later and goes off at the end of the first step whose clock reaches it (ONE STEP, 4), so
## it is the same every run. A chain still to land, a burn's ticks and a fragment in flight included, keeps the round
## from ending BALL_LOST.
##
## ONE BOUNCE. The ball is put exactly on the surface and given its new direction:
##   wall, brick   mirrored in the surface (Hit.normal)
##   shield        as a wall, and the face layer breaks (THE SHIELD)
##   paddle        RIGHT turned by stats.paddle_max_angle times where it landed, from -1 at the top end to
##                 1 at the bottom end. The angle it came in at does not matter. Its static charge goes back to 0
##                 and it is loaded with Frag charges; its boost stays, for as long as the ball lasts.
##   the boss      as a brick, and the ball's boost rises by stats.boss_boost, to stats.boost_cap (Boss Rush).
## Then the minimum angles apply (see _legal): a direction closer than stats.min_angle_horizontal to level or
## than stats.min_angle_vertical to upright is turned to that angle, on the side the surface faces. So the dead
## centre of the paddle sends the ball back min_angle_horizontal below level, not along the line it came on.
## Turned like that, a ball can leave straight back along the line it came on. Once is harmless. Twice, with
## whatever it touched in between, can be a ball passed back and forth for ever. So every second time a ball is turned straight back (Ball.back) it gets the same angle on
## the other side of the axis instead. That still leaves the surface.
## # ponytail: only straight back is caught, not a loop through three surfaces. Catch repeats in general (the same
## # contacts again with no brick between) if players meet one.
## A bounce never changes the speed.
## One exception to the angles: a ball wedged (WEDGED contacts in a row, each under WEDGE_TRAVEL from the one
## before) leaves along the line between the two surfaces it is caught by. If no legal angle fits in that gap it
## keeps the line's angle until its next bounce. Two ways to get there:
##   - where two surfaces close to a gap narrower than itself. On a board under 12 rows the paddle's face is less
##     than a ball away from the grid, and the paddle, which does not mirror, can send a ball back into the gap
##     between itself and a brick every time.
##   - in a slot between two facing surfaces barely wider than itself, where it zigzags a hair at a time. The
##     paddle's end makes one with a wall: it can stop anywhere, so a ball can be caught beside it with a
##     hundredth of a unit to spare. The line between two facing surfaces is the slot's own, the way the ball
##     was going along it, and no legal angle fits, so it slides out flat.
##
## TICK RATE. A ball's line is measured from where it last turned (Ball.from), so its bounces fall in the same
## places whatever the step size: a round with one ball and a paddle that stays put breaks the same bricks in the
## same order at 60, 120 and 240 steps a second. Two things are still tied to the step: the paddle is where step()
## last put it when a ball lands on it, and with several balls each one finishes its whole step before the next starts, so which of two balls
## reaches a brick first can differ within one step.
##   # ponytail: one ball at a time. To make several balls exact, move them all to the next contact in time order.

## What hit a brick.
enum Cause {
	BALL,
	BLAST,  ## An explosion
	ARC,  ## A jump of Chain Lightning
	SHARD,  ## A shard of Frag
	BURN,  ## A tick of Burn
}

## Why the round ended.
enum End {
	LINE,  ## The boss crossed the loss line (THE LOSS LINE)
	BALL_LOST,  ## The last ball left through the open side
	CLEARED,  ## The boss died, or on a board with no boss, every brick is broken: the level is cleared
}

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
## Seconds left on a countdown (the combo window, the volley) that count as none: a step such as 1/120 s
## is not an exact number, so counting down by it ends a hair off 0, and a hair above 0 would be one more whole step
## at some rates and not at others. Far above what rounding leaves behind (3e-9 after
## two minutes at 10000 steps a second, 1e-11 in a real round) and far below any step.
const TIME_SLOP := 1e-6
## Units from the paddle's face to the loss line at least (THE LOSS LINE): 4 brick widths, the same on every level.
const LOSS_LINE := 64.0
## The paddle's HP (THE PADDLE'S HP): the share of its full length a crossing takes, and the shortest it gets, in
## units: a brick's length.
const CROSS_TAKE := 0.25
const PADDLE_FLOOR := 64.0
## The Return Lane (docs/design/physics.md): its edge in units right of the arena's left edge, the cap on an inbound
## ball past it as a share of stats.base_speed for 1, 2 and 3 copies (speed_of), and units of position that count as
## on the edge, so a ball stopped there by _move is past it.
const RETURN_LANE := 80.0
const RETURN_CAPS: Array[float] = [1.0, 0.75, 0.5]
const EDGE_SLOP := 1e-3
## The launch sways at most this many degrees above or below level: a 90 degree spread (see launch_dir).
const LAUNCH_ANGLE := 45.0
## Seconds a moving level's step waits for balls in its way before it carries them instead (MOVING LEVELS).
const ADVANCE_WAIT := 2.0
## Seconds from a proc's hit to the explosive brick it breaks blasting, and between an arc's jumps (PROCS AND CHAINS).
const CHAIN_DELAY := 0.15
## The most balls in play a splitter splits up to (SPLITTERS).
const MAX_BALLS := 8
## Ball sizes, centre to centre, a split's copy that leaves the near side starts from the ball (SPLITTERS).
const SPLIT_APART := 2.0
## Units, centre to centre: the nearest and the farthest brick an arc jumps to (PROCS AND CHAINS).
const ARC_REACH := Vector2(90.0, 200.0)
## Frag (PROCS AND CHAINS): a shard's speed in units a second and the farthest it flies, and in degrees the fan's
## spacing and the most a shard is turned at random.
const SHARD_SPEED := 450.0
const SHARD_REACH := 260.0
const SHARD_FAN := 30.0
const SHARD_TURN := 8.0
## Burn (PROCS AND CHAINS): ticks a burn, seconds between them, and the share of Burn's damage a tick deals.
const BURN_TICKS := 3
const BURN_GAP := 0.5
const BURN_SHARE := 0.5
## The Shield (THE SHIELD): its most layers, and in units a layer's strip width, the step from one strip to the
## next and the gap from the frontmost strip's face to the paddle's back.
const SHIELD_LAYERS := 3
const SHIELD_STRIP := 3.0
const SHIELD_PITCH := 4.5
const SHIELD_GAP := 3.0
## The boss's throws (THE BOSS): seconds between them, and below THROW_RAGE of its HP; columns a throw; and the fewest
## columns from the loss line to a thrown brick's face.
const THROW_EVERY := 6.0
const THROW_FAST := 3.0
const THROW_RAGE := 1.0 / 3.0
const THROW_COLUMNS := 2
const THROW_CLEAR := 6
## The most squares a Vault has past the 3 x 3 round its core (VAULTS).
const VAULT_MORE := 4
## Explosion (PROCS AND CHAINS): units each grid square of an explosive brick's size past the first adds to its
## blast's reach (64, 128 and 256 for 1, 2 and 4 at a 64 explosion_reach); the fragments one past 1 x 1 throws, and
## degrees apart; the most degrees one is turned more at random; units out it lands, times half its thrower's size,
## so it and what it throws stay inside its thrower's blast; and seconds it flies.
const BLAST_GROW := 64.0
const FRAGMENTS := 4
const FRAGMENTS_APART := 90.0
const FRAGMENT_TURN := 20.0
const FRAGMENT_GO := Vector2(36.0, 64.0)
const FRAGMENT_FLY := 0.5


## A shard of Frag in flight (PROCS AND CHAINS). Views read pos and dir.
class Shard:
	var pos: Vector2
	var dir: Vector2  ## A unit vector
	var left: float  ## Units it may still fly
	var base: float  ## The damage of the ball's hit that threw it
	var thrower: Brick  ## The brick that threw it, which it flies through; null if that hit broke it


## A fragment of an explosive brick in flight (PROCS AND CHAINS). Views read it.
class Fragment:
	var from: Vector2  ## Its thrower's centre, in units
	var to: Vector2  ## Where it lands and goes off
	var size: int  ## Grid squares a side
	var at: float  ## The clock it lands at


## A brick took a hit and is still there. `hp_left` is its hp after the hit; board.brick(cell) is the brick.
## A level brick's hit has already scored the HP it took: `coins` includes it.
signal brick_hit(cell: Vector2i, hp_left: float, cause: Cause)

## A brick broke. It is already off the board.
##   brick  the brick that broke, with hp 0.
##   dir    a unit vector for the debris: the ball's direction of travel as it hit (BALL), away from the
##          blast's centre (BLAST).
##   coins  what this break added to `coins`.
## combo.count and combo.multiplier already include this break. For a BALL the ball has already bounced: it
## is on the brick's face (ball.pos) with its new dir.
signal brick_broken(cell: Vector2i, brick: Brick, cause: Cause, dir: Vector2, coins: int)

## A ball's hit on the brick at `cell` is a crit (A BALL'S HIT). Emitted just before its brick_hit or brick_broken;
## the ball has already bounced: it is on the brick's face with its new dir.
signal crit(ball: Ball, cell: Vector2i)

## A ball bounced off a wall, the paddle or the Shield. Not emitted for bricks: those give brick_hit or brick_broken. ball.dir
## is the new direction.
signal ball_bounced(ball: Ball, hit: Hit)

## A ball was made during play: the opening volley's, or add_ball's. It is already in `balls`. The ball a round
## starts with is not announced.
signal ball_added(ball: Ball)

## A ball left through the open side. It is already out of `balls`; ball.pos is where it left.
signal ball_lost(ball: Ball)

## An explosion went off. Emitted before its hits land, so every brick in `cells` is still on the board.
##   pos    the blast's centre (explode()), in units
##   reach  how far the blast reaches from that centre on every side, in units: it is a square
##   cells  every brick cell the blast is about to hit, by column from the paddle side and then down
signal exploded(pos: Vector2, reach: float, cells: Array[Vector2i])

## An arc jumped (PROCS AND CHAINS): from the centre of the brick cell it struck last to the centre of the one it
## is about to hit, in units. `first` on its first jump, from the brick hit. Emitted before that hit lands.
signal arced(from: Vector2, to: Vector2, first: bool)

## A shard of Frag struck the brick at `cell` (PROCS AND CHAINS) at `pos`, flying along `dir`, in units. Emitted
## after its hit, so the brick may be gone.
signal shard_hit(cell: Vector2i, pos: Vector2, dir: Vector2)

## The brick at `cell` caught fire (PROCS AND CHAINS): Brick.burn is set. A ball's hit's catch comes after its
## brick_hit.
signal caught(cell: Vector2i)

## A burning brick at `cell` broke (PROCS AND CHAINS): the bricks at `cells`, beside it, catch CHAIN_DELAY s later.
## Emitted after its brick_broken.
signal spread(cell: Vector2i, cells: Array[Vector2i])

## A group of a moving level moved `columns` columns toward the paddle (see MOVING LEVELS). `cells`: where every
## brick that moved now is, off-grid ones too. The arena slides them in from `columns` back (LevelArena,
## Fx.SHIFT_SLIDE). Bricks a repeating pattern makes are not in it: they are made off screen.
signal shifted(cells: Array[Vector2i], columns: int)

## The boss threw bricks onto `cells` (THE BOSS). The arena flies them in from its face (LevelArena).
signal thrown(cells: Array[Vector2i])

## The combo grew, or it reset (count 0, multiplier 1). Not emitted while combos are off.
signal combo_changed(count: int, multiplier: int)

## A layer of the Shield grew back (THE SHIELD): `shield` layers are up now.
signal shield_grew()

## Level bricks crossed the loss line from `cells` (THE LOSS LINE). They are already off the board, and the paddle
## is already shorter.
signal crossed(cells: Array[Vector2i])

## The round is over. Emitted once.
signal ended(reason: End)

var board: Board
var stats: Balance
var rng := RandomNumberGenerator.new()
## Every ball in play, and the one `waiting` on the paddle. Empty once the last ball is lost.
var balls: Array[Ball] = []
## Every shard of Frag in flight (PROCS AND CHAINS).
var shards: Array[Shard] = []
## Every fragment of an explosive brick in flight (PROCS AND CHAINS).
var fragments: Array[Fragment] = []
## The ball riding the paddle until launch(): the first one (hold()). Null for none. It is
## in `balls`, but it does not move on its own, bounce or get thrown.
var waiting: Ball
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
## True while a ball waits on the paddle for launch(): `waiting` is set. While it holds the first ball (hold()),
## play has not started.
var held: bool:
	get: return waiting != null
## The boss (THE BOSS): null on a board with no boss. It stays set once it has broken, with hp 0.
var boss: Brick
## Layers of the Shield up, and seconds the one growing back has grown (THE SHIELD).
var shield := 0
var shield_charge := 0.0
## Seconds of play since the paddle last shrank, while it is short (THE PADDLE'S HP).
var paddle_rest := 0.0
## A moving level: how many columns each group (Board.moves) has stepped so far. The backdrop's motif follows it.
var moved: Array[int] = []
## Seconds a ball has waited on the paddle, from a random start: launch_dir() sways with it.
var sway := 0.0

var _next_id := 0
# The opening volley (launch): balls still to come, seconds to the next, and the line they all start on.
var _volley := 0
var _volley_wait := 0.0
var _volley_from: Vector2
var _volley_dir: Vector2
# A moving level: for each group (Board.moves), the clock its next move is due at (INF for never).
var _shift_at: Array[float] = []
# Columns of Shove due at the end of the step (KNOCKBACK).
var _knock := 0
# A repeating pattern (Board.repeat): for each brick it copies, [the cell its next copy goes to, the brick].
var _seeds: Array[Array] = []
# The pattern's front and last columns as painted (BRICK HP), and its rightmost level brick's (a seed's, MOVING LEVELS).
var _first := 0
var _last := 0
var _rightmost := -1
# The chain still to land (PROCS AND CHAINS): [the clock it is due at, the proc], soonest first.
var _chain: Array[Array] = []
var _throws: Array[Array] = []  # the pattern's columns that hold bricks, from the moat on: _seeds' seeds each (THE BOSS)
var _thrown := 0  # columns of _throws thrown
var _throw_at := THROW_EVERY
var _bombs: Array[Vector2i] = []  # cells whose brick rolled explosive as it was made, to cut (_cuts)


func _init(p_board: Board, p_stats: Balance, p_seed: int) -> void:
	board = p_board.copy()
	stats = p_stats
	board.grow(int(stats.arena_rows))
	rng.seed = p_seed
	for move in board.moves:
		_shift_at.append(move.first)
		moved.append(0)
	var columns := board.bricks.keys().map(func(c: Vector2i) -> int: return c.x)
	_first = columns.min() if columns else 0
	_rightmost = columns.max() if columns else -1
	_last = board.pattern_end() - 1 if board.length > 0 else _rightmost
	for cell in board.bricks:
		if board.repeat > 0 and cell.x > _rightmost - board.repeat:  # a seed keeps the painted HP
			_seeds.append([cell + Vector2i(board.repeat, 0), board.bricks[cell].copy()])
		_make(board.bricks[cell], cell.x, cell)
	_cuts()
	if board.repeat > 0 and board.boss_hp > 0:
		var pattern := {}  # by columns past the moat's front, round the pattern
		for seed in _seeds:
			pattern.get_or_add(posmod(seed[0].x - board.pattern_end(), board.repeat), []).append(seed)
		for k in board.repeat:
			if pattern.has(k):
				_throws.append(pattern[k])
	if board.repeat > 0:
		_repeat(-1)  # as if painted
	var vaults: Dictionary[Vector2i, Brick] = {}  # apart until all are made, so none reads as the pattern (_open)
	for x in range(_first, _last + 1):
		if _rolls(stats.vault):
			_vault(Vector2i(x + 1, rng.randi_range(1, board.rows * 2 - 2)), vaults)
	board.bricks.merge(vaults)
	if board.boss_hp > 0:
		boss = Brick.new(board.boss_hp)
		boss.boss = true
		boss.group = 0 if board.moves else -1
		var size := board.boss_size()
		for x in size.x:
			for y in size.y:
				board.bricks[Vector2i(board.length + x, y)] = boss
	paddle.length = stats.paddle_size
	paddle.thickness = stats.paddle_thickness
	paddle.x = paddle_face(board, stats)
	paddle.y = board.size().y * 0.5
	shield = shield_layers()
	_spawn(ball_start(board, stats), Vector2.LEFT, 1.0)


## The x of the paddle's face on a board. Round places things from it.
static func paddle_face(p_board: Board, p_stats: Balance) -> float:
	return -p_board.lane() + p_stats.paddle_inset + p_stats.paddle_thickness


## The Shield's layers when all are up (THE SHIELD).
func shield_layers() -> int:
	return mini(int(stats.shield), SHIELD_LAYERS)


## The x of the paddle-side face of the Shield's layer `i`, 0 the backmost (THE SHIELD). With every layer up the
## frontmost's is SHIELD_GAP behind the paddle's back, however many there are.
func shield_face(i: int) -> float:
	return paddle.x - paddle.thickness - SHIELD_GAP - SHIELD_PITCH * (shield_layers() - 1 - i)


## The level bricks past the loss line break, paying nothing, and the paddle shrinks (THE LOSS LINE). True if the
## boss stands past it (LINE).
func _cross() -> bool:
	var line := loss_line(board, stats)
	var cells: Array[Vector2i] = []
	var boss_crossed := false
	for cell in board.bricks:
		if board.cell_rect(cell).position.x < line:
			if board.bricks[cell] == boss:
				boss_crossed = true
			else:
				cells.append(cell)
	if cells.is_empty():
		return boss_crossed
	for cell in cells:
		board.bricks.erase(cell)
	paddle.length = maxf(paddle.length - stats.paddle_size * CROSS_TAKE, minf(PADDLE_FLOOR, stats.paddle_size))
	paddle_rest = 0.0
	crossed.emit(cells)
	return boss_crossed


## The x of the loss line on a board (THE LOSS LINE): the column boundary LOSS_LINE to LOSS_LINE + 16 units right of
## the paddle's face, and one column into the grid at least: on 28 rows and more (Arena Size) the wide lane would put it
## on or left of the grid's edge.
static func loss_line(p_board: Board, p_stats: Balance) -> float:
	return maxf(ceilf((paddle_face(p_board, p_stats) + LOSS_LINE) / Board.BRICK.x), 1.0) * Board.BRICK.x


## Units from the loss line to the paddle-side face of the nearest brick, the boss included, below 0 once one stands
## past it; INF with none. The arena glows the line from it.
func line_gap() -> float:
	var x := INF
	for cell in board.bricks:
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
	var corner := Vector2i(board.length - (moved[0] if moved else 0), 0)
	return Rect2(board.cell_rect(corner).position, Vector2(board.boss_size()) * Board.BRICK)


## The centre of the ball at rest, before the first step.
static func ball_start(p_board: Board, p_stats: Balance) -> Vector2:
	return Vector2(paddle_face(p_board, p_stats) + p_stats.launch_gap + p_stats.ball_size * 0.5, p_board.size().y * 0.5)


## Everything the first ball covers before it touches the paddle: its square at rest and the strip that square
## crosses on its way straight left to the paddle's face. A level keeps its bricks out of it, so the launch always
## reaches the paddle (docs/design/physics.md, "Start position").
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


## Sends the `waiting` ball off along launch_dir() and starts the opening volley: int(stats.multiball) more
## balls, the first stats.multiball_gap s later and then one every multiball_gap s, each from where it left and the
## same way, announced by ball_added (ONE STEP, 2). The ball leaves loaded with Frag charges. Does nothing with no
## ball waiting.
func launch() -> void:
	var ball := waiting
	if ball == null:
		return
	var dir := launch_dir()
	_volley = int(stats.multiball)
	_volley_wait = stats.multiball_gap
	_volley_from = ball.pos
	_volley_dir = dir
	waiting = null
	ball.frag_charges = int(stats.frag_charges)
	ball.put(ball.pos, dir)


## Where the waiting ball would leave if launched now. It sways from LAUNCH_ANGLE above level to as far below and
## back once every stats.launch_sway seconds, slowing at each end. The minimum angles then apply, so the aim skips
## the few degrees around level.
func launch_dir() -> Vector2:
	return _legal(Vector2.RIGHT.rotated(deg_to_rad(LAUNCH_ANGLE * sin(TAU * sway / stats.launch_sway))), Vector2.RIGHT)


# Puts the `waiting` ball on the paddle's face: the paddle's centre can reach a wall; the ball stays clear of it.
func _glue() -> void:
	if waiting:
		var half := waiting.size * 0.5
		waiting.put(Vector2(paddle.x + half, clampf(paddle.y, half, board.size().y - half)), Vector2.RIGHT)


## Advances the round by `delta` seconds. The level screen calls this from _physics_process; to freeze the game
## it skips the call. `paddle_target` is where the paddle's centre should go along y, in units: the mouse's y, or
## -INF / INF while a key is held, or paddle.y to stay.
func step(delta: float, paddle_target: float) -> void:
	if over:
		return
	move_paddle(delta, paddle_target)
	sway += delta
	var shifted := false
	var boss_crossed := false
	if not held:
		for shard in shards.duplicate():  # a copy: a shard that lands leaves `shards`
			_fly(shard, delta)
		for ball in balls.duplicate():  # a copy: a lost ball leaves `balls`
			_move(ball, delta)
		if _volley > 0:
			_volley_wait -= delta
			if _volley_wait < TIME_SLOP:
				_volley -= 1
				_volley_wait += stats.multiball_gap
				ball_added.emit(_spawn(_volley_from, _volley_dir, 1.0))
		if combo.tick(delta):
			combo_changed.emit(0, 1)
		clock += delta
		if shield < shield_layers():
			shield_charge += delta
			if shield_charge >= stats.shield_recharge - TIME_SLOP:
				shield_charge = 0.0
				shield += 1
				shield_grew.emit()
		if paddle.length < stats.paddle_size:
			paddle_rest += delta
			if paddle_rest >= stats.paddle_regen_delay - TIME_SLOP:
				paddle.length = minf(paddle.length + stats.paddle_regen * stats.paddle_size * delta, stats.paddle_size)
		while _chain and _chain[0][0] <= clock + TIME_SLOP:  # what lands queues only past clock: the loop ends
			_chain.pop_front()[1].call()
		if _knock > 0:
			for g in _shift_at.size():
				_shift(g, -_knock)
			_knock = 0
		for g in _shift_at.size():
			if _shift_at[g] <= clock + TIME_SLOP and _shift(g, board.moves[g].by):
				_shift_at[g] += board.moves[g].every
				shifted = true
		if _throws and boss.hp > 0 and _throw_at <= clock + TIME_SLOP:
			_throw_bricks()
			_throw_at += THROW_FAST if boss.hp < boss.max_hp * THROW_RAGE else THROW_EVERY
		if shifted:
			boss_crossed = _cross()
	if board.bricks.is_empty() or (boss and boss.hp <= 0):
		_end(End.CLEARED)
	elif boss_crossed:
		_end(End.LINE)
	elif balls.is_empty() and _volley == 0 and _chain.is_empty() and shards.is_empty():
		_end(End.BALL_LOST)


## Step 1 of step() alone: the paddle moves toward `paddle_target` at stats.paddle_speed, and nothing else moves.
func move_paddle(delta: float, paddle_target: float) -> void:
	# Only the centre stays on the board: half the paddle can go past a wall, so the edges are easy to aim at.
	paddle.y = clampf(move_toward(paddle.y, paddle_target, stats.paddle_speed * delta), 0.0, board.size().y)
	_glue()


## A ball's speed in units per second: stats.ball_speed * ball.boost, except that a ball heading for the paddle
## (dir.x < 0) on the paddle's side of the Return Lane's edge goes at most return_cap(). _move stops a ball at the
## edge to change it there, so it steps, not eases; a ball heading away goes at full speed anywhere.
func speed_of(ball: Ball) -> float:
	var speed := stats.ball_speed * ball.boost
	if ball.dir.x < 0.0 and ball.pos.x <= return_edge() + EDGE_SLOP:
		return minf(speed, return_cap())
	return speed


## The Return Lane's edge, the x RETURN_LANE units right of the arena's left edge (the open side).
func return_edge() -> float:
	return -board.lane() + RETURN_LANE


## The Return Lane's cap in units per second: stats.base_speed times RETURN_CAPS by the copies owned, INF with none.
func return_cap() -> float:
	var share := return_share(int(stats.return_lane))
	return INF if share == INF else stats.base_speed * share  # not base_speed * INF: NaN at a base speed of 0


## RETURN_CAPS by the Return Lane's copies, INF with none.
static func return_share(copies: int) -> float:
	return INF if copies < 1 else RETURN_CAPS[mini(copies, RETURN_CAPS.size()) - 1]


## The damage of a ball's hit before a crit: stats.damage times 1 + stats.damage_percent, times 1 +
## stats.combo_damage per step of the running combo's multiplier above 1 (docs/design/bricks.md, "Damage").
func ball_damage() -> float:
	return stats.damage * (1.0 + stats.damage_percent) * (1.0 + stats.combo_damage * (combo.multiplier - 1))


## Gives the brick at `cell` one hit of `damage`, as described at the top. Does nothing if the cell is empty.
## `dir` is passed on to brick_broken. The order of several calls is the order they were made in.
## `y` is the height a ball struck it at: on a brick of pieces (Brick.pieces) the hit takes the piece there; a
## proc's, with none, takes the top one.
func hit_brick(cell: Vector2i, cause: Cause, dir: Vector2, damage := 1.0, y := -INF) -> void:
	var brick := board.brick(cell)
	if brick == null:
		return
	var piece := _piece(cell, y)
	var taken := minf(1.0 if brick.splitter else damage, piece.hp)
	piece.hp -= taken
	if brick.pieces:
		_fracture(brick, piece)
		for c in _holders(cell, piece):  # an explosive brick's other cells
			_fracture(board.bricks[c], piece)
			if board.bricks[c].pieces.is_empty():
				board.bricks.erase(c)
	taken *= brick.worth
	if brick == boss or brick.thrown:
		taken = 0.0  # the boss's HP pays nothing, nor what it throws
	if piece.core:
		if piece.hp <= 0.0:
			tally.gold += 1
	else:
		if stats.combo_rank >= 1.0:
			combo.add(stats)
			combo_changed.emit(combo.count, combo.multiplier)
		tally.hit(combo, taken)
	if brick.hp > 0:
		coins = Coins.total(tally, stats)
		brick_hit.emit(cell, brick.hp, cause)
		return
	if brick == boss:
		for c in board.bricks.keys():
			if board.bricks[c] == boss:
				board.bricks.erase(c)
		tally.boss = board.boss_pay
	else:
		board.bricks.erase(cell)
		tally.broken += 1
		if brick.shove:
			_knock += 1
	var paid := Coins.total(tally, stats) - coins
	coins += paid
	brick_broken.emit(cell, brick, cause, dir, paid)


## What of the brick at `cell` a hit at height `y` takes (FRACTURE): the piece of a brick of pieces nearest it, the
## first one for -INF (the top one, or a Vault's core, VAULTS); any other brick is itself.
func _piece(cell: Vector2i, y: float) -> Brick:
	var brick := board.bricks[cell]
	if brick.pieces.is_empty():
		return brick
	var rects := board.brick_rects(cell)
	var best := brick.pieces[0]
	var off := INF
	for i in rects.size():
		var d := maxf(rects[i].position.y - y, y - rects[i].end.y)
		if d < off:
			best = brick.pieces[i]
			off = d
	return best


## The cells but `cell` that hold `piece` of the brick at `cell` as a piece too: an explosive brick's other cells in
## its row (PROCS AND CHAINS); none for any other.
func _holders(cell: Vector2i, piece: Brick) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(cell.x - piece.size + 1, cell.x + piece.size):
		var c := Vector2i(x, cell.y)
		if c != cell and board.bricks.has(c) and board.bricks[c].pieces.has(piece):
			out.append(c)
	return out


## Where `piece` of the brick at `cell` stands, in units, across every cell that holds it (_holders).
func _piece_rect(cell: Vector2i, piece: Brick) -> Rect2:
	var left := cell.x
	for c in _holders(cell, piece):
		left = mini(left, c.x)
	var rect := Board.part(board.cell_rect(Vector2i(left, cell.y)), piece.span)
	rect.size.x = Board.BRICK.x * piece.size
	return rect


## A hit took HP off `piece` of the brick of pieces `brick` (FRACTURE): a piece with none left leaves the cell, its
## two halves, of half its HP each, in its place if it has a break left. The brick's hp is its pieces' again.
func _fracture(brick: Brick, piece: Brick) -> void:
	if piece.hp <= 0.0:
		var i := brick.pieces.find(piece)
		brick.pieces.erase(piece)
		var size := piece.span.y >> 1
		if piece.fracture > 0:
			for k in 2:
				var half := Brick.new(piece.max_hp * 0.5)
				half.fracture = piece.fracture - 1
				half.span = Vector2i(piece.span.x + k * size, size)
				brick.pieces.insert(i + k, half)
	brick.hp = 0.0
	for p in brick.pieces:
		brick.hp += p.hp


## An explosion from the brick cell `cell`: a square centred on the cell's centre, reaching `reach` units from it
## on every side. A brick is hit if its cell rectangle overlaps that square; touching edges do not count. At a reach
## of 64 (4 grid squares of 16) that is 4 columns to each side and 1 brick row above and below; every 32 more adds 2
## columns, and a brick row each 64.
## `cell` itself may be empty; if it still stands, it is in the blast too. See explode().
func blast(cell: Vector2i, reach: float, damage := 1.0) -> void:
	explode(board.cell_rect(cell).get_center(), reach, damage)


## An explosion at `centre`, a square reaching `reach` units from it on every side: emits `exploded`, then gives each
## brick it overlaps a proc's hit of `damage` with Cause.BLAST (PROCS AND CHAINS); an explosive brick one of them
## breaks goes off for `damage` too (_hit).
func explode(centre: Vector2, reach: float, damage := 1.0) -> void:
	var cells := board.bricks_in(Rect2(centre, Vector2.ZERO).grow(reach))
	exploded.emit(centre, reach, cells)
	for c in cells:
		var away := board.cell_rect(c).get_center() - centre
		_hit(c, Cause.BLAST, away.normalized() if away else Vector2.RIGHT, damage, damage)


## An explosive brick of `size` grid squares a side goes off at `at` for `damage` (PROCS AND CHAINS): its blast, and
## past 1 x 1 its fragments, each going off as it lands.
func _detonate(at: Vector2, size: int, damage: float) -> void:
	explode(at, reach_of(stats.explosion_reach, size), damage)
	if size < 2:
		return
	var turn := rng.randf_range(0.0, FRAGMENTS_APART)
	for i in FRAGMENTS:
		var f := Fragment.new()
		var way := Vector2.RIGHT.rotated(deg_to_rad(turn + FRAGMENTS_APART * i + rng.randf_range(-FRAGMENT_TURN, FRAGMENT_TURN)))
		f.from = at
		f.to = (at + way * rng.randf_range(FRAGMENT_GO.x, FRAGMENT_GO.y) * size * 0.5).clamp(Vector2.ZERO, Vector2(back_wall(), board.size().y))
		f.size = size >> 1
		f.at = clock + FRAGMENT_FLY
		fragments.append(f)
		_go(false, _land_fragment.bind(f, damage), FRAGMENT_FLY)


func _land_fragment(f: Fragment, damage: float) -> void:
	fragments.erase(f)
	_detonate(f.to, f.size, damage)


## The square a blast from `cell` reaching `reach` covers (blast()).
func blast_area(cell: Vector2i, reach: float) -> Rect2:
	return Rect2(board.cell_rect(cell).get_center(), Vector2.ZERO).grow(reach)


## A hit of `damage` on `cell` going along `dir` (PROCS AND CHAINS). An explosive brick it breaks goes off for
## `blast_damage`: at once if `now` (a ball's hit), else CHAIN_DELAY s later. A burning brick it breaks spreads.
## `y` goes to hit_brick.
func _hit(cell: Vector2i, cause: Cause, dir: Vector2, damage: float, blast_damage: float, now := false, y := -INF) -> void:
	var brick := board.brick(cell)
	if brick == null:
		return
	var piece := _piece(cell, y)  # the brick itself, but on a brick of pieces
	var at := _piece_rect(cell, piece).get_center() if piece.explosive else Vector2.ZERO
	hit_brick(cell, cause, dir, damage, y)
	if piece.explosive and piece.hp <= 0.0:
		_go(now, _detonate.bind(at, piece.size, blast_damage))
	if brick.hp <= 0.0:
		if brick.burn > 0.0:
			_spread(cell, brick.burn)
		if brick.splitter and cause != Cause.BALL and not board.bricks.has(cell) and balls.size() < MAX_BALLS:
			add_ball(board.cell_rect(cell).get_center(), dir)


## `ball` hit the splitter at `cell` coming along `dir`, and has bounced (SPLITTERS): a new ball goes on along `dir`
## out of the far side of the cell, whether or not anything still stands in it. If there is no room there (a brick
## or a wall), it leaves the near side, mirrored to the bounced ball along the face, SPLIT_APART ball sizes from it
## along the face the way it goes; with no room that way either, as far the other way, going the ball's way. It is
## on the ball only with no room for any of those, so a bounce that sends the two the same way leaves them apart (109).
func _split(ball: Ball, cell: Vector2i, dir: Vector2) -> void:
	if balls.size() >= MAX_BALLS:
		return
	var axis := Vector2(1, 0) if signf(ball.dir.x) != signf(dir.x) else Vector2(0, 1)  # x flipped: a side face
	var near := ball.dir.reflect(axis)
	var along := Vector2(axis.y, axis.x) * signf(near.dot(Vector2(axis.y, axis.x)))
	var apart := along * SPLIT_APART * ball.size
	var spots := [[ball.pos - 2.0 * axis * (ball.pos - board.cell_rect(cell).get_center()).dot(axis), dir],
			[ball.pos + apart, near], [ball.pos - apart, ball.dir]]
	for spot: Array in spots:
		var box := Rect2(spot[0] - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size).grow(-Collide.SKIN)
		if board.grid().encloses(box) and board.bricks_in(box).is_empty():
			add_ball(spot[0], spot[1], ball.boost)
			return
	add_ball(ball.pos, near, ball.boost)  # ponytail: no room anywhere (1 split in 300 in the 109 probe): on it; more spots if that shows


## True at chance `p`: one rng draw, none for a chance of 0.
func _rolls(p: float) -> bool:
	return p > 0.0 and rng.randf() < p


## `ball`'s hit of `base` damage on `cell` going along `dir` rolls Chain Lightning, then Frag, then Burn (PROCS AND
## CHAINS). An arc's first jump and the shards come CHAIN_DELAY s later.
func _roll(ball: Ball, cell: Vector2i, base: float, dir: Vector2) -> void:
	var brick := board.brick(cell)
	if stats.lightning_chance > 0.0 and _rolls(stats.lightning_chance + ball.static_charge):
		var struck: Array[Brick] = [brick]
		_go(false, _arc.bind(cell, struck, int(stats.arc_jumps), base))
	if ball.frag_charges > 0:
		ball.frag_charges -= 1
		_go(false, _frag.bind(cell, brick, dir, base))
	if brick and stats.burn > 0.0 and combo.multiplier >= stats.burn_threshold:
		_ignite(brick, base)


## Calls `proc` now, or if not `now` puts it in `_chain` to go off `delay` s later.
func _go(now: bool, proc: Callable, delay := CHAIN_DELAY) -> void:
	if now:
		proc.call()
	else:  # after any due by then, so the list stays soonest first and in order
		var due := [clock + delay, proc]
		_chain.insert(_chain.bsearch_custom(due, func(a: Array, b: Array) -> bool: return a[0] <= b[0]), due)


## `brick` catches fire for `base`, the damage of the ball's hit that started its chain (PROCS AND CHAINS), unless it
## is gone or already burning.
func _ignite(brick: Brick, base: float) -> void:
	if brick.burn > 0.0:
		return
	var cell: Variant = board.bricks.find_key(brick)
	if cell == null:
		return
	brick.burn = base
	caught.emit(cell)
	_go(false, _tick.bind(brick, BURN_TICKS), BURN_GAP)


## A tick of the burn on `brick`, with `left` to go, this one included (PROCS AND CHAINS). Found by the Brick, not
## its cell, since the field moves while it burns.
# ponytail: find_key scans every brick, at each tick and catch; give Brick its cell, kept by Board as the field
# moves, if a spread over a whole level ever shows in a profile.
func _tick(brick: Brick, left: int) -> void:
	var cell: Variant = board.bricks.find_key(brick)
	if cell == null:
		return  # it broke, and spread as it did
	_hit(cell, Cause.BURN, Vector2.UP, brick.burn * stats.burn_damage * BURN_SHARE, brick.burn * stats.explosion_damage)
	if left > 1 and brick.hp > 0.0:
		_go(false, _tick.bind(brick, left - 1), BURN_GAP)
	else:
		brick.burn = 0.0


## The burning brick at `cell` broke (PROCS AND CHAINS): each brick in view sharing an edge with it catches
## CHAIN_DELAY s later, for `base`; the boss once.
func _spread(cell: Vector2i, base: float) -> void:
	var rect := board.cell_rect(cell)
	var cells := board.bricks_in(rect.grow_individual(1.0, 0.0, 1.0, 0.0))  # beside it in its row, then its column
	cells.append_array(board.bricks_in(rect.grow_individual(0.0, 1.0, 0.0, 1.0)))
	for c in cells:
		_go(false, _ignite.bind(board.bricks[c], base))
	spread.emit(cell, cells)


## An arc's jump from the brick cell `cell` (PROCS AND CHAINS), with `left` jumps to go, this one included, and
## `struck` the bricks it has struck, for `base` the damage of the ball's hit that started it. A brick of many cells
## (the boss) is in reach if one of its cells is.
# ponytail: `cell` is where the brick struck last was as it was struck, so a step of the field in between starts
# the jump up to a column off. Keep the Brick and look its cell up if that is ever seen.
func _arc(cell: Vector2i, struck: Array[Brick], left: int, base: float) -> void:
	var from := board.cell_rect(cell).get_center()
	var near := {}  # brick -> its first cell in reach
	for c: Vector2i in board.bricks:
		var brick: Brick = board.bricks[c]
		var way := from.distance_to(board.cell_rect(c).get_center())
		if way >= ARC_REACH.x and way <= ARC_REACH.y and board.has_cell(c) and not near.has(brick) and not struck.has(brick):
			near[brick] = c
	if near.is_empty():
		return
	var to: Vector2i = near.values()[rng.randi_range(0, near.size() - 1)]
	var at := board.cell_rect(to).get_center()
	struck.append(board.brick(to))
	arced.emit(from, at, struck.size() == 2)
	_hit(to, Cause.ARC, from.direction_to(at), base * stats.lightning_damage, base * stats.explosion_damage)
	if left > 1:
		_go(false, _arc.bind(to, struck, left - 1, base))


## Frag from the brick cell `cell` (PROCS AND CHAINS) for a ball's hit of `base` on `thrower` (null if it broke):
## its shards, fanned about `dir`, into `shards`.
# ponytail: as in _arc, `cell` is where the brick was hit, so a field step in the CHAIN_DELAY throws from a column off.
func _frag(cell: Vector2i, thrower: Brick, dir: Vector2, base: float) -> void:
	var n := int(stats.frag_shards)
	var from := board.cell_rect(cell).get_center()
	for i in n:
		var shard := Shard.new()
		shard.pos = from
		shard.dir = dir.rotated(deg_to_rad((i - (n - 1) * 0.5) * SHARD_FAN + rng.randf_range(-SHARD_TURN, SHARD_TURN)))
		shard.left = SHARD_REACH
		shard.base = base
		shard.thrower = thrower
		shards.append(shard)


## Moves a shard `delta` s along its way (PROCS AND CHAINS), swept as a point, so no step size passes a brick. A
## brick the field moved onto it is the first it meets.
func _fly(shard: Shard, delta: float) -> void:
	var here := board.cell_at(shard.pos)
	if board.has_cell(here) and board.bricks.has(here) and board.bricks[here] != shard.thrower:
		_land(shard, here)
		return
	var go := minf(SHARD_SPEED * delta, shard.left)
	shard.left -= go
	var bottom := board.size().y
	var back := back_wall()
	var side := -board.lane()
	while true:
		var d := shard.dir
		var to := shard.pos + d * go
		# The nearest brick it enters, of the cells the move crosses.
		var t := INF
		var cell := Vector2i.ZERO
		var first := board.cell_at(shard.pos.min(to)).max(Vector2i.ZERO)
		var last := board.cell_at(shard.pos.max(to)).min(Vector2i(board.cols - 1, board.rows / 2 - 1))
		for x in range(first.x, last.x + 1):
			for y in range(first.y, last.y + 1):
				var c := Vector2i(x, y)
				if board.bricks.has(c) and board.bricks[c] != shard.thrower:
					var r := board.cell_rect(c)
					var e := Collide._slab(r.position.x, r.position.y, r.end.x, r.end.y, shard.pos, d, 0.0)
					if e < t:
						t = e
						cell = c
		var wall := INF if d.y == 0.0 else ((0.0 if d.y < 0.0 else bottom) - shard.pos.y) / d.y
		var out := INF if d.x == 0.0 else ((back if d.x > 0.0 else side) - shard.pos.x) / d.x
		if t <= minf(go, minf(wall, out)):
			shard.pos += d * t
			_land(shard, cell)
			return
		if out <= minf(go, wall):  # the back wall or the open side
			shards.erase(shard)
			return
		if wall > go:
			shard.pos = to
			if shard.left <= 0.0:
				shards.erase(shard)
			return
		shard.pos = Vector2(shard.pos.x + d.x * wall, 0.0 if d.y < 0.0 else bottom)  # off the top or bottom wall
		shard.dir.y = -d.y
		go -= wall


## A shard meets the brick at `cell` (PROCS AND CHAINS): its proc hit, then `shard_hit` (a blast it sets off only
## queues, so nothing lands in between).
func _land(shard: Shard, cell: Vector2i) -> void:
	shards.erase(shard)
	_hit(cell, Cause.SHARD, shard.dir, shard.base * stats.frag_damage, shard.base * stats.explosion_damage)
	shard_hit.emit(cell, shard.pos, shard.dir)


## A moving level's step for group `g` (MOVING LEVELS), `columns` toward the paddle, or with fewer than 0 away
## from it (KNOCKBACK). Returns false, changing nothing, if it has to wait or has stopped.
func _shift(g: int, columns: int) -> bool:
	var step := Vector2i(-columns, 0)
	var by := Vector2(step) * Board.BRICK.x
	var carry := columns < 0 or clock - _shift_at[g] >= ADVANCE_WAIT  # a move back, or a step that has waited long enough
	var moving: Array[Rect2] = []  # everything that moves, over the whole way it goes
	for cell in board.bricks:
		var brick := board.bricks[cell]
		if brick.group == g:
			var under := board.brick(cell + step)
			if under and under.group != g:
				return false  # another group's brick is in the way
			moving.append(board.cell_rect(cell).merge(board.cell_rect(cell + step)))
	var wall := back_wall()
	var wall_to := minf(wall, back_wall(by.x)) if boss and boss.group == g else wall
	if wall_to < wall:  # the back wall riding on the boss sweeps the whole height
		moving.append(Rect2(wall_to, 0.0, wall - wall_to, board.size().y))
	for rect in moving:
		if rect.position.x < -Collide.SKIN:
			_shift_at[g] = INF  # the group has reached the paddle lane
			return false
		if not carry:
			for ball in balls:
				if Collide.overlap(rect, ball.rect()):
					return false
	var bricks: Dictionary[Vector2i, Brick] = {}
	var landed: Array[Vector2i] = []  # where every brick that moved is now
	for cell in board.bricks:  # what stays first, so what moves is never written over by it
		if board.bricks[cell].group != g:
			bricks[cell] = board.bricks[cell]
	for cell in board.bricks:
		if board.bricks[cell].group == g:
			landed.append(cell + step)
			bricks[cell + step] = board.bricks[cell]
	board.bricks = bricks
	for seed in _seeds:
		if seed[1].group == g:
			seed[0] += step
	if carry:  # carries what is in its way
		for ball in balls:
			var box := ball.rect()
			if moving.any(func(r: Rect2) -> bool: return Collide.overlap(box, r)):
				var move := minf(by.x, board.size().x - ball.size * 0.5 - ball.pos.x)  # never through the back wall
				ball.pos.x += move
				ball.from.x += move
	moved[g] += columns
	_repeat(g)
	shifted.emit(landed, columns)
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
				board.bricks[seed[0]] = _make(brick.copy(), seed[0].x + painted, seed[0])
			seed[0] += Vector2i(board.repeat, 0)
	_cuts()


# A level brick as it is made for `cell`: its painted HP times its column's (BRICK HP), `column` as painted, and its
# rolls to hold an explosive brick (PROCS AND CHAINS; _cuts cuts it once it is on the board), else to be a splitter
# (SPLITTERS), else a shove brick (KNOCKBACK), else a Fracture brick (FRACTURE). Returns it.
# ponytail: a brick rolls as it is made, a column or so past the back wall, not as it comes into view; the same odds.
func _make(brick: Brick, column: int, cell: Vector2i) -> Brick:
	var at := clampf(float(column - _first) / (_last - _first), 0.0, 1.0) if _last > _first else 0.0
	brick.hp *= roundf(board.front_hp * pow(board.back_hp / board.front_hp, at))
	brick.max_hp = brick.hp
	var breaks := 0  # a Fracture brick's or Splitter Split splitter's (FRACTURE)
	var size := explosive_size(stats.explosive_grow)
	if _rolls(stats.explosion_chance / (size * size)):
		brick.explosive = true
		_bombs.append(cell)
	elif _rolls(stats.splitter_chance):
		var hits := float(maxi(int(stats.splitter_hits), 1))
		brick.splitter = true
		brick.worth = brick.hp / hits
		brick.hp = hits
		brick.max_hp = hits
		breaks = int(stats.splitter_split)
	elif _rolls(stats.shove):
		brick.shove = true
	elif _rolls(stats.fracture):
		breaks = 1 + int(stats.fault_lines)
	if breaks > 0:
		var whole := Brick.new(brick.hp)
		whole.fracture = breaks
		brick.pieces.append(whole)
	return brick


## An explosive brick's side in grid squares (PROCS AND CHAINS) for `grow`, stats.explosive_grow: 1, 2 with Cluster, 4
## with Payload as well.
static func explosive_size(grow: float) -> int:
	return 1 << clampi(int(grow), 0, 2)


## How far the blast of an explosive brick of `size` grid squares reaches (PROCS AND CHAINS), from `reach`, a 1 x 1's.
static func reach_of(reach: float, size: int) -> float:
	return reach + BLAST_GROW * (size - 1)


# The explosive bricks rolled since the last call (_bombs) are cut, from the paddle side on, so the cells each takes
# toward the paddle are made and any cut before it is already in its way.
func _cuts() -> void:
	_bombs.sort()
	for cell in _bombs:
		_cut(cell, explosive_size(stats.explosive_grow))
	_bombs.clear()


## The level brick at `cell` holds an explosive brick of `size` grid squares a side, or the biggest that fits
## (PROCS AND CHAINS): it and the plain bricks beside it toward the paddle give up its squares, at a random height in
## the row (one draw), and keep the rest as pieces.
func _cut(cell: Vector2i, size: int) -> void:
	var brick := board.bricks[cell]
	brick.explosive = false
	while size > 1 and not range(1, size).all(func(i: int) -> bool: return _plain(board.brick(cell - Vector2i(i, 0)), brick)):
		size >>= 1
	var bomb := Brick.new(0.0)
	bomb.explosive = true
	bomb.size = size
	bomb.span = Vector2i(rng.randi_range(0, 4 - size), size)
	var hosts: Array[Brick] = []
	for i in size:
		hosts.append(board.bricks[cell - Vector2i(i, 0)])
		bomb.hp += hosts[i].hp * size * 0.25
	bomb.max_hp = bomb.hp
	for host in hosts:
		var square := host.hp * 0.25
		host.pieces.append(bomb)
		for rest: Vector2i in [Vector2i(0, bomb.span.x), Vector2i(bomb.span.x + size, 4 - bomb.span.x - size)]:
			if rest.y > 0:
				var piece := Brick.new(square * rest.y)
				piece.span = rest
				host.pieces.append(piece)
		host.hp = bomb.hp + square * (4 - size)
		host.max_hp = host.hp


# True if `b` is a plain level brick that an explosive brick cut from `like` may take squares of too (_cut).
func _plain(b: Brick, like: Brick) -> bool:
	return b != null and b.group == like.group and b.thrown == like.thrown and b.pieces.is_empty() \
			and not (b.boss or b.explosive or b.splitter or b.shove)


## A Vault (VAULTS) with its core at `core`, in squares: Vector2i(column, quarter of a brick row from the top), into
## `into` (cell -> Brick), if its 3 x 3 squares are all _open. Returns whether it was made.
func _vault(core: Vector2i, into: Dictionary[Vector2i, Brick]) -> bool:
	var squares: Array[Vector2i] = [core]  # the core first, so it is its cell's first piece
	var more: Array[Vector2i] = []
	for i in 3:
		for j in 3:
			if i != 1 or j != 1:
				squares.append(core + Vector2i(i - 1, j - 1))
		more.append_array([core + Vector2i(i - 1, -2), core + Vector2i(i - 1, 2), core + Vector2i(-2, i - 1), core + Vector2i(2, i - 1)])
	if not squares.all(_open.bind(into)):
		return false
	more = more.filter(_open.bind(into))
	for n in mini(rng.randi_range(0, VAULT_MORE), more.size()):
		squares.append(more.pop_at(rng.randi_range(0, more.size() - 1)))
	for square in squares:
		var cell := Vector2i(square.x, square.y >> 2)
		if not into.has(cell):
			into[cell] = Brick.new(0.0)
			into[cell].group = 0 if board.moves else -1  # ponytail: every level moves in one group; take the column's if one ever has more
		var b := into[cell]
		var piece := Brick.new(1.0)
		piece.span = Vector2i(square.y & 3, 1)
		piece.core = square == core
		b.pieces.append(piece)
		b.hp += 1.0
		b.max_hp = b.hp
	return true


## True if a Vault's square (_vault) may go at `square`: on the board's rows, in the pattern's columns (BRICK HP's,
## front to last), and on a cell that neither `into` nor the pattern as built holds; past the rightmost painted column
## a repeating pattern's cell is its copy's, `repeat` columns back, whether made yet or not.
func _open(square: Vector2i, into: Dictionary[Vector2i, Brick]) -> bool:
	var cell := Vector2i(square.x, square.y >> 2)
	if square.y < 0 or square.y >= board.rows * 2 or cell.x < _first or cell.x > _last or into.has(cell):
		return false
	if board.repeat > 0 and cell.x > _rightmost:
		cell.x -= ceili(float(cell.x - _rightmost) / board.repeat) * board.repeat
	return not board.bricks.has(cell)


## The boss's throw (THE BOSS): the next THROW_COLUMNS columns of the pattern, landed in front of the moat.
func _throw_bricks() -> void:
	var front := int(boss_rect().position.x / Board.BRICK.x) - Board.MOAT - THROW_COLUMNS
	var clear := loss_line(board, stats) + THROW_CLEAR * Board.BRICK.x
	var cells: Array[Vector2i] = []
	for i in THROW_COLUMNS:
		for seed: Array in _throws[(_thrown + i) % _throws.size()]:
			var cell := Vector2i(front + i, seed[0].y)
			var rect := board.cell_rect(cell)
			if board.has_cell(cell) and not board.bricks.has(cell) and rect.position.x >= clear \
					and not balls.any(func(b: Ball) -> bool: return Collide.overlap(rect, b.rect())):
				var brick := _make(seed[1].copy(), board.length, cell)  # past the pattern's last column: its back HP
				brick.thrown = true
				brick.group = boss.group
				board.bricks[cell] = brick
				cells.append(cell)
	_cuts()
	_thrown += THROW_COLUMNS
	if cells:
		thrown.emit(cells)


## The clock the next move of group `g` (Board.moves) is due at, or with -1 the soonest of any group: in the past
## while it waits for a ball, INF once it has stopped, for a group there is not, or on a level that stands still.
func next_shift(g := -1) -> float:
	if g == -1:
		return _shift_at.min() if _shift_at else INF
	return _shift_at[g] if g >= 0 and g < _shift_at.size() else INF


## Adds a ball at `pos` moving along `dir`, turned to the minimum angles (_legal), and emits ball_added. A splitter
## calls it (SPLITTERS).
func add_ball(pos: Vector2, dir: Vector2, boost := 1.0) -> Ball:
	var ball := _spawn(pos, _legal(dir), boost)
	ball_added.emit(ball)
	return ball


## Sets a ball's boost, kept between 1 and stats.boost_cap. A hit on the boss raises it (ONE BOUNCE).
func set_boost(ball: Ball, boost: float) -> void:
	ball.boost = clampf(boost, 1.0, maxf(stats.boost_cap, 1.0))


func _spawn(pos: Vector2, dir: Vector2, boost: float) -> Ball:
	var ball := Ball.new()
	ball.id = _next_id
	_next_id += 1
	ball.size = stats.ball_size
	ball.put(pos, dir)
	set_boost(ball, boost)
	balls.append(ball)
	return ball


## Moves one ball for `time` seconds, resolving every contact on the way.
func _move(ball: Ball, time: float) -> void:
	if ball.pos != ball.from + ball.dir * ball.gone:  # someone set pos or dir by hand
		ball.put(ball.pos, ball.dir)
	# ponytail: static grows for the whole move, a paddle bounce in it then zeroes it; at most one step off.
	ball.static_charge = minf(ball.static_charge + stats.static_growth * time, stats.static_cap)
	var still := 0  # contacts in a row that did not move the ball
	var last := Vector2.ZERO  # the normal of the contact before
	for i in MAX_CONTACTS:
		var speed := speed_of(ball)
		var reach := speed * time
		var hit := Collide.sweep(self, ball, reach)
		# The Return Lane's edge: an inbound ball faster than its cap stops on it, and the rest of the move goes at the cap.
		if ball.dir.x < 0.0 and speed > return_cap():
			var edge := (return_edge() - ball.from.x) / ball.dir.x - ball.gone
			if edge < reach and (hit == null or edge < hit.travel):
				ball.gone += edge
				ball.pos = ball.from + ball.dir * ball.gone
				time -= edge / speed
				continue
		# The open side: the ball is lost once all of it is past the line.
		if ball.dir.x < 0.0:
			var out := (-board.lane() - ball.size * 0.5 - ball.from.x) / ball.dir.x - ball.gone
			if out <= reach and (hit == null or out < hit.travel):
				ball.gone += maxf(out, 0.0)
				ball.pos = ball.from + ball.dir * ball.gone
				balls.erase(ball)
				ball_lost.emit(ball)
				return
		if hit == null:
			ball.gone += reach
			ball.pos = ball.from + ball.dir * ball.gone
			return
		time = maxf(time - hit.travel / speed, 0.0)
		ball.pos = hit.point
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


## A bounce's new direction (ONE BOUNCE), put on the ball, then its hit or signal; the paddle also resets its static
## charge and loads its Frag charges, and the boss raises its boost.
func _bounce(ball: Ball, hit: Hit) -> void:
	var was := ball.dir
	var n := hit.normal
	if hit.surface == Hit.Surface.PADDLE:
		var where := clampf((ball.pos.y - paddle.y) / (paddle.length * 0.5), -1.0, 1.0)
		ball.put(ball.pos, _legal(Vector2.RIGHT.rotated(deg_to_rad(where * stats.paddle_max_angle)), Vector2.RIGHT))
		ball.static_charge = 0.0
		ball.frag_charges = int(stats.frag_charges)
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
		if hit.surface == Hit.Surface.SHIELD:
			shield -= 1
	else:
		ball.put(ball.pos, was)
	if hit.surface == Hit.Surface.BRICK:
		var brick: Brick = board.bricks[hit.cell]
		if brick == boss:
			set_boost(ball, ball.boost + stats.boss_boost)
		var damage := ball_damage()
		if _rolls(stats.crit_chance):
			damage *= stats.crit_damage
			crit.emit(ball, hit.cell)
		_hit(hit.cell, Cause.BALL, was, damage, damage * stats.explosion_damage, true, hit.point.y)
		_roll(ball, hit.cell, damage, was)
		if brick.splitter:
			_split(ball, hit.cell, was)
		return
	ball_bounced.emit(ball, hit)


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
