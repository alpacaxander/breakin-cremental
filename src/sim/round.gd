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
##   1. The board is copied; it grows int(stats.arena_rows) rows (Board.grow, Arena Size), and its advance is paced
##      and, a level's, its length set at those rows (Board.schedule: rows / 12 columns a second, or its speed, and the
##      boss on time to the middle); its length, if it has one, grows by stats.long_field of itself, rounded (Long
##      Field), so the boss comes later; it is packed to its density at rank int(stats.brick_density) (Board.fills,
##      Board.densify, Brick Density), and then a level's first cycle is put off so that, from the length before Long
##      Field, the boss's front reaches the arena's middle at Board.middle s (Laying.reaches); its painted bricks take their column's HP (BRICK HP)
##      and their squares are filled again in three passes (FILLING), and phase 2 brings in the boss (THE BOSS).
##   2. The paddle is centred (paddle.y = board.size().y / 2). One ball is at rest: its centre is at
##      x = paddle.x + stats.launch_gap + stats.ball_size / 2, y = paddle.y, its dir is LEFT, its boost is 0.
##      Every layer of the Shield is up (THE SHIELD).
## Nothing moves until step() is called. The first step sends the ball straight left into the paddle.
##
## ONE STEP, in this order:
##   1. The paddle moves toward paddle_target at stats.paddle_speed.
##   2. Each shard of Frag in flight moves (_fly; PROCS AND CHAINS): one thrown during this step starts on the next.
##      Each ball, in `balls` order, moves speed_of(ball) * delta along its dir, stepping down at the Return Lane's
##      edge (speed_of). Movement is swept, so nothing is passed through. Every contact is resolved where it happens
##      and its signals are emitted then; then, with a Black hole open, it is pulled or taken in (THE BLACK HOLE).
##      A ball made during this step starts moving on the next one. The `waiting` ball rides the paddle instead.
##      Then, while the opening volley has balls to come (launch), its countdown runs and a ball
##      that is due is made at the launch point and ball_added is emitted. Then a ball short counts down (RESPAWN).
##   3. The combo's window counts down. If it runs out the combo resets and combo_changed(0, 1) is emitted.
##      Less than TIME_SLOP left has run out (TIME_SLOP).
##   4. `clock` goes up by delta, the Shield's layer growing back grows by it (THE SHIELD), and the paddle grows back
##      (THE PADDLE'S HP). Then every proc of a chain due by now goes off (PROCS AND CHAINS). Then each ghost the boss laid that is in its place lands (THE BOSS). Then a knockback due is done (KNOCKBACK). Then, on a moving level, the next cycle is sorted
##      into waves if its time has come, and each body that owes a step moves (MOVING LEVELS). On Locks a lock due locks, on Teeth a switch due switches, and each body short of its place moves toward it (LOCKS, TEETH); on Invaders each squadron whose tick is due sweeps or steps (INVADERS); on Jostle the field steps if due, and each loose crate moves (JOSTLE). Then each lay due is laid (lay_at). Then the Black hole's pulses, its end, and its exit's opening, firing and collapse, as each is due (THE BLACK HOLE). Then the cannons move (THE CANNON).
##   5. While a body slides, each ball it has moved onto is pushed out of it (_nudge; SLIDES). If a body moved or slid
##      in 4, the level bricks now past the loss line break and the paddle shrinks (THE LOSS LINE).
##   6. The round ends if the boss died or every level brick is broken (CLEARED), else if the boss crossed the line in 4 (LINE), else if no ball is left and no ball
##      of the opening volley is still to come, no chain is still to land or shard in flight and no Black hole
##      stands, entry or exit (BALL_LOST), unless Second Wind has a comeback left this round (int(stats.second_wind)
##      a round): then a ball waits on the paddle, as a respawn does (RESPAWN), and play goes on. It is cleared only if it ended CLEARED. The
##      tally notes the score and whether it cleared, then `ended` is emitted, once; after it step() does nothing. A board with no level bricks ends on its first step.
##
## MOVING LEVELS. A board with an `advance` (LevelMove) comes on toward the paddle in waves. Every `every` s of `clock`
## from `first` a cycle begins. notice() s before it, the cycle is sorted (_sort): every body on the board, the
## boss, Vaults and the bricks the boss laid included, is put in a wave by where it stands in the pattern once it has made every
## step it owes (its column plus `moved`, less what it owes), never by a group of its own, and is given its next step:
## `by` columns at the cycle's start plus its wave's time (LevelMove.wave_at says how a level sorts). A body
## across two waves goes with the later. Then `moved` goes up by `by`.
## From its step's time a body owes it (Brick.owed), and on every step of play each body that owes one moves, front
## first, as far as it can toward the paddle (_advance): up to the first square of another body in its way, past the
## grid's edge if it must, as a body sliding across the loss line has not crossed it till it stands past it. It owes the rest and goes on as soon as it is clear (at a ball's break, or the end of the step), so a blocked body waits alone and the
## rest of its wave goes on. It never waits for a ball: its slide pushes a ball in its way ahead of it (SLIDES). The
## bodies that moved are emitted in `shifted`, once for each distance moved in the step.
## Boss Slow (_hold): a ball's hit on the boss, once a cycle, puts every step still due, and the next cycle, back
## stats.boss_slow s.
## With Board.repeat, the pattern goes on: the level bricks in the last `repeat` columns of the board as given are
## copied every `repeat` columns further right, made off screen, up to a step past the back wall, at build and as each
## cycle is sorted, before it, so each steps into view with its wave; they are counted. With Board.length, no copy
## is made at or past that column as painted, so the pattern ends and the board can be wiped; with 0 it goes on for
## ever. A copy is a level brick like any.
##
## SLIDES. Nothing jumps. A body takes its new squares at once, so what blocks what is by squares (Board.move), and
## slides onto them from where it stood, steadily, over LevelMove.slide_time() (a share of the cycle, LevelMove.glide;
## an Invaders squadron's over its tick); a move made while it slides starts from where it stands. Its slide
## (Brick.slide) moves on at whole Brick.TICKs of the clock and a step is split at each while one runs (_due), so at
## any step size it stands in the same places (TICK RATE). A ball meets it where it stands (Collide), it crosses the
## loss line from there (_cross) and the arena draws it there. Each ball a slide moves onto is pushed out ahead of it,
## or behind it at a wall (_nudge). At a glide of 1 the field creeps on and never stops. ponytail: a proc's reach (a
## blast, an arc, a shard, the Black hole, a cannon's shot) finds bodies by their squares, up to a slide from where
## they stand; by where they stand if one is seen to miss. step_in() says when a body's next step is due.
##
## LOCKS (LevelMove LOCKS, Board._locks; 311's Airlock). The doors stand shut SHUT_CYCLES cycles, then open
## OPEN_CYCLES, over and over from the first cycle, shut (_turns): as a cycle that turns them is sorted, its first lock
## is set for the cycle's start. A lock (_lock) moves one door, and the doors go one after another, DOOR_BEAT of a
## cycle spread evenly over them: front to back as they shut, back to front as they open. Every
## body but the boss whose column as painted, its steps still to come taken off (_owes), is in that door (Board.slab)
## is given its place: its home, the square row it stood on at its first lock, open, and Board.lock squares nearer the
## middle shut, down for one whose centre is above the middle, up for one below, so the halves meet there and, with
## the A frame in front, wall the lane off: a ball between two shut doors is locked in. From then on each step (_snap),
## each body short of its place moves toward it as far as it can, nearest the middle first, up to the first square of
## another body; a ball in its way holds it until ADVANCE_WAIT s, then is put out of the way toward the paddle, into the
## A frame in front. `shifted` names what moved, with 0 columns. Each slides to its place over DOOR_BEAT of a cycle
## (SLIDES), so the last door is home as the field's step begins.
##
## TEETH (LevelMove TEETH, Board._teeth). The steps are waves: the comb on the ceiling first, the floor's LevelMove.apart
## s on, the boss with the floor's. As each cycle is sorted the odd lanes' switch is set for half a cycle on, and it
## sets the even lanes' for a quarter cycle after it (_relay_at). A switch (_lock) gives every body of its comb its
## place, away and home by turns from away, as a lock does: Board.lock squares down for the comb painted on the
## ceiling, up for the other, so each tooth goes to the other wall and the combs trade walls every cycle; then they snap
## to it as a lock's do (_snap), sliding (SLIDES). A tooth the boss lays (THE BOSS, sprout) is a ghost until it is in
## the place its comb's next switch gives it, growing out of that wall over the switch's slide, and solid from there.
##
## INVADERS (LevelMove INVADERS, Board._invaders). As the round is built each lane of LevelMove.lane, from the front,
## is a squadron (Squad, Brick.squad; a splitter's halves keep it), the first sweeping down, the next up, by turns, each from
## the middle of its room (Board.lock). Each sweeps on its own (_march): a tick every `every` / (room + 1) s, quicker as
## it thins, up to 1 + THIN_FAST times at its last square (_beat), so a whole squadron comes on `by` columns a cycle. A
## tick moves it a square its way, or, with the edge of its bodies still standing at that wall, `by` columns toward
## the paddle (the grid's edge at the most), and it turns. A step that would bring it within a column of the squadron
## ahead is not taken: it waits at the wall, ticking, until there is room. Each tick slides over the tick, so a squadron
## sweeps on steadily (SLIDES). A squadron never waits for a ball: its slide pushes a ball it moves onto out ahead of
## the body, or behind it at a wall (_nudge). Only the boss is sorted into the cycles, stepping `by` at each start as
## far as it can, and what it could not take is dropped, so it follows the field and never leaps a gap. Boss Slow
## holds the ticks too. A squadron the boss lays (THE BOSS; src/sim/laying/invaders.gd) joins as the rearmost (enlist), a
## ghost sweeping and stepping with the rest, its slide out of the boss still ending when it would (Board.move). ponytail:
## no step glow (step_in is INF for a squadron's bodies); the arena's when 211 places Invaders.
##
## JOSTLE (LevelMove JOSTLE, Board._jostle, Crate). The field is crates of bricks, racked: still and exactly on the
## grid, their bodies on its squares, filled as any (FILLING) but never across two crates. Only the boss is sorted
## into the cycles; at each cycle's start the racked field steps `by` columns with it (_drift), sliding over the whole
## cycle (LevelMove.glide 1), so it creeps on, and each loose crate creeps on at the same pace from the first cycle on
## (_jostle). A ball's hit on a crate's body knocks the crate (_shove): a racked one goes loose (Board.loosen) and takes KNOCK at the hit's point, against the face hit, so it slides and
## spins; an explosion knocks each crate it reaches BLAST_KNOCK away from its centre. Each step every loose crate
## that moves slides and spins on, slowed by friction till it stops (_jostle, Crate.integrate), and meets each crate it
## overlaps, as 223's Rack: a racked one goes loose as it is met, and both take the impulse; and the walls: the top,
## the bottom and the moat's front (the back wall's, with no boss). A loose crate's bodies are off the squares, met in
## its frame (Collide.crates, Board.bricks_in by their bounding boxes, Board.loose_at) and cross the loss line by their
## bounding boxes; a crate shrinks to the bodies it has left.
##
## THE LOSS LINE. A vertical line on the first column boundary at least LOSS_LINE units right of the paddle's face,
## and never on or left of the grid's edge, where no brick goes (loss_line()), so a level, moving whole columns,
## brings a brick's paddle-side face onto it: that brick touches the line and the round goes on. A brick whose face is
## left of it has crossed it, and a level only gets there by
## moving (ONE STEP, 5). A step that carries level bricks across breaks them (_cross): they pay nothing, count as no
## break and set nothing off, and the paddle loses CROSS_TAKE units of length for each of them; then `crossed`
## is emitted. The field goes on. A step that carries the boss across ends the
## round (LINE). line_gap() says how far the nearest brick, the boss included, is from it.
##
## THE PADDLE'S HP. paddle.length is its HP: stats.paddle_size at the start, and the most it has. Each brick
## that crosses takes CROSS_TAKE units off it, to 0 at least: at 0 it catches nothing (Collide), so
## the ball goes past it and is lost unless the Shield sends it back. While it is short, paddle_rest counts the
## seconds of play since the last crossing, and from stats.paddle_regen_delay on it grows back stats.paddle_regen
## of stats.paddle_size a second, to its full length.
##
## KNOCKBACK (Shove). A painted brick that is neither explosive nor a splitter rolls stats.shove as it is filled (_odd;
## one rng draw, none for a chance of 0) to be a shove brick. A shove brick's break, whatever broke
## it (ONE BRICK HIT), pushes the field back 1 + int(stats.shove_force) columns (Shove Force) at the end of the step, before the moves (ONE STEP, 4), but never past where it began (`moved` 0, 297): every
## body, the boss included, moves -columns (_push), sliding as a step does, so `moved` drops by as many and the pattern's copies and
## what each body owes keep their places. It pushes a ball in its way ahead of it (_nudge), stopping short of the back
## wall; a push that would pin a ball there goes a column less, as many times as it must. The beat keeps its time.
## Shoves in the same step add up. `shifted` is emitted with -columns.
##
## BRICK HP. Each level brick's HP is its painted HP times its column's (as painted), for a pattern from the
## leftmost level brick's column to the last before Board.pattern_end() (on a board with no length, the rightmost
## brick's): Board.front_hp at the first, Board.back_hp at the last and past it, the same factor each column between,
## rounded to a whole number (docs/design/bricks.md, "Brick HP"). The pattern's copies take their own column's. A
## board with front_hp and back_hp 1 keeps its painted HP.
##
## FILLING (docs/design/bricks.md, "Brick shapes"). The painted bricks made at once (as the round is built, by each
## _repeat, by each copy the boss lays) give up their squares, and _fill fills those again in three passes. A body takes a quarter
## of its painted brick's HP for each of its squares, and its anchor square's painted brick's depth and flags.
##   1. The odd kinds (_odd): each painted brick, from the paddle side on, while still whole, rolls them in this order
##      and the first it rolls takes squares: an explosive brick (PROCS AND CHAINS), a splitter (SPLITTERS), a shove
##      brick (KNOCKBACK), a booster (BOOSTERS) and a Vault (VAULTS). A splitter, shove brick or
##      booster is the painted brick's own squares. One shorter than 4 squares (Scatter's, painted by square,
##      Board._scatter) rolls each at its share of 4, and makes no explosive brick taller than itself.
##   2. Normal bricks (_normal), on each square left, column by column from the paddle side and down each: a size
##      drawn from NORMAL (one draw), less while none of its SHAPES fits there, down to 2, and one of the shapes of
##      that size that fit, drawn (one draw, none if only one fits), its top left corner on the square.
##   3. A 1 x 1 on a square where no size of 2 or more fits.
## On a board with Board.level 0 (one built by hand) pass 2 draws nothing and makes only upright bricks, the
## tallest that fits, so a painted brick no kind took stays whole.
## On Locks (LOCKS) no body crosses from one slab to the next, by its columns as painted.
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
## RESPAWN (Multiball). While a ball is in play, none waits on the paddle and the balls in play, held by a Black hole
## (THE BLACK HOLE) and still to come of the opening volley number at most int(stats.multiball) (one short of the volley's), the round counts the
## seconds; at stats.respawn_time a new ball waits on the paddle (`waiting`), ball_added is emitted, and the count
## starts again. Play goes on while it waits; launch() fires it, alone. With no ball left the round ends as ever.
##
## THE BOSS. A board with boss_hp > 0 has a boss: one level Brick with that hp, `boss`, a square body of
## Board.boss_size() squares put as it is built across every row, at column Board.length (phase 1's end), or where its
## laying starts it. It moves in the wave its columns put it in (MOVING LEVELS) and can be hit wherever a ball reaches
## it. Each kind of damage hurts it as it hurts a brick, once per hit. The pattern stops Board.MOAT columns short of
## Board.length (Board.pattern_end), so nothing stands beside or behind it. The back wall (back_wall) stays at the
## grid's edge until the boss's back face is nearer, then rides on it as it slides, the knockback included (SLIDES); a
## ball past it is brought back to it (Collide). When it breaks it pays nothing (a first clear pays its key, Progress),
## and the round ends CLEARED at the end of the step. It makes no bricks of its own but by laying.
## Laying (414): on a repeating board whose advance names a Laying (LevelMove.lays), the boss lays its level as it comes
## on, by the pattern's own rule, and the copies of the pattern are made by it alone, not by _repeat. As the round is
## built the rule sets where the boss starts and lays what is laid before (Laying.start); as each cycle is sorted it
## gives the columns the boss steps in it, 0 to `by` (Laying.step, _by), and lays what it lays: the pattern's next copy
## (lay, copy_end; or lay_at, later in the cycle; on Invaders a squadron as built, held off the board: INVADERS), made
## at its place once the cycle's step is taken, as a level brick like any (its column's HP, its odd kinds rolled,
## paying when broken), and a ghost on its way there (haunt): it slides out of the boss's face over the slide time (on
## Teeth it grows out of a wall at its comb's switch instead: sprout, TEETH) and lands (Board.land) on the first step
## that reaches its slide's end, before anything moves in it (ONE STEP, 4), so one whose slide ends as the next step
## begins (on a field that creeps) lands first. Or it is printed in its place (imprint) and goes there with the field.
## A rule may give the boss's step a slide time of its own (Laying.slide). A ghost (Brick.ghost) covers no square, so
## no ball, slide, sweep or proc finds it and Board.holds is false: it takes no damage, and an arc never jumps to it.
## Locks' rule lays a unit it took off as the round was built, at its place as the cycle began, owing the cycle's step,
## sliding out as one over a quarter cycle (haunt_as_one); a door laid on a close shuts as a ghost (LOCKS, _snap), and
## one laid while the doors stand shut comes out shut (shut_laid).
## Once the boss's front is at the arena's middle (half Board.cols) as a cycle is sorted, it lays nothing more and
## steps `by` with the field. A rule starts the boss so that it gets there at the time it did coming in at
## Board.length (tests/cases/middle.gd), and may set the advance's `first` and `apart` to. On a ladder
## (LevelMove.ladder) the boss takes a cycle's columns in two steps: half, rounded down, with the bands that step first
## and the rest with its own wave, the later (_boss_then).
##
## SPLITTERS (docs/design/bricks.md, "Splitters"). A painted brick that did not roll explosive rolls stats.splitter_chance
## (one rng draw, none for a chance of 0) as it is filled (_odd): a splitter has int(stats.splitter_hits) HP, each hit
## takes 1 whatever its damage, and its break pays as any brick's (Coins.worth). After a ball's hit
## on one, and the procs that hit rolls, the ball splits (_split), while fewer than MAX_BALLS are in play: a new ball at
## its boost, with no static and no Frag charges, goes on the way the ball came in, out of the brick's far side, or
## from beside the ball if there is no room there. A proc's hit that breaks one, and
## leaves nothing (no halves), lets a new ball out of its centre along the hit; one that only dents it splits nothing.
## With stats.splitter_split a splitter is made with halves to leave (Brick.halves): it breaks as any brick (a
## brick_broken, counted, paid by its size), and its top and bottom halves take its place (_halve), two small
## splitters of half its shape's height and half its hits, full (a hit still takes at most 1, so a half of a 1-hit
## splitter takes 1 hit). A small one splits a ball as any splitter does, and leaves nothing when it breaks.
##
## BOOSTERS (docs/design/bricks.md, "Booster bricks"). A painted brick that is not explosive, a splitter or a shove brick
## rolls stats.booster_chance (one rng draw, none for a chance of 0) as it is filled (_odd): a booster has
## stats.booster_charges HP (1 at least), each hit takes 1 whatever its damage, and its break pays as any brick's, as a
## splitter's. A ball that meets one it may pass (lets) does not bounce (_move): it goes on along its line from the face
## it met, its boost rises by stats.booster_boost, with no cap, and the booster takes one hit_brick with Cause.BALL along
## its way. It rolls no proc, spends no Frag charge and emits no ball_bounced. Ball.through keeps the sweep from meeting
## it again until the ball next turns. A proc's hit takes 1 off it as off a splitter.
## With One-Way (stats.booster_one_way >= 1) a ball moving toward the paddle that meets a booster not cooling bounces off
## it, on whichever face it met, as off a wall: no HP, no pay, no boost, no proc, and a ball_bounced with Surface.BOOSTER
## and hit.brick the booster. The booster then cools for booster_cooldown() s (Brick.open_until), open both ways.
##
##
## VAULTS (docs/design/bricks.md, "Vaults"). A painted brick that is none of the kinds above rolls stats.vault as it
## is filled (_odd; one rng draw, none for a chance of 0), and one that comes up tries a Vault in
## its squares and those toward the paddle (_vault): its core in the column in front of it at its second or third
## square (one draw), the squares round it in a ring 1 + int(stats.vault_size) thick (8 at 1: Vault Size), and 0 to
## VAULT_MORE more touching those (one draw, then one a square),
## each a 1 x 1 level brick of 1 HP, on squares still to fill. If the whole square does not fit there is no Vault; a square
## more that does not fit is left out. The core (Brick.core) pays 1 + int(stats.vault_gold) gold (Vault Core)
## (tally.gold) as it breaks, whatever broke it; its hits score nothing and leave the combo alone: it neither grows
## nor restarts, and no combo_changed.
## Gilded Bricks: a level brick that pays coins (not the boss or a core) rolls stats.gilded as it breaks
## (one rng draw, none for a chance of 0) and pays 1 gold (tally.gold) if it comes up.
##
## ONE BRICK HIT (hit_brick), in this order:
##   The brick loses the hit's damage, at most the HP it has left: that is the HP taken. A splitter or a booster loses 1 (SPLITTERS, BOOSTERS).
##   The HP taken is tallied by its source (Tally.damage, SOURCES), whatever the body: a crit's extra apart.
##   A Vault's core skips the next two steps, and pays its gold if it broke (VAULTS).
##   If combos are on (stats.combo_rank >= 1), the combo grows and combo_changed is emitted. Every point in the combo is paid at the multiplier it has now reached, so a hit
##   that raises it pays the rise on the earlier ones too (Coins.total).
##   A hit that breaks a level brick scores Coins.worth points, its size plus the level (Tally, into the running
##   combo's worth too); one that leaves it standing scores none, nor does the boss (THE BOSS).
##   If it has HP left, `coins` is updated.
##   Then brick_hit is emitted.
##   If not: it is taken off the board. The tally and `coins` are
##   updated, and a brick that pays coins rolls Gilded Bricks (VAULTS). A shove brick pushes the field back (KNOCKBACK); a splitter's halves take its place (SPLITTERS).
##   brick_broken is emitted.
##   Hits a blast gives go through hit_brick too.
##
## A BALL'S HIT deals ball_damage(), which reads the combo as it stands before the hit, times 1 plus its conditional
## bonus: stats.execute on a brick below half its HP, stats.opener on one at its full HP, and stats.deep_strike a
## column of its Brick.depth (the boss's is the pattern's last column), and on any brick stats.rampage for every
## stats.rampage_bricks level bricks broken this round (Tally.broken), stats.overtime a second of `clock` and
## stats.bulwark a Shield layer up (`shield`). With stats.crit_chance > 0 it rolls a crit
## (rng): a crit deals stats.crit_damage times that, and `crit` is emitted just before its hit_brick. That is the base
## its procs take their shares of; on the boss any hit, a proc's too, deals 1 + stats.boss_damage + stats.boss_rampage
## for every stats.boss_rampage_bricks level bricks broken times it (_hit). Each extra's share is tallied apart: &"execute", &"opener",
## &"deep_strike", &"rampage", &"overtime", &"bulwark", &"crit", &"boss" and &"boss_rampage" (EXTRAS). Overkill: the hit also deals the ball's Ball.overkill, set by its last
## brick hit: stats.overkill of that hit's damage past the HP of the brick it broke (none if it broke none, or a splitter),
## spent by this one and tallied as &"overkill"; it is no proc's base. After its hit_brick, an explosive brick it broke blasts and it rolls
## the other procs (PROCS AND CHAINS).
##
## PROCS AND CHAINS (docs/design/bricks.md, "Procs" and "Chains"). Each proc deals its share of the damage of the
## ball's hit that started its chain (the base), its crit included: no decay.
##   Explosion        Each painted brick rolls stats.explosion_chance over its size squared as it is filled (_odd;
##                    one rng draw a brick, none for a chance of 0, never the boss), so the share of the field that is
##                    explosive is the same at every size. One that comes up holds an explosive brick: a square body
##                    of explosive_size() squares a side (1, 2 or 4: Cluster, Payload), its back column the brick's, at
##                    a random height in it (one draw), over its squares and those of the bricks still whole beside it
##                    toward the paddle; where those are not all still to fill it is the biggest size that fits. Its
##                    HP is theirs by area, a quarter of a brick's a square. An explosive brick that breaks, whatever broke it, goes
##                    off (_detonate) at its centre for base * stats.explosion_damage: at once if a ball's hit broke
##                    it, CHAIN_DELAY s later if a proc's did (_hit). Going off is a blast (explode) reaching
##                    reach_of(stats.explosion_reach, size) and then, past 1 x 1, FRAGMENTS fragments of half its
##                    size (`fragments`), FRAGMENTS_APART degrees apart from a random turn (one draw), each turned
##                    up to FRAGMENT_TURN more and landing fragment_out() out on the larger axis, past its blast by
##                    FRAGMENT_GO times its own blast's reach (one draw each), on the grid. Each flies FRAGMENT_FLY s
##                    through everything and goes off where it lands as an explosive brick of its size does, its own
##                    fragments and all. A blast's hit that breaks an explosive brick sets it off for the same damage.
## A ball's hit then rolls the other procs (_roll), in this order, one rng draw each, and none for a chance of 0:
##   Chain Lightning  with Chain Lightning owned (lightning_chance > 0), lightning_chance plus the ball's static
##                    charge (Ball.static_charge: it grows stats.static_growth a second in _move, up to
##                    stats.static_cap, and a paddle bounce puts it back to 0): an arc of int(stats.arc_jumps)
##                    jumps (_arc), the first CHAIN_DELAY s after the hit and each next one CHAIN_DELAY s after the
##                    last. A jump goes from the brick the arc
##                    struck last (at first the brick hit) to a random brick on the grid ARC_REACH from it, point to
##                    point (Board.point), that the arc has not struck, and gives it a proc hit of base * stats.lightning_damage
##                    with Cause.ARC; with none in reach the arc ends. `arced` comes first. The boss grounds it:
##                    in view with its Board.point at most ARC_REACH.y from there (from the boss itself always), the
##                    jump goes to the boss instead, its hit times the jumps left, this one included, and the arc ends.
##   Frag             no draw on the hit: a ball with Frag charges left (Ball.frag_charges: the paddle's face and
##                    launch() load int(stats.frag_charges), a load filling it up) spends one on the hit, break or not
##                    (`frag_spent`), and SHARD_WAIT s later int(stats.frag_shards) shards (_frag) leave the ball from wherever it is
##                    then, 360° / their count apart round a circle turned at random (one rng draw a volley), into
##                    `shards`, then `frag_thrown`. A shard is a point that flies SHARD_SPEED for up to
##                    SHARD_REACH units (_fly), off the top and bottom walls and through balls and the paddle, and is
##                    gone at the back wall or the open side; the first brick it meets other than the one that threw
##                    it (or its halves, SPLITTERS) takes a proc hit of base * stats.frag_damage with Cause.SHARD along its way, then
##                    `shard_hit`.
##   Burn             no draw: with Burn owned (stats.burn > 0) and the combo's multiplier at stats.burn_threshold or
##                    more after the hit, the brick hit, if it held and is not burning, catches (_ignite; `caught`):
##                    Brick.burn holds the base, and BURN_TICKS ticks follow, BURN_GAP s apart, the first BURN_GAP s
##                    after it catches. Each is a proc hit of base * stats.burn_damage * BURN_SHARE with Cause.BURN
##                    (_tick); after the last the brick stops burning and can catch again. A burning brick that
##                    breaks, whatever broke it, spreads (_spread; `spread`): each brick in view sharing an edge
##                    with it catches CHAIN_DELAY s later, whatever the combo, burning for the same base.
## A proc's hit is a hit_brick like any (it pays and grows the combo), with its proc's Cause. It rolls nothing; it
## only sets off an explosive brick it breaks and spreads a burning one's fire. What a proc's hit sets off is due
## CHAIN_DELAY s of `clock` later and goes off at the end of the first step whose clock reaches it (ONE STEP, 4), so
## it is the same every run. A chain still to land, a burn's ticks and a fragment in flight included, keeps the round
## from ending BALL_LOST.
##
## THE BLACK HOLE (docs/design/bricks.md, "Black hole"). With stats.black_hole, each ball counts its crits in a row
## (Ball.streak): a ball's hit on a brick or the boss that crits adds 1, one that does not puts it back to 0; a proc's
## hit and a pass through a booster leave it. At int(stats.black_hole_streak) it goes back to 0 and, with no `hole`
## standing, opens one (_open_hole) where the ball is, on the face it hit, for the damage of that hit (Hole.base), and
## the ball is taken in at once. With one standing, the streak is spent and opens nothing.
## The entry hole stands still. Each step, after its move, a free ball whose square touches the hole's is taken in
## (_take): it leaves `balls` for Hole.held, keeping its dir (turned to the minimum angles) as the way it will leave,
## the hole grows by stats.black_hole_growth (Hole.size, up to HOLE_MOST) and its end is set HOLE_LIFE s on. A ball
## within Hole.pull() of its centre is turned toward it (_pull), HOLE_PULL rad a unit it moves at the centre, falling to
## 0 at the reach, never past its bearing and with no minimum angles. Every HOLE_PULSE s from its opening each body
## within Hole.reach() takes a proc hit of base * HOLE_BITE with Cause.HOLE (_pulse); each body a pulse breaks grows it
## by stats.black_hole_accretion, and with stats.black_hole_rebirth every HOLE_REBIRTH-th becomes a ball, held at
## once (HOLE_HELD at most), that will leave along the line from the body to the hole and neither grows it nor
## sets its end on.
## At its end the entry closes (hole_closed), and HOLE_BLAST_WAIT s later every body within twice its reach takes a
## proc hit of base with Cause.HOLE (a chain step). `hole` is then its exit, which opens EXIT_WAIT s on (_place_exit,
## hole_opened) in the EXIT_ZONE of the arena's width (the open side to the grid's edge) in front of back_wall(), or
## of the boss's face with the boss in view: at a random point (two draws a try) whose square, grown by a ball, holds
## no body, in EXIT_TRIES tries, else the last. It deals nothing and pulls nothing. EXIT_FIRST s after it opens, and every EXIT_GAP s after,
## it fires the ball held longest from its edge along that ball's way (hole_fired), back into `balls` with its boost,
## streak 0; EXIT_END s after the last it collapses (hole_closed) and `hole` is null.
## A held ball is in no list but Hole.held: it is not lost, it counts toward Multiball's respawn, and while a hole
## stands, entry or exit, the round does not end BALL_LOST.
## ponytail: the pull and the touch are taken once a step, not swept: a ball faster than the hole is wide in a step
## (36 units, 4300 units/s at 120 steps) can pass it by. Sweep them as the shards are if that shows.
##
## THE CANNON (docs/design/bricks.md, "Cannon"; 279 round 4's Favourite). int(stats.cannon) cannons (`cannons`) float
## in the strip behind the Shield, made as the round is built near the paddle's middle. They move in step 4
## (_move_cannons) on draws of their own (_cannon_rng), so owning them changes nothing `rng` deals. Each is ranked by
## its distance to the paddle, nearest 0, easing toward its place (Cannon.rank), and springs toward its mark: where
## the paddle was CANNON_DELAY s a rank ago, plus its place in a stack CANNON_SPREAD apart and three slow waves
## (CANNON_WAVES), pulled CANNON_FOLLOW times (1 - CANNON_LAG) a rank, damped, floating and capped at CANNON_SPEED. It
## tilts toward a lean with its climb plus a rock, up to CANNON_TILT, drifts sideways about CANNON_X, and bounces off
## the top and bottom walls and off its neighbours with CANNON_BOUNCE of their closing speed.
## A paddle bounce fires every cannon then within half the paddle's length of its middle (in_reach), nearest the hit
## first, CANNON_STAGGER s apart, as chain steps (_fire). A shot is a Rail (_rail) from the muzzle along the barrel, off
## the top and bottom walls up to RAIL_BOUNCES times, through the bodies in its line in the order it meets them, until
## it has met int(stats.cannon_pierce) or reaches the back wall. `cannon_fired` comes first; then each body takes a
## proc hit of ball_damage() * stats.cannon_damage with Cause.CANNON: it never crits and rolls nothing, but it pays,
## grows the combo and sets off an explosive brick it breaks. With stats.cannon_frag the shot is loaded as a ball is,
## int(stats.frag_charges): each of the first that many bodies it meets throws Frag's shards from where it met it
## SHARD_WAIT s later (_frag), with no frag_thrown. The shot kicks its cannon back along its barrel (CANNON_KICK).
## ponytail: a shot passes through loose crates (Jostle); meet them as the shards do (Collide.crates) if that shows.
##
## ONE BOUNCE. The ball is put exactly on the surface and given its new direction:
##   wall, brick   mirrored in the surface (Hit.normal)
##   shield        as a wall, and the face layer breaks (THE SHIELD)
##   paddle        RIGHT turned by stats.paddle_max_angle times where it landed, from -1 at the top end to
##                 1 at the bottom end. The angle it came in at does not matter. Its static charge goes back to 0
##                 and it is loaded with Frag charges; its boost stays, for as long as the ball lasts. The cannons
##                 behind the paddle fire (THE CANNON).
##   the boss      as a brick, and the ball's boost rises by stats.boss_boost, with no cap (Boss Rush).
##   a booster     no bounce: the ball goes through (BOOSTERS), but off a closed One-Way booster, as a wall.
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
## same order at 60, 120 and 240 steps a second. So that the field keeps to it too, a step is split at each of the
## field's times inside it and at each TICK of a slide (step(), _due; SLIDES), a combo's window counts from the hit (Combo.add), and a body another one
## blocked goes on as the ball's break clears its way (_move). Four things are still tied to the step: the paddle is where step()
## last put it, and as long as it last grew back to, when a ball lands on it; with several balls each one finishes its whole step before the next starts, so which of two balls
## reaches a brick first can differ within one step; a body of Locks or Teeth that a ball holds goes on at the end of the
## first step the ball has left its way (LOCKS), up to a step later at 60 steps a second than at 120; and the
## cannons float step by step (THE CANNON), so where they are, and which fire and where they aim, moves with the rate.
##   # ponytail: one ball at a time. To make several balls exact, move them all to the next contact in time order.

