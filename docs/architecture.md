# Architecture

How the code is organised. This is meant to last through development, not only the demo. The names of files, signals and functions below are the contract the code is built against; the doc comments in the files themselves give the details. Change a name when it turns out wrong, and update this file.

## Goal

The game grows in two ways: more levels and more upgrades. Adding one of these should mean adding a file, not editing a central script.

The purged build is the warning. Its `arena.gd` was 1,536 lines that held rules, drawing and effects together.

## Three layers

| Layer | Where | What it is |
|---|---|---|
| **Rules** | `src/sim/` | Plain GDScript objects. No nodes, no drawing, no sound, no autoloads |
| **Screens** | `src/level/`, `src/hub/`, `src/menu/`, `src/ui/`, `src/main.gd`, `src/play.gd` | Nodes that draw the state of the rules and send them input |
| **Data** | `data/`, `levels/` | Godot resources and scenes, edited in the editor. Numbers live here, not in code |

`src/content/` sits between data and the rest: it finds the level and upgrade files and reads them. `src/autoload/` holds the three autoloads.

Dependencies point one way: screens know the rules, and the rules know nothing about screens. Effects and sound listen to signals from the rules. The rules never call them and never wait for them.

Because the rules have no nodes, a round runs headless. Tests check the physics without a window, and a bot can play a level to check its difficulty (see [Tests](#tests)).

`tests/cases/layers.gd` holds two of these rules: nothing under `src/sim/` extends Node or names an autoload or a screen class, and no file but `src/ui/palette.gd` contains a colour literal.

## The round

`Round` (`src/sim/round.gd`) is one attempt at a level. It owns the board grid, the balls, the paddle, the combo, the advance and the tally. Its doc comment gives the order of everything that happens when a round is built, in one step and on one brick hit.

- **Inputs.** `Round.new(board, stats, seed)`. A round is built from three things: the level's bricks (a `Board`), a snapshot of the stats (a `Balance`), and a random seed. It reads nothing else, so the same three inputs and the same paddle input always give the same round.
- **Tick.** The level screen calls `round.step(delta, paddle_target)` from `_physics_process`, so the rules run on Godot's fixed tick, 120 a second. Collision is swept (see [physics.md](design/physics.md)) and a ball's path is measured from where it last turned (`Ball.from`), so nothing tunnels at any speed or step size. With one ball and a paddle that stays put the result doesn't depend on the tick rate at all. With a moving paddle or several balls a round is still deterministic but tied to the step: the paddle is where `step` last put it, and each ball finishes its step before the next one starts.
- **Built once.** The round counts its level bricks when it is built, so after `Round.new` the board changes only through the round itself (`hit_brick`, the advance and the pattern's copies). Prepare the `Board` first, then build. To place or aim a ball, use `ball.put(pos, dir)`.
- **Paddle input.** `paddle_target` is where the paddle's centre should go, in round units. The round moves the paddle toward it at paddle speed. A held key passes `-INF` or `INF`.
- **Freeze on big hits.** The level screen owns the clock. To freeze, it skips `step`. The effects ask for a freeze through `Fx.frozen` (see [Scene tree](#scene-tree)). The rules don't know about it. A round ends inside `step`, so a freeze on the last hit holds the end back by its length (0.05 s at most).
- **Random.** The round has its own seeded `RandomNumberGenerator`; the launch sway's start is drawn from it. The level screen takes a new seed for every round (Retry included); `start(seed)` fixes one, so a test or a shot gets the same round every time.

### The level as built

A level scene is phase 1's pattern, painted; the round builds the rest when it starts, so every brick is known up front ([levels.md](design/levels.md)).

- **The generator, Arena Size and Brick Density.** `Levels.read(n, rows, density, speed)` builds the level at `Board.ROWS` (12) rows, or the pattern read by name at its own, or at the numbers it is given (levels.md, "The generator"). Before anything else, the round grows its copy of the board by `int(stats.arena_rows)` rows (`Board.grow`, at most `Board.MAX_ROWS`, 32): the painted bricks tile down into the new rows. It then paces it and sets its length at those rows (`Board.schedule`: rows ÷ 12 columns a second, or its speed, `Board.pace`, and a level's length the longest that brings the boss's front to the middle by `Levels.MIDDLE`, 75 s). Every screen reads `round.board`, so the view zooms with it; the level dialog reads the level as painted. Then Brick Density packs it to its density at rank `int(stats.brick_density)` (`Board.fills`, `Board.densify`): the level's scene gives the layouts it packs to, a repeat, band, shift and the advance's `size` each (`Board.density`), and the bricks are laid out again on the one whose fill is nearest; a scene with a `slope` (Stairs) is laid out as diagonal bands widened to its density instead (`Board._stairs`), and one with a `noise` (Scatter) as that noise dithered by square, risen to its density (`Board._scatter`), and one whose advance is `LOCKS` (Locks) as 311's Airlock, A frames and B doors 6 columns wide with rooms between, a block at each wall of a quarter of the height or more, the rooms shrinking first with its density (`Board._locks`), and one whose advance is `TEETH` (Teeth) as teeth on the floor and the ceiling by turns, widened to its density (`Board._teeth`), and one whose advance is `SHOVE` (Blocks) as square blocks a lane each, larger with its density, on the conveyor its size sets (`Board._blocks`, `Board._conveyor`, which also sets its own pace and length), and one whose advance is `INVADERS` (Invaders) as squadrons of aliens as tall as the rows let them, their style and pitch picked for its density (`Board._invaders`), and one whose advance is `JOSTLE` (Jostle) as strips of crates of bricks 4, 8 and 12 squares a side, racked on the grid, as wide as its density asks (`Board._jostle`, `src/sim/crate.gd`). A pattern not yet in the list is read by name (`Levels.read_named`, `levels/<name>.tscn`).
- **Pattern and end distance.** `Board.repeat` is the pattern's width: the level bricks in its last `repeat` columns are copied every `repeat` columns further right, made off screen as each cycle is sorted, so they step into view. `Board.length` is the end distance, in columns as painted: the boss's column. The copies stop `Board.MOAT` (4) columns short of it, across the whole height (`Board.pattern_end()`), so nothing stands above, below or behind the boss.
- **The boss.** With `Board.boss_hp` above 0 the round puts one level `Brick` with `boss` set (`Round.boss`), a body of `Board.boss_size()` squares from column `length` (the whole height, and as wide as it is tall), or, on a level whose advance names a `Laying` (`LevelMove.lays`; `src/sim/laying.gd`, one script a pattern in `src/sim/laying/`), from where its rule starts it: there the boss lays the pattern's copies itself as it comes on (`Round`, "THE BOSS"), each a ghost (`Brick.ghost`) on its way, on no square, so no ball, slide or proc finds it, solid in its place as its slide ends. It throws nothing. Every kind of damage hurts it once per hit, however many of its squares a blast covers or an arc reaches. When it breaks it pays nothing (its first kill pays the level's key), and the round ends `CLEARED`. A board with no boss (the bot's and the tests' own) clears when every level brick is broken.
- **The advance.** Each level has one `LevelMove` (`Board.advance`, `src/sim/level_move.gd`). Every `every` s the round sorts every body, the boss included, into a wave by where it stands in the pattern (`Round._sort`), and each wave steps `by` columns at its own time in the cycle. A body owes its step (`Brick.owed`) and moves as far as it can each step of play, front first (`Round._advance`), so one held up by another body waits alone and catches up once it is clear; a ball holds none, the slide pushing it ahead. A body takes its new squares at once and slides onto them steadily (`Brick.slid`, `Board.move`; Round, SLIDES), where the ball meets it and the arena draws it. While a ball waits on the paddle (`Round.held`) the field, the clock and the combo wait too. `round.step_in(brick)` says when a body's next step is due.
- **The loss line** is on the first column boundary at least `Round.LOSS_LINE` (64 units, 4 brick widths) right of the paddle's face, and one column into the grid at least (`Round.loss_line()`), so a brick can stand on it. A step of the field that carries level bricks past it breaks them (`_cross()`), paying nothing, and takes `Round.CROSS_TAKE` units off `paddle.length`, the paddle's HP, for each brick, to 0 at least, where `Collide` skips the paddle so it catches nothing; `crossed` follows. The paddle grows back `stats.paddle_regen` of its full length a second once `round.paddle_rest` reaches `stats.paddle_regen_delay`. The boss moving past it ends the round `LINE`. `round.line_gap()` is how far the nearest brick, the boss included, is from it, which the arena reads to fade the line in.
- **The back wall** (`Round.back_wall()`) stays at the grid's edge until the boss's back face is nearer, then rides on it, the knockback included.
- **Shove.** A level brick that is neither explosive nor a splitter rolls `stats.shove` to be a shove brick (`Brick.shove`) in `Round._make`; each one `Round.hit_brick` breaks pushes the field, boss and back wall with it, back a column at the end of the step (`shifted` with negative columns), and the beat keeps its time. Shoves in the same step add up. A ball the field's way back overlaps is carried back with it. The arena slides and lands it as it does a step, and Sfx plays the old Knockback Brick's cue.
- **Splitters** (`Round`, "SPLITTERS"). `Round._make` rolls `stats.splitter_chance` for a level brick that did not roll explosive: `Brick.splitter`, with `int(stats.splitter_hits)` HP. `hit_brick` takes 1 HP off it whatever the damage; `_bounce` calls `_split` after a ball's hit, and `_hit` lets a ball out of the centre of one a proc broke, up to `Round.MAX_BALLS`, through `add_ball`. With `stats.splitter_split`, `_make` sets `Brick.halves`: when `hit_brick` breaks it, `Round._halve` puts its top and bottom halves in its place, two small splitters, each a body of its own with half its hits and no halves of their own, and only those let a ball out. Every break is a `brick_broken`, the halves' too, and counts in `tally.broken`.
- **Vaults** (`Round`, "VAULTS"). As the pattern is filled (`Round._fill`), a painted brick no other kind took rolls `stats.vault`, and `Round._vault` lays out a core and its ring of squares in the squares still to fill, each a 1 × 1 body of 1 HP, the core with `Brick.core`. `Round.hit_brick` pays a broken core 1 gold into `tally.gold` and leaves the combo and the coins alone; the level screen pays `tally.gold` into `Progress.gold` with the coins (`Progress.finish_round`).
- **The Shield.** `int(stats.shield)` layers (at most `Round.SHIELD_LAYERS`) stand behind the paddle (`round.shield` up, `round.shield_face(i)`); a ball moving left that reaches the face bounces off it (`Hit.Surface.SHIELD`) and breaks that layer, and the next grows back over `shield_recharge` s (`round.shield_charge`, then `shield_grew`). The paddle only meets balls not moving right, so a ball the Shield sent back passes through it. The arena draws the strips; Fx breaks the face into squares and flashes a layer that grew back.
- **Ending.** The round ends `CLEARED` when the boss dies, `LINE` when the boss crosses the line, and `BALL_LOST` when no ball is left in play and no ball of the opening volley is still to come.

### Units and cells

`Board` (`src/sim/board.gd`) defines the space every rule and every view uses.

- **Round units.** One unit is `Board.SCALE` (1.1875) screen pixels on a 16-row level, so a cell is a whole-pixel 19 × 38 on screen. The sizes in [art.md](art.md#level-screen) are the sizes in units at every level size. Speeds are units per second.
- **Origin.** `(0, 0)` is the top left corner of the grid; x grows toward the back wall and y grows downward. The paddle lane is at negative x: the open side is the line `x = -board.lane()`.
- **To the screen.** The grid is 1140 × 608 on screen at every level size. The level screen's `Arena` node sits at `(110, 94)` (`LevelArena.ORIGIN`) with scale `board.zoom()` (`SCALE × 16 ÷ rows`) and its children draw in units, so `screen = (110, 94) + units × zoom`. The lane is `Board.LANE_PX` screen pixels at every level size (58 units on 16 rows), which is `LANE_PX ÷ zoom` units. Columns are always rows × 3.75, so rows are a multiple of 4.
- **Squares and bodies.** The rules address the field by square, `Vector2i(column, square row)`, 16 × 16 units (`Board.SQUARE`): a grid row is two squares. Every brick, the boss included, is one body (`Brick`): its own footprint (`Brick.shape`, rectangles of squares measured from the square `Brick.at`, not always one rectangle), one HP pool and one kind. `board.bricks` lists the bodies and `board.squares` maps each covered square to its body; `put`, `take`, `move`, `holds` and `fits` place and find them, so a body of any shape can sit anywhere, the gaps of a pattern included. `brick.rect()` is its bounding rectangle in units. Signals and hooks name bodies, never cells. On a moving level a body may also sit right of the grid, off screen (`board.in_view`), until it moves onto it.
- **Brick cells.** Levels are painted, and blasts aimed, on brick cells: `Vector2i(column, brick row)`, 16 × 64 units, 1 × 4 squares. Brick row `r` covers grid rows `2r` and `2r + 1`. `Board.square(cell)` is a cell's top square and `board.brick(cell)` the body on it.
- **Smallest level.** The lane is the same on screen at every size, but the paddle and the ball keep their size in units. With the numbers in `balance.tres` a ball fits between the paddle's face and the grid from 12 rows up (see [levels.md](design/levels.md#arena-size)); `tests/cases/contracts.gd` checks it for every level.
- **Launch.** `Level` calls `Round.hold()`, which keeps the first ball on the paddle's face (`Round.waiting`) until `Round.launch()` sends it off along `Round.launch_dir()`: an aim that sways within ±`Round.LAUNCH_ANGLE` (45°), or to the steepest legal angle with the Guide, from a random start. The sway runs all the time. `Round.guide()` traces that aim for the Guide's line with a ghost ball through `Collide.sweep`, turning it as `_bounce` would (`_turn`). The waiting ball stays in `balls`, and the round skips it when moving balls. `launch()` of the held ball (`Round.held`) also starts the opening volley: `int(stats.multiball)` more balls, `stats.multiball_gap` apart, from the same point and the same way. A round a ball short of the volley puts a new ball in `waiting` after `stats.respawn_time` (Round, RESPAWN) while play goes on, and `launch()` fires it alone. `Round.launch_path(board, stats)` is the rectangle the first ball covers between its rest and the paddle's face: a level must not paint a brick there, and `tests/cases/contracts.gd` checks that for every level. The ball at rest and its path stay for the rules tests, which build rounds without `hold()` (see the `ponytail:` comment on `hold()`).
- **A blast** (`Round.blast(cell, reach, damage)`, or `Round.explode(centre, reach, damage)` from a point) is a square centred on its cell's centre, reaching `reach` units from it on every side, and gives every body with a square that overlaps it one proc hit of `damage`. At a reach of 64 that is 4 columns to each side and 1 brick row above and below. An explosive brick that breaks goes off (`Round._detonate`) at `Round.reach_of(stats.explosion_reach, size)`, and a blast's hit that breaks one sets that off too.
- **Brick shapes** (`Round`, "FILLING"). `Round._make` gives a painted brick its column's HP; `Round._fill` then fills the squares of the painted bricks made at once in three passes: the odd kinds each rolls (`Round._odd`), normal bricks of `Round.NORMAL`'s sizes and `Round.SHAPES` (`Round._normal`), and 1 × 1s, each body (`Round._body`) a quarter of its painted brick's HP a square. Only a board with a `Board.level` is cut, so a board built by hand in the tests keeps its bricks whole.
- **Explosive bricks** (`Round`, "PROCS AND CHAINS"). `Round._odd` rolls `stats.explosion_chance` over the size squared first: one body of 1 × 1, 2 × 2 or 4 × 4 squares (`explosive`, the size from `stats.explosive_grow`) over its painted brick's squares and those beside it toward the paddle, with the HP of the squares it took. Past 1 × 1 it throws `Round.fragments`, each landing `Round.FRAGMENT_FLY` s later through `_chain`; Fx draws them in flight.
- **Procs and chains** (`Round`, "PROCS AND CHAINS"). Each proc has its own trigger ([bricks.md](design/bricks.md#procs)). `Round._roll` runs the ones a ball's hit sets off: Chain Lightning's chance plus the ball's static charge, a Frag charge, and Burn past the combo threshold. What a proc sets off is queued in `Round._chain`, soonest first, and landed at the end of a step. Chain Lightning's arc (`Round._arc`) is queued a jump at a time, its first a `CHAIN_DELAY` after the hit even from a ball's. A ball's Frag charge (`Ball.frag_charges`, loaded by the paddle) is spent on its hit (`frag_spent`), which queues Frag's throw for `Round.SHARD_WAIT`: the shards (`Round.shards`, `Round.Shard`) leave the ball from wherever it is then, and `frag_thrown` follows; they fly from the step after, before the balls move, swept as points (`Round._fly`), and a shard in flight keeps the round going too. A burning brick (`Brick.burn`, `Round._ignite`) queues its ticks (`Round._tick`) `Round.BURN_GAP` apart, each for the body itself, so the advance does not lose it; when it breaks, `Round._spread` queues the bricks beside it to catch a `CHAIN_DELAY` later. The Black hole (`Round`, "THE BLACK HOLE") is its own: a ball's crit streak (`Ball.streak`) opens `round.hole`, which `_pull` and `_take` feed after each ball's move and `_hole_step` runs after the chains. A new proc is a branch in `Round`, its stats in `Balance`, its upgrades in `data/upgrades/`.
- **An area of bricks.** `board.bricks_in(area)` lists the bodies with a square on the grid that overlaps a rectangle in units, each once, by column and then row. A blast uses it. `Board.point(brick, near)` is where an arc, a shard or a blast's push meets a body: its centre, or for one bigger than a brick cell (the boss) the point of it nearest `near`, half a brick cell in. The sweep (`Collide`) meets the squares a ball's path crosses, one at a time.

### Signals

There is no global event bus. A round's events are signals on the `Round` object, and whoever holds the round connects to them:

| Signal | When |
|---|---|
| `brick_hit(brick, hp_left, cause)` | A body took a hit and is still there. `hp_left` is a float: damage is not rounded. A level brick's hit has already scored the HP it took in `coins` |
| `brick_broken(brick, cause, dir, coins)` | A body broke and is off the board. `brick` is the body as it was (`boss` for the boss), `dir` is the direction for the debris, `coins` is what this break paid |
| `crit(ball, brick)` | A ball's hit on `brick` is a crit (`stats.crit_chance`, rolled on `Round.rng`), dealing `stats.crit_damage` times `Round.ball_damage()`. Emitted just before that hit's `brick_hit` or `brick_broken`; Fx draws 073's look A from it |
| `ball_bounced(ball, hit)` | A ball bounced off a wall or the paddle. `hit` (`src/sim/hit.gd`) says which, where, and the surface normal |
| `ball_added(ball)` / `ball_lost(ball)` | A ball of the opening volley (Multiball) set off, or `round.add_ball` made one (a splitter's); or a ball left through the open side. The ball a round starts with is not announced (read `waiting`) |
| `exploded(pos, reach, bricks)` | A Blast went off (`round.blast`). `bricks` are the bodies it is about to hit, still on the board |
| `arced(from, to, first)` | An arc of Chain Lightning jumped, from the brick it struck last to the one it is about to hit (each at `Board.point`) (`first`: from the brick hit). Fx draws 073 round 3's bolt from it |
| `frag_spent(ball)` | A hit spent one of `ball`'s Frag charges; its throw follows `Round.SHARD_WAIT` later. Fx closes 225 D's corner marks on the ball till then |
| `frag_thrown(ball)` | `ball` threw Frag's shards from where it is (`ball.pos`), already in `round.shards`. Fx sets off 225 D's muzzle ring, pool and shake from it; Sfx plays frag throw |
| `cannon_fired(cannon, way)` | `cannon` (`Round.Cannon`, in `round.cannons`) fired its Rail along `way`, from its muzzle off the walls to where it ended; the bricks it met take their hits (cause `CANNON`) just after. Fx draws the beam, the muzzle ring and the sparks; the arena kicks the cannon back from `cannon.fired`; Sfx plays cannon |
| `hole_opened(hole)` / `hole_closed(hole)` | A Black hole (`Round.Hole`, `round.hole`) opened or closed: the entry, or its exit (`hole.exit`), whose `hole_opened` comes as it is placed and whose `hole_closed` as it collapses, `round.hole` already null. Fx's `HoleLook` (src/level/fx/hole.gd) draws them; Sfx plays hole open and hole collapse |
| `hole_took(ball)` / `hole_fired(ball)` | The entry took `ball` in (already out of `round.balls`, in `hole.held`), or the exit fired it back out (in `round.balls` again, with no `ball_added`). HoleLook winds it in and out; Sfx plays hole take and hole exit |
| `shard_hit(brick, pos, dir)` | A shard of Frag struck `brick`, at `pos`, flying along `dir`; emitted after its hit, so the brick may be gone. Fx draws 225 D's landing from it, and the shards in flight from `round.shards` |
| `caught(brick)` | `brick` caught fire (Burn): `Brick.burn` is set. LevelArena draws its glowing hole edge while it burns |
| `spread(brick, bricks)` | The burning `brick` broke; `bricks`, beside it, catch a `CHAIN_DELAY` later. Fx sends 073 C's orange squares arcing to them |
| `shifted(bricks, columns)` | Bodies stepped `columns` columns toward the paddle (a wave of the advance, or a body catching up), or the whole field went back for a knockback (`columns` negative): `bricks` are every body that moved as far, in its new place, off-grid ones too; a step of play emits it once for each distance. Copies the pattern makes as a cycle is sorted are not in it until they step. The arena slides them in from `columns` back, Fx lands them with a shake and squares, Sfx plays place item pitched down as they land. `round.step_in(brick)` is when a body's next step is due; the arena's glow before it reads that |
| `combo_changed(count, multiplier)` | The combo grew or reset |
| `crossed(bricks)` | The level bricks `bricks` crossed the loss line: they are off the board and the paddle is shorter. Fx throws danger-red squares from them and a danger-red ring at the paddle; Sfx plays ball lost |
| `ended(reason)` | The round is over, once. `reason` is a `Round.End`: `CLEARED` (the boss died), `LINE` (the boss crossed the loss line) or `BALL_LOST` (see [Ending](#the-level-as-built)) |

The cause of a hit is `Round.Cause.BALL`, `BLAST`, `ARC`, `SHARD` or `BURN`. Screens read continuous state, such as ball positions, the combo's window, `line_gap()` and the boss's HP, straight from the round each frame.

## How content plugs in

| To add | You add | Why nothing else changes |
|---|---|---|
| A level | The next scene in `levels/`, `level_<n>.tscn` | `Levels.read(n)` (`src/content/levels.gd`) turns the scene into a `LevelData`: number, title, keys, tint, motif, a `Board`, and the cells marked for the bot to aim at. The level screen, the hub's level dialog, the tests and the bot all go through it. The scene is the place (rows, HP, boss, length, pace) where its `pattern`, a scene such as `stairs.tscn` that is how phase 1's pattern is written down, is played (levels.md, "The boss"); it is not shown in the game (see [The level as built](#the-level-as-built)) |
| An upgrade | One `.tres` in `data/upgrades/`, and one node in the web scene, which holds its copies | The file name is the upgrade's id. Game code asks for a stat value, never for a rank (see [Stats](#stats)) |

### Stats

Every upgrade changes one named stat. Game code only reads stats.

- **An upgrade** (`data/upgrades/*.tres`, script `src/content/upgrade.gd`) holds its title, category (`Upgrade.Category`: `DAMAGE`, `HITS`, `PROCS`, `INCOME` or `CONTROL`: what it grows, which sets its colour, while its glyph names its mechanic), whether it is priced in gold (`in_gold`; coins if not), effect text, first cost (in coins or gold), cost growth, maximum rank, its key price (`keys`: a key node's one copy costs that many keys and no coins, and its first cost is 0; 0 for any other), the stat it changes, the amount per rank, and whether the amount is a percent. `upgrade.cost(owned)` is the price of the next rank.
- **The base value** of each stat is in `data/balance.tres` (script `src/sim/balance.gd`, class `Balance`), as a typed property.
- **`Progress.stat(name)`** returns the base value plus the amount for every rank owned. A percent amount is a share of the base value.
- **`Progress.snapshot()`** returns a `Balance`: a copy of `balance.tres` with every stat replaced by `stat()`. The level screen takes one when a round starts and passes it to the round, so rules code reads `stats.ball_speed` and gets the upgraded value.

Some of the demo's upgrades. The id is the file name in `data/upgrades/`:

| Id | Stat | Amount per rank |
|---|---|---|
| `paddle_speed`, `paddle_size` | `paddle_speed`, `paddle_size` | 100%, 40% |
| `regen`, `recovery` | `paddle_regen`, `paddle_regen_delay` | 0.02 (2% of the full length a second), -1 s |
| `combo`, `combo_window` | `combo_rank` | 1 |
| `multiball` | `multiball` | 1 |
| `guide`, `guide_bounces` | `guide`, `guide_bounces` | 250, 1 |

The web scene (`src/hub/web.tscn`) holds only layout: where each node sits (`cell`, with the seed at (0, 0) in the middle of the view), which `.tres` it shows, and which nodes it connects to. There is one node per upgrade, 35 in all, which holds every copy: a click buys the next, at the next rank's price. A node is owned from its first copy, so the ranks say which nodes are owned and the save keeps no list of them (`Progress.copies()` lists each owned node once per copy, as `HubWeb.own` and the play log take purchases). Whether a node can be reached yet, and whether the web still hangs together after an undo, is the hub's question; `Progress.buy` checks only the price (coins, or keys) and the maximum rank, and `Progress.undo` only that a copy is owned.

### Other numbers

- `data/balance.tres` also holds the numbers that are not stats: ball and paddle sizes, the launch gap, the minimum angles, the paddle's steepest angle, the launch sway, the base ball speed the Return Lane caps at shares of (`base_speed`), the combo numbers, coins per brick, the gap between the opening volley's balls (`multiball_gap`). The defaults in `balance.gd` are 0, so a number can only come from the file. A level's own numbers (the step's beat, the end distance, the boss's HP and pay) are in its scene. The rules' fixed numbers are constants on `Round` (`LOSS_LINE`, `ADVANCE_WAIT` ...) and `Board` (`MOAT`, `SCALE`).
- The coin formula is one function, `Coins.total(tally, stats)` in `src/sim/coins.gd`. It turns a tally into coins; `Coins.worth(brick, board, stats)` is what a level brick's break scores, its squares (at most 4) plus `Board.level` plus `stats.brick_coins` (Bounty's copies), whatever its HP.
- Colours are constants in `src/ui/palette.gd`, copied from [palette.md](palette.md). No other file contains a colour value, scenes and resources included: a script assigns the colour.

## Scene tree

```
Main                         never unloaded (src/main.tscn)
├─ View                      SubViewport, HDR 2D. The whole game draws in here at 1280 × 720
│   ├─ Backdrop              the base colour
│   ├─ Screen                holds MainMenu, Settings, End or Play; carries the theme
│   │   └─ Play              src/play.tscn
│   │       ├─ Hub           src/hub/hub.tscn; kept while a level is open
│   │       │   ├─ Bar       UiTopBar: back, the keys and coins, PLAY
│   │       │   ├─ Web       web.tscn: one upgrade_node.tscn per upgrade, with its cell and its links
│   │       │   ├─ Card      card.tscn: the pointed-at node's name, price and effect
│   │       │   └─ Levels    level_dialog.gd: the level dialog PLAY opens, a picture per level
│   │       └─ Level         src/level/level.tscn; play → summary, Retry back to play; freed when you leave
│   │           ├─ Arena     arena.gd, at (110, 94) plus the effects' shake, scaled by the level's zoom
│   │           │   ├─ Backdrop      the tint, motif, dust, the walls and the loss line
│   │           │   ├─ BoardView     every brick, in one draw
│   │           │   ├─ PaddleView
│   │           │   ├─ BallViews     the balls
│   │           │   └─ Fx            particles, shockwaves, trails, pop-ups (src/level/fx/fx.gd)
│   │           ├─ Hud               hud.gd: the top bar: the pause button, combo, keys and coins (the cash-out, the boss's drop)
│   │           └─ Summary           summary.gd: the result, Retry or Next, Upgrades
│   └─ WorldEnvironment      bloom
└─ Crt                       shows View through the CRT shader
```

- **Navigation.** Screens call `Main.show_menu()`, `Main.show_settings()`, `Main.show_hub()`, `Main.show_level(n)`, `Main.show_end()` and `Main.quit()`. `Main.show_end()` opens the end of the game (`src/menu/end.tscn`), the demo's text and wishlist when the build has the `demo` feature tag (`EndScreen.DEMO`) and the full game's otherwise; `show_end(demo)` picks one: `Level._ending()` calls it in place of Retry, Next or the way back from a Summary when `EndScreen.take()` says it is due, which is once per save once `Progress.unlocked` is past the last level, counted in `Progress.hints` as `demo_end`. `Main` swaps the child of `Screen` and `Play` switches between the hub and a level. Nothing uses `change_scene_to_file`, so bloom, the CRT and the music are set up once. `Main.show_level(n)` returns the level scene's root.
- **Back.** Every screen but the main menu has a back icon button and handles `ui_cancel` (Esc) itself: Settings and the hub go to the main menu, and a level's Summary and the end of the game go to the hub. During Play, Esc or the top bar's pause button pauses (and resumes) instead: `Level.pause()` stops the round, disables the Arena (so Fx holds still too) and shows a panel with Resume, Retry and Upgrades; the latter two drop the round unpaid. That panel is the way from a round to the hub. The pause button takes no focus, and a click on it never launches or fires. The window losing focus (`NOTIFICATION_APPLICATION_FOCUS_OUT`) pauses it as well. A handler marks the event handled (`get_viewport().set_input_as_handled()`) before it navigates, or the screen it wakes gets the same Esc.
- **Fullscreen.** Alt+Enter is the `toggle_fullscreen` action, and `Main._input` takes it before passing input on to `View`, so the Enter never presses the focused button or launches a ball. It checks the action exactly, since a plain Enter's release matches it otherwise. It turns `Settings.fullscreen` over, and `Settings` sets the window mode.
- **Entry scenes.** Each screen lane owns one or two scenes at fixed paths: `src/menu/main_menu.tscn`, `src/menu/settings.tscn`, `src/menu/end.tscn`, `src/hub/hub.tscn` and `src/level/level.tscn`. Each root is a full-rect `Control`.
- **The level's root** has four members, written out in `src/play.gd`: `level: int`, which `Play` sets before the scene enters the tree; `round`, the round on screen; `fx`, its `Fx` node; and `start(seed := -1)`, which starts a new round at once (the level opens with it and Retry calls it), with a fixed seed if one is given. Tests, shots and the effects drive the real level screen through them.
- `Level` (`level.gd`) holds the phase as an enum (play, summary). There is no state machine library. It owns the clock: it builds the round, steps it on the physics tick, and hands it to `Arena`, `Hud` and `Summary`, which only read it. A level opens straight into play with the ball on the paddle; the main menu's Play opens the highest level unlocked that way. It calls `Progress.finish_round` once, as the round ends, and `PlayLog.add` (`play_log.gd`, the play log in [devtools.md](devtools.md#what-exists-today)) once per round, as it ends or is left from the pause panel.
- Bricks are not nodes. `Arena`'s layers are plain `Node2D` nodes with no script: `arena.gd` draws each through its `draw` signal, and only when what it shows has changed. Every brick is one draw on `BoardView`, redrawn when a brick is hit or broken.
- The round steps 120 times a second and the screen draws at its own rate, so the paddle and the balls are drawn between where they were one step ago and where they are now. They are one step (8 ms) behind `ball.pos`, which the effects read directly.
- `Hud` and `Summary` build their controls in code, like the theme and the UI kit. The Summary appears half a second after the round ends, over an Arena that stays as it was, so effects keep running under it; later while a cash-out (`LevelHud.CASH_END`) or the boss's kill and drop (`LevelHud.boss_end()`, from `Fx.KILL_END`) is still playing.
- **The hub** is drawn from `Progress`: it redraws on `coins_changed`, `rank_changed`, `level_unlocked` and its own `visibility_changed`, never from `_process`, because `Play` turns its processing off while a level is open. A node's state is `HubWeb.state(node)`, worked out from the ranks (`Progress.rank`) and the links in `web.tscn` (read once): `OWNED` from its first copy, else `AVAILABLE` if it is the seed or next to a bought node, else `LOCKED` (`PREVIEW` instead under the Admin panel's Show all, `HubWeb.reveal`; nothing is previewed in play, 363). Only an `AVAILABLE` or `OWNED` node's next copy can be bought (`HubWeb.buyable`, which also asks `Progress.can_buy`, so not once maxed), and an `OWNED` node's last copy can be undone only while every other owned node still reaches the seed through owned nodes without it (`HubWeb.can_undo`; the seed only when it is the only one owned; a node's other copies always); a `PREVIEW` is shown dimmed and can be selected, not bought. A `LOCKED` node is hidden, with its links, and the arrow keys skip it. The web pans and zooms in `HubWeb._layout`: each node keeps its laid-out `home()` rect from `web.tscn`, and the view sets its `position` and `scale` from `pan` and `zoom` (its pivot is its centre). `HubWeb.fit()`, called once from the hub's `_ready`, centres the view on the shown nodes and zooms to fit them (0.5 to 1; the player's zoom runs from 0.45 to 1.5); `Play` keeps the hub, so after that the pan and zoom are the player's until the screen is opened again from the menu. The nodes pass the mouse on (`MOUSE_FILTER_PASS`), so a drag or the wheel over one reaches the web.
- **The menus** (the main menu, Settings, the Summary's buttons) share one selection, `UiTheme.selection(controls)`: hover takes the focus, the focus outline is off, and a plain button is drawn primary while focused and secondary otherwise. Settings shows it with `src/menu/cursor.gd`, a lit triangle beside the focused control.
- **The seam between the level screen and the effects** is written at the top of `src/level/fx/fx.gd`: where the `Fx` node sits, `watch(round)` and `clear()`, the `frozen` flag, the `shake` offset, and the z order. `z_index` sorts across the whole canvas layer, so the numbers are shared: what the level screen draws in `Arena` is at 0 (backdrop), 10 (bricks, items, paddle) and 20 (balls), `Fx` uses 1 to 99 (21 for Frag's, which ride over the ball they leave from), and `Hud` and `Summary` are at 100.
- **`Fx`** is one script with nine layers, each drawn from a plain list and clipped to `board.field()`: the combo fire's floor and flames at z 4 (`ComboFire`, src/level/fx/fire.gd, drawn through a shader), light pools at 5 and the Black hole's rings under the bricks, the Black hole at 16 (`HoleLook`, src/level/fx/hole.gd, which also stretches a ball it pulls through `Fx.ball_stretch`), squares and shockwaves at 15, pop-ups at 18, the trail at 19 and Frag's at 21, so nothing it draws covers a ball but Frag's, which ride over the ball they leave from. It holds the round it watches until `clear()`, which also disconnects it; a round that is thrown away without `clear()` is never freed. `frozen` is true during a freeze of its own or while someone holds it (a test, to stand a round still); `Fx` never clears a flag it did not set. The pop-up layer is scaled back by 1 ÷ zoom and draws in screen pixels. What each effect looks like is in [art.md](art.md#effects).
- **The HUD and the hub answer too.** A HUD number swells for a moment when it goes up, and the upgrade node just bought (not its other copies), through `UiTheme.pulse`. They read the round and `Progress`; `Fx` does not touch them. The HUD's combo cash-out ([art.md](art.md#level-screen)) draws its ring and squares on a child of its own, over everything in the HUD, not clipped to the arena and not shaken. It asks `Fx` for the bloom and the shake through `LevelHud.smashed`, which `Level` connects to `Fx.kick`: the one wire between them.

### Input

Everything is the mouse, Godot's built-in `ui_*` actions and these actions in the input map:

| Action | Keys |
|---|---|
| `paddle_up` | W, Up |
| `paddle_down` | S, Down |
| `toggle_fullscreen` | Alt+Enter |

`rotate_ccw` and `rotate_cw` (Q, E, the wheel) are still in the map from Setup, and nothing reads them.

A left click or Space (`ui_accept`) does one thing in Play: `round.launch()`, which sends the ball waiting on the paddle's face. `Level` reads the click in `_input`, since the screen's controls take clicks before `_unhandled_input` sees them, and never for a click on the pause button.

**The paddle** goes where the last thing the player used says. A held key (polled each tick) always has it. The mouse takes it back only by moving 4 px up or down from where it rested (`MOUSE_WAKES` in `level.gd`), so a resting mouse never pulls a key player's paddle away. The mouse's height is read in the level screen's own pixels and turned into units by `LevelArena.to_units`, not read inside `Arena`, so a screen shake does not move the target.

## Rendering

A render spike settled this in Godot 4.7.2 before any screen was built.

- **Renderer:** Forward+ on desktop. The web build (`tests/run.sh export web`) can only use the Compatibility renderer (WebGL 2). It runs the same chain with two differences, each handled where it happens:
  - Its glow pass hands the Crt pass sRGB, not linear. It gets there through an approximate round trip that crushes dark neutrals. The Compatibility branch of `to_srgb` in `crt.gdshader` undoes that round trip instead of converting. Neutrals then read back exact, except that a channel under about 7/255 comes back as 7, and lit colours land within a few values of Forward+.
  - Its glow is screen-blended in sRGB, so halos are much fainter and grow with an area's brightness, not with its boost. `Main` multiplies `glow_intensity` by `GLOW_COMPAT` (4) on that renderer. At that scale, bricks at rest and at the top of a combo look like Forward+. The halos on the menu and the hub are about a third as strong, and the ball's is mostly gone. No single scale matches everywhere; a match would need the glow done in the Crt pass for that renderer.
- **The chain.** The game draws into `View`, a `SubViewport` with HDR 2D on and a `WorldEnvironment` whose glow is the bloom. `Crt`, a `TextureRect` under `Main`, shows `View`'s picture through `assets/shaders/crt.gdshader`. HDR 2D is on for `View` only, never in the project settings, so a screenshot of the window is exactly what is on screen.
- **The Crt pass always runs.** `View`'s picture is linear and holds values over 1. The shader brings them back into range without changing their hue and converts to sRGB; with the CRT setting off it does only that. The setting switches the shader's `enabled` flag. Never hide `Crt` or remove its material.
- **Lit colours.** A lit thing is drawn in `Palette.lit(colour)`, which multiplies the colour in linear light so it lands over the bloom threshold. Anything not passed through it keeps its palette value and does not glow: every neutral reads back pixel-exact. `Palette` names the boosts: 4 for shapes and big numbers, 12 for the ball, 8 for small lit text, 2 for a lit fill under dark text.
- **What a lit colour looks like.** On screen it is the full-brightness version of its hue. Cyan, gold, lemon, red and white come out exact. The others come out brighter than their hex: a plain brick's `ca52c9` shows as `ff6afe`, blue as `00d2ff`, green as `aaff6a`. So [art.md](art.md#checking-an-asset)'s colour check holds for unlit colours only. A pale colour comes out almost white, which is the ball's, so no lit colour is pale (see [palette.md](palette.md#rules)).
- **Bloom strength.** `glow_intensity` is 0.06 at rest. Effects raise it through `Main.set_bloom(0..1)`, up to 0.18; from about 0.2 the 2 px gaps between bricks fill in. The combo alone takes it to 0.7 of that range and flashes use the rest. Reduce flashing lowers the top to 0.09.
- **Fading a lit colour.** The Crt pass shows any over-bright colour at the full brightness of its hue, so a lit colour at half alpha looks the same as at full. To fade one, lower its boost toward 1 first and its alpha only after that (`Fx._lit`).
- **Resolution.** `Main` resizes `View` to the window's real pixels and keeps 1280 × 720 coordinates inside, so text is sharp at any window size, and it shifts the glow levels so halos keep their size.
- **A double click across a change of screen.** `Main` drops the second press of a double click (the press Godot marks `double_click`, from the OS) when the screen has changed since the press before it. Otherwise it presses whatever the new screen has under the pointer: a level's round, where a click launches the ball, opens under the hub's PLAY and the menu's Play. A second click slower than the OS's double click goes through.
- **Input.** `View` gets no input by itself. `Main` pushes every event into it, with mouse positions moved the way the shader curves the picture, so a click lands on what is drawn under it. Code inside `View` reads the mouse as usual. `Main` also tells `View` when the pointer enters and leaves the window; without that no tooltip shows.
- **A tooltip costs a key press.** While a tooltip shows, Godot spends the next key press on closing it, and no screen gets that key. Give `tooltip_text` only to controls nobody presses keys over, and to nothing that is on screen during Play. Nothing in the game has one now: the back button lost its tooltip because the key it ate was the one that launches the ball.
- **Stay on canvas layer 0.** Anything on a `CanvasLayer` above 0 inside `View` is drawn after bloom and does not glow. Pop-ups and tooltips are embedded in `View`, so they get the CRT too.
- **Limits.** Thin lit shapes need more boost than thick ones. A lit hue drawn without `lit()` still glows faintly as a large shape if its largest channel is near `ff`. Halo size is close across window sizes, not equal.
- **Screenshots can be trusted** for colour, bloom and the CRT: the same frame on a real GPU and under `xvfb-run` differed by at most 6 in 255. They say nothing about frame rate, the letterbox bars, or how the pixel fonts land at window sizes that are not a whole multiple of 720.

## Autoloads

| Autoload | Holds | Signals |
|---|---|---|
| `Progress` | The save slot: coins, upgrade ranks (which are also the web nodes owned, one per upgrade: `owned_count()`, `copies()`), highest level unlocked and how many times each hint has shown (`hints`). Also `upgrades()`, `rank`, `cost`, `keys()` (the keys the bosses' first kills paid, plus `key_bonus` (the Admin panel's, not saved), less the key prices of the key upgrades owned; `level_keys` holds each level's payout), `can_buy`, `buy(u)`, `undo(u)`, `stat(name)`, `snapshot()`, `is_unlocked`, `is_cleared`, `finish_round` and `save()`. `level_count` is the number of levels, which a test may set | `coins_changed(coins)`, `rank_changed(upgrade)`, `level_unlocked(level)` |
| `Hints` | The onboarding hints: one table of rows (`rows`), the moments (`WAITING`, `CLICKED` ...), `moment(m, ctx)`, `text(place)`, `showing(place)`, `context(place)` and `seen(id)`. The seen counts are `Progress.hints`. See [Hints](#hints) | `changed(place)` |
| `Settings` | CRT, reduce flashing, fullscreen, music volume, sound volume, mute in background. It also sets the two bus volumes, and mutes Master while the window is out of focus if asked | `changed` |
| `Sfx` | A constant for every cue, `play(cue, pitch)`, `music(level, screen)` (the level's piece, its base stems set by the screen and its heat by the combo; `music_targets` and `music_step` are the rules as pure functions), `payoff(count)` (a combo's cash-out tier), and `connect_round(round)`, which wires a round's signals to their cues and the combo count to the heat so no scene holds audio glue (see [audio.md](audio.md), "Music playback"). It also plays the click of every button itself, by listening for buttons entering the tree, except those in the group `Sfx.QUIET`; the header of `sfx.gd` says which screen plays each other UI cue. `Sfx.combo_pitch(count)` is the brick break's pitch at a combo count. A cue in `Sfx.GAP` (cue to seconds: the boss hit's booster shot blast) plays at most once per its gap, and a play inside it is dropped | `played(cue, player)`, for tests |

- The save is `user://save.json` with a `version` field, so a later build can read an older save (version 1 had no node names, so its ranks are refunded as coins; version 3 removed Wall Segment, Growth, Growth Reach, Growth Pulses and Overgrowth; version 4 priced Arena Size in gold and version 5, the pacing's list, moved it back, priced the four gold upgrades (then a Gold category; 192 moved them to their mechanics' with no bump, as no price or resource changed) in gold and made the key nodes one copy each, and version 6 (292) made Arena Size, Brick Density and Shove key nodes and Frag a coin node, so an older save's copies of what moved are refunded in the resource they cost, at `Progress.MOVED`'s prices). The refund rules are in [overview.md](design/overview.md#save-data), "Saves across tweaks": `Progress.web_nodes()` reads `web.tscn`'s nodes for them, and `Progress.GONE` holds a removed upgrade's prices. An older file's `owned` (node names, which the ranks give) and `layouts` (from when items were placed) are ignored on load and dropped at the next save, with no version bump. Its shape is written at the top of `src/autoload/progress.gd`. Settings are `user://settings.cfg`.
- `user://` is `~/.local/share/breakin-cremental/` on Linux (a custom user dir), so the purged build's files under `godot/app_userdata/` are never read.
- `Progress` saves after every purchase and undo and after every round.
- `Progress.use(path)` and `Settings.use(path)` switch to another file. Tests and the screenshot harness call them, so they never touch the player's files.
- Audio buses (`default_bus_layout.tres`): `Music` and `Sfx` feed `Master`, which has a limiter.
- Nothing in `src/sim/` touches an autoload.

## Hints

A hint is a line of text or a swelling control that teaches one thing at the moment it is about, and goes when the player does that thing. It never pauses the round and never needs a click. Everything about what to say and when is one table, `rows`, at the top of `src/autoload/hints.gd`; screens only report what happened and show what they are given. The header of `hints.gd` is the full contract.

Three words:

- A **moment** is something that happened: a round began and its ball waits to launch (`WAITING`), a ball left the paddle by a click (`CLICKED`) or by a click or Space (`FIRED`), a ball came back to wait on the paddle mid-round (`RESPAWNED`) and has waited 5 s there unfired (`UNFIRED`, which the level screen times in play), the Summary opened (`SUMMARY`), the hub came on screen (`HUB`), a node was bought or undone (`BOUGHT`). The level screen reports its own with `Hints.moment(Hints.WAITING, ctx)`, where `ctx` is a Dictionary of what the rows may ask about: the level and the round's stats (its `Balance`). A place keeps the ctx of the moment that showed its hint for as long as the hint shows, which can outlast the level screen, so the ctx holds the stats and never the round itself. `SUMMARY` adds whether the level was cleared, whether this was its first clear and the round's end (`reason`); a row reads the reason rather than the round because Retry starts a new round while the Summary's hint still shows. The hub reports `HUB` deferred, and only while it is visible, because `Play` makes the hub on its way into a level too and hides it at once; its ctx says whether the seed can be bought (`seed`) and whether a key node can (`keys`). `Hints` hears `BOUGHT` from `Progress.rank_changed` itself.
- A **place** is where a hint shows: `&"hud"` (the level HUD's hint line, in the top bar's middle while the ball waits), or `&"summary"` (a line on the Summary). Only one hint shows at a place at a time. The hub shows no text hints. A row with only a pulse takes a place of its own (`&"hub_seed"`, `&"hub_play"`, `&"hub_keys"`), so it never knocks a line down.
- A **row** is one hint: an `id`, the moment it shows `on`, the place it shows `at`, an optional condition `when` (a function of `ctx`), a `text`, an optional `pulse` (node names to swell), the moment `until` that retires it for good, the moment `ends` that takes it down without retiring it, and how many `times` it may show (1 if left out).

On a moment, any row showing whose `until` it is retires, and any whose `ends` it is goes. Then each place that has a row for the moment is decided again: what showed there goes, and the first row in the table for that moment whose condition holds and that has showings left takes the place. Each showing is counted in the save (`Progress.hints`, id to count), so a hint shows only so many times in a save's life, and a new or reset save brings them all back. A hint due while another holds its place waits for the next time its moment comes.

**Showing hints on a screen.** A screen that hosts a place reads `Hints.text(place)` when it draws its line, and again when `Hints.changed` names that place:

```gdscript
Hints.changed.connect(_on_hints)        # in _ready: a method, so it goes with the screen
func _on_hints(place: StringName) -> void:
    if place == &"summary":
        _line.text = Hints.text(&"summary")
```

A placeholder in a row's text that the moment's `ctx` does not fill is left for the screen: the HUD fills `{line}` with its own first line, so a row whose text is `"{line}"` turns the line the screen already shows into primary text. The HUD (`hud.gd`, `_show_hint`) shows a hint in the `Lead` type, primary text, over one line of its own secondary text.

A pulse needs no screen code: `Hints` swells every visible control whose name matches (`UiTheme.swell`) while the row shows and stops it (`UiTheme.unswell`) when the row goes. The names are the pattern, so the nodes a pulse points at are named for it: web nodes by their names in `web.tscn`, and the top bar's PLAY is `PlayLevel`, because a pattern `Play` would also match the `Play` scene's root. Two screens adjust what `Hints` swelled: the hub (`_still()`) stops the pulse on any web node it can't buy now, and the web's `_layout` swells a node again after a zoom, from its new scale.

**Adding a hint** is adding a row under its bucket's comment in `rows`. If no moment fits, add a constant beside the others, call `Hints.moment` where it happens, and list it in the header. The checks for the table's rules are in `tests/cases/hints.gd`, which swaps `rows` for test rows. Each bucket of hints has its own case and shot list: `hints.gd` (the table, O1, O5 and O16), `hints_level.gd` (the combo line and the Summary) and `hints_hub.gd` (the hub and its web).

## File layout

```
project.godot  default_bus_layout.tres  icon.svg  icon.png (the boot splash, a render of icon.svg)
flake.nix  flake.lock     the Nix dev shell: Godot and its export templates, xvfb-run, Node and patchelf
export_presets.cfg        the Linux, Windows and Web release builds (see Tests, `tests/run.sh export`)
licences/     godot.gd    writes the engine's licence and third-party notices beside a build; left out of the export
src/
  main.tscn  main.gd      the render chain and navigation
  play.tscn  play.gd      the Hub and Level switch
  autoload/   progress.gd  hints.gd  settings.gd  sfx.gd
  sim/        round.gd  board.gd  brick.gd  crate.gd  level_move.gd  ball.gd  paddle.gd  hit.gd  collide.gd
              combo.gd  tally.gd  coins.gd  balance.gd  laying.gd  laying/<pattern>.gd
  content/    levels.gd  level_data.gd  upgrade.gd
  level/      level.tscn  level.gd  arena.gd  hud.gd  summary.gd  play_log.gd
              fx/fx.gd  fx/fire.gd  fx/hole.gd
  hub/        hub.tscn  web.tscn  upgrade_node.tscn  card.tscn, each with its script, and level_dialog.gd
  menu/       main_menu.tscn  settings.tscn  end.tscn (the end of the game, the demo's in the demo build), each with its script, cursor.gd, credits.gd (the credits text) and logo.gd (the menu's logo)
  ui/         palette.gd  theme.gd  glyph.gd  upgrade_icon.gd  coin.gd  price.gd  pips.gd  bar.gd  back_button.gd  top_bar.gd
              links.gd    `Links`: the wishlist and feedback URLs, the one place they are set, and `wire()`, which hides a button while its URL is empty
  debug/      admin.gd    the testing panel (` in a debug build): coins, gold and keys (`Progress.key_bonus`, not saved), the copies owned (a count per upgrade owns that many on its node, joined to the seed or not; `HubWeb.own`), levels unlocked, presets for each level's three phases and Cleared (`phases.gd`, for the strategy and key order picked), Show all (`HubWeb.reveal`: locked nodes show as previews). A release export leaves debug/ out, so `Main` loads admin.gd by path
              looks.gd    `Looks`: the animation preset picker (F1 in a debug build, devtools.md): flips `Fx.looks`, the game's six beats, by hand or by a preset from `looks.json` (069's seven and each level's three, copied from plan/)
              metrics.gd  the playtest metrics (devtools.md): one JSON line an event to the git-ignored `playtest.jsonl` when Main is run from the project with a window; `Main` adds it beside the Admin panel, and it reads the rounds from the level screen and the buys from `Progress.rank_changed`
              phases.gd   `Phases`: the nodes owned at the start of each level's three phases (upgrades.md, "Mechanics by level") for every bot strategy and key order, read from `phases.json` (made by `bot presets`) by the Admin presets and `bot sample phase=N`
data/
  balance.tres
  upgrades/   one .tres per upgrade
levels/       level_1.tscn ... level_10.tscn    each level a place that plays a pattern scene (316's order with 379's swap, levels.md "The boss")
              columns.tscn  march.tscn  checkerboard.tscn    the painted patterns
              stairs.tscn  scatter.tscn  locks.tscn  teeth.tscn  blocks.tscn  invaders.tscn  jostle.tscn    the generated patterns
              level.gd  bricks.tres  bricks.png    the root script and the tile set every level shares
assets/
  audio/      gen.mjs  demo.html  wav/    the sound cues
    music/    gen.js  kit/  manifest.json  music_<level>_<role>.ogg  payoff_<tier>.ogg    the music (audio.md, "Music files")
  fonts/      each font with its licence
  shaders/    crt.gdshader  fire.gdshader
tests/
  run.sh                  every command below
  test.gd  test.tscn      the headless runner
  cases/                  one case file per lane, plus the few that belong to none (see Tests)
  shots.gd  shots.tscn    the screenshot harness
  shots/                  one shot list per lane with something to show, plus contracts, the two play-test lists, hud, upgrade_icon, ending (the end of the demo and of the full game, and the link buttons, shown), store, store_hd and brand
  balance.gd  balance.tscn   the bot
  clips.gd  clips.tscn    the clip harness: records a clip with the movie maker and encodes it (see Tests)
  clips/                  one clip per file, for the store page and the creators (docs/business/media/raw/)
  render.gd  render.tscn  the render harness: pieces through the real bloom, keyed to transparent PNGs at any scale (see Tests)
  renders/                one render list per file (docs/business/media/render/)
  media/                  scripts that cut the store media from shots and clips: brand.sh, shorts.sh, trailers.sh, gallery.mjs, beats/, trailer/
  export.gd               the release check, added to the exported Linux build as an autoload
  out/                    what tests write; ignored by git and by Godot
build/        what `tests/run.sh export` writes; ignored by git and by Godot
```

The theme is built in code (`UiTheme.build()` in `src/ui/theme.gd`), because a theme saved with colours in it would be a second place that defines them. `build()` always returns the same `Theme`, and `Main` puts it on `Screen`. A theme only passes down through `Control` nodes, so text under a `Node2D` (the effects' pop-ups) takes its font from `UiTheme.numbers()` and its size from `UiTheme.number_size(px)`. The top of `theme.gd` lists the type variations and shared widgets by name. A screen picks a look with `theme_type_variation` and never restyles a control. The two pixel fonts only come in the sizes where every stem is the same width (see [art.md](art.md#type)), so lay out against the sizes `theme.gd` gives, not the ones a mockup shows.

A level scene's root is a `TileMapLayer` with `levels/level.gd` and the tile set `levels/bricks.tres`. The scene paints phase 1's pattern; the round builds the rest from its fields ([The level as built](#the-level-as-built)), and each level's values are in [levels.md](design/levels.md):

| Field | What it is |
|---|---|
| `title` | The name in the hub's level dialog |
| `rows` | Grid rows, a multiple of 4; columns are rows × 3.75 |
| `advance` | One `LevelMove` (`src/sim/level_move.gd`): how the field comes on, in waves (`waves`, `size`, `apart`) that step `by` columns once a cycle, from `first` s and every `every` s after |
| `repeat` | The pattern's width in columns (`Board.repeat`) |
| `length` | The end distance in columns as painted: where the pattern ends and the boss stands (`Board.length`) |
| `boss_hp` | The boss's HP (`Board.boss_hp`); 0 for no boss |
| `keys` | The keys the boss's first kill pays, read alone by `Levels.keys(n)` |
| `tint`, `motif` | The screen's colours (`Palette.TINTS`) and the backdrop's faint pattern |
| `density`, `fills`, `slope`, `noise` | The layouts Brick Density packs to, the density at each rank, for Stairs the columns each brick row steps right, and for Scatter the noise its density follows (`Board.densify`; Locks, Teeth, Blocks, Invaders and Jostle need none: their `LOCKS`, `TEETH`, `SHOVE`, `INVADERS` and `JOSTLE` advances lay them out) |

A tile is one brick cell. Its custom data `hp` is the brick's HP. The tile with `hp` 0 is no brick but a cell the bot aims at (`LevelData.aims`; no level marks one now). The tile picture is white with the HP as a digit, and `level.gd` tints it in the editor (`Palette.BRICK` for 1 HP, `TOUGH` above, `PLAYER` for an aim mark), so no colour is stored in `levels/`.

**Class names are global.** A script gets a `class_name` only when another file has to name the type. A screen's classes start with `Level`, `Hub` or `Menu`. No class is named after an autoload.

Godot's generated `.import` and `.uid` files are committed. `.godot/` is not.

## Tests

Everything runs through `tests/run.sh`, which moves `user://` inside the checkout (`tests/out/user`), so worktrees running at the same time share nothing. Tests and shots are scenes, not `godot -s` scripts, because a `-s` script cannot see the autoloads.

| Command | What it does |
|---|---|
| `tests/run.sh import` | Imports assets. Needed once in a new checkout and after adding files |
| `tests/run.sh test [case…]` | The headless self-check: plain checks with no test framework. It runs every file in `tests/cases/`, prints `ok` or `FAIL` lines and exits 1 on a failure. A Godot error while a case runs fails the case |
| `tests/run.sh boot` | Runs the main scene headless for 5 seconds and fails on any error |
| `tests/run.sh shots [list…]` | Boots the real `Main` under `xvfb-run` and saves PNGs to `tests/out/shots/<list>/`, bloom and CRT included. Each file in `tests/shots/` is a list of shots; a shot can start from a fresh, mid-game or maxed save and can capture a strip of frames. A shot's setup can also measure the picture and log an error, which fails the run: the `white_<n>` shots of the `contracts` list check that no brick on any level comes near the ball's white, at rest and at the top of the bloom |
| `tests/run.sh bot [mode] [key=value…]` | `tests/balance.tscn`: a bot plays the rules headless with a paddle that stands in for a person: one player who plays well (it sees the ball 0.12 s late, aims with an error of 8 units and steers the ball toward the bricks' middle, or at the cells a level marks) but moves the paddle at 80% of its upgraded speed, so it drops balls when the paddle has shrunk, the ball is fast or several are in play. `sample` (the default) plays one level (or each, `level=all`) with one set of upgrades (`ranks`, or `phase=1` to 3 for the phase table's copies at that phase, of a `strategy` and `keys` order, `src/debug/phases.gd`, the one source the Admin presets read too) over `seeds` seeds, split over `workers` Godot processes at once (the CPU count by default), each writing its own JSON to `tests/out/bot/<out>/`, then joined in seed order, so the results do not depend on the worker count. Per round it reports the coins and gold paid, the distance reached (the share of the way the boss came toward the loss line), the share of the boss's HP taken and whether it was killed, the round's length, the damage by source (`Tally.damage`: the ball, the extras of crit, Execute, Opener, Deep Strike and Boss Damage, Explosion, Lightning, Frag, Burn), the paddle's HP left and the balls lost; per sample each as min, quartiles, max and mean. `check` (the bot's own self-check, seconds) checks the player almost never drops its one ball on a test board, that a seed gives the same line twice, that every source's damage shows with every upgrade owned, that 2 workers give the rounds one process plays, that a short path buys on its first round, and that the same path again plays no new round; `trace` prints one round's bounces, hits and losses. The keys are listed at the top of `tests/balance.gd`. Results go to `tests/out/bot/<out>.json`. It is the tool for the difficulty risk in [design.md](design.md#risks). `paths` chains samples into an upgrade path for each strategy from a fresh save, all paths a round in one batch over the workers, every sample on the same seeds, so each level and set of upgrades is played once a run and shared by every path that reaches it (kept for the next run in `tests/out/bot/cache/`, under a hash of `src/`, `data/`, `levels/`, the bot and `project.godot`, so a change to any of them plays it again): each round the median round of each level in play, the level played, what was bought, the rounds each level's phases start and it is overtaken, the web (owned, on offer, affordable) at each phase change, and flags where the pace is off ([design.md](design.md#progression), "How it is measured"; the rules atop `tests/balance.gd`), to `tests/out/bot/paths.json`. `presets` plays every strategy in every key order and cuts each path at its phase changes into `src/debug/phases.json`, the phase table. *Planned (138):* an HTML report from it |
| `tests/run.sh export [linux\|windows\|web\|all]` | Release builds from `export_presets.cfg` into `build/<platform>/` (all by default), with the official export templates the dev shell names, and beside each the licence texts a distributed build must carry: the engine's, written by `licences/godot.gd`, and each font's `OFL.txt`. Scripts are exported as compressed binary tokens (no comments), text resources become binary (behind `.remap` files, which `ResourceLoader.list_directory` sees through, so `Progress` still finds every file) and `tests/`, `docs/`, `src/debug/` and `licences/` are left out. It then runs the Linux build headless for 5 seconds and fails on any error: a release build ignores `-s`, so an `override.cfg` beside a copy of it adds `tests/export.gd` as an autoload, which checks that every upgrade loads and that neither `src/debug/` nor a debug build (the Admin panel) got in. On NixOS the copy is pointed at the shell's glibc with patchelf. This check runs only on `export linux` or `export all`. The Web build, `build/web/index.html`, is for itch.io. It is single-threaded with no GDExtension, so the host needs no cross-origin isolation (SharedArrayBuffer), and it always runs the Compatibility renderer (see [Rendering](#rendering)). Nothing checks it automatically. To check it, serve `build/web/` (`nix shell nixpkgs#python3 -c python3 -m http.server`) and open it in a browser. The build saves to the browser's IndexedDB. Its AudioContext starts suspended and resumes on the first click |

A lane adds its own `tests/cases/<lane>.gd` and `tests/shots/<lane>.gd` and never edits another's. All the cases run in one process, so the runner gives each a fresh save and the default settings, whatever the case before it did. The cases cover the physics rules (constant speed, minimum angles, no tunnelling), the brick and hit counts of each level against [levels.md](design/levels.md), upgrade costs, the coin formula, a save round trip, the layer rules, the onboarding hints (see [Hints](#hints)), and each screen through the real `Main` with pushed input events. `tests/cases/middle.gd` holds every level to its boss's front reaching the arena's middle at `Levels.MIDDLE` (75 s) and a pace of rows ÷ 12 columns a second (Blocks to the nearest its whole blocks come, at twice the pace), at 12 to 32 rows and every Brick Density rank (438), and each such level checks its rule in a case of its own, `tests/cases/lays_<pattern>.gd`.

`tests/cases/loop.gd` walks the whole game in one go, with the CRT on and through input events alone (only the coins for its purchases are handed to it): the menu, Play into level 1's round, the pause panel to the hub on a fresh save, a round to its end, the Summary, purchases, the level again, Retry, the way back out, and the CRT toggle in Settings. After each step it checks the screen and the save file, and after Retry that the round just played has been freed. It belongs to no lane; it is the check that the lanes still fit together.

Four more cases and five shot lists belong to no lane. They overlap the lane cases on purpose and are kept apart from them:

- `tests/cases/fuzz_logic.gd` and `tests/cases/fuzz_physics.gd` play random rounds against the rules, with the docs as the oracle: the first checks what counts (hits, blasts, the tally, coins), the second the ball and the sweep at every step. Both use fixed seeds, so a run always gives the same result. For a longer hunt, `FUZZ_N=500 FUZZ_SEED=7 tests/run.sh test fuzz_logic` and `FUZZ_ROUNDS=<n> FUZZ_FROM=<seed> tests/run.sh test fuzz_physics`.
- `tests/cases/play_level.gd` and `tests/cases/play_hub_menu.gd` are a first player's pass, with real input events, over the level screen on all three levels and over the hub, the menu, Settings and the joins between the screens. They hold the regressions for what the play tests found (a double click that crosses a change of screen, the panels' sizes, each node's text against [upgrades.md](design/upgrades.md)). `tests/shots/play_level.gd` and `tests/shots/play_hub_menu.gd` are their pictures.
- `tests/shots/upgrade_icon.gd` shows every upgrade's icon.
- `tests/shots/store.gd` takes the store page's pictures ([demo-release.md](business/demo-release.md), item 17) from real play by the bot's player at the mouse: a cash-out mid-flight, a busy level 3, the web well filled in and level 1 early, mostly as strips to pick a frame from. The picks go in `tests/out/shots/store/`. `tests/shots/store_hd.gd` takes the Steam screenshots the same way at 1920 × 1080, and `tests/shots/brand.gd` the 4K frames `tests/media/brand.sh` cuts the capsules from (run only when named).
- `tests/run.sh clip <name> [knob=value...]` records `tests/clips/<name>.gd` with Godot's movie maker (`tests/clips.gd`, whose top gives the contract): the real `Main` in a 1920 × 1080 window on the virtual display (or the clip's `size`), 60 fps fixed, bloom and CRT on, its own save and settings in `tests/out/clips/`. The clip's one function, `record(main)`, sets the save, leaves the menu before its first await (the menu shows the title, which is not final) and plays, usually with `tests/shots/store.gd` `play()`, the bot's player at the mouse. `ffmpeg` (in the dev shell) encodes the AVI to `$MEDIA/<name>.mp4` (default `docs/business/media/raw/`, git-ignored): H.264 CRF 16, limited-range BT.709, AAC through a limiter that keeps the true peak under -1 dB, printed at the end. `size` reaches the movie maker through an `override.cfg` written for the run, since it takes its size from the project settings as Godot starts. `tests/clips/cash_out_l3.gd` plays level 3 with everything owned to its clear and the Summary (about 15 s).
- `tests/run.sh render [list...]` runs `tests/render.gd` (its top gives the contract): the real `Main` offscreen in a SubViewport sized 1280 × 720 times each scale (1, 2 and 4 by default), so `Main._fit` sets View and the glow levels as for a window that big, CRT off, View clear so the backdrop is black. A second SubViewport keys the picture: alpha is the brightest channel and the colour is divided by it, exact over black and close over the base colour. Each picture is cropped to what was drawn and saved to `docs/business/media/render/<list>/<name>@<scale>x.png` (committed). Each list in `tests/renders/` returns pieces, each a function building a fresh node for the Screen. Under Hyprland the window goes to the hidden special workspace `render` and the real GPU; elsewhere to xvfb.

A case that connects a lambda to a round's own signal must not read that round inside the lambda, or must disconnect it when done: the round then holds itself and is never freed, and Godot reports thousands of leaked objects when the run exits.

`tests/cases/contracts.gd` also holds the checks that cross lanes, for the ids typed by hand in more than one place: every `Sfx` cue has a wav file, every upgrade's category is a `Palette` meaning and its stat a `Balance` property; the web scene has one node per upgrade and one seed, every node can be bought in the scene's order and nothing is reached before what it needs; each Admin preset is a list of copies bought in order, each a web node's name on offer or owned and not maxed once the ones before it are owned, that leaves the keys at 0 or more; the key rule holds on the real levels and upgrades; with every Explosion and Explosion Size copy owned a blast sets off fewer than one other explosive brick on average; with every upgrade owned the snapshot moves each number a round reads off its base. It then plays every level to its end, on a fresh save and with every upgrade owned. A new upgrade or level is covered without touching the case. The shots are for the check in [art.md](art.md#checking-an-asset).

## Left out on purpose

- An entity-component system
- A state machine library
- One node per brick
- A global event bus
- A general modifier system. The stat lookup is enough until an upgrade needs something it can't express.

