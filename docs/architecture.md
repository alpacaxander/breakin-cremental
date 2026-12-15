# Architecture

How the code is organised. This is meant to last through development, not only the demo. The names of files, signals and functions below are the contract the code is built against; the doc comments in the files themselves give the details. Change a name when it turns out wrong, and update this file.

## Goal

The game grows in four ways: more levels, more upgrades, more special bricks and more powers. Adding one of these should mean adding a file, not editing a central script.

The purged build is the warning. Its `arena.gd` was 1,536 lines that held rules, drawing and effects together.

## Three layers

| Layer | Where | What it is |
|---|---|---|
| **Rules** | `src/sim/`, `src/kinds/` | Plain GDScript objects. No nodes, no drawing, no sound, no autoloads |
| **Screens** | `src/level/`, `src/hub/`, `src/menu/`, `src/ui/`, `src/main.gd`, `src/play.gd` | Nodes that draw the state of the rules and send them input |
| **Data** | `data/`, `levels/` | Godot resources and scenes, edited in the editor. Numbers live here, not in code |

`src/content/` sits between data and the rest: it finds the level and upgrade files and reads them. `src/autoload/` holds the three autoloads.

Dependencies point one way: screens know the rules, and the rules know nothing about screens. Effects and sound listen to signals from the rules. The rules never call them and never wait for them.