## What hit a brick.
enum Cause {
	BALL,
	BLAST,  ## An explosion
	ARC,  ## A jump of Chain Lightning
	SHARD,  ## A shard of Frag
	BURN,  ## A tick of Burn
	HOLE,  ## A pulse of the Black hole, or its blast at the end
	CANNON,  ## A cannon's shot (THE CANNON)
}

## The source each Cause's damage is tallied under (Tally.damage); a ball hit's extras under EXTRAS.
const SOURCES := {Cause.BALL: &"ball", Cause.BLAST: &"explosion", Cause.ARC: &"lightning", Cause.SHARD: &"frag",
		Cause.BURN: &"burn", Cause.HOLE: &"black_hole", Cause.CANNON: &"cannon"}
## The extras a ball's hit tallies apart from &"ball" (A BALL'S HIT).
const EXTRAS: Array[StringName] = [&"crit", &"execute", &"opener", &"deep_strike", &"rampage", &"overtime", &"bulwark",
		&"boss", &"boss_rampage", &"overkill"]

## Why the round ended.
enum End {
	LINE,  ## The boss crossed the loss line (THE LOSS LINE)
	BALL_LOST,  ## The last ball left through the open side
	CLEARED,  ## The boss died, or on a board with no boss, every brick is broken: the level is cleared
}

## The most contacts one ball resolves in one step, so that no step can run for ever.
# ponytail: a ball in a slot just too wide to count as wedged (WEDGE_TRAVEL) can need more at a huge step (the
# bot at 10 steps a second with a ball boosted to 3 times ball_speed) and then loses the rest of that step. Raise it, or shorten the step,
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
## The paddle's HP (THE PADDLE'S HP): the units of length each brick that crosses takes, an eighth of the base
## paddle_size, so Paddle Size adds HP.
const CROSS_TAKE := 12.0
## The Return Lane (docs/design/physics.md): its edge in units right of the arena's left edge, the cap on an inbound
## ball past it as a share of stats.base_speed for 1, 2 and 3 copies (speed_of), and units of position that count as
## on the edge, so a ball stopped there by _move is past it. 50 units in front of the paddle's face, as before the
## paddle moved in to make room for the cannons (291).
const RETURN_LANE := 160.0
const RETURN_CAPS: Array[float] = [1.0, 0.75, 0.5]
const EDGE_SLOP := 1e-3
## The launch sways at most this many degrees above or below level: a 90 degree spread (see launch_dir).
const LAUNCH_ANGLE := 45.0
## Seconds a ball holds a body of Locks or Teeth short of its place before the ball is put out of its way (LOCKS).
const ADVANCE_WAIT := 2.0
## Locks (LOCKS): the share of a cycle (half a beat) each door slides over, and the doors' starts are spread over.
const DOOR_BEAT := 0.25
## Locks (LOCKS): the cycles its doors stand shut, then open, over and over from the round's first cycle, shut.
const SHUT_CYCLES := 4
const OPEN_CYCLES := 2
## Seconds before a moving level's cycle begins that its waves are sorted, so the picture can glow each body before
## its step (MOVING LEVELS; at least Fx.SHIFT_WARN).
const WAVE_NOTICE := 0.4
## Seconds from a proc's hit to the explosive brick it breaks blasting, and between an arc's jumps (PROCS AND CHAINS).
const CHAIN_DELAY := 0.15
## The most balls in play a splitter splits up to (SPLITTERS).
const MAX_BALLS := 8
## One-Way's cooldown (BOOSTERS): seconds at its first copy, and what each copy after it takes off.
const BOOSTER_COOL := Vector2(2.0, 0.5)
## Ball sizes, centre to centre, a split's copy that leaves the near side starts from the ball (SPLITTERS).
const SPLIT_APART := 2.0
## Units, centre to centre: the nearest and the farthest brick an arc jumps to (PROCS AND CHAINS).
const ARC_REACH := Vector2(90.0, 200.0)
## Frag (PROCS AND CHAINS): a shard's speed in units a second and the farthest it flies, and the seconds from the hit
## that spends a charge to the throw.
const SHARD_SPEED := 450.0
const SHARD_REACH := 260.0
const SHARD_WAIT := 0.1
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
## Invaders (INVADERS): how much quicker a squadron ticks at its last square than whole, 0.5 for 1.5 times.
const THIN_FAST := 0.5
## Jostle (JOSTLE): the impulse of a ball's hit on a crate and of a blast, in units/s of a painted brick's mass.
const KNOCK := 420.0
const BLAST_KNOCK := 300.0
## The most squares a Vault has past the 3 x 3 round its core (VAULTS).
const VAULT_MORE := 4
## A normal brick's size in squares (FILLING, pass 2), drawn evenly from these: 3 half the time, 4 and 2 a quarter
## each. A size that does not fit falls to the next smaller, so 3 comes up more still.
const NORMAL: Array[int] = [4, 3, 3, 2]
## Each size's shapes, in squares, upright first: what a board built by hand keeps to (FILLING).
const SHAPES := {4: [Vector2i(1, 4), Vector2i(2, 2), Vector2i(4, 1)], 3: [Vector2i(1, 3), Vector2i(3, 1)], 2: [Vector2i(1, 2), Vector2i(2, 1)]}
## Explosion (PROCS AND CHAINS): units each grid square of an explosive brick's size past the first adds to its
## blast's reach (64, 128 and 256 for 1, 2 and 4 at a 64 explosion_reach); the fragments one past 1 x 1 throws, and
## degrees apart; the most degrees one is turned more at random; how far past its thrower's blast it lands on the
## larger axis, in its own blast's reach (fragment_out), so 15 to 35% of its blast's width overlaps its thrower's;
## and seconds it flies.
const BLAST_GROW := 64.0
const FRAGMENTS := 4
const FRAGMENTS_APART := 90.0
const FRAGMENT_TURN := 20.0
const FRAGMENT_GO := Vector2(0.3, 0.7)
const FRAGMENT_FLY := 0.5
## The Black hole (THE BLACK HOLE; 278's numbers). The entry: seconds it stands from its last ball taken; half its
## square's side, its damage reach and its pull's reach at size 1, and units of pull reach each 1 of size past 1 adds;
## the most it grows to; rad a unit its pull turns a ball at the centre; seconds between pulses and the share of its
## base a pulse deals; every how many bodies it breaks Rebirth makes a ball, and the most it holds; seconds from its
## end to its blast.
const HOLE_LIFE := 4.0
const HOLE_HALF := 12.0
const HOLE_REACH := 64.0
const HOLE_PULL_REACH := Vector2(160.0, 64.0)
const HOLE_MOST := 2.5
const HOLE_PULL := 0.01
const HOLE_PULSE := 0.25
const HOLE_BITE := 0.25
const HOLE_REBIRTH := 3
const HOLE_HELD := 16
const HOLE_BLAST_WAIT := 0.12
## The exit: half its square's side; seconds from the entry's end to its opening, from that to its first ball,
## between balls and from the last to its collapse; the share of the arena's width it opens in, and tries at a clear spot.
const EXIT_HALF := 16.0
const EXIT_WAIT := 0.35
const EXIT_FIRST := 0.4
const EXIT_GAP := 0.3
const EXIT_END := 0.3
const EXIT_ZONE := 0.25
const EXIT_TRIES := 20
## The Cannon (THE CANNON; 279 round 4's Favourite, its Nudge and Speed falloff 0, so left out). A cannon's box (270's
## Breech) and its centre's x from the open side, and the most it drifts from there; its follow (units/s² a unit off
## its mark), damping, top speed, stack's spread, its three waves (units, and radians a second at pace 1) and its float
## (units/s²); the share of their closing speed two cannons bounce apart with; its lean (radians a unit/s of climb),
## rock (radians) and most tilt; Lag, the follow's loss a rank, and Delay, seconds further back a rank it follows.
const CANNON_SIZE := Vector2(64, 12)
const CANNON_X := 40.0
const CANNON_DRIFT := 8.0
const CANNON_FOLLOW := 1.3
const CANNON_DAMPING := 1.0
const CANNON_SPEED := 200.0
const CANNON_SPREAD := 60.0
const CANNON_WAVES: Array[Vector2] = [Vector2(50, 0.09), Vector2(30, 0.23), Vector2(14, 0.51)]
const CANNON_FLOAT := 40.0
const CANNON_BOUNCE := 1.5
const CANNON_LEAN := 0.015
const CANNON_ROCK := 0.1
const CANNON_TILT := 0.3
const CANNON_LAG := 0.6
const CANNON_DELAY := 0.5
## Its tilt's wobbly spring and its sideways spring (stiffness, damping); a shot's: seconds between the cannons of one
## paddle hit, the kick back along the barrel in units/s, and the most wall bounces of its Rail.
const CANNON_SWING := Vector2(7.0, 1.1)
const CANNON_SIDE := Vector2(1.5, 0.8)
const CANNON_STAGGER := 0.04
const CANNON_KICK := 40.0
const RAIL_BOUNCES := 4


## A Black hole (THE BLACK HOLE): the entry, or once it has closed its exit. Views read it.
class Hole:
	var pos: Vector2  ## Its centre; an exit's is set as it opens
	var exit := false
	var size := 1.0  ## An entry's: its square, reach and pull scale with it
	var base: float  ## An entry's: the damage of the ball's hit that opened it
	var held: Array[Ball] = []  ## The balls it holds, longest first, each its dir the way it will leave
	var open := false  ## An exit is not, from the entry's end till it opens
	var opened: float  ## The clock it opened at, or an exit not open yet is due to
	var ends := INF  ## An entry's: the clock it closes at. An exit's: the clock it collapses at, INF while it holds a ball
	var next: float  ## An entry's next pulse, an exit's next ball
	var eaten := 0  ## Bodies an entry's pulses broke (Rebirth)

	## Half its square's side, in units.
	func half() -> float:
		return EXIT_HALF if exit else HOLE_HALF * size

	## How far from its centre its pulses reach on every side, in units: a square.
	func reach() -> float:
		return HOLE_REACH * size

	## How far from its centre it pulls a ball, in units.
	func pull() -> float:
		return HOLE_PULL_REACH.x + HOLE_PULL_REACH.y * (size - 1.0)

	## Its square, in units.
	func rect() -> Rect2:
		return Rect2(pos, Vector2.ZERO).grow(half())

	## The point on its square's edge along `dir` from its centre.
	func edge(dir: Vector2) -> Vector2:
		return pos + dir * half() / maxf(absf(dir.x), absf(dir.y))


## A cannon (THE CANNON). Views read pos, angle and fired.
class Cannon:
	var pos: Vector2  ## Its centre, in units
	var vel: Vector2
	var angle := 0.0  ## Its tilt in radians, the muzzle toward the field: above 0 it aims down (y grows downward)
	var spin := 0.0  ## The tilt's speed, radians a second
	var rank := 0.0  ## Its place by distance to the paddle, nearest 0, eased (Lag, Delay)
	var fired := -INF  ## The clock it last fired at
	var phases: Array[float] = []  ## Its own phases: its three waves, its float, its rock and its drift
	var paces: Array[float] = []  ## and its own paces, 0.7 to 1.3: its three waves and its float

	## The middle of its muzzle, where its shot leaves.
	func muzzle() -> Vector2:
		return pos + Vector2.from_angle(angle) * CANNON_SIZE.x * 0.5

	## Half its height along y as it is tilted, for the walls.
	func half() -> float:
		return CANNON_SIZE.y * 0.5 * absf(cos(angle)) + CANNON_SIZE.x * 0.5 * absf(sin(angle)) * 0.8


## A shard of Frag in flight (PROCS AND CHAINS). Views read pos and dir.
class Shard:
	var pos: Vector2
	var dir: Vector2  ## A unit vector
	var left: float  ## Units it may still fly
	var base: float  ## The damage of the ball's hit that threw it
	var thrower: Brick  ## The brick that threw it, which it flies through, and its halves if it broke into them (SPLITTERS)


## A fragment of an explosive brick in flight (PROCS AND CHAINS). Views read it.
class Fragment:
	var from: Vector2  ## Its thrower's centre, in units
	var to: Vector2  ## Where it lands and goes off
	var size: int  ## Grid squares a side
	var at: float  ## The clock it lands at


## A squadron of Invaders (INVADERS): its bodies are those whose Brick.squad is its index in _squads.
class Squad:
	var dir := 1  ## The way it sweeps: 1 down, -1 up
	var room := 0  ## Squares it has to sweep as made, the grid's height less its own
	var total := 0  ## Its squares as made
	var next := INF  ## The clock its next tick is due at
	var at := Vector2i.ZERO  ## The square it is measured from: its front column and top square as made, moved with it


## A brick took a hit and is still there, on the board. `hp_left` is its hp after the hit.
## `coins` is already up to date: a multiplier the hit raised has paid its rise.
signal brick_hit(brick: Brick, hp_left: float, cause: Cause)

## A brick broke. It is already off the board, with hp 0; brick.rect() is where it stood. A splitter's halves
## (SPLITTERS) are already on the board in its place.
##   dir    a unit vector for the debris: the ball's direction of travel as it hit (BALL), away from the
##          blast's centre (BLAST).
##   coins  what this break added to `coins`.
## combo.count and combo.multiplier already include this break. For a BALL the ball has already bounced: it
## is on the brick's face (ball.pos) with its new dir.
signal brick_broken(brick: Brick, cause: Cause, dir: Vector2, coins: int)

## A ball's hit on `brick` is a crit (A BALL'S HIT). Emitted just before its brick_hit or brick_broken;
## the ball has already bounced: it is on the brick's face with its new dir.
signal crit(ball: Ball, brick: Brick)

## A ball bounced off a wall, the paddle or the Shield. Not emitted for bricks: those give brick_hit or brick_broken. ball.dir
## is the new direction.
signal ball_bounced(ball: Ball, hit: Hit)

## A ball was made during play: the opening volley's, add_ball's or one come back (RESPAWN). It is already in `balls`. The ball a round
## starts with is not announced.
signal ball_added(ball: Ball)

## A ball left through the open side. It is already out of `balls`; ball.pos is where it left.
signal ball_lost(ball: Ball)

## An explosion went off. Emitted before its hits land, so every brick in `bricks` is still on the board.
##   pos     the blast's centre (explode()), in units
##   reach   how far the blast reaches from that centre on every side, in units: it is a square
##   bricks  every brick the blast is about to hit, by column from the paddle side and then down (Board.bricks_in)
signal exploded(pos: Vector2, reach: float, bricks: Array[Brick])

## An arc jumped (PROCS AND CHAINS): from the brick it struck last to the one it is about to hit, in units, each
## point Board.point. `first` on its first jump, from the brick hit. Emitted before that hit lands.
signal arced(from: Vector2, to: Vector2, first: bool)

## A shard of Frag struck `brick` (PROCS AND CHAINS) at `pos`, flying along `dir`, in units. Emitted after its hit,
## so the brick may be gone.
signal shard_hit(brick: Brick, pos: Vector2, dir: Vector2)

## `ball`'s hit spent a Frag charge (PROCS AND CHAINS): its shards follow SHARD_WAIT s later, with `frag_thrown`.
signal frag_spent(ball: Ball)

## `ball` threw Frag's shards from where it is, `ball.pos` (PROCS AND CHAINS). Emitted after they are in `shards`.
signal frag_thrown(ball: Ball)

## `brick` caught fire (PROCS AND CHAINS): Brick.burn is set. A ball's hit's catch comes after its brick_hit.
signal caught(brick: Brick)

## A burning `brick` broke (PROCS AND CHAINS): `bricks`, beside it, catch CHAIN_DELAY s later.
## Emitted after its brick_broken.
signal spread(brick: Brick, bricks: Array[Brick])

## Bodies of a moving level moved `columns` columns toward the paddle (see MOVING LEVELS), or away (KNOCKBACK), or
## up or down with 0 (LOCKS).
## `bricks`: every body that moved as far, off-grid ones too, already on its new squares, sliding onto them (SLIDES).
## Bricks a repeating pattern makes are not in it: they are made off screen.
signal shifted(bricks: Array[Brick], columns: int)

## The combo grew, or it reset (count 0, multiplier 1). Not emitted while combos are off.
signal combo_changed(count: int, multiplier: int)

## A layer of the Shield grew back (THE SHIELD): `shield` layers are up now.
signal shield_grew()

## Level bricks crossed the loss line (THE LOSS LINE). They are already off the board, and the paddle
## is already shorter.
signal crossed(bricks: Array[Brick])

## A Black hole opened (THE BLACK HOLE): an entry, emitted before it takes its first ball, or an exit, now placed.
signal hole_opened(hole: Hole)

## The entry hole took `ball` in (THE BLACK HOLE): it is in hole.held now, at the point it was taken from (a ball
## Rebirth made, at its body's centre), its dir the way it will leave.
signal hole_took(ball: Ball)

## The exit fired `ball` out (THE BLACK HOLE): it is back in `balls`, on the exit's edge, going its way.
signal hole_fired(ball: Ball)

## A Black hole closed (THE BLACK HOLE): an entry at its end, `hole` now its exit still to open; or an exit, empty,
## and `hole` null.
signal hole_closed(hole: Hole)

## A cannon fired a shot along `way` (THE CANNON): from its muzzle, off the walls, to where it ended. Its hits
## follow, each a brick_hit or brick_broken with Cause.CANNON.
signal cannon_fired(cannon: Cannon, way: PackedVector2Array)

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
## The Black hole standing (THE BLACK HOLE), entry or exit; null for none.
var hole: Hole
## The cannons (THE CANNON), int(stats.cannon) of them, in the order they were made.
var cannons: Array[Cannon] = []
## The ball riding the paddle until launch(): the first one (hold()), or one come back (RESPAWN). Null for none. It is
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
## True from hold() to the first launch(): the first ball waits on the paddle and play has not started.
var held := false
## The boss (THE BOSS): null on a board with no boss. It stays set once it has broken, with hp 0.
var boss: Brick
## Layers of the Shield up, and seconds the one growing back has grown (THE SHIELD).
var shield := 0
var shield_charge := 0.0
## Seconds of play since the paddle last shrank, while it is short (THE PADDLE'S HP).
var paddle_rest := 0.0
## A moving level: the columns the field has been given to step so far, less the Shove's pushes (MOVING LEVELS). A
## body's column plus this, less what it owes, is its column as painted. The backdrop's motif follows it.
var moved := 0
## Seconds a ball has waited on the paddle, from a random start: launch_dir() sways with it.
var sway := 0.0