Because the rules have no nodes, a round runs headless. Tests check the physics without a window, and a bot can play a level to check its difficulty (see [Tests](#tests)).

`tests/cases/layers.gd` holds two of these rules: nothing under `src/sim/` or `src/kinds/` extends Node or names an autoload or a screen class, and no file but `src/ui/palette.gd` contains a colour literal.

## The round

`Round` (`src/sim/round.gd`) is one attempt at a level. It owns the board grid, the balls, the paddle, the items the rules put up (Black Holes, Cannons, the Valve's wall), the drops and the power queue, the combo, the advance and the tally. Its doc comment gives the order of everything that happens when a round is built, in one step and on one brick hit.

- **Inputs.** `Round.new(board, layout, stats, seed)`. A round is built from four things: the level's bricks (a `Board`), a `Layout`, a snapshot of the stats (a `Balance`), and a random seed. It reads nothing else, so the same four inputs and the same paddle input always give the same round. Nothing is placed by the player: the level screen passes an empty `Layout.new()` and the cross-lane tests `null`; only the rules tests build layouts by hand. `Layout` (items, `fits`, `fitted`, `to_data`) stays because the items the rules put up are `Layout.Item`s.
- **Tick.** The level screen calls `round.step(delta, paddle_target)` from `_physics_process`, so the rules run on Godot's fixed tick, 120 a second. Collision is swept (see [physics.md](design/physics.md)) and a ball's path is measured from where it last turned (`Ball.from`), so nothing tunnels at any speed or step size. With one ball and a paddle that stays put the result doesn't depend on the tick rate at all. With a moving paddle or several balls a round is still deterministic but tied to the step: the paddle is where `step` last put it, and each ball finishes its step before the next one starts.
- **Built once.** The round counts its level bricks when it is built, so after `Round.new` the board changes only through the round itself (`hit_brick`, `restore`, the advance and the pattern's copies). Prepare the `Board` first, then build. To place or aim a ball, use `ball.put(pos, dir)`.
- **Paddle input.** `paddle_target` is where the paddle's centre should go, in round units. The round moves the paddle toward it at paddle speed. A held key passes `-INF` or `INF`.
- **Freeze on big hits.** The level screen owns the clock. To freeze, it skips `step`. The effects ask for a freeze through `Fx.frozen` (see [Scene tree](#scene-tree)). The rules don't know about it. A round ends inside `step`, so a freeze on the last hit holds the end back by its length (0.05 s at most).
- **Random.** The round has its own seeded `RandomNumberGenerator`. It picks the special bricks with it as it is built, and the Black Holes' spots and Wormhole exits as they come. The level screen takes a new seed for every round (Retry included); `start(seed)` fixes one, so a test or a shot gets the same special bricks every time.

### The level as built

A level scene is phase 1's pattern, painted; the round builds the rest when it starts, so every brick is known up front ([levels.md](design/levels.md)).

- **Pattern and end distance.** `Board.repeat` is the pattern's width: the level bricks in its last `repeat` columns are copied every `repeat` columns further right, made off screen as the field moves. `Board.length` is the end distance, in columns as painted: the boss's column. The copies stop `Board.MOAT` (4) columns short of it, across the whole height (`Board.pattern_end()`), so nothing stands above, below or behind the boss.
- **The boss.** With `Board.boss_hp` above 0 the round puts one level `Brick` of kind `&"boss"` (`Round.boss`) in `Board.boss_size()` brick cells from `length` (every brick row, and as wide as it is tall); every one of its cells holds the same brick. Every kind of damage hurts it once per hit, however many of its cells a blast or a Zap covers. When it breaks it pays `Board.boss_pay` as a lump sum in points (`tally.boss`), flat, never multiplied, and the round ends `CLEARED`. A board with no boss (the bot's and the tests' own) clears when every level brick is broken.
- **Special bricks** are picked across the whole level as it is built: the bricks on the board, off screen included, and every copy the pattern will make before the end distance. First, for each `BrickKind` in `Kinds.bricks()` order, `kind.count(stats)` bricks are picked at pure random among the standard level bricks no earlier count took; then each brick left rolls each kind's `stats.chance(id)` in the same order and the first that lands wins, so one brick is never two kinds. The boss is never special, nor is a painted special changed. A copy not made yet keeps its kind in `Round.ahead` and takes it when it is made ([bricks.md](design/bricks.md#placing-special-bricks)).
- **The advance.** Each level has one `LevelMove` (`Board.moves`, `src/sim/level_move.gd`): the whole field, boss included, steps one column toward the paddle every `every` s. A step waits while a ball is in its way (or while the back wall would move over one), and catches up after; once it has waited `Round.ADVANCE_WAIT` (2 s) it goes anyway, carrying the balls and shots in its way its step toward the paddle. While a ball waits on the paddle (`Round.held`) the field, the clock and the combo wait too. `round.next_shift()` says when the next step is due.
- **The loss line** is on the first column boundary at least `Round.LOSS_LINE` (64 units, 4 brick widths) right of the paddle's face (`Round.loss_line()`), so a brick can stand on it. A level brick whose paddle-side face has moved past it ends the round `LINE`; placed bricks never cross it. `round.line_gap()` is how far the nearest level brick is from it, which the arena reads to fade the line in.
- **The back wall** (`Round.back_wall()`) stays at the grid's edge until the boss's back face is nearer, then rides on it, the knockback included. A shot it moves over is gone at the wall, and a Black Hole it moves over closes.
- **Knockback.** `round.knock_back(columns, pause)` (a Knockback Brick going off) pushes the field, boss and back wall with it, back at the end of the step, and puts the next step off by the pause. Knockbacks in the same step add up, as does each pause. A ball or shot the field's way back overlaps is carried back with it. Black Holes, Cannons and the Valve's wall (`PlaceableKind.still`) stay put: the advance and a knockback pass under them.
- **Chains.** A special brick goes off (its kind's `on_broken`) whatever broke it. One a ball, a pierce or a cannon shot broke goes off at once; one a blast or a Zap broke is lit instead: a `Round.Fuse` in `Round.fuses` goes off `Round.CHAIN_DELAY` (0.15 s) of the round's clock later, at the first step end past it, so the delay is a whole number of steps and the same every run. Only the effect waits: the break pays, grows the combo and emits `brick_broken` at once. A fuse moves with the field and keeps the round alive. Kinds whose break does nothing (gold, tough, the Booster) never wait ([bricks.md](design/bricks.md#chains)).
- **Ending.** The round ends `CLEARED` when the boss dies, `LINE` when a level brick crosses the line, and `BALL_LOST` when no ball is left in play, caught or held in a Black Hole, no fuse burns and no ball of the opening volley is still to come. A queued power, a falling drop and a falling Cannon do not keep it going. While a Spare Ball is left (`int(stats.spare_ball)`, less those used) one is held on the paddle instead (`hold()`), and its launch brings the opening volley again.

### Units and cells

`Board` (`src/sim/board.gd`) defines the space every rule and every view uses.

- **Round units.** One unit is `Board.SCALE` (1.1875) screen pixels on a 16-row level, so a cell is a whole-pixel 19 × 38 on screen. The sizes in [art.md](art.md#level-screen) are the sizes in units at every level size. Speeds are units per second.
- **Origin.** `(0, 0)` is the top left corner of the grid; x grows toward the back wall and y grows downward. The paddle lane is at negative x: the open side is the line `x = -board.lane()`.
- **To the screen.** The grid is 1140 × 608 on screen at every level size. The level screen's `Arena` node sits at `(110, 94)` (`LevelArena.ORIGIN`) with scale `board.zoom()` (`SCALE × 16 ÷ rows`) and its children draw in units, so `screen = (110, 94) + units × zoom`. The lane is `Board.LANE_PX` screen pixels at every level size (58 units on 16 rows), which is `LANE_PX ÷ zoom` units. Columns are always rows × 3.75, so rows are a multiple of 4.
- **Brick cells.** A brick always starts on an even grid row, so bricks are addressed by brick cell: `Vector2i(column, brick row)`, a 16 × 64 unit rectangle. Brick row `r` covers grid rows `2r` and `2r + 1`. Every `cell` in a signal or a hook is a brick cell. On a moving level a brick may also sit right of the grid, off screen, until it moves onto it.
- **A row**, for a Zap, is every brick cell with the same brick row. A Zap reaches `zap_range` columns of it each way from the brick it went off at.
- **Smallest level.** The lane is the same on screen at every size, but the paddle and the ball keep their size in units. With the numbers in `balance.tres` a ball fits between the paddle's face and the grid from 12 rows up (see [levels.md](design/levels.md#arena-size)); `tests/cases/contracts.gd` checks it for every level.
- **Launch.** `Level` calls `Round.hold()`, which keeps the first ball on the paddle's face (`Round.waiting`) until `Round.launch()` sends it off along `Round.launch_dir()`: an aim that sways within ±`Round.LAUNCH_ANGLE` (45°), or to the steepest legal angle with the Guide, from a random start. The sway runs all the time, since a power's ball leaves along it too. `Round.guide()` traces that aim for the Guide's line with a ghost ball through `Collide.sweep`, turning it as `_bounce` would (`_turn`). The waiting ball stays in `balls`, and the round skips it when moving balls and in a Shockwave. `launch()` of the held ball also starts the opening volley: `int(stats.multiball)` more balls, `stats.multiball_gap` apart, from the same point and the same way. With Catch, caught balls (`Round.caught_balls`) ride the face after it and go first; only with nothing on the face (`Round.face()`) does `launch()` fire the next power. `Round.launch_path(board, stats)` is the rectangle the first ball covers between its rest and the paddle's face: a level must not paint a brick there, and `tests/cases/contracts.gd` checks that for every level. The ball at rest and its path stay for the rules tests, which build rounds without `hold()` (see the `ponytail:` comment on `hold()`).
- **A blast** reaches `blast_size × 64` units out from the edges of the brick the charged ball hit, and hits every brick whose cell overlaps that rectangle. At the base size that is 4 columns to each side and 1 brick row above and below.
- **Drops and powers.** A power brick that breaks calls `Round.drop(cell, power)`, which puts a `Drop` (`src/sim/drop.gd`: `id`, `power`, `pos` its centre, `size`, `rect()`) in `Round.drops` at the cell's centre. Each step, after the balls move, every drop moves `drop_speed × delta` left; one that overlaps the paddle is caught and its power joins the end of `Round.queue`, which has no limit, and one wholly past the open side is removed. `launch()` with nothing on the face takes the first power off the queue and calls its `AbilityKind.use`; the player never picks which. Zap and Blast fire a new ball off the face carrying the power in `Ball.charge` (`Round.fire_charge`, announced by `released`); on its first hit on a level brick, after the hit lands, the charge is spent and the kind's `fire` hook runs at that cell. A power needs no unlock: whatever is caught can be fired ([bricks.md](design/bricks.md#powers)).
- **An area of bricks.** `board.bricks_in(area)` lists the brick cells that overlap a rectangle in units, by column and then row, with one cell for the boss. A blast, a shot's blast (Booster Shot) and a Splitter's new ball all use it.

### Signals

There is no global event bus. A round's events are signals on the `Round` object, and whoever holds the round connects to them:

| Signal | When |
|---|---|
| `brick_hit(cell, hp_left, cause)` | A brick took a hit and is still there. A level brick's hit has already scored its point in `coins` |
| `brick_broken(cell, brick, cause, dir, coins)` | A brick broke. `brick` is the brick as it was (its kind and `placed`), `dir` is the direction for the debris, `coins` is what this break paid |
| `ball_bounced(ball, hit)` | A ball bounced off a wall, the paddle or a free-form item (a Cannon, the Valve's wall). `hit` (`src/sim/hit.gd`) says which, where, and the surface normal |
| `ball_added(ball)` / `ball_lost(ball)` | A Splitter or a Multiply made a ball (`round.add_ball`), or a ball of the opening volley (Multiball) set off; or a ball left through the open side. The ball a round starts with and a Spare Ball are not announced (read `waiting`), nor is a power's ball, which has `released` |
| `exploded(pos, reach, cells)` | A Blast went off (`round.blast`). `cells` are the bricks it is about to hit, still on the board |
| `zapped(cell, cells)` | A Zap went off at `cell` (`round.zap`). `cells` are the bricks it is about to hit, still on the board, paddle side first |
| `dropped(drop)` / `caught(drop)` | A power brick made a drop (already in `drops`), or the paddle caught one (already out of `drops`, its power already last in `queue`). A missed drop has no signal |
| `restored(cell, cells)` | Broken level bricks came back (`round.restore`): `cells` are the cells now holding a plain 1 HP level brick, nearest first; `cell` is the Refresh block that brought them. Not emitted when none came. Nothing puts up a Refresh block now, so only the rules tests see it |
| `shifted(cells, items, columns)` | The field stepped `columns` columns toward the paddle (the advance), or back for a knockback (`columns` negative): `cells` are where every brick that moved now is, off-grid ones too, `items` the pushed free-form items. Copies the pattern made are not in it. The arena slides them in from `columns` back, Fx lands them with a shake and squares, Sfx plays place item pitched down as they land. `round.next_shift()` is when the next step is due; the arena's glow before it reads that |
| `pierced(ball, cell)` | A ball goes through the level brick at `cell` on its pierce (Pierce). Emitted before the hits land; the pierce is already spent |
| `ball_caught(ball)` / `released(ball)` | The paddle caught a ball (Catch; in place of `ball_bounced`), or a ball left the paddle: a caught ball, or a power's (`fire_charge`, a Volley's too) |
| `fired(item, shot)` / `shot_ended(shot, out)` / `shot_blasted(pos, cells)` | A Cannon fired a shot (`src/sim/shot.gd`, in `round.shots`), a shot is gone (`out`: through the open side or out of `shot_life`), or a charged shot (Booster Shot) set off its blast |
| `valve_bounced(item, ball, hit)` / `valve_passed(item, ball)` | A ball or shot bounced off the Valve's wall, or crossed its centre line |
| `hole_captured(item, ball)` / `hole_launched(ball, entry, exit, copy)` | A Black Hole took a ball into `holds`, or a ball left one; `copy` is a Wormhole's extra ball, which has no `ball_added` |
| `combo_changed(count, multiplier)` | The combo grew or reset |
| `ended(reason)` | The round is over, once. `reason` is a `Round.End`: `CLEARED` (the boss died), `LINE` (a level brick crossed the loss line) or `BALL_LOST` (see [Ending](#the-level-as-built)) |

The cause of a hit is `Round.Cause.BALL` (a shot's too), `BLAST` or `ZAP`. Screens read continuous state, such as ball positions, the combo's window, the queue, `line_gap()`, `fuses` and the boss's HP, straight from the round each frame.

## How content plugs in

| To add | You add | Why nothing else changes |
|---|---|---|
| A level | The next scene in `levels/`, `level_<n>.tscn` | `Levels.read(n)` (`src/content/levels.gd`) turns the scene into a `LevelData`: number, title, keys, tint, motif, a `Board`, and the cells marked for the bot to aim at. The level screen, the hub's level dialog, the tests and the bot all go through it. The scene is only how phase 1's pattern is written down; it is not shown in the game (see [The level as built](#the-level-as-built)) |
| An upgrade | One `.tres` in `data/upgrades/`, and `max_rank` nodes in the web scene, one per copy | The file name is the upgrade's id. Game code asks for a stat value, never for a rank (see [Stats](#stats)) |
| A special brick or a power | One script in `src/kinds/` and one `.tres` in `data/kinds/` (a power needs its power brick too: one more `.tres` using `power.gd`) | The file name is the kind's id, and `Kinds` (`src/kinds/kinds.gd`) finds it. The round calls the kind's hooks and has no branches per kind; the views draw it from its fields; `Sfx` plays its cue. Its upgrade raises `<id>_count` or `<id>_chance` |

### Kinds

A kind is a `Resource`. `Kind` is the base, with the id, the title, the colour meaning, the cue, `order` and the hooks. Each kind extends one of three bases, and its `.tres` holds its numbers:

- **`BrickKind`**: a special brick. Standard level bricks are picked to become one as the round is built, by its count and then its chance ([The level as built](#the-level-as-built)). Its fields: `hp` (what the brick gets), `worth` (bricks it counts as in the coins), `most` (a cap on its count, -1 for none) and `gate` (balls and shots pass through it).
- **`AbilityKind`**: a power. It comes only from its power brick's drop, and `use(round)` runs when it is fired off the queue.
- **`PlaceableKind`**: an item on the round's `Layout`, FREE (a rectangle anywhere on the grid) or BRICK (a brick cell). Nothing places one: the rules put up the three in use (`hole`, `turret`, `valve_wall`).

| Hook | Called when | Example |
|---|---|---|
| `on_ball_hit(round, ball, hit)` | A ball has bounced off a free-form item, or is going into a gate brick (`gate`: no bounce) | The Booster adds a boost; a Cannon fires; the Valve's wall kicks the ball |
| `on_shot_hit(round, shot, hit)` | A Cannon's shot has bounced off a free-form item, or is going into a gate brick; no `ball_bounced` follows | The Booster charges the shot (Booster Shot) |
| `on_hit(round, cell, brick, cause, dir, ball)` | The brick took a hit and still stands | The Splitter splits a ball that hits it (with more than 1 HP) |
| `on_broken(round, cell, brick, cause, dir, ball)` | The brick broke and goes off: at once for a ball, a pierce or a shot, `CHAIN_DELAY` later for a blast or a Zap (`ball` is then null) | A power brick calls `round.drop`; the Splitter lets out a ball and may spread; the Knockback Brick calls `round.knock_back`; the Black Hole Brick `round.spawn_holes`; the Cannon Brick `round.drop_cannon` |
| `use(round)` | An AbilityKind fired off the queue | By default `round.fire_charge(id)`: a ball carrying the power. The Valve calls `round.raise_valve`; the Volley fires plain balls fanned (`fire_charge` with a turn); Multiply calls `round.add_ball` for every ball in play |
| `fire(round, cell, dir, ball)` | A charged `ball` has hit the level brick at `cell`, the hit has landed and the charge is spent | Zap calls `round.zap(cell)`; Blast calls `round.blast` at the cell with a reach of `blast_size` squares |

A hook changes the round through the round's own functions (`hit_brick`, `blast`, `zap`, `drop`, `fire_charge`, `add_ball`, `set_boost`, `add_kept_boost`, `make_special`, `knock_back`, `spawn_holes`, `drop_cannon`, `fire_cannon`, `bounce_valve`, `raise_valve`, `restore`), so a hit a hook asks for, such as a blast's, calls the hooks of the bricks it hits too. Everything chains: a blast that breaks a power brick makes a drop, a Zap through a Knockback Brick knocks the field back, and each step of the chain waits `CHAIN_DELAY` ([The level as built](#the-level-as-built)).

The demo's kinds. The id is the file name in `data/kinds/`. A special brick is counted by `<id>_count` and rolled by `<id>_chance` ([Stats](#stats)); what each does is in [bricks.md](design/bricks.md#special-bricks):

| Id | Base | Shape and size (units) | Colour | Cue | Its own numbers |
|---|---|---|---|---|---|
| `zap_brick`, `blast_brick`, `valve_brick`, `volley_brick`, `multiply_brick` | BrickKind, script `power.gd` | 1 HP, worth 1 | `ability` | `splitter` | `power`, the AbilityKind it drops (`round.drop`). Its count is its own, plus `power_bricks` once that is 1 or more (Power Brick) |
| `gold` | BrickKind (no hook) | 1 HP, worth 20 | `coins` | `gold_brick` | Placed by `gold_chance` |
| `knockback` | BrickKind | 1 HP | `knockback` | `knockback_brick` | `columns` 2, plus `knockback_distance`; then the advance pauses `knockback_freeze` s |
| `splitter` | BrickKind | 1 HP, plus `splitter_health` (`round.special_hp`) | `placeable` | none (`ball_added` has its own) | `spread` 0.1: each Splitter Spread copy gives that chance a plain neighbour becomes a Splitter (`round.make_special`) |
| `tough` | BrickKind (no script of its own) | 3 HP | none: drawn deep violet (`Palette.TOUGH`), as the boss | none (the brick sounds) | Placed by `tough_chance` |
| `booster` | BrickKind, `gate` | 3 HP, passed through, a hit a pass | `placeable` | `booster` | `boost` 0.1 on each pass, plus `booster_speed`; it lasts the round |
| `black_hole` | BrickKind, `most` 1 | 1 HP | `placeable` | `black_hole_capture` | Spawns `holes` (2) `hole`s per copy of its upgrade, each lasting `seconds` (6) s and at least `apart` (128) units from the others (`round.spawn_holes`) |
| `cannon` | BrickKind | 1 HP | `placeable` | `cannon_fire` | Lets out a `turret` that falls toward the paddle and sets up just right of the loss line (`round.drop_cannon`) |
| `hole` | PlaceableKind, FREE, `hole`, `still` (no script of its own) | RECT 24 × 24, not solid | `placeable` | none (Sfx plays `black_hole_capture`, `black_hole_launch` and `wormhole` on its signals) | The round pulls balls within `black_hole_reach`, holds one for `black_hole_hold` s and sends it out `black_hole_boost` faster, from another hole with `wormhole` (Round, BLACK HOLES) |
| `turret` (the Cannon) | PlaceableKind, FREE, `still` | RECT 64 × 12 | `placeable` | none (Sfx plays `cannon_fire` on `fired`) | `hp` 5: each ball hit fires a shot along it (`round.fire_cannon`) and takes one. A shot pierces `shot_pierce` HP of bricks and lasts at most `shot_life` s |
| `valve_wall` | PlaceableKind, FREE, `one_way`, `still` | RECT 12 × 64; the Valve grows it to the board's height (`Layout.Item.grow`) | `ability` | none (Sfx plays `valve_bounce` and `valve_pass` on its signals) | Lets a ball through going right; one going left bounces off (`round.bounce_valve`), `valve_kick` faster until the paddle (`round.set_boost`) |
| `zap` | AbilityKind | none: it is not drawn | `ability` | none (Sfx plays `zap` on `zapped`) | Range and damage come from the `zap_range` and `zap_damage` stats |
| `blast` | AbilityKind | none: it is not drawn | `ability` | none (Sfx plays `explosion` on `exploded`) | Reach and damage come from the `blast_size` and `explosion_damage` stats |
| `valve` | AbilityKind | none | `ability` | none | `wall`: puts up `valve_wall` on the loss line for `valve_duration` s (`round.raise_valve`); one fired while it stands adds its time |
| `volley` | AbilityKind | none | `ability` | none | `balls` 3 plain balls off the face at once, `spread` 20° apart |
| `multiply` | AbilityKind | none | `ability` | none | Every ball in play becomes `balls` (2), each copy `spread` 30° off; none is added once the round holds `cap` (64) |
| `bumper`, `refresh` | PlaceableKind | A 30 × 30 diamond; a block that never breaks | `placeable` | `bumper`; `place_item` | In the code, but no upgrade counts them and nothing puts them up |

`order` sorts the kinds within each base, ties by id: it is the order special bricks are picked and rolled in (the power bricks, gold, knockback, splitter, tough, booster, then black hole and cannon) and the order lists show them in. A kind with no hook, such as `tough`, uses `src/kinds/brick_kind.gd` itself as its script, so it is one file. A brick's colour is its kind's, never its HP (`Palette.brick`): a plain brick is `Palette.BRICK`, a kind with no colour (the tough brick, the boss) `Palette.TOUGH`. HP shows as a hole in the brick ([art.md](art.md)).

A placeable brick with `unbreakable` set (Refresh, the only one) is a block: a ball bounces off it, and a hit calls its `on_hit` and emits `brick_hit` but takes no HP. It pays nothing and does not grow the combo, as any placed brick. Bricks come back only through `round.restore(cell, cells)`, onto cells in `round.level_cells` that are empty and clear of every ball (`round.restorable`); `round.broken_near(cell, count)` picks the nearest such cells. Both stay for Refresh and its rules tests.

### Stats

Every upgrade changes one named stat. Game code only reads stats.

- **An upgrade** (`data/upgrades/*.tres`, script `src/content/upgrade.gd`) holds its title, category (`Upgrade.Category`: `ARENA`, `BRICKS` or `POWERS`), effect text, first cost, cost growth, maximum rank, its key price (`keys`: a key upgrade, or key option, costs that many keys and no coins, and its first cost is 0; 0 for any other), the stat it changes, the amount per rank, and whether the amount is a percent. `upgrade.cost(owned)` is the price of the next rank.
- **The base value** of each stat is in `data/balance.tres` (script `src/sim/balance.gd`, class `Balance`), as a typed property.
- **`Progress.stat(name)`** returns the base value plus the amount for every rank owned. A percent amount is a share of the base value.
- **`Progress.snapshot()`** returns a `Balance`: a copy of `balance.tres` with every stat replaced by `stat()`. The level screen takes one when a round starts and passes it to the round, so rules code reads `stats.ball_speed` and gets the upgraded value.
- **Counts and chances** have no property. Every special brick has both: `<kind id>_count`, how many bricks are picked to be it (read with `stats.count(kind_id)`, which a kind's `count()` caps at `most`), and `<kind id>_chance`, how likely each brick left after the counts is to become it (`stats.chance(kind_id)`). They live in `Balance.extra` and are 0 when missing, so a new kind needs no change to `Balance`. An upgrade's `stat` names the one it adds to: Gold Brick and Tough Brick add a chance, every other special brick's upgrade a count.

The demo's 41 upgrades. The id is the file name in `data/upgrades/`:

| Id | Stat | Amount per rank |
|---|---|---|
| `paddle_speed`, `paddle_size` | `paddle_speed`, `paddle_size` | 100%, 40% |
| `combo`, `combo_window` | `combo_rank` | 1 |
| `combo_reach` | `combo_reach` | 0.01 |
| `guide`, `guide_bounces` | `guide`, `guide_bounces` | 250, 1 |
| `rear_paddle` | `rear_paddle` | 0.2 |
| `multiball`, `spare_ball`, `pierce`, `catch` | `multiball`, `spare_ball`, `pierce`, `catch` | 1 |
| `splitter`, `booster`, `cannon` | `<id>_count` | 2 |
| `black_hole` | `black_hole_count` (one brick at most; each copy spawns 2 more holes) | 1 |
| `knockback_brick` | `knockback_count` | 1 |
| `gold_brick`, `tough_brick` | `gold_chance`, `tough_chance` | 0.05 |
| `splitter_health`, `splitter_spread` | `splitter_health`, `splitter_spread` | 1, 1 |
| `booster_speed` | `booster_speed` | 0.2 |
| `cannon_pierce`, `booster_shot` | `shot_pierce`, `booster_shot` | 2, 1 |
| `knockback_distance`, `knockback_freeze` | `knockback_distance`, `knockback_freeze` | 1, 1 |
| `black_hole_speed`, `wormhole` | `black_hole_boost`, `wormhole` | 0.1, 1 |
| `zap`, `blast`, `volley` | `zap_brick_count`, `blast_brick_count`, `volley_brick_count` | 2 |
| `valve`, `multiply` | `valve_brick_count`, `multiply_brick_count` | 1 |
| `power_brick` | `power_bricks`: one more brick each round of every power owned | 1 |
| `zap_range`, `zap_damage` | `zap_range`, `zap_damage` | 2, 1 |
| `blast_size` (Blast Size), `explosion_damage` (Blast Damage), `shockwave` | `blast_size`, `explosion_damage`, `shockwave` | 1 |
| `valve_duration`, `valve_kick` | `valve_duration`, `valve_kick` | 3, 0.2 |

The web scene (`src/hub/web.tscn`) holds only layout: where each node sits (`cell`, with the seed at (0, 0) in the middle of the view), which `.tres` it shows, and which nodes it connects to. There is one node per purchase, 92 in all: an upgrade with three ranks has three nodes, its copies, which share its price ladder, so the next copy bought costs the next rank's price whichever node it is. A node is bought once, and the save records its name in `Progress.owned`. Whether a node can be reached yet, and whether the web still hangs together after an undo, is the hub's question; `Progress.buy` checks only the price (coins, or keys) and the maximum rank, and `Progress.undo` only that a copy is owned.

### Other numbers

- `data/balance.tres` also holds the numbers that are not stats: ball and paddle sizes, the launch gap, the minimum angles, the paddle's steepest angle, the boost cap, the Shockwave's boost, the launch sway, the combo numbers, coins per brick, the gap between the opening volley's balls (`multiball_gap`), a drop's speed and size (`drop_speed`, `drop_size`), a shot's size and life (`shot_size`, `shot_life`) and a Black Hole's reach, pull and hold (`black_hole_reach`, `black_hole_pull`, `black_hole_hold`). The defaults in `balance.gd` are 0, so a number can only come from the file. A kind's own amounts are in its `.tres`. A level's own numbers (the step's beat, the end distance, the boss's HP and pay) are in its scene. The rules' fixed numbers are constants on `Round` (`LOSS_LINE`, `CHAIN_DELAY`, `ADVANCE_WAIT` ...) and `Board` (`MOAT`, `SCALE`).
- The coin formula is one function, `Coins.total(tally, stats)` in `src/sim/coins.gd`. It turns a tally into coins, the boss's lump sum (`tally.boss`) added flat.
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
│   │       │   ├─ Web       web.tscn: one upgrade_node.tscn per copy of an upgrade, with its cell and its links
│   │       │   ├─ Card      card.tscn: the pointed-at node's name, price and effect
│   │       │   └─ Levels    level_dialog.gd: the level dialog PLAY opens, a picture per level
│   │       └─ Level         src/level/level.tscn; play → summary, Retry back to play; freed when you leave
│   │           ├─ Arena     arena.gd, at (110, 94) plus the effects' shake, scaled by the level's zoom
│   │           │   ├─ Backdrop      the tint, motif, dust, the walls and the loss line
│   │           │   ├─ BoardView     every brick, in one draw
│   │           │   ├─ ItemViews     the Cannons, Black Holes and the Valve's wall
│   │           │   ├─ PaddleView
│   │           │   ├─ BallViews     the Guide's line, the drops, the power queue, the balls
│   │           │   └─ Fx            particles, shockwaves, trails, pop-ups (src/level/fx/fx.gd)
│   │           ├─ Hud               hud.gd: the top bar: the pause button, combo, keys and coins (the cash-out, the boss's drop)
│   │           └─ Summary           summary.gd: the result, Retry or Next, Upgrades
│   └─ WorldEnvironment      bloom
└─ Crt                       shows View through the CRT shader
```

- **Navigation.** Screens call `Main.show_menu()`, `Main.show_settings()`, `Main.show_hub()`, `Main.show_level(n)`, `Main.show_end()` and `Main.quit()`. `Main.show_end()` opens the end of the demo (`src/menu/end.tscn`): `Level._ending()` calls it in place of Retry, Next or the way back from a Summary when `EndScreen.take()` says it is due, which is once per save once `Progress.unlocked` is past the last level, counted in `Progress.hints` as `demo_end`. `Main` swaps the child of `Screen` and `Play` switches between the hub and a level. Nothing uses `change_scene_to_file`, so bloom, the CRT and the music are set up once. `Main.show_level(n)` returns the level scene's root.
- **Back.** Every screen but the main menu has a back icon button and handles `ui_cancel` (Esc) itself: Settings and the hub go to the main menu, and a level's Summary and the end of the demo go to the hub. During Play, Esc or the top bar's pause button pauses (and resumes) instead: `Level.pause()` stops the round, disables the Arena (so Fx holds still too) and shows a panel with Resume, Retry and Upgrades; the latter two drop the round unpaid. That panel is the way from a round to the hub. The pause button takes no focus, and a click on it never launches or fires. The window losing focus (`NOTIFICATION_APPLICATION_FOCUS_OUT`) pauses it as well. A handler marks the event handled (`get_viewport().set_input_as_handled()`) before it navigates, or the screen it wakes gets the same Esc.
- **Fullscreen.** Alt+Enter is the `toggle_fullscreen` action, and `Main._input` takes it before passing input on to `View`, so the Enter never presses the focused button or launches a ball. It checks the action exactly, since a plain Enter's release matches it otherwise. It turns `Settings.fullscreen` over, and `Settings` sets the window mode.
- **Entry scenes.** Each screen lane owns one or two scenes at fixed paths: `src/menu/main_menu.tscn`, `src/menu/settings.tscn`, `src/menu/end.tscn`, `src/hub/hub.tscn` and `src/level/level.tscn`. Each root is a full-rect `Control`.
- **The level's root** has four members, written out in `src/play.gd`: `level: int`, which `Play` sets before the scene enters the tree; `round`, the round on screen; `fx`, its `Fx` node; and `start(seed := -1)`, which starts a new round at once (the level opens with it and Retry calls it), with a fixed seed if one is given. Tests, shots and the effects drive the real level screen through them.
- `Level` (`level.gd`) holds the phase as an enum (play, summary). There is no state machine library. It owns the clock: it builds the round, steps it on the physics tick, and hands it to `Arena`, `Hud` and `Summary`, which only read it. A level opens straight into play with the ball on the paddle; the main menu's Play opens the highest level unlocked that way. It calls `Progress.finish_round` once, as the round ends, and `PlayLog.add` (`play_log.gd`, the play log in [devtools.md](devtools.md#what-exists-today)) once per round, as it ends or is left from the pause panel.
- Bricks are not nodes. `Arena`'s layers are plain `Node2D` nodes with no script: `arena.gd` draws each through its `draw` signal, and only when what it shows has changed. Every brick is one draw on `BoardView`, redrawn when a brick is hit or broken.
- The round steps 120 times a second and the screen draws at its own rate, so the paddle and the balls are drawn between where they were one step ago and where they are now. They are one step (8 ms) behind `ball.pos`, which the effects read directly.
- `Hud` and `Summary` build their controls in code, like the theme and the UI kit. The Summary appears half a second after the round ends, over an Arena that stays as it was, so effects keep running under it; later while a cash-out (`LevelHud.CASH_END`) or the boss's kill and drop (`LevelHud.boss_end()`, from `Fx.KILL_END`) is still playing.
- **The hub** is drawn from `Progress`: it redraws on `coins_changed`, `rank_changed`, `level_unlocked` and its own `visibility_changed`, never from `_process`, because `Play` turns its processing off while a level is open. A node's state is `HubWeb.state(node)`, worked out from `Progress.owned` and the links in `web.tscn` (read once): `OWNED` if it was bought, else `AVAILABLE` if it is the seed or next to a bought node, else `PREVIEW` if it is next to an `AVAILABLE` node or behind an open key node, else `LOCKED`. What is behind each key node (up to `HubWeb.PEEK`, 3, links past it, further from the seed, on the part of the web no other way reaches) is worked out once with the links. Only an `AVAILABLE` node can be bought (`HubWeb.buyable`, which also asks `Progress.can_buy`), and an `OWNED` node can be undone only while every other owned node still reaches the seed through owned nodes without it (`HubWeb.can_undo`; the seed only when it is the only one owned); a `PREVIEW` is shown dimmed and can be selected. A `LOCKED` node is hidden, with its links, and the arrow keys skip it. The web pans and zooms in `HubWeb._layout`: each node keeps its laid-out `home()` rect from `web.tscn`, and the view sets its `position` and `scale` from `pan` and `zoom` (its pivot is its centre). `HubWeb.fit()`, called once from the hub's `_ready`, centres the view on the shown nodes and zooms to fit them (0.5 to 1; the player's zoom runs from 0.45 to 1.5); `Play` keeps the hub, so after that the pan and zoom are the player's until the screen is opened again from the menu. The nodes pass the mouse on (`MOUSE_FILTER_PASS`), so a drag or the wheel over one reaches the web.
- **The menus** (the main menu, Settings, the Summary's buttons) share one selection, `UiTheme.selection(controls)`: hover takes the focus, the focus outline is off, and a plain button is drawn primary while focused and secondary otherwise. Settings shows it with `src/menu/cursor.gd`, a lit triangle beside the focused control.
- **The seam between the level screen and the effects** is written at the top of `src/level/fx/fx.gd`: where the `Fx` node sits, `watch(round)` and `clear()`, the `frozen` flag, the `shake` offset, and the z order. `z_index` sorts across the whole canvas layer, so the numbers are shared: what the level screen draws in `Arena` is at 0 (backdrop), 10 (bricks, items, paddle) and 20 (balls), `Fx` uses 1 to 99, and `Hud` and `Summary` are at 100.
- **`Fx`** is one script with six layers, each drawn from a plain list and clipped to `board.field()`: the combo fire's floor and flames at z 4 (`ComboFire`, src/level/fx/fire.gd, drawn through a shader), light pools at 5, squares and shockwaves at 15, pop-ups at 18 and the trail at 19, so nothing it draws covers a ball. It holds the round it watches until `clear()`, which also disconnects it; a round that is thrown away without `clear()` is never freed. `frozen` is true during a freeze of its own or while someone holds it (a test, to stand a round still); `Fx` never clears a flag it did not set. The pop-up layer is scaled back by 1 ÷ zoom and draws in screen pixels. What each effect looks like is in [art.md](art.md#effects).
- **The HUD and the hub answer too.** A HUD number swells for a moment when it goes up, and the upgrade node just bought (not its other copies), through `UiTheme.pulse`. They read the round and `Progress`; `Fx` does not touch them. The HUD's combo cash-out ([combo-effects.md](combo-effects.md), G2) draws its ring and squares on a child of its own, over everything in the HUD, not clipped to the arena and not shaken. It asks `Fx` for the bloom and the shake through `LevelHud.smashed`, which `Level` connects to `Fx.kick`: the one wire between them.

### Input

Everything is the mouse, Godot's built-in `ui_*` actions and these actions in the input map:

| Action | Keys |
|---|---|
| `paddle_up` | W, Up |
| `paddle_down` | S, Down |
| `catch` | Right mouse button, Shift (held) |
| `toggle_fullscreen` | Alt+Enter |

`rotate_ccw` and `rotate_cw` (Q, E, the wheel) are still in the map from Setup, and nothing reads them.

A left click or Space (`ui_accept`) does one thing in Play: `round.launch()`, which sends what waits on the paddle's face (the held ball, then the caught balls) or, with nothing there, fires the next power in the queue. `Level` reads the click in `_input`, since the screen's controls take clicks before `_unhandled_input` sees them, and never for a click on the pause button. `catch` is polled each tick into `round.catching` (Catch).

**The paddle** goes where the last thing the player used says. A held key (polled each tick) always has it. The mouse takes it back only by moving 4 px up or down from where it rested (`MOUSE_WAKES` in `level.gd`), so a resting mouse never pulls a key player's paddle away. The mouse's height is read in the level screen's own pixels and turned into units by `LevelArena.to_units`, not read inside `Arena`, so a screen shake does not move the target.

## Rendering

A render spike settled this in Godot 4.7.2 before any screen was built.

- **Renderer:** Forward+ on desktop. The web build (`tests/run.sh export web`) can only use the Compatibility renderer (WebGL 2). It runs the same chain with two differences, each handled where it happens:
  - Its glow pass hands the Crt pass sRGB, not linear. It gets there through an approximate round trip that crushes dark neutrals. The Compatibility branch of `to_srgb` in `crt.gdshader` undoes that round trip instead of converting. Neutrals then read back exact, except that a channel under about 7/255 comes back as 7, and lit colours land within a few values of Forward+.
  - Its glow is screen-blended in sRGB, so halos are much fainter and grow with an area's brightness, not with its boost. `Main` multiplies `glow_intensity` by `GLOW_COMPAT` (4) on that renderer. At that scale, bricks at rest and at the top of a combo look like Forward+. The halos on the menu and the hub are about a third as strong, and the ball's is mostly gone. No single scale matches everywhere; a match would need the glow done in the Crt pass for that renderer.
- **The chain.** The game draws into `View`, a `SubViewport` with HDR 2D on and a `WorldEnvironment` whose glow is the bloom. `Crt`, a `TextureRect` under `Main`, shows `View`'s picture through `assets/shaders/crt.gdshader`. HDR 2D is on for `View` only, never in the project settings, so a screenshot of the window is exactly what is on screen.
- **The Crt pass always runs.** `View`'s picture is linear and holds values over 1. The shader brings them back into range without changing their hue and converts to sRGB; with the CRT setting off it does only that. The setting switches the shader's `enabled` flag. Never hide `Crt` or remove its material.
- **Lit colours.** A lit thing is drawn in `Palette.lit(colour)`, which multiplies the colour in linear light so it lands over the bloom threshold. Anything not passed through it keeps its palette value and does not glow: every neutral reads back pixel-exact. `Palette` names the boosts: 4 for shapes and big numbers, 12 for the ball, 8 for small lit text, 2 for a lit fill under dark text.
- **What a lit colour looks like.** On screen it is the full-brightness version of its hue. Cyan, gold, lemon, red and white come out exact. The others come out brighter than their hex: a plain brick's `ca52c9` shows as `ff6afe`, blue as `00b1ff`, green as `aaff6a`. So [art.md](art.md#checking-an-asset)'s colour check holds for unlit colours only. A pale colour comes out almost white, which is the ball's, so no lit colour is pale (see [palette.md](palette.md#rules)).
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
| `Progress` | The save slot: coins, upgrade ranks, the web nodes bought (`owned`), highest level unlocked and how many times each hint has shown (`hints`). Also `upgrades()`, `rank`, `cost`, `keys()` (the keys the bosses' first kills paid, less the key prices of the key upgrades owned; `level_keys` holds each level's payout), `can_buy`, `buy(u, node)`, `undo(u, node)`, `stat(name)`, `snapshot()`, `is_unlocked`, `is_cleared`, `finish_round` and `save()`. `level_count` is the number of levels, which a test may set | `coins_changed(coins)`, `rank_changed(upgrade)`, `level_unlocked(level)` |
| `Hints` | The onboarding hints: one table of rows (`rows`), the moments (`WAITING`, `LAUNCHED` ...), `moment(m, ctx)`, `text(place)`, `showing(place)`, `context(place)`, `seen(id)` and `connect_round(round)`. The seen counts are `Progress.hints`. See [Hints](#hints) | `changed(place)` |
| `Settings` | CRT, reduce flashing, fullscreen, music volume, sound volume, mute in background. It also sets the two bus volumes, and mutes Master while the window is out of focus if asked | `changed` |
| `Sfx` | A constant for every cue, `play(cue, pitch)`, `music(level, screen)` (the level's piece, its base stems set by the screen and its heat by the combo; `music_targets` and `music_step` are the rules as pure functions), `payoff(count)` (a combo's cash-out tier), and `connect_round(round)`, which wires a round's signals to their cues and the combo count to the heat so no scene holds audio glue (see [audio.md](audio.md), "Music playback"). It also plays the click of every button itself, by listening for buttons entering the tree, except those in the group `Sfx.QUIET`; the header of `sfx.gd` says which screen plays each other UI cue. `Sfx.combo_pitch(count)` is the brick break's pitch at a combo count. A cue in `Sfx.GAP` (cue to seconds: pierce, cannon fire, shot pierce, booster shot blast, valve pass) plays at most once per its gap, and a play inside it is dropped | `played(cue, player)`, for tests |

- The save is `user://save.json` with a `version` field, so a later build can read an older save (version 1 had no node names, so its ranks are refunded as coins; version 3 removed Wall Segment, Growth, Growth Reach, Growth Pulses and Overgrowth). Whatever its version, a node no longer in `web.tscn` is dropped and its copy refunded at today's price (`Progress.web_nodes()` reads the scene's node names), and an upgrade with no file is dropped and refunded at the prices in `Progress.GONE` ([overview.md](design/overview.md#save-data), "Saves across tweaks"). Its shape is written at the top of `src/autoload/progress.gd`. Settings are `user://settings.cfg`.
- `user://` is `~/.local/share/breakin-cremental/` on Linux (a custom user dir), so the purged build's files under `godot/app_userdata/` are never read.
- `Progress` saves after every purchase and undo and after every round. An older file's `layouts` (from when items were placed) is ignored on load and dropped at the next save, with no version bump.
- `Progress.use(path)` and `Settings.use(path)` switch to another file. Tests and the screenshot harness call them, so they never touch the player's files.
- Audio buses (`default_bus_layout.tres`): `Music` and `Sfx` feed `Master`, which has a limiter.
- Nothing in `src/sim/` or `src/kinds/` touches an autoload.

## Hints

A hint is a line of text or a swelling control that teaches one thing at the moment it is about, and goes when the player does that thing. It never pauses the round and never needs a click. Everything about what to say and when is one table, `rows`, at the top of `src/autoload/hints.gd`; screens only report what happened and show what they are given. The header of `hints.gd` is the full contract.

Three words:

- A **moment** is something that happened: a round began and its ball waits to launch (`WAITING`), something left the paddle (`LAUNCHED`, and `CLICKED` when by a click), the Summary opened (`SUMMARY`), the hub came on screen (`HUB`), a node was bought or undone (`BOUGHT`), a drop was made or caught (`DROPPED`, `CAUGHT`), the paddle caught a ball (`GRABBED`, Catch). The level screen reports its own with `Hints.moment(Hints.WAITING, ctx)`, where `ctx` is a Dictionary of what the rows may ask about: the level and the round's stats (its `Balance`). A place keeps the ctx of the moment that showed its hint for as long as the hint shows, which can outlast the level screen, so the ctx holds the stats and never the round itself. `SUMMARY` adds whether the level was cleared, whether this was its first clear and the round's end (`reason`); a row reads the reason rather than the round because Retry starts a new round while the Summary's hint still shows. The hub reports `HUB` deferred, and only while it is visible, because `Play` makes the hub on its way into a level too and hides it at once; its ctx says whether the seed can be bought (`seed`) and whether a key node can (`keys`). `Hints` hears `BOUGHT` from `Progress.rank_changed` itself, and the round's drops and caught balls through `Hints.connect_round(round)`, which works like `Sfx.connect_round` and also clears the arena place when a round starts and when it ends, so a label left by a round abandoned from the pause panel does not wait for the next one.
- A **place** is where a hint shows: `&"hud"` (the level HUD's hint line, in the top bar's middle while the ball waits), `&"summary"` (a line on the Summary) or `&"arena"` (a label in the arena). Only one hint shows at a place at a time. The hub shows no text hints. A row with only a pulse takes a place of its own (`&"hub_seed"`, `&"hub_play"`, `&"hub_keys"`), so it never knocks a line down.
- A **row** is one hint: an `id`, the moment it shows `on`, the place it shows `at`, an optional condition `when` (a function of `ctx`), a `text`, an optional `pulse` (node names to swell), the moment `until` that retires it for good, and how many `times` it may show (1 if left out).

On a moment, any row showing whose `until` it is retires. Then each place that has a row for the moment is decided again: what showed there goes, and the first row in the table for that moment whose condition holds and that has showings left takes the place. Each showing is counted in the save (`Progress.hints`, id to count), so a hint shows only so many times in a save's life, and a new or reset save brings them all back. A hint due while another holds its place waits for the next time its moment comes.

**Showing hints on a screen.** A screen that hosts a place reads `Hints.text(place)` when it draws its line, and again when `Hints.changed` names that place:

```gdscript
Hints.changed.connect(_on_hints)        # in _ready: a method, so it goes with the screen
func _on_hints(place: StringName) -> void:
    if place == &"summary":
        _line.text = Hints.text(&"summary")
```

A placeholder in a row's text that the moment's `ctx` does not fill is left for the screen: the HUD fills `{line}` with its own first line, so a row whose text is `"{line}"` turns the line the screen already shows into primary text. The HUD (`hud.gd`, `_show_hint`) shows a hint in the `Lead` type, primary text, over one line of its own secondary text. The arena is the one place drawn every frame rather than on `changed`: `Fx.hint()` reads `Hints.text(&"arena")` as it draws the pop-ups, fills `{ability}` with the queue's next power, and puts the label over the drop in `Hints.context(&"arena")`, by the power queue behind the paddle, or by the caught ball on the paddle.

A pulse needs no screen code: `Hints` swells every visible control whose name matches (`UiTheme.swell`) while the row shows and stops it (`UiTheme.unswell`) when the row goes. The names are the pattern, so the nodes a pulse points at are named for it: web nodes by their names in `web.tscn`, and the top bar's PLAY is `PlayLevel`, because a pattern `Play` would also match the `Play` scene's root. Two screens adjust what `Hints` swelled: the hub (`_still()`) stops the pulse on any web node it can't buy now, and the web's `_layout` swells a node again after a zoom, from its new scale.

**Adding a hint** is adding a row under its bucket's comment in `rows`. If no moment fits, add a constant beside the others, call `Hints.moment` where it happens, and list it in the header. The checks for the table's rules are in `tests/cases/hints.gd`, which swaps `rows` for test rows. Each bucket of hints has its own case and shot list: `hints.gd` (the table, O1 and O5), `hints_level.gd` (the combo, pierce and catch lines and the Summary), `hints_hub.gd` (the hub and its web) and `hints_arena.gd` (the arena labels and the pause line).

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
  sim/        round.gd  board.gd  brick.gd  level_move.gd  ball.gd  shot.gd  drop.gd  paddle.gd  hit.gd  collide.gd
              combo.gd  tally.gd  coins.gd  layout.gd  balance.gd
  kinds/      kind.gd  brick_kind.gd  placeable_kind.gd  ability_kind.gd  kinds.gd  power.gd (every power brick)  and one script per kind that has a hook
  content/    levels.gd  level_data.gd  upgrade.gd
  level/      level.tscn  level.gd  arena.gd  hud.gd  summary.gd  play_log.gd
              fx/fx.gd  fx/fire.gd
  hub/        hub.tscn  web.tscn  upgrade_node.tscn  card.tscn, each with its script, and level_dialog.gd
  menu/       main_menu.tscn  settings.tscn  end.tscn (the end of the demo), each with its script, cursor.gd, credits.gd (the credits text) and logo.gd (the menu's logo)
  ui/         palette.gd  theme.gd  glyph.gd  upgrade_icon.gd  coin.gd  price.gd  pips.gd  bar.gd  back_button.gd  top_bar.gd
              links.gd    `Links`: the wishlist and feedback URLs, the one place they are set, and `wire()`, which hides a button while its URL is empty
  debug/      admin.gd    the testing panel (` in a debug build): coins and keys, the web nodes owned (a count per upgrade owns its first nodes, joined to the seed or not; `HubWeb.own`), levels unlocked, presets for each level's three phases (`phases.gd`), Cleared, Max powers, Show all (`HubWeb.reveal`: locked nodes show as previews). A release export leaves debug/ out, so `Main` loads admin.gd by path
              phases.gd   `Phases`: the nodes owned at the start of each level's three phases (upgrades.md, "Mechanics by level"), read by the Admin presets and `bot phases`
data/
  balance.tres
  upgrades/   one .tres per upgrade
  kinds/      one .tres per kind
levels/       level_1.tscn  level_2.tscn  level_3.tscn    phase 1's pattern of each level (Columns, Pairs, Checkerboard)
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
  shots/                  one shot list per lane with something to show, plus contracts, the two play-test lists, items, hud, upgrade_icon, ending (the end of the demo and the link buttons, shown), store, store_hd and brand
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

A level scene's root is a `TileMapLayer` with `levels/level.gd` and the tile set `levels/bricks.tres`. The scene paints phase 1's pattern; the round builds the rest from its fields ([The level as built](#the-level-as-built)):

| Field | What it is | Columns, Pairs, Checkerboard |
|---|---|---|
| `title` | The name in the hub's level dialog | |
| `rows` | Grid rows, a multiple of 4; columns are rows × 3.75 | 12, 16, 20 |
| `moves` | One `LevelMove` (`src/sim/level_move.gd`): the whole field, stepping `by` 1 column at `first` s and every `every` s after | every 1.0, 1.2, 0.8 s |
| `repeat` | The pattern's width in columns (`Board.repeat`) | 8, 4, 8 |
| `length` | The end distance in columns as painted: where the pattern ends and the boss stands (`Board.length`) | 72, 88, 120 |
| `boss_hp` | The boss's HP (`Board.boss_hp`); 0 for no boss | 25, 125, 150 |
| `boss_pay` | The boss's lump sum in points (`Board.boss_pay`) | 40, 1,600, 18,000 |
| `keys` | The keys the boss's first kill pays, read alone by `Levels.keys(n)` | 1, 3, 5 |
| `tint`, `motif` | The screen's colours (`Palette.TINTS`) and the backdrop's faint pattern | |

A tile is one brick cell. Its custom data `hp` is the brick's HP, and `kind` the id of a special brick painted into the level (none of the demo's are). The tile with `hp` 0 is no brick but a cell the bot aims at (`LevelData.aims`; no level marks one now). The tile picture is white with the HP as a digit, and `level.gd` tints it in the editor (`Palette.BRICK` for 1 HP, `TOUGH` above, `ABILITY` for a painted special, `PLAYER` for an aim mark), so no colour is stored in `levels/`.

Godot's generated `.import` and `.uid` files are committed. `.godot/` is not.

## Tests

Everything runs through `tests/run.sh`, which moves `user://` inside the checkout (`tests/out/user`), so worktrees running at the same time share nothing. Tests and shots are scenes, not `godot -s` scripts, because a `-s` script cannot see the autoloads.

| Command | What it does |
|---|---|
| `tests/run.sh import` | Imports assets. Needed once in a new checkout and after adding files |
| `tests/run.sh test [case…]` | The headless self-check: plain checks with no test framework. It runs every file in `tests/cases/`, prints `ok` or `FAIL` lines and exits 1 on a failure. A Godot error while a case runs fails the case |
| `tests/run.sh boot` | Runs the main scene headless for 5 seconds and fails on any error |
| `tests/run.sh shots [list…]` | Boots the real `Main` under `xvfb-run` and saves PNGs to `tests/out/shots/<list>/`, bloom and CRT included. Each file in `tests/shots/` is a list of shots; a shot can start from a fresh, mid-game or maxed save and can capture a strip of frames. A shot's setup can also measure the picture and log an error, which fails the run: the `white_<n>` shots of the `contracts` list check that no brick on any level comes near the ball's white, at rest and at the top of the bloom |
| `tests/run.sh bot [mode] [key=value…]` | `tests/balance.tscn`: a bot plays the rules headless with a paddle that stands in for a person (it sees the ball late and aims with an error; better players aim at the cells a level marks), as a clumsy, average or good player. A power brick's drop is one more thing arriving: the bot chases whichever ball or drop comes to the paddle's side first. It keeps a queued power as insurance until one ball is left in play (`charges=hold`, the default) or fires it at once (`charges=launch`), and spends what it still holds once the field is within `SPEND` (32) units of the loss line; with Catch it gathers balls the same way (`catch=gather`, or `off`). Each batch line counts drops made and caught, powers fired and balls lost. With no arguments it reports every level on a fresh save and with every upgrade owned, then one campaign from a fresh save that buys the cheapest node the web offers (a key node costs no coins, so it goes first while the keys cover it; `key=zap|blast`, Zap by default, picks which when more than one is on offer) and ends by saying how many of the web's nodes it bought and which key node it took first. The campaign also probes each level it has reached, before every round, with its good and clumsy players, and prints where each level's three stages end against the goals in [design.md](design.md#progression). One campaign is noise: its level 3 clear moves by about 6 rounds from one seed offset to the next. `campaign bases=N` plays N campaigns one after another, at `base`, `base` + 100, + 200 ..., with no stage probes, and prints each one's first clears and the progression table: for each level's first round and first clear, the campaign's round, the rounds played on the level, the coins earned and the nodes owned, each as min, quartiles, max and mean, with the goal from the stages (the average player's clear inside stage 2, summed over the levels for the round) and a ! where the median misses it (each campaign takes about 3.5 minutes, so 20 take about an hour; `merge files=a.json,b.json` joins runs played at the same time in separate checkouts with their own `base`). `phases` plays each phase of a level as the phase table has it (`src/debug/phases.gd`, the one source the Admin presets read too; `key=valve,blast` swaps in the other key options; `phase=1`, 2 or 3 plays one stage alone) and prints, per phase and skill, the nodes owned, the coins a round pays, the clear rate and the rounds a clear takes at that rate. `batch`, `campaign`, `check` (the bot's own self-check: lost balls by skill on a test board, and caught drops by skill on a drop board, `level=-1`) and `trace` run one part; the keys are listed at the top of `tests/balance.gd`. It plays every round with nothing placed. Results also go to `tests/out/bot/` as JSON. It is the tool for the difficulty risk in [design.md](design.md#risks). Its figures in the docs were measured before the redesign and have not been measured again |
| `tests/run.sh export [linux\|windows\|web\|all]` | Release builds from `export_presets.cfg` into `build/<platform>/` (all by default), with the official export templates the dev shell names, and beside each the licence texts a distributed build must carry: the engine's, written by `licences/godot.gd`, and each font's `OFL.txt`. Scripts are exported as compressed binary tokens (no comments), text resources become binary (behind `.remap` files, which `ResourceLoader.list_directory` sees through, so `Kinds` and `Progress` still find every file) and `tests/`, `docs/`, `src/debug/` and `licences/` are left out. It then runs the Linux build headless for 5 seconds and fails on any error: a release build ignores `-s`, so an `override.cfg` beside a copy of it adds `tests/export.gd` as an autoload, which checks that every kind and upgrade loads and that neither `src/debug/` nor a debug build (the Admin panel) got in. On NixOS the copy is pointed at the shell's glibc with patchelf. This check runs only on `export linux` or `export all`. The Web build, `build/web/index.html`, is for itch.io. It is single-threaded with no GDExtension, so the host needs no cross-origin isolation (SharedArrayBuffer), and it always runs the Compatibility renderer (see [Rendering](#rendering)). Nothing checks it automatically. To check it, serve `build/web/` (`nix shell nixpkgs#python3 -c python3 -m http.server`) and open it in a browser. The build saves to the browser's IndexedDB. Its AudioContext starts suspended and resumes on the first click |

A lane adds its own `tests/cases/<lane>.gd` and `tests/shots/<lane>.gd` and never edits another's. All the cases run in one process, so the runner gives each a fresh save, the default settings and only the kinds that have files (`Kinds.reset()`), whatever the case before it did. The cases cover the physics rules (constant speed, minimum angles, no tunnelling), the brick and hit counts of each level against [levels.md](design/levels.md), upgrade costs, the coin formula, a save round trip, the layer rules, the onboarding hints (see [Hints](#hints)), and each screen through the real `Main` with pushed input events.

`tests/cases/loop.gd` walks the whole game in one go, with the CRT on and through input events alone (only the coins for its purchases are handed to it): the menu, Play into level 1's round, the pause panel to the hub on a fresh save, a round to its end, the Summary, purchases, the level again, Retry, the way back out, and the CRT toggle in Settings. After each step it checks the screen and the save file, and after Retry that the round just played has been freed. It belongs to no lane; it is the check that the lanes still fit together.

Four more cases and five shot lists belong to no lane. They overlap the lane cases on purpose and are kept apart from them:

- `tests/cases/fuzz_logic.gd` and `tests/cases/fuzz_physics.gd` play random rounds against the rules, with the docs as the oracle: the first checks what counts (hits, blasts, Zaps, the tally, coins), the second the ball and the sweep at every step. Both use fixed seeds, so a run always gives the same result. For a longer hunt, `FUZZ_N=500 FUZZ_SEED=7 tests/run.sh test fuzz_logic` and `FUZZ_ROUNDS=<n> FUZZ_FROM=<seed> tests/run.sh test fuzz_physics`.
- `tests/cases/play_level.gd` and `tests/cases/play_hub_menu.gd` are a first player's pass, with real input events, over the level screen on all three levels and over the hub, the menu, Settings and the joins between the screens. They hold the regressions for what the play tests found (a double click that crosses a change of screen, the panels' sizes, each node's text against [upgrades.md](design/upgrades.md)). `tests/shots/play_level.gd` and `tests/shots/play_hub_menu.gd` are their pictures.
- `tests/shots/items.gd` shows Catch's lips, strip and release and a ball piercing a column on level 1. `tests/shots/upgrade_icon.gd` shows every upgrade's icon.
- `tests/shots/store.gd` takes the store page's pictures ([demo-release.md](demo-release.md), item 17) from real play by the bot's good player at the mouse: a cash-out mid-flight, a busy level 3, the web well filled in and level 1 early, mostly as strips to pick a frame from. The picks go in `tests/out/shots/store/`. `tests/shots/store_hd.gd` takes the Steam screenshots the same way at 1920 × 1080, and `tests/shots/brand.gd` the 4K frames `tests/media/brand.sh` cuts the capsules from (run only when named).
- `tests/run.sh clip <name> [knob=value...]` records `tests/clips/<name>.gd` with Godot's movie maker (`tests/clips.gd`, whose top gives the contract): the real `Main` in a 1920 × 1080 window on the virtual display (or the clip's `size`), 60 fps fixed, bloom and CRT on, its own save and settings in `tests/out/clips/`. The clip's one function, `record(main)`, sets the save, leaves the menu before its first await (the menu shows the title, which is not final) and plays, usually with `tests/shots/store.gd` `play()`, the bot's good player at the mouse. `ffmpeg` (in the dev shell) encodes the AVI to `$MEDIA/<name>.mp4` (default `docs/business/media/raw/`, git-ignored): H.264 CRF 16, limited-range BT.709, AAC through a limiter that keeps the true peak under -1 dB, printed at the end. `size` reaches the movie maker through an `override.cfg` written for the run, since it takes its size from the project settings as Godot starts. `tests/clips/cash_out_l3.gd` plays level 3 with everything owned to its clear and the Summary (about 15 s).
- `tests/run.sh render [list...]` runs `tests/render.gd` (its top gives the contract): the real `Main` offscreen in a SubViewport sized 1280 × 720 times each scale (1, 2 and 4 by default), so `Main._fit` sets View and the glow levels as for a window that big, CRT off, View clear so the backdrop is black. A second SubViewport keys the picture: alpha is the brightest channel and the colour is divided by it, exact over black and close over the base colour. Each picture is cropped to what was drawn and saved to `docs/business/media/render/<list>/<name>@<scale>x.png` (committed). Each list in `tests/renders/` returns pieces, each a function building a fresh node for the Screen. Under Hyprland the window goes to the hidden special workspace `render` and the real GPU; elsewhere to xvfb.

A case that connects a lambda to a round's own signal must not read that round inside the lambda, or must disconnect it when done: the round then holds itself and is never freed, and Godot reports thousands of leaked objects when the run exits.

`tests/cases/contracts.gd` also holds the checks that cross lanes, for the ids typed by hand in more than one place: every kind's cue is a cue `Sfx` has a file for, every kind's colour is a `Palette` meaning, every upgrade's stat is a `Balance` property, the count of a kind that exists or the chance of a special brick that exists, every kind has an upgrade that raises its count or chance (except the powers, which come from their bricks, the `hole`, `turret` and `valve_wall` the rules put up, and the unused `bumper` and `refresh`), a round picks as many of each special brick as the snapshot's count asks, and each Admin preset is a list of web nodes bought in order (each on offer once the ones before it are owned) that leaves the keys at 0 or more, and the key rule holds on the real levels and upgrades (each key option belongs to the first level the keys paid before it cover it, and for every k the keys levels 1 to k-1 pay cover the cheapest option of each of levels 2 to k, a level with none counting 0); it also checks that the Admin's count for an upgrade owns that upgrade's first nodes. It then plays every level to its end twice, on a fresh save and with every upgrade owned, saved through `Progress` and read back from the file, with `Sfx` wired to the round. A new kind, upgrade or level is covered without touching the case. The shots are for the check in [art.md](art.md#checking-an-asset).

## Left out on purpose

- An entity-component system
- A state machine library
- One node per brick
- A global event bus
- A general modifier system. The stat lookup is enough until an upgrade needs something it can't express.

## Build order

How the demo was first built. The 2026-12-13 redesign then replaced placement, Setup and the timer with the advance, the boss, special bricks placed by counts and chances, and the power queue, ticket by ticket on main (`plan/`), so what the steps below name of those (Setup's lane, layouts, the bot's `layout=`) is gone.

The folders are also how the work divides. A lane writes only in its own folders, plus its own case file and shot list under `tests/`.

1. **Contracts, by one author.** A render spike first. Then the project skeleton and every interface: `project.godot`, the bus layout, `src/main.*`, `src/play.*`, `palette.gd`, `balance.tres`, the resource scripts, the test runner and the screenshot harness, a stub with the full API for every file in the rules, the autoloads, `levels.gd`, `theme.gd` and `fx.gd`, and a placeholder at each screen's entry scene. A file whose header says STUB is filled in by the lane that owns its folder; since step 4 none is left. The other contract files are finished: a lane may add to one inside its own folders, but what it already names stays as it is, and a lane never edits a file outside its folders.
2. **Foundations, in parallel:**

   | Lane | Owns | Case and shots |
   |---|---|---|
   | Rules | `src/sim/`, `src/kinds/`, `data/kinds/` | `rules` |
   | State | `src/autoload/progress.gd`, `src/autoload/settings.gd`, `data/upgrades/` | `state` |
   | Levels | `levels/`, `src/content/levels.gd` | `levels` |
   | Audio | `assets/audio/`, `src/autoload/sfx.gd` | `audio` |
   | UI kit | `src/ui/` except `palette.gd`, and the import settings of `assets/fonts/` | `ui` |

3. **Screens, in parallel, on the finished rules:**

   | Lane | Owns | Case and shots |
   |---|---|---|
   | Level screen | `src/level/` except `fx/` | `level` |
   | Hub | `src/hub/` | `hub` |
   | Menu and Settings | `src/menu/` | `menu` |
   | Balance bot | `tests/balance.gd`, `tests/balance.tscn` | |

4. **Feel:** the effects, in `src/level/fx/` (`fx`). The HUD's and the hub's pulses and the top HP colour came with it.
5. **An audit** against the docs, with fixes. A second, shorter one followed the tuning.
6. **Tuning** with the balance bot, in two passes. It changed the files under `data/`, the brick HP of levels 1 and 3, and the effects' `COMBO_TOP`. The second pass gave the bot a seed offset (`base=`) and layouts from a file (`layout=`, `tests/layouts/`).

The screens wait for the rules so a screen lane can render a real board and check its own work.

Three rules keep parallel lanes from colliding:

- **A lane's case passes in its own worktree,** where the files of the lanes beside it are still stubs, and it still passes after the merge. Where a contract leans on another lane's stub, its header says how to test without it (`Progress.level_count`, the raw `Progress.layouts`, emitting a stub round's signals by hand).
- **Class names are global.** A script gets a `class_name` only when another file has to name the type. The screen lanes can't see each other, so theirs start with `Level`, `Hub` or `Menu`. No class is named after an autoload.
- **Shared files have no owner.** `project.godot`, `data/balance.tres`, `src/main.*`, `src/play.*`, `src/ui/palette.gd`, the resource scripts in `src/content/` other than `levels.gd`, the test runner and the docs are changed only between steps. A lane that needs a change there says so in its report.