var _next_id := 0
# The opening volley (launch): balls still to come, seconds to the next, and the line they all start on.
var _volley := 0
var _volley_wait := 0.0
var _volley_from: Vector2
var _volley_dir: Vector2
var _respawn := 0.0  # seconds the round has been a ball short (RESPAWN)
var _winds := 0  # Second Wind's comebacks spent this round (ONE STEP, 6)
var _gone := 0.0  # seconds of the step a ball being moved has used, at the contact being resolved (Combo.add)
# A moving level: the clock the next cycle begins at (INF for never), the soonest a body's step is due at, and whether
# one still owes some of a step (_advance).
var _cycle_at := INF
var _advance_at := INF
var _owing := false
var _shifted := false  # a body moved during this step's ball moves (_move)
var _held := false  # Boss Slow has held the cycle sorted last (_hold)
# Locks and Teeth (LOCKS, TEETH): the clock the next lock or the odd lanes' switch is due at and the even lanes' (INF for
# none), whether each parity of lanes is away from home, and each moving body's home square row
# and the square row it is going to.
var _lock_at := INF
var _relay_at := INF
var _shut: Array[bool] = [false, false]
var _homes: Dictionary[Brick, int] = {}
var _lock_to: Dictionary[Brick, int] = {}
var _doors := 0  # Locks: the doors as built, and the next a lock moves, counted in the order they go (LOCKS)
var _door := 0
# Columns of Shove due at the end of the step (KNOCKBACK).
var _knock := 0
# A repeating pattern (Board.repeat): for each brick it copies, [the square its next copy goes to as painted, the brick].
var _seeds: Array[Array] = []
# The pattern's front and last columns as painted (BRICK HP), and its rightmost level brick's (a seed's, MOVING LEVELS).
var _first := 0
var _last := 0
var _rightmost := -1
# The chain still to land (PROCS AND CHAINS): [the clock it is due at, the proc], soonest first.
var _chain: Array[Array] = []
var _laying: Laying  # how the boss lays its level, this round's own (THE BOSS); null for none, and once its front is at the middle
var _boss_by := 0  # the columns the boss steps in the cycle sorted last (THE BOSS)
var _boss_then := 0  # a ladder's: the columns it steps with the later set, once it has with the first (THE BOSS)
var _ghosts: Array[Brick] = []  # the ghosts the boss laid, each landing as its slide ends (THE BOSS)
var _lays: Array[Array] = []  # [the clock, the lay] of each lay still due, soonest first (lay_at, sprout)
var _squads: Array[Squad] = []  # Invaders' squadrons, front to back (INVADERS)
var _drifts: Array[float] = []  # when Jostle's field steps next, soonest first: a fast one sorts its next cycle first (JOSTLE)
var _cannon_rng := RandomNumberGenerator.new()  # the cannons' own draws (THE CANNON)
var _trail: Array[Vector2] = []  # the paddle's height at each step's clock, as far back as Delay looks (THE CANNON)


func _init(p_board: Board, p_stats: Balance, p_seed: int) -> void:
	board = p_board.copy()
	stats = p_stats
	board.grow(int(stats.arena_rows))
	var line := loss_line(board, stats)
	board.schedule(line)
	var base := board.length
	board.length += roundi(board.length * stats.long_field)  # Long Field; 0 stays 0, a pattern with no end
	if board.fills:
		board.densify(board.fills[mini(int(stats.brick_density), board.fills.size() - 1)])
	if board.middle > 0.0 and board.boss_hp > 0 and board.advance:  # on time to the middle from the length before Long Field
		board.advance.first = board.middle - board.laying().reaches(board, base, line)  # its own: schedule paced a copy
	rng.seed = p_seed
	var columns := board.bricks.map(func(b: Brick) -> int: return b.at.x)
	_first = columns.min() if columns else 0
	_rightmost = columns.max() if columns else -1
	_last = board.pattern_end() - 1 if board.length > 0 else _rightmost
	if board.advance and board.advance.waves == LevelMove.Waves.LOCKS and columns:
		_doors = floori(board.slab(_rightmost, _first) / 2.0) + 1  # the rearmost brick is the last door's
	var painted := board.bricks.duplicate()
	for brick in painted:
		if board.repeat > 0 and brick.at.x > _rightmost - board.repeat:  # a seed keeps the painted HP
			_seeds.append([brick.at + Vector2i(board.repeat, 0), brick.copy()])
		_make(brick, brick.at.x)
	_fill(painted)
	if board.boss_hp > 0 and board.repeat > 0 and board.advance and board.advance.lays:
		_laying = board.advance.lays.duplicate()
	elif board.repeat > 0:
		_repeat()  # as if painted
	if board.boss_hp > 0:
		boss = Brick.new(board.boss_hp, board.boss_size())
		boss.boss = true
		boss.depth = maxi(_last - _first, 0)  # Deep Strike counts it as the pattern's last column
		board.put(boss, Vector2i(_laying.start(self) if _laying else board.length, 0))
	if board.advance:  # after the laying starts, which may set it (Laying.start)
		_cycle_at = board.advance.first
	if board.advance and board.advance.waves == LevelMove.Waves.INVADERS:  # a squadron a lane, neighbours sweeping opposite ways
		var lanes := {}
		for b in board.bricks:
			if b != boss:
				lanes.get_or_add(board.advance.lane(b.at.x, _first), []).append(b)
		var order := lanes.keys()
		order.sort()
		for j in order.size():
			enlist(lanes[order[j]], -1 if j % 2 else 1)
	paddle.length = stats.paddle_size
	paddle.thickness = stats.paddle_thickness
	paddle.x = paddle_face(board, stats)
	paddle.y = board.size().y * 0.5
	shield = shield_layers()
	_cannon_rng.seed = p_seed + 1
	var n := int(stats.cannon)
	for i in n:  # in their stack about the paddle's middle, each with its own phases and paces
		var c := Cannon.new()
		c.pos = Vector2(cannon_home(), paddle.y + (i - (n - 1) * 0.5 + _cannon_rng.randf() * 0.5 - 0.25) * CANNON_SPREAD)
		for k in 6:
			c.phases.append(_cannon_rng.randf() * 9.0)
		for k in 4:
			c.paces.append(0.7 + _cannon_rng.randf() * 0.6)
		c.rank = i
		cannons.append(c)
	_spawn(ball_start(board, stats), Vector2.LEFT)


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
	var gone: Array[Brick] = []
	var boss_crossed := false
	var reach := board.reach(clock).x
	for brick in board.bricks_in(Rect2(-reach, 0.0, line + reach, board.size().y)):  # those whose squares are past it
		if brick.place(clock).position.x < line:  # and that have slid past it
			if brick == boss:
				boss_crossed = true
			else:
				gone.append(brick)
	if gone.is_empty():
		return boss_crossed
	for brick in gone:
		board.take(brick)
	paddle.length = maxf(paddle.length - CROSS_TAKE * gone.size(), 0.0)
	paddle_rest = 0.0
	crossed.emit(gone)
	return boss_crossed


## Seconds before a cycle of `move` begins that it is sorted: WAVE_NOTICE, but never more than half the cycle, so on a
## fast one (a column a cycle at 24 rows and more) its waves step in the cycle they were sorted for.
static func notice(move: LevelMove) -> float:
	return minf(WAVE_NOTICE, move.every * 0.5) if move else WAVE_NOTICE


## The x of the loss line on a board (THE LOSS LINE): the column boundary LOSS_LINE to LOSS_LINE + 16 units right of
## the paddle's face, and one column into the grid at least: on 28 rows and more (Arena Size) the wide lane would put it
## on or left of the grid's edge.
static func loss_line(p_board: Board, p_stats: Balance) -> float:
	return maxf(ceilf((paddle_face(p_board, p_stats) + LOSS_LINE) / Board.SQUARE), 1.0) * Board.SQUARE


## Units from the loss line to the paddle-side face of the nearest brick, the boss included, below 0 once one stands
## past it; INF with none. The arena glows the line from it.
func line_gap() -> float:
	var x := INF
	for brick in board.bricks:
		x = minf(x, brick.place(clock).position.x)
	return x - loss_line(board, stats)


## The back wall's x (THE BOSS): the grid's edge, or the boss's back face where it stands as it slides (SLIDES), if
## that is nearer. A broken boss keeps its place, so the wall stays.
func back_wall() -> float:
	if not boss:
		return board.size().x
	return minf(board.size().x, boss.place(clock).end.x)


## The boss's rectangle in units, off the grid too: where it stands, or stood when it broke (Fx draws its kill there).
func boss_rect() -> Rect2:
	return boss.rect()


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
	held = true
	sway = rng.randf() * stats.launch_sway
	_glue()


## Sends the `waiting` ball off along launch_dir(). The first ball's launch (held) starts the opening volley:
## int(stats.multiball) more balls, the first stats.multiball_gap s later and then one every multiball_gap s, each
## from where it left and the same way, announced by ball_added (ONE STEP, 2). A ball come back (RESPAWN) goes
## alone. The ball leaves loaded with Frag charges. Does nothing with no ball waiting.
func launch() -> void:
	var ball := waiting
	if ball == null:
		return
	var dir := launch_dir()
	if held:
		_volley = int(stats.multiball)
		_volley_wait = stats.multiball_gap
		_volley_from = ball.pos
		_volley_dir = dir
	held = false
	waiting = null
	ball.frag_charges = int(stats.frag_charges)
	ball.put(ball.pos, dir)


## Where the waiting ball would leave if launched now. It sways from the highest angle above level to as far below
## and back once every stats.launch_sway seconds, slowing at each end. The highest is LAUNCH_ANGLE, or with the
## Guide (stats.guide > 0) as steep as the minimum angles allow. Without the Guide the minimum angles then apply, so
## the aim skips the few degrees around level; with it the line shows a flat launch, so every angle between is allowed.
func launch_dir() -> Vector2:
	var wave := sin(TAU * sway / stats.launch_sway)
	if stats.guide > 0.0:
		return Vector2.RIGHT.rotated(deg_to_rad((90.0 - stats.min_angle_vertical) * wave))
	return _legal(Vector2.RIGHT.rotated(deg_to_rad(LAUNCH_ANGLE * wave)), Vector2.RIGHT)


## The Guide: the waiting ball's way if launched now, as the ball's centre where it starts, at each bounce and
## where the line ends. The line is stats.guide units long, bounces included. Without stats.guide_bounces it ends
## at the first thing the ball would touch; with it, it ends at the paddle or the open side, where the way depends
## on the player. It goes on through a booster, as the ball would. Empty with no Guide or no ball waiting.
## It is the way with nothing else changing: no blast, split or step of the field is foreseen.
func guide() -> PackedVector2Array:
	var points := PackedVector2Array()
	if waiting == null or stats.guide <= 0.0:
		return points
	var ghost := Ball.new()
	ghost.size = waiting.size
	ghost.put(waiting.pos, launch_dir())
	points.append(ghost.pos)
	var left := stats.guide
	for i in MAX_CONTACTS:
		var hit := Collide.sweep(self, ghost, left)
		var travel := hit.travel if hit else INF
		var go := minf(minf(travel, left), maxf(_to_open_side(ghost), 0.0))
		left -= go
		if go >= travel and hit.brick and hit.brick.booster and lets(hit.brick, ghost.dir) and left > 0.0:  # on through it (BOOSTERS)
			ghost.gone += go
			ghost.pos = ghost.from + ghost.dir * ghost.gone
			ghost.through.append(hit.brick)
			continue
		points.append(ghost.from + ghost.dir * (ghost.gone + go))
		if go < travel or left <= 0.0 or stats.guide_bounces < 1.0 or hit.surface == Hit.Surface.PADDLE:
			break
		ghost.pos = hit.point
		_turn(ghost, hit)
	return points


# Puts the `waiting` ball on the paddle's face: the paddle's centre can reach a wall; the ball stays clear of it.
func _glue() -> void:
	if waiting:
		var half := waiting.size * 0.5
		waiting.put(Vector2(paddle.x + half, clampf(paddle.y, half, board.size().y - half)), Vector2.RIGHT)


## Advances the round by `delta` seconds. The level screen calls this from _physics_process; to freeze the game
## it skips the call. `paddle_target` is where the paddle's centre should go along y, in units: the mouse's y, or
## -INF / INF while a key is held, or paddle.y to stay. A field's time falling inside the step (_due) splits it there,
## so what is due then happens at its time, whatever the step size (TICK RATE).
func step(delta: float, paddle_target: float) -> void:
	if over:
		return
	move_paddle(delta, paddle_target)
	sway += delta
	var end := clock + delta
	while not held and not over:
		var due := _due()
		if due <= clock + TIME_SLOP or due >= end - TIME_SLOP:
			break
		_step(due - clock)
	_step(end - clock if not held else delta)


## The soonest of the round's times still to come (step 4 of ONE STEP): a Shield layer back, the paddle starting to
## grow back, a cycle's sort, a body's step, a lock or switch, Jostle's step, a squadron's tick and a ghost's landing.
func _due() -> float:
	var due := minf(minf(_cycle_at - notice(board.advance), _advance_at), minf(_lock_at, _relay_at))
	if _drifts:
		due = minf(due, _drifts[0])
	for b in _ghosts:
		due = minf(due, b.slid_at + b.slid_for)
	if _lays:
		due = minf(due, _lays[0][0])
	for s in _squads:  # an Invaders squadron's tick (INVADERS)
		due = minf(due, s.next)
	if shield < shield_layers():
		due = minf(due, clock + stats.shield_recharge - shield_charge)
	if paddle.length < stats.paddle_size and paddle_rest < stats.paddle_regen_delay:
		due = minf(due, clock + stats.paddle_regen_delay - paddle_rest)
	if board.reach(clock) != Vector2.ZERO:  # a slide's next TICK (Brick.slide)
		due = minf(due, Brick.tick(clock) + Brick.TICK)
	return due


# Steps 2 to 6 of ONE STEP, for `delta` s of the step.
func _step(delta: float) -> void:
	if over:
		return
	var shifted := false
	var boss_crossed := false
	if not held:
		for shard in shards.duplicate():  # a copy: a shard that lands leaves `shards`
			_fly(shard, delta)
		for ball in balls.duplicate():  # a copy: a lost or taken ball leaves `balls`
			if ball != waiting:
				_move(ball, delta)
				_gone = 0.0
				if hole and not hole.exit and ball in balls:
					_pull(ball, delta)
		if _volley > 0:
			_volley_wait -= delta
			if _volley_wait < TIME_SLOP:
				_volley -= 1
				_volley_wait += stats.multiball_gap
				ball_added.emit(_spawn(_volley_from, _volley_dir))
		if balls and waiting == null and balls.size() + _volley + (hole.held.size() if hole else 0) <= int(stats.multiball):  # RESPAWN
			_respawn += delta
			if _respawn >= stats.respawn_time - TIME_SLOP:
				_respawn = 0.0
				_respawn_ball()
		else:
			_respawn = 0.0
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
			var growing := minf(delta, paddle_rest - stats.paddle_regen_delay)  # the step's time past the delay
			if growing > TIME_SLOP:
				paddle.length = minf(paddle.length + stats.paddle_regen * stats.paddle_size * growing, stats.paddle_size)
		while _chain and _chain[0][0] <= clock + TIME_SLOP:  # what lands queues only past clock: the loop ends
			_chain.pop_front()[1].call()
		for b: Brick in _ghosts.duplicate():  # before any move, which would start its slide again (Jostle's ends as the next step starts)
			if b.slid_at + b.slid_for <= clock + TIME_SLOP:  # a ghost the boss laid is in its place (THE BOSS)
				_ghosts.erase(b)
				board.land(b)
		if mini(_knock, moved) > 0:  # 297: never back past where the field began
			_push(-mini(_knock, moved))
		_knock = 0
		if _cycle_at - notice(board.advance) <= clock + TIME_SLOP:
			_sort()
		if board.advance:
			shifted = _advance() or _shifted
			_shifted = false
			if _lock_at <= clock + TIME_SLOP:
				_lock(1)
			if _relay_at <= clock + TIME_SLOP:
				_lock(0)
			if _lock_to:
				_snap(delta)
			if _squads:
				shifted = _march() or shifted
			while _drifts and _drifts[0] <= clock + TIME_SLOP:
				_drifts.pop_front()
				_drift()
				shifted = true
			if board.loose:
				shifted = _jostle(delta) or shifted
		while _lays and _lays[0][0] <= clock + TIME_SLOP:  # into the room the steps due now open (lay_at, sprout)
			var due: Array = _lays.pop_front()
			due[1].call(due[0])
		if hole:
			_hole_step()
		if cannons:
			_move_cannons(delta)
		if board.reach(clock) != Vector2.ZERO:
			_nudge()
			shifted = true  # what slides may slide past the loss line
		if shifted:
			boss_crossed = _cross()
	if board.bricks.is_empty() or (boss and boss.hp <= 0):
		_end(End.CLEARED)
	elif boss_crossed:
		_end(End.LINE)
	elif balls.is_empty() and _volley == 0 and _chain.is_empty() and shards.is_empty() and hole == null:
		if _winds < int(stats.second_wind):  # Second Wind: the last ball comes back, as a respawn does
			_winds += 1
			_respawn_ball()
		else:
			_end(End.BALL_LOST)


# A ball come back (RESPAWN, Second Wind): it waits on the paddle, announced by ball_added.
func _respawn_ball() -> void:
	waiting = _spawn(Vector2.ZERO, Vector2.RIGHT)
	_glue()
	ball_added.emit(waiting)


## Step 1 of step() alone: the paddle moves toward `paddle_target` at stats.paddle_speed, and nothing else moves.
func move_paddle(delta: float, paddle_target: float) -> void:
	# Only the centre stays on the board: half the paddle can go past a wall, so the edges are easy to aim at.
	paddle.y = clampf(move_toward(paddle.y, paddle_target, stats.paddle_speed * delta), 0.0, board.size().y)
	_glue()


## A ball's speed in units per second: stats.ball_speed + ball.boost, except that a ball heading for the paddle
## (dir.x < 0) on the paddle's side of the Return Lane's edge goes at most return_cap(). _move stops a ball at the
## edge to change it there, so it steps, not eases; a ball heading away goes at full speed anywhere.
func speed_of(ball: Ball) -> float:
	var speed := stats.ball_speed + ball.boost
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


## Seconds a One-Way booster cools after a bounce with `copies` One-Way copies (BOOSTERS), INF with none.
static func booster_cooldown(copies: float) -> float:
	return INF if copies < 1.0 else BOOSTER_COOL.x - BOOSTER_COOL.y * (copies - 1.0)


## True if a ball moving along `dir` passes through the booster `brick` now: it has no One-Way, the ball moves away
## from the paddle, or the booster is cooling (BOOSTERS).
func lets(brick: Brick, dir: Vector2) -> bool:
	return stats.booster_one_way < 1.0 or dir.x > 0.0 or clock + _gone < brick.open_until  # at the contact, not the step's start (TICK RATE)


## The damage of a ball's hit before a crit: stats.damage times 1 + stats.damage_percent, times 1 +
## stats.combo_damage per step of the running combo's multiplier above 1 (docs/design/bricks.md, "Damage").
func ball_damage() -> float:
	return stats.damage * (1.0 + stats.damage_percent) * (1.0 + stats.combo_damage * (combo.multiplier - 1))


## `share` for every `per` level bricks broken this round (Rampage, Boss Damage II: A BALL'S HIT); 0 with no share.
func _per_broken(share: float, per: float) -> float:
	return share * floorf(tally.broken / per) if share > 0.0 else 0.0


## Gives `brick` one hit of `damage`, as described at the top. Does nothing if it is not on the board.
## `dir` is passed on to brick_broken. The order of several calls is the order they were made in. `extras` holds the
## share of `damage` each extra source added (A BALL'S HIT), tallied apart from the cause's (Tally.damage).
func hit_brick(brick: Brick, cause: Cause, dir: Vector2, damage := 1.0, extras := {}) -> void:
	if not board.holds(brick):
		return
	var taken := minf(1.0 if brick.splitter or brick.booster else damage, brick.hp)
	brick.hp -= taken
	var own := taken
	for source: StringName in extras:
		if extras[source] <= 0.0:
			continue
		tally.dealt(source, taken * extras[source], brick == boss)
		own -= taken * extras[source]
	tally.dealt(SOURCES[cause], own, brick == boss)
	if brick.core:
		if brick.hp <= 0.0:
			tally.gold += 1 + int(stats.vault_gold)
	else:
		if stats.combo_rank >= 1.0:
			if combo.add(stats, _gone):
				combo_changed.emit(0, 1)
			combo_changed.emit(combo.count, combo.multiplier)
		var worth := Coins.worth(brick, board, stats) if brick.hp <= 0.0 else 0
		tally.hit(combo, worth)
		if worth and _rolls(stats.gilded):  # Gilded Bricks: a break that pays coins (VAULTS)
			tally.gold += 1
	if brick.hp > 0:
		coins = Coins.total(tally, stats)
		brick_hit.emit(brick, brick.hp, cause)
		return
	board.take(brick)
	if brick != boss:
		tally.broken += 1
		if brick.shove:
			_knock += 1 + int(stats.shove_force)
		if brick.halves:
			_halve(brick)
	var paid := Coins.total(tally, stats) - coins
	coins += paid
	brick_broken.emit(brick, cause, dir, paid)


## A splitter with halves to leave broke (SPLITTERS): its top and bottom halves, each with half its HP, full, and
## no halves of their own, take its place.
func _halve(brick: Brick) -> void:
	var size := brick.shape[0].size
	var half := Vector2i(size.x, size.y >> 1)
	for k in 2:
		var piece := brick.copy()
		piece.shape = [Rect2i(Vector2i.ZERO, half)]
		piece.hp = brick.max_hp * 0.5
		piece.max_hp = piece.hp
		piece.halves = false
		board.put(piece, brick.at + Vector2i(0, half.y * k))


## An explosion from the brick cell `cell`: a square centred on the cell's centre, reaching `reach` units from it
## on every side. A brick is hit if one of its squares overlaps that square; touching edges do not count. At a reach
## of 64 (4 squares of 16) that is 4 columns to each side and 1 brick row above and below; every 32 more adds 2
## columns, and a brick row each 64. See explode().
func blast(cell: Vector2i, reach: float, damage := 1.0) -> void:
	explode((Vector2(cell) + Vector2(0.5, 0.5)) * Board.BRICK, reach, damage)


## An explosion at `centre`, a square reaching `reach` units from it on every side: emits `exploded`, then gives each
## brick it overlaps a proc's hit of `damage` with Cause.BLAST (PROCS AND CHAINS); an explosive brick one of them
## breaks goes off for `damage` too (_hit).
func explode(centre: Vector2, reach: float, damage := 1.0) -> void:
	var hit := board.bricks_in(Rect2(centre, Vector2.ZERO).grow(reach))
	exploded.emit(centre, reach, hit)
	var crates := {}
	for b in hit:
		if b.crate and not crates.has(b.crate):
			crates[b.crate] = true
			_shove(b.crate, centre, centre.direction_to(b.crate.pos) * BLAST_KNOCK)
	for b in hit:
		var away := Board.point(b, centre) - centre
		_hit(b, Cause.BLAST, away.normalized() if away else Vector2.RIGHT, damage, damage)


## An explosive brick of `size` squares a side goes off at `at` for `damage` (PROCS AND CHAINS): its blast, and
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
		var out := fragment_out(stats.explosion_reach, size, rng.randf_range(FRAGMENT_GO.x, FRAGMENT_GO.y))
		f.to = (at + way * out / maxf(absf(way.x), absf(way.y))).clamp(Vector2.ZERO, Vector2(back_wall(), board.size().y))
		f.size = size >> 1
		f.at = clock + FRAGMENT_FLY
		fragments.append(f)
		_go(false, _land_fragment.bind(f, damage), FRAGMENT_FLY)


func _land_fragment(f: Fragment, damage: float) -> void:
	fragments.erase(f)
	_detonate(f.to, f.size, damage)


## A hit of `damage` on `brick` going along `dir` (PROCS AND CHAINS), 1 + stats.boss_damage + Boss Damage II's
## (stats.boss_rampage a step of bricks broken) times that on the boss, its extras tallied as &"boss" and &"boss_rampage". An explosive brick it breaks goes off for `blast_damage`: at once if `now` (a ball's
## hit), else CHAIN_DELAY s later. A burning brick it breaks spreads. A brick off the grid is out of reach (Board.in_view).
func _hit(brick: Brick, cause: Cause, dir: Vector2, damage: float, blast_damage: float, now := false,
		extras := {}) -> void:
	if not board.holds(brick) or not board.in_view(brick):  # gone, or pushed off the grid (KNOCKBACK) before it landed
		return
	var rampage := _per_broken(stats.boss_rampage, stats.boss_rampage_bricks) if brick == boss else 0.0
	if brick == boss and stats.boss_damage + rampage > 0.0:
		var by := 1.0 + stats.boss_damage + rampage
		var shares := {&"boss": stats.boss_damage / by, &"boss_rampage": rampage / by}
		for source: StringName in extras:
			shares[source] = extras[source] / by
		extras = shares
		damage *= by
	hit_brick(brick, cause, dir, damage, extras)
	if brick.hp > 0.0:
		return
	var at := brick.rect().get_center()
	if brick.explosive:
		_go(now, _detonate.bind(at, brick.shape[0].size.x, blast_damage))
	if brick.burn > 0.0:
		_spread(brick, brick.burn)
	if brick.splitter and cause != Cause.BALL and not brick.halves and balls.size() < MAX_BALLS:
		var half := Vector2.ONE * stats.ball_size * 0.5  # where it stood as it slid (SLIDES), on the grid
		add_ball(brick.place(clock).get_center().clamp(half, board.size() - half), dir)


## `ball` hit the splitter `brick` coming along `dir`, and has bounced (SPLITTERS): a new ball goes on along `dir`
## out of the far side of the brick, whether or not anything still stands there. If there is no room there (a brick
## or a wall), it leaves the near side, mirrored to the bounced ball along the face, SPLIT_APART ball sizes from it
## along the face the way it goes; with no room that way either, as far the other way, going the ball's way. It is
## on the ball only with no room for any of those, so a bounce that sends the two the same way leaves them apart (109).
func _split(ball: Ball, brick: Brick, dir: Vector2) -> void:
	if balls.size() >= MAX_BALLS:
		return
	var axis := Vector2(1, 0) if signf(ball.dir.x) != signf(dir.x) else Vector2(0, 1)  # x flipped: a side face
	var near := ball.dir.reflect(axis)
	var along := Vector2(axis.y, axis.x) * signf(near.dot(Vector2(axis.y, axis.x)))
	var apart := along * SPLIT_APART * ball.size
	var reach := board.reach(clock)
	var spots := [[ball.pos - 2.0 * axis * (ball.pos - brick.place(clock).get_center()).dot(axis), dir],
			[ball.pos + apart, near], [ball.pos - apart, ball.dir]]
	for spot: Array in spots:
		var box := Rect2(spot[0] - Vector2.ONE * ball.size * 0.5, Vector2.ONE * ball.size).grow(-Collide.SKIN)
		if board.grid().encloses(box) and not board.bricks_in(box.grow_individual(reach.x, reach.y, reach.x, reach.y)).any(
				func(b: Brick) -> bool: return b.place(clock).intersects(box)):  # where each stands as it slides (SLIDES)
			add_ball(spot[0], spot[1], ball.boost)
			return
	add_ball(ball.pos, near, ball.boost)  # ponytail: no room anywhere (1 split in 300 in the 109 probe): on it; more spots if that shows


## True at chance `p`: one rng draw, none for a chance of 0.
func _rolls(p: float) -> bool:
	return p > 0.0 and rng.randf() < p


## `ball`'s hit of `base` damage on `brick` at `point` rolls Chain Lightning, then Frag, then Burn (PROCS AND
## CHAINS). An arc's first jump comes CHAIN_DELAY s later, the shards SHARD_WAIT s later.
func _roll(ball: Ball, brick: Brick, base: float, point: Vector2) -> void:
	if stats.lightning_chance > 0.0 and _rolls(stats.lightning_chance + ball.static_charge):
		var struck: Array[Brick] = [brick]
		_go(false, _arc.bind(point, struck, int(stats.arc_jumps), base))
	if ball.frag_charges > 0:
		ball.frag_charges -= 1
		frag_spent.emit(ball)
		_go(false, _throw.bind(ball, brick, base), SHARD_WAIT)
	if stats.burn > 0.0 and combo.multiplier >= stats.burn_threshold:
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
	if brick.burn > 0.0 or not board.holds(brick):
		return
	brick.burn = base
	caught.emit(brick)
	_go(false, _tick.bind(brick, BURN_TICKS), BURN_GAP)


## A tick of the burn on `brick`, with `left` to go, this one included (PROCS AND CHAINS).
func _tick(brick: Brick, left: int) -> void:
	if not board.holds(brick):
		return  # it broke, and spread as it did
	_hit(brick, Cause.BURN, Vector2.UP, brick.burn * stats.burn_damage * BURN_SHARE, brick.burn * stats.explosion_damage)
	if left > 1 and brick.hp > 0.0:
		_go(false, _tick.bind(brick, left - 1), BURN_GAP)
	else:
		brick.burn = 0.0


## The burning `brick` broke (PROCS AND CHAINS): each brick in view sharing an edge with it catches CHAIN_DELAY s
## later, for `base`; the boss once.
func _spread(brick: Brick, base: float) -> void:
	var rect := brick.rect()
	var near := board.bricks_in(rect.grow_individual(1.0, 0.0, 1.0, 0.0))  # beside it in its rows, then its columns
	near.append_array(board.bricks_in(rect.grow_individual(0.0, 1.0, 0.0, 1.0)))
	for b in near:
		_go(false, _ignite.bind(b, base))
	spread.emit(brick, near)


## An arc's jump (PROCS AND CHAINS), with `left` jumps to go, this one included, and `struck` the bricks it has
## struck, the last the one it jumps from, for `base` the damage of the ball's hit that started it. It jumps from
## that brick's Board.point near `near` (the ball's hit, then where the jump before landed) to a random brick on the
## grid whose Board.point from there is ARC_REACH away, centre to centre, that it has not struck. The boss grounds
## it: in view and at most ARC_REACH.y away (from itself always, struck or not), the jump goes to the boss, for every
## jump left at once, and the arc ends (no draw).
func _arc(near: Vector2, struck: Array[Brick], left: int, base: float) -> void:
	var from := Board.point(struck.back(), near)
	var to := boss
	var grounds := board.holds(boss) and board.in_view(boss) and from.distance_to(Board.point(boss, from)) <= ARC_REACH.y
	if not grounds:
		var reach: Array[Brick] = []
		for brick in board.bricks:
			var way := from.distance_to(Board.point(brick, from))
			if way >= ARC_REACH.x and way <= ARC_REACH.y and board.in_view(brick) and board.holds(brick) and not struck.has(brick):
				reach.append(brick)
		if reach.is_empty():
			return
		to = reach[rng.randi_range(0, reach.size() - 1)]
	var at := Board.point(to, from)
	struck.append(to)
	arced.emit(from, at, struck.size() == 2)
	# ponytail: grounded from the boss itself, from == at: a bolt of no length, its node and shake only. A short
	# bolt into the boss if that reads as nothing on screen.
	var dir := from.direction_to(at) if at != from else Vector2.RIGHT
	_hit(to, Cause.ARC, dir, base * stats.lightning_damage * (left if grounds else 1), base * stats.explosion_damage)
	if left > 1 and not grounds:
		_go(false, _arc.bind(at, struck, left - 1, base))


## Frag from `ball`, wherever it is now (PROCS AND CHAINS), for its hit of `base` on `thrower`, then frag_thrown.
func _throw(ball: Ball, thrower: Brick, base: float) -> void:
	_frag(ball.pos, thrower, base)
	frag_thrown.emit(ball)


## Frag's shards from `at`, for a hit of `base` on `thrower`: evenly round a circle at a random turn, into `shards`.
## They fly through `thrower` while it stands.
func _frag(at: Vector2, thrower: Brick, base: float) -> void:
	var n := int(stats.frag_shards)
	var turn := rng.randf() * TAU
	for i in n:
		var shard := Shard.new()
		shard.pos = at
		shard.dir = Vector2.from_angle(turn + TAU * i / n)
		shard.left = SHARD_REACH
		shard.base = base
		shard.thrower = thrower
		shards.append(shard)


## Moves a shard `delta` s along its way (PROCS AND CHAINS), swept as a point, so no step size passes a brick. A
## brick the field moved onto it is the first it meets.
func _fly(shard: Shard, delta: float) -> void:
	var here := Board.square_at(shard.pos)
	var under: Brick = board.squares.get(here)
	if not under and board.loose:
		under = board.loose_at(shard.pos)
	var skip := shard.thrower.rect() if shard.thrower else Rect2()  # it, or its halves (SPLITTERS)
	if under and not skip.encloses(under.rect()) and board.grid().has_point(shard.pos):
		_land(shard, under)
		return
	var go := minf(SHARD_SPEED * delta, shard.left)
	shard.left -= go
	var bottom := board.size().y
	var back := back_wall()
	var side := -board.lane()
	var sq := Board.SQUARE
	while true:
		var d := shard.dir
		var to := shard.pos + d * go
		# The nearest square of a brick it enters, of the squares the move crosses.
		var t := INF
		var met: Brick = null
		var first := Board.square_at(shard.pos.min(to)).max(Vector2i.ZERO)
		var last := Board.square_at(shard.pos.max(to)).min(Vector2i(board.cols - 1, board.rows * 2 - 1))
		for x in range(first.x, last.x + 1):
			for y in range(first.y, last.y + 1):
				var b: Brick = board.squares.get(Vector2i(x, y))
				if b and not skip.encloses(b.rect()):
					var e := Collide._slab(x * sq, y * sq, (x + 1) * sq, (y + 1) * sq, shard.pos, d, 0.0)
					if e < t:
						t = e
						met = b
		var crated := Collide.crates(board, shard.pos, d, 0.0, go, 0.0, func(b: Brick) -> bool: return skip.encloses(b.rect())) \
				if board.loose else INF  # a loose crate's (JOSTLE)
		if crated < t:
			t = crated
			met = Collide._met
		var wall := INF if d.y == 0.0 else ((0.0 if d.y < 0.0 else bottom) - shard.pos.y) / d.y
		var out := INF if d.x == 0.0 else ((back if d.x > 0.0 else side) - shard.pos.x) / d.x
		if t <= minf(go, minf(wall, out)):
			shard.pos += d * t
			_land(shard, met)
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


## A shard meets `brick` (PROCS AND CHAINS): its proc hit, then `shard_hit` (a blast it sets off only queues, so
## nothing lands in between).
func _land(shard: Shard, brick: Brick) -> void:
	shards.erase(shard)
	_hit(brick, Cause.SHARD, shard.dir, shard.base * stats.frag_damage, shard.base * stats.explosion_damage)
	shard_hit.emit(brick, shard.pos, shard.dir)


## A Black hole opens where `ball` is, for `base`, the damage of its hit (THE BLACK HOLE), and takes it in.
func _open_hole(ball: Ball, base: float) -> void:
	hole = Hole.new()
	hole.pos = ball.pos
	hole.base = base
	hole.open = true
	hole.opened = clock
	hole.next = clock + HOLE_PULSE
	hole_opened.emit(hole)
	_take(ball)


## The entry hole takes `ball` in (THE BLACK HOLE): held, it grows the hole and sets its end on, unless Rebirth `made` it.
func _take(ball: Ball, made := false) -> void:
	balls.erase(ball)
	ball.dir = _legal(ball.dir)
	ball.streak = 0
	hole.held.append(ball)
	if not made:
		hole.size = minf(hole.size + stats.black_hole_growth, HOLE_MOST)
		hole.ends = clock + HOLE_LIFE
	hole_took.emit(ball)


## A free `ball`, after its move of `delta` s, near the entry hole (THE BLACK HOLE): taken in if its square touches the
## hole's, else turned toward its centre within its pull.
func _pull(ball: Ball, delta: float) -> void:
	if ball.rect().intersects(hole.rect()):
		_take(ball)
		return
	var to := hole.pos - ball.pos
	var d := to.length()
	if d >= hole.pull() or ball.through:  # ponytail: put() would forget the boosters it is passing through; pulled once it is out
		return
	var off := ball.dir.angle_to(to)
	var turn := minf(absf(off), HOLE_PULL * (1.0 - d / hole.pull()) * speed_of(ball) * delta)
	ball.put(ball.pos, ball.dir.rotated(signf(off) * turn))


## The Black hole's pulses, end, opening, firing and collapse, as each is due (THE BLACK HOLE; ONE STEP, 4).
func _hole_step() -> void:
	if not hole.exit:
		while hole.next <= clock + TIME_SLOP:
			hole.next += HOLE_PULSE
			_pulse()
		if hole.ends <= clock + TIME_SLOP:
			_close()
		return
	if not hole.open:
		if hole.opened > clock + TIME_SLOP:
			return
		_place_exit()
		hole.open = true
		hole_opened.emit(hole)
	while hole.held and hole.next <= clock + TIME_SLOP:
		var ball: Ball = hole.held.pop_front()
		ball.put(hole.edge(ball.dir), ball.dir)
		balls.append(ball)
		hole.next += EXIT_GAP
		if hole.held.is_empty():
			hole.ends = clock + EXIT_END
		hole_fired.emit(ball)
	if hole.ends <= clock + TIME_SLOP:
		var exit := hole
		hole = null
		hole_closed.emit(exit)


## A pulse of the entry hole (THE BLACK HOLE): a proc hit on each body within its reach. Each it breaks grows it, and
## with Rebirth every HOLE_REBIRTH-th becomes a ball, held.
func _pulse() -> void:
	for b in board.bricks_in(Rect2(hole.pos, Vector2.ZERO).grow(hole.reach())):
		if not board.holds(b):
			continue
		var at := b.rect().get_center()
		_hit(b, Cause.HOLE, at.direction_to(hole.pos), hole.base * HOLE_BITE, hole.base * stats.explosion_damage)
		if board.holds(b) or b == boss:
			continue
		hole.eaten += 1
		hole.size = minf(hole.size + stats.black_hole_accretion, HOLE_MOST)
		if stats.black_hole_rebirth > 0.0 and hole.eaten % HOLE_REBIRTH == 0 and hole.held.size() < HOLE_HELD:
			_take(_ball(at, at.direction_to(hole.pos)), true)


## The entry hole's end (THE BLACK HOLE): it closes, its blast is due HOLE_BLAST_WAIT s on, and `hole` is its exit,
## due EXIT_WAIT s on.
func _close() -> void:
	var entry := hole
	_go(false, _hole_blast.bind(entry.pos, entry.reach() * 2.0, entry.base), HOLE_BLAST_WAIT)
	hole = Hole.new()
	hole.exit = true
	hole.held = entry.held
	hole.opened = clock + EXIT_WAIT
	hole.next = hole.opened + EXIT_FIRST
	hole_closed.emit(entry)


## The entry hole's blast (THE BLACK HOLE): a proc hit of `base` on every body within `reach` of `at`.
func _hole_blast(at: Vector2, reach: float, base: float) -> void:
	for b in board.bricks_in(Rect2(at, Vector2.ZERO).grow(reach)):
		var away := Board.point(b, at) - at
		_hit(b, Cause.HOLE, away.normalized() if away else Vector2.RIGHT, base, base * stats.explosion_damage)


## Places the exit (THE BLACK HOLE): EXIT_ZONE of the arena's width in front of back_wall(), or of the boss's face
## with the boss in view, at a random point whose square, grown by a ball, holds no body, in EXIT_TRIES tries, else
## the last. A ball fired from its edge starts clear of the walls.
func _place_exit() -> void:
	var wide := (board.size().x + board.lane()) * EXIT_ZONE
	var end := boss_rect().position.x if boss and board.in_view(boss) else back_wall()
	var room := hole.half() + stats.ball_size
	for i in EXIT_TRIES:
		hole.pos = Vector2(rng.randf_range(end - wide + room, end - room), rng.randf_range(room, board.size().y - room))
		if board.bricks_in(hole.rect().grow(stats.ball_size)).is_empty():
			return


## True if `cannon` is behind the paddle's length (THE CANNON): a paddle hit now fires it.
func in_reach(cannon: Cannon) -> bool:
	return absf(cannon.pos.y - paddle.y) <= paddle.length * 0.5


## The x the cannons drift about (THE CANNON), CANNON_X from the open side.
func cannon_home() -> float:
	return -board.lane() + CANNON_X


## A paddle hit at `at` along y (THE CANNON): each cannon in reach fires, nearest the hit first, CANNON_STAGGER s apart.
func _fire_cannons(at: float) -> void:
	var ready := cannons.filter(in_reach)
	ready.sort_custom(func(a: Cannon, b: Cannon) -> bool: return absf(a.pos.y - at) < absf(b.pos.y - at))
	for i in ready.size():
		_go(false, _fire.bind(ready[i]), CANNON_STAGGER * i)


## `cannon` fires (THE CANNON): it kicks back, `cannon_fired`, then each body its Rail met takes its hit, and the first
## int(stats.frag_charges) of them, with Cannon Frag, throw Frag's shards from where it met them.
func _fire(cannon: Cannon) -> void:
	var dir := Vector2.from_angle(cannon.angle)
	cannon.vel -= dir * CANNON_KICK
	cannon.fired = clock
	var base := ball_damage() * stats.cannon_damage
	var rail := _rail(cannon.muzzle(), dir, int(stats.cannon_pierce))
	cannon_fired.emit(cannon, rail[0])
	var charges := int(stats.frag_charges) if stats.cannon_frag > 0.0 else 0
	for i in rail[1].size():
		var met: Array = rail[1][i]  # the body, where the Rail met it, the way it was going
		_hit(met[0], Cause.CANNON, met[2], base, base * stats.explosion_damage)
		if i < charges:
			_go(false, _frag.bind(met[1], met[0], base), SHARD_WAIT)


## A Rail from `from` along `dir` (THE CANNON), off the top and bottom walls up to RAIL_BOUNCES times, until it has met
## `pierce` bodies or reaches the back wall: [its way, from `from` to where it ended, and the bodies it met in that
## order, each [the body, where the Rail met it, the way it was going]]. It walks the squares column by column.
func _rail(from: Vector2, dir: Vector2, pierce: int) -> Array:
	var way := PackedVector2Array([from])
	var met: Array[Array] = []
	var seen: Dictionary[Brick, bool] = {}
	var sq := Board.SQUARE
	for leg in RAIL_BOUNCES + 1:
		var out := (back_wall() - from.x) / dir.x
		var wall := INF if dir.y == 0.0 else ((0.0 if dir.y < 0.0 else board.size().y) - from.y) / dir.y
		var length := minf(out, wall)
		var on: Dictionary[Brick, float] = {}  # each body the leg crosses, and how far along it it enters
		for x in range(maxi(floori(from.x / sq), 0), mini(floori((from.x + dir.x * length) / sq), board.cols - 1) + 1):
			var y0 := from.y + dir.y * clampf((x * sq - from.x) / dir.x, 0.0, length)
			var y1 := from.y + dir.y * clampf(((x + 1) * sq - from.x) / dir.x, 0.0, length)
			for y in range(maxi(floori(minf(y0, y1) / sq), 0), mini(floori(maxf(y0, y1) / sq), board.rows * 2 - 1) + 1):
				var b: Brick = board.squares.get(Vector2i(x, y))
				if b and not seen.has(b):
					var t := Collide._slab(x * sq, y * sq, (x + 1) * sq, (y + 1) * sq, from, dir, 0.0)
					if t <= length:
						on[b] = minf(on.get(b, INF), t)
		var order := on.keys()
		order.sort_custom(func(a: Brick, b: Brick) -> bool: return on[a] < on[b])
		for b: Brick in order:
			seen[b] = true
			met.append([b, from + dir * on[b], dir])
			if met.size() >= pierce:
				way.append(met.back()[1])
				return [way, met]
		from += dir * length
		way.append(from)
		if out <= wall:
			break
		dir.y = -dir.y
	return [way, met]


## The cannons move a step of `delta` (THE CANNON), as 279 round 4's mockup moves them.
func _move_cannons(delta: float) -> void:
	var n := cannons.size()
	var near := cannons.duplicate()
	near.sort_custom(func(a: Cannon, b: Cannon) -> bool: return absf(a.pos.y - paddle.y) < absf(b.pos.y - paddle.y))
	for i in n:
		near[i].rank += (i - near[i].rank) * minf(1.0, delta * 2.0)
	_trail.append(Vector2(clock, paddle.y))
	while _trail.size() > 2 and _trail[1].x < clock - CANNON_DELAY * n:
		_trail.pop_front()
	var height := board.size().y
	var home := cannon_home()
	for i in n:
		var c := cannons[i]
		var mark := _paddle_was(CANNON_DELAY * c.rank) + (i - (n - 1) * 0.5) * CANNON_SPREAD
		for w in CANNON_WAVES.size():
			mark += CANNON_WAVES[w].x * sin(clock * CANNON_WAVES[w].y * c.paces[w] + c.phases[w])
		var follow := CANNON_FOLLOW * pow(1.0 - CANNON_LAG, c.rank)
		c.vel.y += (follow * (clampf(mark, 0.0, height) - c.pos.y) - CANNON_DAMPING * c.vel.y
				+ CANNON_FLOAT * sin(clock * 1.3 * c.paces[3] + c.phases[3])) * delta
		c.vel.y = clampf(c.vel.y, -CANNON_SPEED, CANNON_SPEED)
		c.pos.y += c.vel.y * delta
		var lean := clampf(c.vel.y * CANNON_LEAN, -0.35, 0.35) + CANNON_ROCK * sin(clock * 0.8 * c.paces[1] + c.phases[4])
		c.spin += (CANNON_SWING.x * (lean - c.angle) - CANNON_SWING.y * c.spin) * delta
		c.angle += c.spin * delta
		if absf(c.angle) > CANNON_TILT:
			c.angle = signf(c.angle) * CANNON_TILT
			c.spin *= -0.5
		var drift := home + 5.0 * sin(clock * 0.2 * c.paces[2] + c.phases[5])
		c.vel.x += (CANNON_SIDE.x * (drift - c.pos.x) - CANNON_SIDE.y * c.vel.x) * delta
		c.pos.x += c.vel.x * delta
		if absf(c.pos.x - home) > CANNON_DRIFT:
			c.pos.x = home + signf(c.pos.x - home) * CANNON_DRIFT
			c.vel.x *= -0.7
		var half := c.half()
		if c.pos.y < half or c.pos.y > height - half:  # off a wall, its tilt knocked
			c.vel.y = absf(c.vel.y) * 0.9 * (1.0 if c.pos.y < half else -1.0)
			c.pos.y = clampf(c.pos.y, half, height - half)
			c.spin += (_cannon_rng.randf() - 0.5) * 2.0
	var by := cannons.duplicate()
	by.sort_custom(func(a: Cannon, b: Cannon) -> bool: return a.pos.y < b.pos.y)
	for k in 4:  # neighbours by height bounce apart as they close; a tilted pair needs more room, 32 units a radian
		for i in n - 1:
			var a: Cannon = by[i]
			var b: Cannon = by[i + 1]
			var over := CANNON_SIZE.y + 2.0 + 32.0 * absf(sin(a.angle - b.angle)) - (b.pos.y - a.pos.y)
			if over <= 0.0:
				continue
			a.pos.y -= over * 0.5
			b.pos.y += over * 0.5
			var close := a.vel.y - b.vel.y
			if close > 0.0:
				var push := (1.0 + CANNON_BOUNCE) * close * 0.5 + 4.0 + _cannon_rng.randf() * 6.0
				var spin := (-1.0 if _cannon_rng.randf() < 0.5 else 1.0) * minf(1.2, close * 0.02)
				a.vel.y -= push
				b.vel.y += push
				a.spin += spin
				b.spin -= spin
				a.vel.x += (_cannon_rng.randf() - 0.5) * close * 0.4
				b.vel.x += (_cannon_rng.randf() - 0.5) * close * 0.4


## Where the paddle was `ago` s before now (THE CANNON, Delay), as far back as _trail goes.
func _paddle_was(ago: float) -> float:
	var i := _trail.bsearch_custom(Vector2(clock - ago, 0.0), func(e: Vector2, at: Vector2) -> bool: return e.x <= at.x)
	return _trail[maxi(i - 1, 0)].y


## Sorts a moving level's next cycle into waves (MOVING LEVELS): each body's next step, by where it stands in the
## pattern once it has made every step it owes.
func _sort() -> void:
	_repeat()
	var move := board.advance
	var spans: Dictionary[Brick, Rect2i] = {}  # each body's squares, its columns as painted
	var front := 1 << 30  # the frontmost lane and the rearmost column of squares of any body (LevelMove.wave_at)
	var rear := -front
	for b in board.bricks:
		b.owed = _owes(b)  # ponytail: a step of the cycle before still to come is owed now; every level's waves fit in a cycle
		_owing = _owing or b.owed > 0  # and taken now (_advance), so a sweep running past the notice (Stairs from level 5's pace) ends at once; time waves across cycles if that shows
		var r := b.rect()
		var span := Rect2i(Board.square_at(r.position) + Vector2i(moved - b.owed, 0), Vector2i(r.size / Board.SQUARE))
		spans[b] = span
		front = mini(front, move.lane(span.end.x - 1, _first))
		rear = maxi(rear, move.lane(span.end.x - 1, _first))
	@warning_ignore("integer_division")
	var cycle := moved / move.by
	for b in spans:
		if move.waves == LevelMove.Waves.INVADERS and b == boss:  # it banks no step (INVADERS)
			b.owed = 0
		b.next_at = _cycle_at + move.wave_at(spans[b], _first, front, rear, board.repeat, board.rows * 2, cycle)
		_advance_at = minf(_advance_at, b.next_at)
	if move.waves == LevelMove.Waves.LOCKS:
		if _turns(cycle):
			_lock_at = _cycle_at
	elif move.waves == LevelMove.Waves.TEETH:
		_lock_at = _cycle_at + move.every * 0.5
	elif move.waves == LevelMove.Waves.JOSTLE:
		_drifts.append(_cycle_at)
	moved += move.by
	if _laying and boss.at.x - boss.owed > board.cols * 0.5:  # it lays nothing more once its front is at the middle
		_boss_by = _laying.step(self)
		if _boss_by == 0:
			boss.next_at = INF
	else:
		_laying = null
		_boss_by = move.by
	if move.ladder and boss and _boss_by > 0:  # half with the first set, the rest with its own wave, the later (LevelMove.ladder)
		_boss_then = ceili(_boss_by * 0.5)
		_boss_by -= _boss_then
		boss.next_at -= absf(move.apart)
		_advance_at = minf(_advance_at, boss.next_at)
	_cycle_at += move.every
	_held = false


## A ball's hit on the boss with Boss Slow (MOVING LEVELS): once a cycle, the waves of the cycle sorted last still to
## step, and the next cycle, come stats.boss_slow s later, and so do the Invaders squadrons' next ticks and the lays
## due (lay_at).
func _hold() -> void:
	if _held or stats.boss_slow <= 0.0 or not board.advance:
		return
	_held = true
	for b in board.bricks:
		b.next_at += stats.boss_slow  # INF, none due, stays INF
	_advance_at += stats.boss_slow  # the soonest due moved with the rest
	_lock_at += stats.boss_slow
	_relay_at += stats.boss_slow
	for i in _drifts.size():
		_drifts[i] += stats.boss_slow
	_cycle_at += stats.boss_slow
	for s in _squads:
		s.next += stats.boss_slow
	for l in _lays:
		l[0] += stats.boss_slow


## Each body that owes a step moves as far as it can toward the paddle (MOVING LEVELS), front first, so a wave clears
## its own way, sliding there and pushing the balls in its way (_nudge; SLIDES), and `shifted` is emitted. Returns
## whether any moved.
func _advance() -> bool:
	if not _owing and _advance_at > clock + TIME_SLOP:
		return false  # nothing due, nothing owing
	var owing: Array[Brick] = []
	_advance_at = INF
	for b in board.bricks:
		if b.next_at <= clock + TIME_SLOP:
			b.owed += _by(b)
			if b == boss and _boss_then > 0:  # it steps the rest with a ladder's later set (LevelMove.ladder)
				b.next_at += absf(board.advance.apart)
				_boss_by = _boss_then
				_boss_then = 0
			else:
				b.next_at = INF
		_advance_at = minf(_advance_at, b.next_at)
		if b.owed > 0:
			owing.append(b)
	owing.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at.x < b.at.x)  # every shape starts at its body's column
	var went: Dictionary[int, Array] = {}  # columns -> the bodies that moved as far
	for b in owing:
		var n := _room(b)
		if n > 0:
			board.move([b], Vector2i(-n, 0), clock, _laying.slide(self) if b == boss and _laying else board.slide_time())
			b.owed -= n
			went.get_or_add(n, []).append(b)
	for n in went:
		var bodies: Array[Brick] = []
		bodies.assign(went[n])
		shifted.emit(bodies, n)
	_owing = owing.any(func(b: Brick) -> bool: return b.owed > 0)
	return not went.is_empty()


# How many of the columns it owes `b` has room to move: up to the first square of another body in its way.
func _room(b: Brick) -> int:
	var n := b.owed
	for k in range(1, n + 1):
		for r in b.shape:  # each rectangle's paddle-side column, k columns on
			for y in range(r.position.y, r.end.y):
				var on: Brick = board.squares.get(b.at + Vector2i(r.position.x - k, y))
				if on and on != b:
					return k - 1
	return n


## Locks (LOCKS): true if the doors turn, shutting or opening, as cycle `c` from 0 begins: SHUT_CYCLES shut, then
## OPEN_CYCLES open, over and over.
static func _turns(c: int) -> bool:
	var at := posmod(c, SHUT_CYCLES + OPEN_CYCLES)
	return at == 0 or at == SHUT_CYCLES


## Locks (LOCKS, THE BOSS; locks.gd calls it): the doors of the unit `bricks` the boss has just laid, ghosts, come out
## of its face shut if the doors stand shut through the cycle just sorted, with no lock to turn them; a lock turns
## them with the rest (_lock).
func shut_laid(bricks: Array[Brick]) -> void:
	var move := board.advance
	@warning_ignore("integer_division")
	if not _shut[1] or _turns(moved / move.by - 1):
		return
	for b in bricks:
		if board.slab(b.at.x + moved - move.by, _first) % 2 == 1:  # a door, by its column as painted
			_homes[b] = b.at.y
			b.at.y += _inward(b)


## Locks (LOCKS): the square rows a door `b` shuts by, toward the middle: down above it, up below (_lock, shut_laid).
func _inward(b: Brick) -> int:
	return board.lock if b.rect().get_center().y < board.rows * Board.SQUARE else -board.lock


## Locks and Teeth (LOCKS, TEETH): the lock or switch due, `odd` 1 for Locks' doors and Teeth's comb painted on the
## ceiling (the odd lanes) and 0 for the even (Teeth's other comb), gives every body there its place, away from home
## and back by turns, but a Teeth ghost, which takes its own (sprout); a Locks door the boss has just laid shuts as a
## ghost (THE BOSS, _snap). On Teeth the odd lanes' switch sets the even lanes'
## for a quarter cycle on; on Locks a lock moves one door, front to back as they shut and back to front as they open,
## and sets the next door's for DOOR_BEAT of a cycle over the doors on.
func _lock(odd: int) -> void:
	var teeth := board.advance.waves == LevelMove.Waves.TEETH
	var door := -1
	if not teeth:
		if _door == 0:
			_shut[1] = not _shut[1]
		door = _door if _shut[1] else _doors - 1 - _door
		_door = (_door + 1) % maxi(_doors, 1)
		_lock_at = INF if _door == 0 else _lock_at + board.advance.every * DOOR_BEAT / (_doors - 1)
	else:
		if odd == 1:
			_relay_at = _lock_at + board.advance.every * 0.25
			_lock_at = INF
		else:
			_relay_at = INF
		_shut[odd] = not _shut[odd]
	for b in board.bricks:
		var x := Board.square_at(b.rect().position).x + moved - _owes(b)
		if b != boss and not (teeth and b.ghost) and (board.slab(x, _first) == door * 2 + 1 if door >= 0 else posmod(board.advance.lane(x, _first), 2) == odd):
			var home: int = _homes.get_or_add(b, b.at.y)
			var by := (board.lock if odd == 1 else -board.lock) if teeth else _inward(b)
			_lock_to[b] = home + by * int(_shut[odd])


## Locks and Teeth (LOCKS, TEETH): each body short of its place moves toward it as far as it can, nearest the middle first, unless a ball
## in its way has held it less than ADVANCE_WAIT s, `delta` s more now; past that the ball is put out of the way toward
## the paddle. `shifted` names what moved, with 0 columns. A Locks door slides over DOOR_BEAT of a cycle. A door the
## boss has just laid moves as a ghost, which no ball holds, and lands once in its place (THE BOSS).
func _snap(delta: float) -> void:
	var time := board.advance.every * DOOR_BEAT if board.advance.waves == LevelMove.Waves.LOCKS else board.slide_time()
	var due: Array[Brick] = []
	for b: Brick in _lock_to.keys():
		if not (b.ghost or board.holds(b)):
			_lock_to.erase(b)
			_homes.erase(b)
		elif b.at.y == _lock_to[b]:
			_lock_to.erase(b)
		else:
			due.append(b)
	var inward := func(b: Brick) -> int: return b.at.y * signi(_lock_to[b] - b.at.y)
	due.sort_custom(func(a: Brick, b: Brick) -> bool: return inward.call(a) > inward.call(b))
	var went: Array[Brick] = []
	for b in due:
		var step := Vector2i(0, signi(_lock_to[b] - b.at.y))
		var n := 0
		while b.at.y + step.y * n != _lock_to[b] and b.squares(b.at + step * (n + 1)).all(func(s: Vector2i) -> bool: return board.squares.get(s, b) == b):
			n += 1
		if n == 0:
			continue
		var way: Array[Rect2] = [_sweep(b.rect(), Vector2(step * n) * Board.SQUARE)]
		if not b.ghost and balls.any(_in.bind(way)):
			b.held += delta
			if b.held < ADVANCE_WAIT:
				continue
			for ball in balls:
				if _in(ball, way):
					var x := way[0].position.x - ball.size * 0.5 - EDGE_SLOP
					ball.from.x += x - ball.pos.x
					ball.pos.x = x
		board.move([b], step * n, clock, time)
		b.held = 0.0
		went.append(b)
	if went:
		shifted.emit(went, 0)


## Invaders (INVADERS): each squadron whose tick is due, front to back, sweeps a square, or at a wall steps toward the
## paddle and turns, and its next tick is set. Returns whether any stepped.
func _march() -> bool:
	if not _squads.any(func(s: Squad) -> bool: return s.next <= clock + TIME_SLOP):
		return false
	var groups: Array[Array] = []
	for s in _squads:
		var g: Array[Brick] = []
		groups.append(g)
	for b in board.bricks:
		if b.squad >= 0:
			groups[b.squad].append(b)
	var stepped := false
	var back := -2  # the back column of the nearest squadron ahead with bodies left; for the front one, room to the grid's edge
	for i in _squads.size():
		var s := _squads[i]
		var group: Array[Brick] = groups[i]
		if group.is_empty():
			s.next = INF  # none left to tick, so it is never due (_due)
			continue
		var box := group[0].rect()
		var left := 0
		for b in group:
			box = box.merge(b.rect())
			left += b.squares().size()
		if s.next <= clock + TIME_SLOP:
			s.next = clock + _beat(s, left)
			var front := int(box.position.x / Board.SQUARE)
			var n := mini(board.advance.by, front)
			if (box.end.y < board.size().y) if s.dir > 0 else (box.position.y > 0.0):  # short of the wall
				_shift(group, Vector2i(0, s.dir), s.next - clock)
				s.at.y += s.dir
			elif n > 0 and front - n >= back + 2:  # a column apart at the least, or it waits at the wall
				_shift(group, Vector2i(-n, 0), s.next - clock)
				s.at.x -= n
				box.position.x -= n * Board.SQUARE
				s.dir = -s.dir
				stepped = true
		back = int(box.end.x / Board.SQUARE) - 1
	return stepped


## Invaders (INVADERS; a Laying calls it too): `bodies`, on the board and whole, join the squadrons as the rearmost,
## with board.lock squares to sweep, sweeping `dir`, its first tick a tick on. Returns it.
func enlist(bodies: Array, dir: int) -> Squad:
	var s := Squad.new()
	s.dir = dir
	s.room = board.lock
	s.at = Vector2i(1 << 30, 1 << 30)
	for b: Brick in bodies:
		b.squad = _squads.size()
		s.total += b.squares().size()
		s.at = s.at.min(b.at)
	s.next = clock + _beat(s, s.total)
	_squads.append(s)
	return s


## Invaders (INVADERS): the squadrons, front to back, each body's Brick.squad an index. Read-only.
func squads() -> Array[Squad]:
	return _squads


# Invaders (INVADERS): seconds from one tick of `s` to the next with `left` of its squares standing: the advance's
# cycle over its room and the step, so a whole squadron comes on `by` columns a cycle, quicker as it thins.
func _beat(s: Squad, left: int) -> float:
	return board.advance.every / (s.room + 1) / (1.0 + THIN_FAST * (1.0 - float(left) / s.total))


# Jostle (JOSTLE): the whole field but the boss and the loose crates, which creep on their own (_jostle), steps `by`
# columns toward the paddle, sliding over the level's slide time.
func _drift() -> void:
	var group: Array[Brick] = []
	for b in board.bricks:
		if b != boss and not b.loose():
			group.append(b)
	_shift(group, Vector2i(-board.advance.by, 0), board.slide_time())


# The bodies `group` move `step` squares, an Invaders sweep up or down or a step toward the paddle, sliding over
# `time` s and pushing the balls in their way (_nudge; INVADERS, JOSTLE), and `shifted` names the columns they went.
func _shift(group: Array[Brick], step: Vector2i, time: float) -> void:
	board.move(group, step, clock, time)
	shifted.emit(group, -step.x)


# Jostle (JOSTLE): each loose crate creeps on `delta` s toward the paddle at the field's pace, from its first step on,
# and each that moves slides and spins on and meets the crates it overlaps, a racked one going loose, and the walls.
# True if one stands on the loss line, so it may have crossed. ponytail: the creep keeps no Boss Slow.
func _jostle(delta: float) -> bool:
	var back := boss_rect().position.x - Board.MOAT * Board.SQUARE if boss else board.size().x
	var line := loss_line(board, stats)
	var creep := board.advance.by * Board.SQUARE / board.advance.every * delta if clock >= board.advance.first else 0.0
	var crossing := false
	for c in board.loose.duplicate():  # a copy: what it meets joins the list
		if c.bricks.is_empty():
			continue
		c.pos.x -= creep
		if not c.still():
			c.integrate(delta)
			var near := {}
			for b in board.bricks_in(c.rect().grow(Board.SQUARE)):  # grown: what moved this step was filed where it was
				if b.crate and b.crate != c:
					near[b.crate] = true
			for o: Crate in near:
				var touch := Crate.touch(c, o)
				if touch:
					board.loosen(o, clock)
					Crate.resolve(c, o, touch[0], touch[1], touch[2])
			c.walls(board.size().y, back)
		crossing = crossing or c.rect().position.x < line
	for c in board.loose:  # each crept, and what each met went loose
		board.file(c)
	return crossing


# Jostle (JOSTLE): `crate` takes a blow of `impulse` at `point`, going loose if racked.
func _shove(crate: Crate, point: Vector2, impulse: Vector2) -> void:
	board.loosen(crate, clock)
	crate.knock(point, impulse)


# `rect` over the whole way it goes moving `by` units.
static func _sweep(rect: Rect2, by: Vector2) -> Rect2:
	return rect.merge(Rect2(rect.position + by, rect.size))


# True if `ball` overlaps any of `way`.
func _in(ball: Ball, way: Array[Rect2]) -> bool:
	return way.any(func(r: Rect2) -> bool: return Collide.overlap(r, ball.rect()))


# Each ball that a body sliding onto its squares, or moved onto them at once this step, now stands on is pushed out
# ahead of it, the way it slides, or behind it if a wall is in the way (MOVING LEVELS). Not out of a booster: a ball
# goes through one.
func _nudge() -> void:
	var reach := board.reach(clock)
	for ball in balls:
		if ball == waiting:
			continue
		var half := ball.size * 0.5 + EDGE_SLOP
		# A push may put it on a body beside the one it left (a tooth's other half): look again till none moves it.
		# ponytail: 8 looks at most, so two bodies closing on it cannot loop; left on one past that.
		var again := true
		for look in 8:
			if not again:
				break
			again = false
			for b in board.bricks_in(ball.rect().grow_individual(reach.x, reach.y, reach.x, reach.y)):
				if b.loose() or b.booster or clock >= b.slid_at + b.slid_for + Brick.TICK:
					continue
				var r := b.place(clock)
				if not Collide.overlap(r, ball.rect()):
					continue
				var to := ball.pos
				if absf(b.slid.x) >= absf(b.slid.y):  # it stood `slid` from its squares: it moves the other way
					to.x = r.position.x - half if b.slid.x > 0.0 else minf(r.end.x + half, board.size().x - half)
				else:
					to.y = r.position.y - half if b.slid.y > 0.0 else r.end.y + half
					if to.y < half or to.y > board.size().y - half:
						to.y = r.end.y + half if b.slid.y > 0.0 else r.position.y - half
				again = again or to != ball.pos
				ball.from += to - ball.pos
				ball.pos = to
				ball.pushes += 1



## Moves the whole field `columns` toward the paddle, or with fewer than 0 away from it (KNOCKBACK), sliding as a
## step does and pushing the balls in its way (_nudge), and emits `shifted`; `moved` goes with it, so the pattern's
## copies keep their places. Returns false, moving nothing, if a body would leave the grid on the paddle side. Away
## from it, it moves a column less while a ball in its way would be pinned against the back wall, where the bricks
## behind it would close over it. ponytail: a loose crate (Jostle) goes at once.
func _push(columns: int) -> bool:
	var by := -columns * Board.SQUARE
	var way: Array[Rect2] = []
	for b in board.bricks:
		var rect := b.rect()
		if rect.position.x + by < 0.0:
			return false
		if by > 0.0:  # only to see whether a ball would be pinned at the back wall
			way.append(_sweep(rect, Vector2(by, 0.0)))
	if by > 0.0 and balls.any(func(ball: Ball) -> bool: return _in(ball, way) and ball.pos.x + by > board.size().x - ball.size * 0.5):
		return columns < -1 and _push(columns + 1)
	board.move(board.bricks, Vector2i(-columns, 0), clock, board.slide_time())
	for s in _squads:
		s.at.x -= columns
	moved += columns
	_repeat()
	shifted.emit(board.bricks.duplicate(), columns)
	return true


## A repeating pattern's part (Board.repeat, MOVING LEVELS): every copy whose square is less than a step right of the
## grid is made, as a level brick, filled (FILLING) and counted. None where the boss lays them, past the middle too
## (THE BOSS).
func _repeat() -> void:
	if boss and board.advance.lays:
		return
	var reach := board.cols + (board.advance.by if board.advance else 0)
	var end := board.pattern_end()
	var made: Array[Brick] = []
	for seed in _seeds:
		var brick: Brick = seed[1]
		while seed[0].x - moved < reach and (board.length == 0 or seed[0].x < end):
			var at: Vector2i = seed[0] - Vector2i(moved, 0)
			if board.fits(brick, at):  # never into the boss
				made.append(_make(board.put(brick.copy(), at), seed[0].x))
			seed[0] += Vector2i(board.repeat, 0)
	_fill(made)


## The pattern's next copy as the boss lays it (Board.repeat, THE BOSS; a Laying calls it): each brick it copies at
## its next square as painted, short of Board.pattern_end(), made at its place less `moved` as a level brick and
## filled (FILLING). Returns the bodies made. With `take`, only the bricks whose next square as painted it is true
## for, the rest left to a later lay (Stairs lays a step of every staircase at a time).
func lay(take := Callable()) -> Array[Brick]:
	var made: Array[Brick] = []
	for seed in _seeds:
		if take.is_valid() and not take.call(seed[0]):
			continue
		var at: Vector2i = seed[0] - Vector2i(moved, 0)
		if seed[0].x < board.pattern_end() and board.fits(seed[1], at):
			made.append(_make(board.put(seed[1].copy(), at), seed[0].x))
		seed[0] += Vector2i(board.repeat, 0)
	return _fill(made)


## The column, as painted, just behind the pattern's copy `k` copies on from the next lay() makes (-1 the last made,
## at first the painted pattern's last `repeat` columns), short of Board.pattern_end(); -1 if it has none (THE BOSS).
func copy_end(k := 0) -> int:
	var end := -1
	for seed in _seeds:
		var x: int = seed[0].x + k * board.repeat
		if x < board.pattern_end():
			end = maxi(end, x + seed[1].shape[0].end.x)
	return end


## The pattern's next copy, or the bricks of it `take` picks (lay), laid at the round's clock `at` once the steps due
## then are taken, into the room they open, as ghosts out of the boss's face at the column `face` as painted (haunt)
## (THE BOSS; a Laying calls it).
func lay_at(at: float, face: int, take := Callable()) -> void:
	_lay_at(at, _haunt_lay.bind(face, take))


func _haunt_lay(at: float, face: int, take: Callable) -> void:
	haunt(lay(take), face, at)


# `lay` called with the round's clock `at` (moved by a hold, _hold), once the steps due then are taken (lay_at,
# sprout): a bound method, not a lambda, so the queue holds no reference back to the round.
func _lay_at(at: float, lay: Callable) -> void:
	var due := [at, lay]
	_lays.insert(_lays.bsearch_custom(due, func(a: Array, b: Array) -> bool: return a[0] <= b[0]), due)


## The bodies `bricks` the boss lays in the cycle just sorted, as ghosts (Board.ghost, THE BOSS; a Laying calls it):
## each slides from the boss's face, at the column `face` as painted, to its place over the slide time, from the
## boss's own step in the cycle (Brick.next_at), LevelMove.apart s later for each column back from the front one (all
## from the round's clock `at`, if given), and lands as it gets there. One laid with a step of the cycle still to come
## (its next_at) stands until it and goes with it, its slide and the step's as one (Blocks).
func haunt(bricks: Array[Brick], face: int, at := INF) -> void:
	if bricks.is_empty():
		return
	var front: int = bricks.map(func(b: Brick) -> int: return b.at.x).min()
	for b in bricks:
		var from := at if at < INF else b.next_at if b.next_at < INF else boss.next_at + (b.at.x - front) * board.advance.apart
		board.ghost(b, Vector2((face - moved - b.at.x) * Board.SQUARE, 0.0), from, board.slide_time())
	_ghosts.append_array(bricks)


## Teeth (TEETH, THE BOSS; teeth.gd calls it): the pattern's next copy (lay) as the boss lays it in the cycle just
## sorted, laid once both combs have taken the cycle's steps (_lay_at), into the room they open, as the teeth may stand
## closer than a step (Board.BITES): each at its home, as a ghost that grows out of a wall at its comb's switch in the
## cycle: it takes the place its comb goes to there, stands a tooth's length beyond that wall till then, slides onto
## its place over the slide time, and lands as it gets there; its home is kept for the switches after (_lock).
## ponytail: timed as it is laid, so a Boss Slow hold after that grows it before its comb's switch; time it at the
## switch if that shows.
func sprout() -> void:
	_lay_at(_cycle_at + absf(board.advance.apart), _sprout_now)


func _sprout_now(_at: float) -> void:
	var tall := (board.rows * 2 - board.lock) * Board.SQUARE  # a tooth's length
	var bricks := lay()
	for b in bricks:
		var odd := posmod(board.advance.lane(b.at.x + moved, _first), 2)
		var away := not _shut[odd]  # as the switch leaves its comb
		_homes[b] = b.at.y
		board.ghost(b, Vector2(0.0, -tall if (odd == 1) != away else tall), _lock_at + board.advance.every * 0.25 * (1 - odd), board.slide_time())
		b.at.y += (board.lock if odd == 1 else -board.lock) * int(away)
	_ghosts.append_array(bricks)


## The bodies `bricks` the boss prints in the cycle just sorted, as ghosts in their places (Board.ghost, THE BOSS; a
## Laying calls it): each goes with the field, standing until its first step or creeping on with it, and lands as the
## cycle's step ends. ponytail: a field that creeps (LevelMove.creeps), Scatter's; on one that steps, something else
## sliding as the cycle is sorted would start them creeping early.
func imprint(bricks: Array[Brick]) -> void:
	var end := _cycle_at + board.slide_time()
	var at := clock if board.reach(clock) != Vector2.ZERO else _cycle_at
	for b in bricks:
		board.ghost(b, Vector2((end - at) / board.slide_time() * board.advance.by * Board.SQUARE, 0.0), at, end - at)
	_ghosts.append_array(bricks)


## The bodies `bricks`, on the board, laid by the boss as ghosts sliding out of its face as one (Board.ghost, THE BOSS;
## Locks' rule calls it): `from` units right of their places until the round's clock `at`, then over `time` s, each
## landing as it gets there.
func haunt_as_one(bricks: Array[Brick], from: float, at: float, time: float) -> void:
	for b in bricks:
		board.ghost(b, Vector2(from, 0.0), at, time)
	_ghosts.append_array(bricks)


# A painted level brick as it is made: its painted HP times its column's (BRICK HP), `column` as painted, and that
# column's Brick.depth. _fill gives it its kind and shape. Returns it.
# ponytail: a brick rolls as it is made, a column or so past the back wall, not as it comes into view; the same odds.
func _make(brick: Brick, column: int) -> Brick:
	brick.depth = clampi(column - _first, 0, maxi(_last - _first, 0))
	var at := float(brick.depth) / (_last - _first) if _last > _first else 0.0
	brick.hp *= roundf(board.front_hp * pow(board.back_hp / board.front_hp, at))
	brick.max_hp = brick.hp
	return brick


## An explosive brick's side in squares (PROCS AND CHAINS) for `grow`, stats.explosive_grow: 1, 2 with Cluster, 4
## with Payload as well.
static func explosive_size(grow: float) -> int:
	return 1 << clampi(int(grow), 0, 2)


## How far the blast of an explosive brick of `size` squares a side reaches (PROCS AND CHAINS), from `reach`, a 1 x 1's.
static func reach_of(reach: float, size: int) -> float:
	return reach + BLAST_GROW * (size - 1)


## How far out a fragment of an explosive brick of `size` squares a side lands (PROCS AND CHAINS), on the larger axis
## (the blasts are squares), from `reach`, a 1 x 1's: past its thrower's blast by `go` times its own blast's reach.
static func fragment_out(reach: float, size: int, go: float) -> float:
	return reach_of(reach, size) + go * reach_of(reach, size >> 1)


## The three passes (FILLING): the painted bricks `made`, on the board, give up their squares, which are filled again.
## Returns the bodies made, in the order they were.
func _fill(made: Array[Brick]) -> Array[Brick]:
	var free := _free(made)
	made.sort_custom(func(a: Brick, b: Brick) -> bool: return a.at < b.at)
	var out: Array[Brick] = []
	for host in made:
		if _whole(free, host):
			_odd(host, free, out)
	_rest(free, out)
	return out


## Each square of the bricks `hosts` -> its brick: the squares still to fill (FILLING), each painted brick on the
## board until a body is put over it.
static func _free(hosts: Array) -> Dictionary[Vector2i, Brick]:
	var free: Dictionary[Vector2i, Brick] = {}
	for host: Brick in hosts:
		for s in host.squares():
			free[s] = host
	return free


# True if every square of `b` is still to fill.
static func _whole(free: Dictionary[Vector2i, Brick], b: Brick) -> bool:
	return b.squares().all(func(s: Vector2i) -> bool: return free.has(s))


## Passes 2 and 3 (FILLING): the squares left in `free` filled, column by column from the paddle side, down each.
func _rest(free: Dictionary[Vector2i, Brick], out: Array[Brick]) -> void:
	var squares := free.keys()
	squares.sort()
	for s: Vector2i in squares:
		if not free.has(s):
			continue
		var host := free[s]
		if board.level == 0 and _whole(free, host):  # a board built by hand keeps it as it is
			for q in host.squares():
				free.erase(q)
			out.append(host)
		else:
			_normal(s, free, out)


## Pass 1 (FILLING): the painted brick `host`, whole in `free`, rolls the odd kinds, and the first it rolls is made.
func _odd(host: Brick, free: Dictionary[Vector2i, Brick], out: Array[Brick]) -> void:
	var size := explosive_size(stats.explosive_grow)
	var tall := host.shape[0].size.y  # 4 squares, or fewer on a level painted by square (Board._scatter)
	var share := tall / 4.0
	if _rolls(stats.explosion_chance / (size * size) * share):
		while size > 1 and (size > tall or not _fits(free, host.at + Vector2i(1 - size, 0), Vector2i(size, tall))):
			size >>= 1
		_body(free, host.at + Vector2i(1 - size, rng.randi_range(0, tall - size)), Vector2i(size, size), out).explosive = true
	elif _rolls(stats.splitter_chance * share):
		var b := _body(free, host.at, host.shape[0].size, out, maxi(int(stats.splitter_hits), 1))
		b.splitter = true
		b.halves = stats.splitter_split > 0.0
	elif _rolls(stats.shove * share):
		_body(free, host.at, host.shape[0].size, out).shove = true
	elif _rolls(stats.booster_chance * share):
		_body(free, host.at, host.shape[0].size, out, maxf(stats.booster_charges, 1.0)).booster = true
	elif _rolls(stats.vault * share):
		_vault(host.at + Vector2i(-1, rng.randi_range(1, 2)), free, out)


## Pass 2 and 3 (FILLING): a normal brick with its top left corner on `at`, the first square of `free` in order, or
## a 1 x 1 where none fits.
func _normal(at: Vector2i, free: Dictionary[Vector2i, Brick], out: Array[Brick]) -> void:
	var cut := board.level > 0
	for size in range(NORMAL[rng.randi_range(0, NORMAL.size() - 1)] if cut else 4, 1, -1):
		var fit: Array = (SHAPES[size] if cut else SHAPES[size].slice(0, 1)).filter(func(s: Vector2i) -> bool: return _fits(free, at, s))
		if fit:
			_body(free, at, fit[rng.randi_range(0, fit.size() - 1)] if fit.size() > 1 else fit[0], out)
			return
	_body(free, at, Vector2i.ONE, out)


# True if every square of a rectangle `size` squares from `at` is in `free`, all of one crate (JOSTLE), and on Locks
# in one slab (FILLING).
func _fits(free: Dictionary[Vector2i, Brick], at: Vector2i, size: Vector2i) -> bool:
	var move := board.advance
	if move and move.waves == LevelMove.Waves.LOCKS and board.slab(at.x + moved, _first) != board.slab(at.x + size.x - 1 + moved, _first):
		return false
	for x in size.x:
		for y in size.y:
			var s := at + Vector2i(x, y)
			if not free.has(s) or free[s].crate != free[at].crate:
				return false
	return true


## A body of `size` squares from the square `at`, all in `free`, put on the board and appended to `out`: a quarter of
## its painted brick's HP a square, or `hp` if more than 0, and the depth and flags of the painted brick at `at`.
## Returns it.
func _body(free: Dictionary[Vector2i, Brick], at: Vector2i, size: Vector2i, out: Array[Brick], hp := 0.0) -> Brick:
	var b := free[at].copy()
	b.shape = [Rect2i(Vector2i.ZERO, size)]
	b.hp = hp
	for s in b.squares(at):
		if hp <= 0.0:
			b.hp += free[s].hp / free[s].squares().size()
		free.erase(s)
	b.max_hp = b.hp
	out.append(board.put(b, at))
	return b


## A Vault (VAULTS) with its core at the square `core`, its squares out of `free`, if its whole square (3 x 3, 5 x 5
## with a Vault Size copy, ...) is in it.
func _vault(core: Vector2i, free: Dictionary[Vector2i, Brick], out: Array[Brick]) -> void:
	var t := 1 + int(stats.vault_size)  # the ring's thickness (Vault Size)
	if not _fits(free, core - Vector2i.ONE * t, Vector2i.ONE * (2 * t + 1)):
		return
	var squares: Array[Vector2i] = [core]
	var more: Array[Vector2i] = []
	for i in range(-t, t + 1):
		for j in range(-t, t + 1):
			if i or j:
				squares.append(core + Vector2i(i, j))
		more.append_array([core + Vector2i(i, -t - 1), core + Vector2i(i, t + 1), core + Vector2i(-t - 1, i), core + Vector2i(t + 1, i)])
	more = more.filter(func(s: Vector2i) -> bool: return free.has(s))
	for n in mini(rng.randi_range(0, VAULT_MORE), more.size()):
		squares.append(more.pop_at(rng.randi_range(0, more.size() - 1)))
	for square in squares:
		_body(free, square, Vector2i.ONE, out, 1.0).core = square == core


## Seconds until `brick`'s next step on a moving level (MOVING LEVELS): 0 while it owes one (it waits, for a ball or
## a body in its way), INF while it has none.
func step_in(brick: Brick) -> float:
	return 0.0 if brick.owed > 0 else brick.next_at - clock


# The columns `b` owes on a moving level, its step still to come this cycle included (MOVING LEVELS).
func _owes(b: Brick) -> int:
	return b.owed + (_by(b) if b.next_at < INF else 0)


# The columns `b` steps in its wave of a cycle: LevelMove.by, or the boss's as its laying sets them (THE BOSS).
func _by(b: Brick) -> int:
	return _boss_by if b == boss else board.advance.by


## Adds a ball at `pos` moving along `dir`, turned to the minimum angles (_legal), and emits ball_added. A splitter
## calls it (SPLITTERS).
func add_ball(pos: Vector2, dir: Vector2, boost := 0.0) -> Ball:
	var ball := _spawn(pos, _legal(dir), boost)
	ball_added.emit(ball)
	return ball


func _spawn(pos: Vector2, dir: Vector2, boost := 0.0) -> Ball:
	var ball := _ball(pos, dir, boost)
	balls.append(ball)
	return ball


# A new ball, in no list yet.
func _ball(pos: Vector2, dir: Vector2, boost := 0.0) -> Ball:
	var ball := Ball.new()
	ball.id = _next_id
	_next_id += 1
	ball.size = stats.ball_size
	ball.put(pos, dir)
	ball.boost = boost
	return ball


## Moves one ball for `time` seconds, resolving every contact on the way.
func _move(ball: Ball, time: float) -> void:
	if ball.pos != ball.from + ball.dir * ball.gone:  # someone set pos or dir by hand
		ball.put(ball.pos, ball.dir)
	# ponytail: static grows for the whole move, a paddle bounce in it then zeroes it; at most one step off.
	ball.static_charge = minf(ball.static_charge + stats.static_growth * time, stats.static_cap)
	var whole := time  # the move's seconds, for _gone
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
		var out := _to_open_side(ball)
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
		_gone = whole - time
		if hit.brick and hit.brick.booster:
			if lets(hit.brick, ball.dir):  # BOOSTERS: on through it, faster from the face it met
				ball.gone += hit.travel
				ball.pos = ball.from + ball.dir * ball.gone
				ball.through.append(hit.brick)
				ball.boost += stats.booster_boost
				hit.brick.passed_at = clock + _gone
				hit_brick(hit.brick, Cause.BALL, ball.dir)
				continue
			hit.surface = Hit.Surface.BOOSTER  # One-Way: off its face as off a wall, then it cools
			hit.brick.open_until = clock + _gone + booster_cooldown(stats.booster_one_way)
		ball.pos = hit.point
		_bounce(ball, hit)
		if _owing and hit.brick and hit.brick.hp <= 0.0:  # a body its break clears the way for goes on now (MOVING LEVELS)
			_shifted = _advance() or _shifted
		if ball not in balls:  # its streak opened a Black hole, which took it
			return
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


## How far `ball` goes along its line until all of it is past the open side (below 0: it already is); INF while it
## is not moving toward it. _move loses it there; the Guide's line ends there.
func _to_open_side(ball: Ball) -> float:
	return (-board.lane() - ball.size * 0.5 - ball.from.x) / ball.dir.x - ball.gone if ball.dir.x < 0.0 else INF


## A bounce's new direction (ONE BOUNCE), put on the ball, then its hit or signal; the paddle also resets its static
## charge, loads its Frag charges and fires the cannons behind it (THE CANNON), and the boss raises its boost.
func _bounce(ball: Ball, hit: Hit) -> void:
	var was := _turn(ball, hit)
	if hit.surface == Hit.Surface.PADDLE:
		ball.static_charge = 0.0
		ball.frag_charges = int(stats.frag_charges)
		_fire_cannons(ball.pos.y)
	elif hit.surface == Hit.Surface.SHIELD and was.dot(hit.normal) < 0.0:
		shield -= 1
	if hit.surface == Hit.Surface.BRICK:
		var brick := hit.brick
		if brick == boss:
			ball.boost += stats.boss_boost
			_hold()
		if brick.crate:
			_shove(brick.crate, hit.point, -hit.normal * KNOCK)
		# each extra as a multiple of the plain hit, then as its share of the whole (hit_brick)
		var extras := {&"execute": stats.execute if brick.hp < brick.max_hp * 0.5 else 0.0,
				&"opener": stats.opener if brick.hp >= brick.max_hp else 0.0, &"deep_strike": stats.deep_strike * brick.depth,
				&"rampage": _per_broken(stats.rampage, stats.rampage_bricks), &"overtime": stats.overtime * clock,
				&"bulwark": stats.bulwark * shield}
		var sum := 1.0
		for source: StringName in extras:
			sum += extras[source]
		var times := 1.0
		if _rolls(stats.crit_chance):
			times = stats.crit_damage
			ball.streak += 1
			crit.emit(ball, brick)
		else:
			ball.streak = 0
		extras.crit = sum * (times - 1.0)
		for source: StringName in extras:
			extras[source] /= sum * times
		var damage := ball_damage() * sum * times
		var carry := ball.overkill  # Overkill: added to this hit alone, no proc's base
		ball.overkill = 0.0
		if carry > 0.0:
			for source: StringName in extras:
				extras[source] *= damage / (damage + carry)
			extras.overkill = carry / (damage + carry)
		var hp := brick.hp
		_hit(brick, Cause.BALL, was, damage + carry, damage * stats.explosion_damage, true, extras)
		if brick.hp <= 0.0 and not brick.splitter:
			ball.overkill = stats.overkill * maxf(damage + carry - hp, 0.0)
		_roll(ball, brick, damage, hit.point)
		if brick.splitter:
			_split(ball, brick, was)
		if stats.black_hole > 0.0 and ball.streak >= int(stats.black_hole_streak):  # THE BLACK HOLE
			ball.streak = 0
			if hole == null:
				_open_hole(ball, damage)
		return
	ball_bounced.emit(ball, hit)


## A bounce's new direction alone (ONE BOUNCE), put on the ball. Returns the direction it had. The Guide turns its
## ghost ball with this too.
func _turn(ball: Ball, hit: Hit) -> Vector2:
	var was := ball.dir
	var n := hit.normal
	if hit.surface == Hit.Surface.PADDLE:
		var where := clampf((ball.pos.y - paddle.y) / (paddle.length * 0.5), -1.0, 1.0)
		ball.put(ball.pos, _legal(Vector2.RIGHT.rotated(deg_to_rad(where * stats.paddle_max_angle)), Vector2.RIGHT))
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
