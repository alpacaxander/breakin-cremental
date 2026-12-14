# Architecture

How the code is organised. This is meant to last through development, not only the demo. The names of files, signals and functions below are the contract the code is built against; the doc comments in the files themselves give the details. Change a name when it turns out wrong, and update this file.

## Goal

The game grows in four ways: more levels, more upgrades, more placeables and more brick kinds. Adding one of these should mean adding a file, not editing a central script.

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

`Round` (`src/sim/round.gd`) is one attempt at a level. It owns the board grid, the balls, the paddle, the placed items, the combo, the timer and the tally. Its doc comment gives the order of everything that happens when a round is built, in one step and on one brick hit.

- **Inputs.** `Round.new(board, layout, stats, seed)`. A round is built from four things: the level's bricks (a `Board`), the saved `Layout`, a snapshot of the stats (a `Balance`), and a random seed. It reads nothing else, so the same four inputs and the same paddle input always give the same round.
- **Tick.** The level screen calls `round.step(delta, paddle_target)` from `_physics_process`, so the rules run on Godot's fixed tick, 120 a second. Collision is swept (see [physics.md](design/physics.md)) and a ball's path is measured from where it last turned (`Ball.from`), so nothing tunnels at any speed or step size. With one ball and a paddle that stays put the result doesn't depend on the tick rate at all. With a moving paddle or several balls a round is still deterministic but tied to the step: the paddle is where `step` last put it, and each ball finishes its step before the next one starts.
- **Built once.** The round counts its level bricks when it is built, so after `Round.new` the board changes only through `round.hit_brick`. Prepare the `Board` first, then build. To place or aim a ball, use `ball.put(pos, dir)`.
- **Paddle input.** `paddle_target` is where the paddle's centre should go, in round units. The round moves the paddle toward it at paddle speed. A held key passes `-INF` or `INF`.
- **Freeze on big hits.** The level screen owns the clock. To freeze, it skips `step`. The effects ask for a freeze through `Fx.frozen` (see [Scene tree](#scene-tree)). The rules don't know about it. A round ends inside `step`, so a freeze on the last hit holds the end back by its length (0.05 s at most).
- **Random.** The round has its own seeded `RandomNumberGenerator`. It picks the special bricks with it, before the layout is applied, so the same seed gives the same special bricks whatever the layout. Setup shows a round, and Start builds it again with the same seed and the final layout.

### Units and cells

`Board` (`src/sim/board.gd`) defines the space every rule and every view uses.

- **Round units.** One unit is one screen pixel on a 16-row level. The sizes in [art.md](art.md#level-screen) are the sizes in units at every level size. Speeds are units per second.
- **Origin.** `(0, 0)` is the top left corner of the grid; x grows toward the back wall and y grows downward. The paddle lane is at negative x: the open side is the line `x = -board.lane()`.
- **To the screen.** The level screen's `Arena` node sits at `(154, 110)` with scale `board.zoom()` (16 ÷ rows) and its children draw in units, so `screen = (154, 110) + units × zoom`. The lane is 58 screen pixels at every level size, which is `58 ÷ zoom` units.
- **Brick cells.** A brick always starts on an even grid row, so bricks are addressed by brick cell: `Vector2i(column, brick row)`, a 16 × 64 unit rectangle. Brick row `r` covers grid rows `2r` and `2r + 1`. Every `cell` in a signal, a hook or a saved layout is a brick cell.
- **A row**, for a Zap, is every brick cell with the same brick row. A Zap reaches `zap_range` columns of it each way from the brick it went off at.
- **Smallest level.** The lane is 58 screen pixels at every size, but the paddle and the ball keep their size in units. With the numbers in `balance.tres` a ball fits between the paddle's face and the grid from 12 rows up (see [levels.md](design/levels.md#arena-size)); `tests/cases/contracts.gd` checks it for every level.
- **Launch path.** `Round.launch_path(board, stats)` is the rectangle the first ball covers before it touches the paddle: its square at rest and the strip from there straight left to the paddle's face. `Layout.fits` refuses a free-form item or a placeable brick that overlaps it or comes within `Layout.CLEAR` (0.02 units) of it from above or below, and an item may still touch the right side of that square. A level must not paint a brick there, and `tests/cases/contracts.gd` checks that for every level. The game no longer launches along it. `Level` calls `Round.hold()`, which keeps the first ball on the paddle's face until `Round.launch()` sends it off along `Round.launch_dir()`: an aim that sways within ±`Round.LAUNCH_ANGLE` (45°), or to the steepest legal angle with the Guide, from a random start. `Round.guide()` traces that aim for the Guide's line with a ghost ball through `Collide.sweep`, turning it as `_bounce` would (`_turn`). The ball at rest and its path stay for the rules tests, which build rounds without `hold()` (see the `ponytail:` comment on `hold()`). The ball on the paddle is `Round.waiting`, which is also each charge as it comes on (`Round.charges`; see `round.gd`'s header): it stays in `balls`, and the round skips it when moving balls and in a Shockwave. `launch()` of the first ball also starts the opening volley: `int(stats.multiball)` more balls, `stats.multiball_gap` apart, from the same point and the same way, each through `add_ball`. `launch()` of a charge sets `waiting.charge` to `Round.ability` first.
- **A blast** reaches `blast_size × 64` units out from the edges of the brick the charged ball hit, and hits every brick whose cell overlaps that rectangle. At the base size that is 4 columns to each side and 1 brick row above and below.
- **Drops and abilities.** `Round.drop(cell)` puts a `Drop` (`src/sim/drop.gd`: `id`, `pos` its centre, `size`, `rect()`) in `Round.drops` at the cell's centre. Each step, after the balls move, every drop moves `drop_speed × delta` left; one that overlaps `paddle.rect(board.size().y)` is caught (`Round.add_charge()`), and one wholly past the open side is removed. A ball carries the ability it was fired with in `Ball.charge` (`&""` for none). On its first hit on a level brick, after the hit lands, the charge is spent and the ability kind's `fire` hook runs at that cell. `Round.ability` is the selected ability (`&""` when none is unlocked, else the first unlocked one when the round is built), `Round.abilities()` lists the unlocked ones in kind order, and `Round.cycle(steps)` moves the selection, wrapping. An ability is unlocked when `stats.count(id) >= 1`.
- **An area of bricks.** `board.bricks_in(area)` lists the brick cells that overlap a rectangle in units, by column and then row. A blast, a shot's blast (Booster Shot) and a Splitter's new ball all use it.

### Signals

There is no global event bus. A round's events are signals on the `Round` object, and whoever holds the round connects to them:

| Signal | When |
|---|---|
| `brick_hit(cell, hp_left, cause)` | A brick took a hit and is still there. A level brick's hit has already scored its point in `coins` |
| `brick_broken(cell, brick, cause, dir, coins)` | A brick broke. `brick` is the brick as it was (its kind and `placed`), `dir` is the direction for the debris, `coins` is what this break paid |
| `ball_bounced(ball, hit)` | A ball bounced off a wall, the paddle or a placed item. `hit` (`src/sim/hit.gd`) says which, where, and the surface normal |
| `ball_added(ball)` / `ball_lost(ball)` | A Splitter made a ball or a ball of the opening volley (Multiball) set off, or a ball left through the open side. A charge going onto the paddle is not announced: read `waiting` and `charges` |
| `exploded(pos, reach, cells)` | A Blast went off (`round.blast`). `cells` are the bricks it is about to hit, still on the board |
| `zapped(cell, cells)` | A Zap went off at `cell` (`round.zap`). `cells` are the bricks it is about to hit, still on the board, paddle side first |
| `dropped(drop)` / `caught(drop)` | A Power Brick made a drop (already in `drops`), or the paddle caught one (already out of `drops`, `charges` already raised). A missed drop has no signal |
| `restored(cell, cells)` | Broken level bricks came back (`round.restore`): `cells` are the cells now holding a plain 1 HP level brick, in the order they were asked for; `cell` is the block that brought them (Refresh). Each raises the count of level bricks left. Not emitted when none came. A broken Splitter rebuilt by Splitter Respawn (`round.rebuild`) emits it too, with `cell` and `cells` both its own cell; it adds no level brick |
| `shifted(cells, items, columns)` | A group of a moving level stepped `columns` columns toward the paddle (Round's MOVING LEVELS): `cells` are where every brick that moved now is (level bricks and pushed placed bricks, off-grid ones too), `items` the pushed free-form items (the round's copies). Copies a repeating pattern made are not in it. The arena slides them in from `columns` back, Fx lands them with a shake and squares, Sfx plays place item pitched down as they land. `round.next_shift(group)` is when a group's next step is due (`next_shift()` the soonest); the arena's glow before it reads that |
| `pierced(ball, cell)` | A ball goes through the level brick at `cell` on its pierce (Pierce). Emitted before the hits land; the pierce is already spent |
| `ball_caught(ball)` / `released(ball)` | The paddle caught a ball (Catch; in place of `ball_bounced`), or a caught ball, or a charge leading them, left the paddle |
| `fired(item, shot)` / `shot_ended(shot, out)` / `shot_blasted(pos, cells)` | A Cannon fired a shot (`src/sim/shot.gd`, in `round.shots`), a shot is gone (`out`: through the open side or out of `shot_life`), or a charged shot (Booster Shot) set off its blast |
| `valve_bounced(item, ball, hit)` / `valve_passed(item, ball)` | A ball or shot bounced off a Valve's closed side, or crossed its centre line |
| `hole_captured(item, ball)` / `hole_launched(ball, entry, exit, copy)` | A Black Hole took a ball into `holds`, or a ball left one; `copy` is a Wormhole's extra ball, which has no `ball_added` |
| `combo_changed(count, multiplier)` | The combo grew or reset |
| `time_changed(seconds_left, added)` | An hourglass brick added time |
| `ended(reason)` | The timer ran out, the last ball was lost (with no charge held, no drop falling and no volley ball to come), or the level was cleared |

The cause of a hit is `Round.Cause.BALL`, `BLAST` or `ZAP`. Screens read continuous state, such as ball positions, the combo's window and the time left, straight from the round each frame.

## How content plugs in

| To add | You add | Why nothing else changes |
|---|---|---|
| A level | The next scene in `levels/`, `level_<n>.tscn` | `Levels.read(n)` (`src/content/levels.gd`) turns the scene into a `LevelData`: number, title, target score, a `Board`, and the cells marked for the bot to aim at. The level screen, the hub's thumbnail, the tests and the bot all go through it. The scene is only how a level is written down; it is not shown in the game |
| An upgrade | One `.tres` in `data/upgrades/`, and `max_rank` nodes in the web scene, one per copy | The file name is the upgrade's id. Game code asks for a stat value, never for a rank (see [Stats](#stats)) |
| A placeable, a brick kind or an ability | One script in `src/kinds/` and one `.tres` in `data/kinds/` | The file name is the kind's id, and `Kinds` (`src/kinds/kinds.gd`) finds it. The round calls the kind's hooks and has no branches per kind; the views draw it from its fields; `Sfx` plays its cue |

### Kinds

A kind is a `Resource`. `Kind` is the base, with the id, the title, the colour meaning, the cue and the hooks. `BrickKind`, `PlaceableKind` and `AbilityKind` extend it; each kind extends one of them, and its `.tres` holds its numbers.

| Hook | Called when | Example |
|---|---|---|
| `on_ball_hit(round, ball, hit)` | A ball has bounced off a placed item, or crossed a gate's middle line (`gate`: no bounce; `Round._cross`) | The Booster adds a boost |
| `on_shot_hit(round, shot, hit)` | A Cannon's shot has bounced off a free-form placed item, or crossed a gate's middle line; no `ball_bounced` follows | The Cannon fires; the Booster charges the shot (Booster Shot) |
| `on_hit(round, cell, brick, cause, dir, ball)` | The brick took a hit and still stands | The Splitter splits a ball that hits it (with more than 1 HP) |
| `on_broken(round, cell, brick, cause, dir, ball)` | The brick broke | The Power Brick calls `round.drop`; the Splitter adds a ball and, with Splitter Respawn, calls `round.rebuild` |
| `fire(round, cell, dir, ball)` | An AbilityKind's only hook: a charged `ball` has hit the level brick at `cell`, the hit has landed and the charge is spent | Zap calls `round.zap(cell)`; Blast calls `round.blast` at the cell with a reach of `blast_size` squares |

A hook changes the round through the round's own functions (`hit_brick`, `blast`, `zap`, `drop`, `restore`, `rebuild`, `add_ball`, `set_boost`, `add_time`, `fire_cannon`, `bounce_valve`), so a hit a hook asks for, such as a blast's, calls the hooks of the bricks it hits too: a blast that breaks a Power Brick makes a drop. Nothing chains: no hook sets off another blast or Zap.

The demo's kinds. The id is the file name in `data/kinds/`, and `<id>_count` is the stat that counts it:

| Id | Base | Shape and size (units) | Colour | Cue | Its own numbers |
|---|---|---|---|---|---|
| `bumper` | PlaceableKind, FREE | RECT 30 × 30, turn 45 | `placeable` | `bumper` | |
| `booster` | PlaceableKind, FREE, `gate` | RECT 16 × 96, rotatable, passed through | `placeable` | `booster` | Adds 0.1 to the ball's boost (a Booster's lasts the round) |
| `splitter` | PlaceableKind, BRICK | A brick cell, 1 HP | `placeable` | none (`ball_added` has its own) | `respawn` 6 s, `respawn_per_rank` 2 s (Splitter Respawn) |
| `cannon` | PlaceableKind, FREE, rotatable | RECT 64 × 12 | `placeable` | none (Sfx plays `cannon_fire` on `fired`) | A hit on it fires a shot along it (`round.fire_cannon`), which pierces `shot_pierce` HP of bricks and lasts at most `shot_life` s |
| `valve_wall` | PlaceableKind, FREE, rotatable, `one_way`, `still` | RECT 12 × 64; the Valve power grows it to the board's height (`Layout.Item.grow`) | `ability` | none (Sfx plays `valve_bounce` and `valve_pass` on its signals) | Lets a ball through one way; off the other side it bounces (`round.bounce_valve`), a ball `valve_kick` faster until the paddle (`round.set_boost`) |
| `valve` | AbilityKind | none: it is not drawn | `ability` | none | Puts up `valve_wall` on the loss line for `valve_duration` s (`round.raise_valve`) |
| `black_hole` | PlaceableKind, FREE, `hole` (no script of its own) | RECT 24 × 24, not solid | `placeable` | none (Sfx plays `black_hole_capture`, `black_hole_launch` and `wormhole` on its signals) | The round pulls balls within `black_hole_reach`, holds one for `black_hole_hold` s and sends it out `black_hole_boost` faster, from another hole with `wormhole` (Round, BLACK HOLES) |
| `refresh` | PlaceableKind, BRICK, `unbreakable`, 2 panes | A brick cell that never breaks | `placeable` | `place_item` (on `restored`) | A ball's hit brings back the `refresh_size` broken level bricks nearest it (`round.broken_near`, `round.restore`), then it cools for 4 s (`cooldown`), in `Brick.ready_at` |
| `power` | BrickKind | 1 HP, worth 1 | `ability` | `splitter` | `round.drop(cell)` when it breaks, by any cause |
| `gold` | BrickKind | 1 HP, worth 20 | `coins` | `gold_brick` | `share` 0.05: each copy turns that share of the level's standard bricks, at least 1 (`BrickKind.rolls`) |
| `hourglass` | BrickKind | 1 HP | `time` | `hourglass_brick` | Adds 5 s |
| `tough` | BrickKind (no script of its own) | 3 HP | none: drawn in the HP steps, like a plain brick | none (the brick sounds) | `share` 0.05, as `gold` |
| `zap` | AbilityKind | none: it is not drawn | `ability` | none (Sfx plays `zap` on `zapped`) | Range and damage come from the `zap_range` and `zap_damage` stats |
| `blast` | AbilityKind | none: it is not drawn | `ability` | none (Sfx plays `explosion` on `exploded`) | Reach and damage come from the `blast_size` and `explosion_damage` stats |

`order` sorts the kinds within each base: it is the tray order, the order special bricks are rolled in (the Power Brick first) and the order the abilities are cycled through (Zap, then Blast). A kind with no hook, such as `tough`, uses `src/kinds/brick_kind.gd` itself as its script, so it is one file. A brick kind with no colour is drawn by its HP, as a plain brick is (`Palette.brick`).

A placeable brick with `unbreakable` set is a block: a ball bounces off it as off any brick, and a ball, blast or Zap hit calls its `on_hit`, counts in the tally's `hits` and emits `brick_hit`, but takes no HP. It pays nothing, does not count toward a clear and does not grow the combo, as any placed brick. A charged ball keeps its charge when it hits one, as on any placed brick. Refresh is the only one. A block that acts when hit does it from `on_hit`, and one that waits between acts keeps the time in its own `Brick` (Refresh: `ready_at`, the `round.clock` it is ready again; the arena draws it dim until then). `panes` (1 or 2) is how its centre is drawn, so blocks read apart. Bricks come back only through `round.restore(cell, cells)`, which puts a plain 1 HP level brick on each of `cells` that is in `round.level_cells` (the cells that held a level brick when the round was built), empty and clear of every ball (`round.restorable`), and returns the ones it filled; `round.broken_near(cell, count)` picks the nearest such cells. A broken Splitter comes back through `round.rebuild(cell, delay)` (Splitter Respawn).

### Stats

Every upgrade changes one named stat. Game code only reads stats.

- **An upgrade** (`data/upgrades/*.tres`, script `src/content/upgrade.gd`) holds its title, category, effect text, first cost, cost growth, maximum rank, its key price (`keys`: a key upgrade, or key option, costs that many keys and no coins, and its first cost is 0; 0 for any other), the stat it changes, the amount per rank, and whether the amount is a percent. `upgrade.cost(owned)` is the price of the next rank.
- **The base value** of each stat is in `data/balance.tres` (script `src/sim/balance.gd`, class `Balance`), as a typed property.
- **`Progress.stat(name)`** returns the base value plus the amount for every rank owned. A percent amount is a share of the base value.
- **`Progress.snapshot()`** returns a `Balance`: a copy of `balance.tres` with every stat replaced by `stat()`. The level screen takes one when a round starts and passes it to the round, so rules code reads `stats.ball_speed` and gets the upgraded value.
- **Counts** have no property. The stat `<kind id>_count` lives in `Balance.extra`, is 0 when missing, and is read with `stats.count(kind_id)`. So a new kind needs no change to `Balance`.

The demo's upgrades. The id is the file name in `data/upgrades/`:

| Id | Stat | Amount per rank |
|---|---|---|
| `paddle_speed` | `paddle_speed` | 100% |
| `paddle_size` | `paddle_size` | 40% |
| `combo`, `combo_window` | `combo_rank` | 1 |
| `guide`, `guide_bounces` | `guide`, `guide_bounces` | 250, 1 |
| `rear_paddle` | `rear_paddle` | 0.2 |
| `blast_size` (Blast Size) | `blast_size` | 1 |
| `explosion_damage` (Blast Damage) | `explosion_damage` | 1 |
| `zap_range`, `zap_damage` | `zap_range`, `zap_damage` | 2, 1 |
| `shockwave` | `shockwave` | 1 |
| `booster`, `splitter`, `cannon`, `black_hole` | `<id>_count` | 1 |
| `valve` | `valve_brick_count` | 1 |
| `booster_speed` | `booster_speed` | 0.2 |
| `splitter_respawn`, `splitter_health` | `splitter_respawn`, `splitter_health` | 1, 1 |
| `cannon_pierce`, `booster_shot` | `shot_pierce`, `booster_shot` | 2, 1 |
| `valve_kick`, `valve_duration` | `valve_kick`, `valve_duration` | 0.2, 3 |
| `black_hole_speed`, `wormhole` | `black_hole_boost`, `wormhole` | 0.1, 1 |
| `multiball`, `round_time` | `multiball`, `round_time` | 1, 10 |
| `pierce`, `catch`, `power_efficiency` | `pierce`, `catch`, `power_efficiency` | 1 |
| `gold_brick`, `hourglass_brick`, `tough_brick` | `gold_count`, `hourglass_count`, `tough_count` | 1 |
| `hourglass_time`, `hourglass_freeze` | `hourglass_time`, `hourglass_freeze` | 5, 1 |
| `power_brick`, `zap`, `blast` | `power_count`, `zap_count`, `blast_count` | 1 |

The web scene (`src/hub/web.tscn`) holds only layout: where each node sits (`cell`, with the seed at (0, 0) in the middle of the view), which `.tres` it shows, and which nodes it connects to. There is one node per purchase: an upgrade with three ranks has three nodes, its copies, which share its price ladder, so the next copy bought costs the next rank's price whichever node it is. A node is bought once, and the save records its name in `Progress.owned`. Whether a node can be reached yet, and whether the web still hangs together after an undo, is the hub's question; `Progress.buy` checks only the price (coins, or keys) and the maximum rank, and `Progress.undo` only that a copy is owned.

### Other numbers

- `data/balance.tres` also holds the numbers that are not stats: ball and paddle sizes, the launch gap, the minimum angles, the paddle's steepest angle, the boost cap, the combo numbers, the low-timer mark, coins per brick, the rotation step, the gap between the opening volley's balls (`multiball_gap`), a drop's speed and size (`drop_speed`, `drop_size`), a shot's size and life (`shot_size`, `shot_life`) and a Black Hole's reach, pull and hold (`black_hole_reach`, `black_hole_pull`, `black_hole_hold`). The defaults in `balance.gd` are 0, so a number can only come from the file. A kind's own amounts are in its `.tres`.
- The coin formula is one function, `Coins.total(tally, stats)` in `src/sim/coins.gd`. It turns a tally into coins.
- Colours are constants in `src/ui/palette.gd`, copied from [palette.md](palette.md). No other file contains a colour value, scenes and resources included: a script assigns the colour.

## Scene tree

```
Main                         never unloaded (src/main.tscn)
├─ View                      SubViewport, HDR 2D. The whole game draws in here at 1280 × 720
│   ├─ Backdrop              the base colour
│   ├─ Screen                holds MainMenu, Settings, End or Play; carries the theme
│   │   └─ Play              src/play.tscn
│   │       ├─ Hub           src/hub/hub.tscn; kept while a level is open
│   │       │   ├─ Bar       UiTopBar: back, title, the coin counter
│   │       │   ├─ Web       web.tscn: one upgrade_node.tscn per copy of an upgrade, with its cell and its links
│   │       │   ├─ Detail    detail_panel.tscn: the selected node, and Buy
│   │       │   └─ Levels    level_panel.tscn: the level picker, its thumbnail, Play Level
│   │       └─ Level         src/level/level.tscn; setup → play → summary; freed when you leave
│   │           ├─ Arena     arena.gd, at (154, 110) plus the effects' shake, scaled by the level's zoom
│   │           │   ├─ Backdrop      the backdrop grid and the walls
│   │           │   ├─ BoardView     every brick, in one draw
│   │           │   ├─ ItemViews, PaddleView, BallViews
│   │           │   ├─ Ghost         the item being dragged in Setup
│   │           │   └─ Fx            particles, shockwaves, trails, pop-ups (src/level/fx/fx.gd)
│   │           ├─ Hud               hud.gd: time, combo, coins (with the combo's cash-out), the ability readout, and Play's footer
│   │           ├─ SetupUi           setup_ui.gd: tray, placement, Start
│   │           └─ Summary           summary.gd: the result, Retry or Next, Upgrades
│   └─ WorldEnvironment      bloom
└─ Crt                       shows View through the CRT shader
```

- **Navigation.** Screens call `Main.show_menu()`, `Main.show_settings()`, `Main.show_hub()`, `Main.show_level(n)`, `Main.show_end()` and `Main.quit()`. `Main.show_end()` opens the end of the demo (`src/menu/end.tscn`): `Level._ending()` calls it in place of Retry, Next or the way back from a Summary when `EndScreen.take()` says it is due, which is once per save once `Progress.unlocked` is past the last level, counted in `Progress.hints` as `demo_end`. `Main` swaps the child of `Screen` and `Play` switches between the hub and a level. Nothing uses `change_scene_to_file`, so bloom, the CRT and the music are set up once. `Main.show_level(n)` returns the level scene's root.
- **Back.** Every screen but the main menu has a back icon button and handles `ui_cancel` (Esc) itself: Settings and the hub go to the main menu, and a level in Setup or in the Summary and the end of the demo go to the hub. During Play, Esc pauses (and resumes) instead: `Level.pause()` stops the round, disables the Arena (so Fx holds still too) and shows a panel with Resume, Retry and Upgrades; the latter two drop the round unpaid. The window losing focus (`NOTIFICATION_APPLICATION_FOCUS_OUT`) pauses it as well. A handler marks the event handled (`get_viewport().set_input_as_handled()`) before it navigates, or the screen it wakes gets the same Esc.
- **Fullscreen.** Alt+Enter is the `toggle_fullscreen` action, and `Main._input` takes it before passing input on to `View`, so the Enter never presses the focused button or starts a round. It checks the action exactly, since a plain Enter's release matches it otherwise. It turns `Settings.fullscreen` over, and `Settings` sets the window mode.
- **Entry scenes.** Each screen lane owns one or two scenes at fixed paths: `src/menu/main_menu.tscn`, `src/menu/settings.tscn`, `src/menu/end.tscn`, `src/hub/hub.tscn` and `src/level/level.tscn`. Each root is a full-rect `Control`.
- **The level's root** has four members, written out in `src/play.gd`: `level: int`, which `Play` sets before the scene enters the tree; `round`, the round on screen; `fx`, its `Fx` node; and `start(seed := -1)`, which does what the Start button does, with a fixed seed if one is given. Tests, shots and the effects drive the real level screen through them.
- `Level` (`level.gd`) holds the phase as an enum (setup, play, summary). There is no state machine library. It owns the clock: it builds the round, steps it on the physics tick, and hands it to `Arena`, `Hud`, `SetupUi` and `Summary`, which only read it. It calls `Progress.finish_round` once, as the round ends, and `PlayLog.add` (`play_log.gd`, the play log in [devtools.md](devtools.md#what-exists-today)) once per round, as it ends or is left from the pause panel.
- Bricks are not nodes. `Arena`'s layers are plain `Node2D` nodes with no script: `arena.gd` draws each through its `draw` signal, and only when what it shows has changed. Every brick is one draw on `BoardView`, redrawn when a brick is hit or broken.
- The round steps 120 times a second and the screen draws at its own rate, so the paddle and the balls are drawn between where they were one step ago and where they are now. They are one step (8 ms) behind `ball.pos`, which the effects read directly.
- `Hud`, `SetupUi` and `Summary` build their controls in code, like the theme and the UI kit. The Summary appears half a second after the round ends, over an Arena that stays as it was, so effects keep running under it.
- **The hub** is drawn from `Progress`: it redraws on `coins_changed`, `rank_changed`, `level_unlocked` and its own `visibility_changed`, never from `_process`, because `Play` turns its processing off while a level is open. A node's state is `HubWeb.state(node)`, worked out from `Progress.owned` and the links in `web.tscn` (read once): `OWNED` if it was bought, else `AVAILABLE` if it is the seed or next to a bought node, else `PREVIEW` if it is next to an `AVAILABLE` node or behind an open key node, else `LOCKED`. What is behind each key node (up to `HubWeb.PEEK`, 3, links past it, further from the seed, on the part of the web no other way reaches) is worked out once with the links. Only an `AVAILABLE` node can be bought (`HubWeb.buyable`, which also asks `Progress.can_buy`), and an `OWNED` node can be undone only while every other owned node still reaches the seed through owned nodes without it (`HubWeb.can_undo`; the seed only when it is the only one owned); a `PREVIEW` is shown dimmed and can be selected. A `LOCKED` node is hidden, with its links, and the arrow keys skip it. The web pans and zooms in `HubWeb._layout`: each node keeps its laid-out `home()` rect from `web.tscn`, and the view sets its `position` and `scale` from `pan` and `zoom` (its pivot is its centre). `HubWeb.fit()`, called once from the hub's `_ready`, centres the view on the shown nodes and zooms to fit them (0.6 to 1); `Play` keeps the hub, so after that the pan and zoom are the player's until the screen is opened again from the menu. The nodes pass the mouse on (`MOUSE_FILTER_PASS`), so a drag or the wheel over one reaches the web.
- **The menus** (the main menu, Settings, the Summary's buttons) share one selection, `UiTheme.selection(controls)`: hover takes the focus, the focus outline is off, and a plain button is drawn primary while focused and secondary otherwise. Settings shows it with `src/menu/cursor.gd`, a lit triangle beside the focused control.
- **The seam between the level screen and the effects** is written at the top of `src/level/fx/fx.gd`: where the `Fx` node sits, `watch(round)` and `clear()`, the `frozen` flag, the `shake` offset, and the z order. `z_index` sorts across the whole canvas layer, so the numbers are shared: what the level screen draws in `Arena` is at 0 (backdrop), 10 (bricks, items, paddle) and 20 (balls), `Fx` uses 1 to 99, and `Hud`, `SetupUi` and `Summary` are at 100. The one thing above them is Setup's ghost, at 101: the held item follows the cursor over the tray.
- **`Fx`** is one script with six layers, each drawn from a plain list and clipped to `board.field()`: the combo fire's floor and flames at z 4 (`ComboFire`, src/level/fx/fire.gd, drawn through a shader), light pools at 5, squares and shockwaves at 15, pop-ups at 18 and the trail at 19, so nothing it draws covers a ball. It holds the round it watches until `clear()`, which also disconnects it; a round that is thrown away without `clear()` is never freed. `frozen` is true during a freeze of its own or while someone holds it (a test, to stand a round still); `Fx` never clears a flag it did not set. The pop-up layer is scaled back by 1 ÷ zoom and draws in screen pixels. What each effect looks like is in [art.md](art.md#effects).
- **The HUD and the hub answer too.** A HUD number swells for a moment when it goes up, and the upgrade node just bought (not its other copies), through `UiTheme.pulse`. They read the round and `Progress`; `Fx` does not touch them. The HUD's combo cash-out ([combo-effects.md](combo-effects.md), G2) draws its ring and squares on a child of its own, over everything in the HUD, not clipped to the arena and not shaken. It asks `Fx` for the bloom and the shake through `LevelHud.smashed`, which `Level` connects to `Fx.kick`: the one wire between them.

### Input

The input map has four actions. Everything else is the mouse and Godot's built-in `ui_*` actions.

| Action | Keys |
|---|---|
| `paddle_up` | W, Up |
| `paddle_down` | S, Down |
| `rotate_ccw` | Q, wheel up |
| `rotate_cw` | E, wheel down |

A wheel notch is pressed and released within one frame, so read the rotate actions from the event (`event.is_action_pressed`), not by polling. In Setup one press turns the item by `rotate_step` degrees: the one being dragged, or else the placed one under the cursor. In Play it cycles the selected ability (`round.cycle(-1)` and `round.cycle(1)`); `Level` keeps the selection from one round to the next while the screen is open, and it is not saved. A left click or Space launches the ball waiting on the paddle, the first one or a charge.

**The paddle** goes where the last thing the player used says. A held key (polled each tick) always has it. The mouse takes it back only by moving 4 px up or down from where it rested (`MOUSE_WAKES` in `level.gd`), so a resting mouse never pulls a key player's paddle away, and after a click on Start the paddle does not run down toward the button. The mouse's height is read in the level screen's own pixels and turned into units by `LevelArena.to_units`, not read inside `Arena`, so a screen shake does not move the target. In Setup, Space or Enter does what Start does.

**Placing** is all in `setup_ui.gd`, and `Layout.fits` is the only judge. Drag from a tray slot or from a placed item; release where it fits to place it. Released on the board where it does not fit, a new item goes back to the tray and a moved one back where it was. Released outside the arena, a moved item is removed. A right click removes the item under the cursor, or drops the drag. The tray scrolls when its slots are wider than the room left for it (arrows, or the wheel while nothing is held), and only the part of a slot in view can be picked. Every change is saved, and the round on screen is built again with the same seed.

## Rendering

A render spike settled this in Godot 4.7.2 before any screen was built.

- **Renderer:** Forward+ on desktop. The web build (`tests/run.sh export web`) can only use the Compatibility renderer (WebGL 2). It runs the same chain with two differences, each handled where it happens:
  - Its glow pass hands the Crt pass sRGB, not linear. It gets there through an approximate round trip that crushes dark neutrals. The Compatibility branch of `to_srgb` in `crt.gdshader` undoes that round trip instead of converting. Neutrals then read back exact, except that a channel under about 7/255 comes back as 7, and lit colours land within a few values of Forward+.
  - Its glow is screen-blended in sRGB, so halos are much fainter and grow with an area's brightness, not with its boost. `Main` multiplies `glow_intensity` by `GLOW_COMPAT` (4) on that renderer. At that scale, bricks at rest and at the top of a combo look like Forward+. The halos on the menu and the hub are about a third as strong, and the ball's is mostly gone. No single scale matches everywhere; a match would need the glow done in the Crt pass for that renderer.
- **The chain.** The game draws into `View`, a `SubViewport` with HDR 2D on and a `WorldEnvironment` whose glow is the bloom. `Crt`, a `TextureRect` under `Main`, shows `View`'s picture through `assets/shaders/crt.gdshader`. HDR 2D is on for `View` only, never in the project settings, so a screenshot of the window is exactly what is on screen.
- **The Crt pass always runs.** `View`'s picture is linear and holds values over 1. The shader brings them back into range without changing their hue and converts to sRGB; with the CRT setting off it does only that. The setting switches the shader's `enabled` flag. Never hide `Crt` or remove its material.
- **Lit colours.** A lit thing is drawn in `Palette.lit(colour)`, which multiplies the colour in linear light so it lands over the bloom threshold. Anything not passed through it keeps its palette value and does not glow: every neutral reads back pixel-exact. `Palette` names the boosts: 4 for shapes and big numbers, 12 for the ball, 8 for small lit text, 2 for a lit fill under dark text.
- **What a lit colour looks like.** On screen it is the full-brightness version of its hue. Cyan, gold, lemon, red and white come out exact. The others come out brighter than their hex: 1 HP `ca52c9` shows as `ff6afe`, blue as `00b1ff`, green as `aaff6a`. So [art.md](art.md#checking-an-asset)'s colour check holds for unlit colours only. A pale colour comes out almost white, which is the ball's, so no lit colour is pale (see [palette.md](palette.md#rules)).
- **Bloom strength.** `glow_intensity` is 0.06 at rest. Effects raise it through `Main.set_bloom(0..1)`, up to 0.18; from about 0.2 the 2 px gaps between bricks fill in. The combo alone takes it to 0.7 of that range and flashes use the rest. Reduce flashing lowers the top to 0.09.
- **Fading a lit colour.** The Crt pass shows any over-bright colour at the full brightness of its hue, so a lit colour at half alpha looks the same as at full. To fade one, lower its boost toward 1 first and its alpha only after that (`Fx._lit`).
- **Resolution.** `Main` resizes `View` to the window's real pixels and keeps 1280 × 720 coordinates inside, so text is sharp at any window size, and it shifts the glow levels so halos keep their size.
- **A double click across a change of screen.** `Main` drops the second press of a double click (the press Godot marks `double_click`, from the OS) when the screen has changed since the press before it. Otherwise it presses whatever the new screen has under the pointer: Start sits under Play Level, and Setup's arena under the menu's Play. A second click slower than the OS's double click goes through.
- **Input.** `View` gets no input by itself. `Main` pushes every event into it, with mouse positions moved the way the shader curves the picture, so a click lands on what is drawn under it. Code inside `View` reads the mouse as usual. `Main` also tells `View` when the pointer enters and leaves the window; without that no tooltip shows.
- **A tooltip costs a key press.** While a tooltip shows, Godot spends the next key press on closing it, and no screen gets that key. Give `tooltip_text` only to controls nobody presses keys over, and to nothing that is on screen during Play. Nothing in the game has one now: the back button lost its tooltip because in Setup the key it ate was Space, Q or E.
- **Stay on canvas layer 0.** Anything on a `CanvasLayer` above 0 inside `View` is drawn after bloom and does not glow. Pop-ups and tooltips are embedded in `View`, so they get the CRT too.
- **Limits.** Thin lit shapes need more boost than thick ones. A lit hue drawn without `lit()` still glows faintly as a large shape if its largest channel is near `ff`. Halo size is close across window sizes, not equal.
- **Screenshots can be trusted** for colour, bloom and the CRT: the same frame on a real GPU and under `xvfb-run` differed by at most 6 in 255. They say nothing about frame rate, the letterbox bars, or how the pixel fonts land at window sizes that are not a whole multiple of 720.

## Autoloads

| Autoload | Holds | Signals |
|---|---|---|
| `Progress` | The save slot: coins, upgrade ranks, the web nodes bought (`owned`), highest level unlocked, each level's layout and how many times each hint has shown (`hints`). Also `upgrades()`, `rank`, `cost`, `keys()` (the keys the levels cleared paid, less the key prices of the key upgrades owned; `level_keys` holds each level's payout), `can_buy`, `buy(u, node)`, `undo(u, node)`, `stat(name)`, `snapshot()`, `is_unlocked`, `is_cleared`, `finish_round`, `layout`, `set_layout` and `save()`. `level_count` is the number of levels, which a test may set | `coins_changed(coins)`, `rank_changed(upgrade)`, `level_unlocked(level)` |
| `Hints` | The onboarding hints: one table of rows (`rows`), the moments (`SETUP`, `WAITING` ...), `moment(m, ctx)`, `text(place)`, `showing(place)`, `context(place)`, `seen(id)` and `connect_round(round)`. The seen counts are `Progress.hints`. See [Hints](#hints) | `changed(place)` |
| `Settings` | CRT, reduce flashing, fullscreen, music volume, sound volume, mute in background. It also sets the two bus volumes, and mutes Master while the window is out of focus if asked | `changed` |
| `Sfx` | A constant for every cue, `play(cue, pitch)`, `music(level, screen)` (the level's piece, its base stems set by the screen and its heat by the combo; `music_targets` and `music_step` are the rules as pure functions), `payoff(count)` (a combo's cash-out tier), and `connect_round(round)`, which wires a round's signals to their cues and the combo count to the heat so no scene holds audio glue (see [audio.md](audio.md), "Music playback"). It also plays the click of every button itself, by listening for buttons entering the tree, except those in the group `Sfx.QUIET`; the header of `sfx.gd` says which screen plays each other UI cue. `Sfx.combo_pitch(count)` is the brick break's pitch at a combo count. A cue in `Sfx.GAP` (cue to seconds: pierce, cannon fire, shot pierce, booster shot blast, valve pass) plays at most once per its gap, and a play inside it is dropped | `played(cue, player)`, for tests |

- The save is `user://save.json` with a `version` field, so a later build can read an older save (version 1 had no node names, so its ranks are refunded as coins; version 3 removed Wall Segment, Growth, Growth Reach, Growth Pulses and Overgrowth). Whatever its version, a node no longer in `web.tscn` is dropped and its copy refunded at today's price (`Progress.web_nodes()` reads the scene's node names), and an upgrade with no file is dropped and refunded at the prices in `Progress.GONE` ([overview.md](design/overview.md#save-data), "Saves across tweaks"). Its shape is written at the top of `src/autoload/progress.gd`. Settings are `user://settings.cfg`.
- `user://` is `~/.local/share/breakin-cremental/` on Linux (a custom user dir), so the purged build's files under `godot/app_userdata/` are never read.
- `Progress` saves after every purchase and undo, after every round and when a layout changes.
- `Progress.use(path)` and `Settings.use(path)` switch to another file. Tests and the screenshot harness call them, so they never touch the player's files.
- Audio buses (`default_bus_layout.tres`): `Music` and `Sfx` feed `Master`, which has a limiter.
- Nothing in `src/sim/` or `src/kinds/` touches an autoload.

## Hints

A hint is a line of text or a swelling control that teaches one thing at the moment it is about, and goes when the player does that thing. It never pauses the round and never needs a click. Everything about what to say and when is one table, `rows`, at the top of `src/autoload/hints.gd`; screens only report what happened and show what they are given. The header of `hints.gd` is the full contract.

Three words:

- A **moment** is something that happened: Setup opened (`SETUP`), the ball waits to launch (`WAITING`), it was launched (`LAUNCHED`, and `CLICKED` when by a click), an item was placed (`PLACED`, then `Hints.placed(kind)` naming its kind), the Summary opened (`SUMMARY`), the hub came on screen (`HUB`), the web was panned or zoomed (`PANNED`), a node was bought or undone (`BOUGHT`), a drop was made or caught (`DROPPED`, `CAUGHT`). The level screen reports its own with `Hints.moment(Hints.SETUP, ctx)`, where `ctx` is a Dictionary of what the rows may ask about: the level, its target, the round's stats (its `Balance`) and the items left in the tray. A place keeps the ctx of the moment that showed its hint for as long as the hint shows, which can outlast the level screen, so the ctx holds the stats and never the round itself. `SUMMARY` adds whether the level was cleared, whether this was its first clear and the round's end (`reason`); a row reads the reason rather than the round because Retry starts a new round while the Summary's hint still shows. The hub reports `HUB` deferred, and only while it is visible, because `Play` makes the hub on its way into a level too and hides it at once; its ctx says whether the web shows every node whole (`fits`), whether the seed can be bought (`seed`) and whether a key node can (`keys`). The web reports `PANNED` on each drag, wheel notch or pinch. `Hints` hears `BOUGHT` from `Progress.rank_changed` itself, and the round's drops through `Hints.connect_round(round)`, which works like `Sfx.connect_round` and also clears the arena place when a round starts and when it ends, so a label left by a round abandoned from the pause panel does not wait for the next one.
- A **place** is where a hint shows: `&"hud"` (the level HUD's hint line), `&"summary"` (a line on the Summary), `&"hub"` (the hub bar's hint line, where a hint replaces the bar's own undo line in primary text) or `&"arena"` (a label in the arena). Only one hint shows at a place at a time. A row with only a pulse takes a place of its own (`&"new_<kind>"`, one per placeable, `&"hub_seed"`, `&"hub_play"`, `&"hub_keys"`), so it never knocks a line down.
- A **row** is one hint: an `id`, the moment it shows `on`, the place it shows `at`, an optional condition `when` (a function of `ctx`), a `text`, an optional `pulse` (node names to swell), the moment `until` that retires it for good, and how many `times` it may show (1 if left out).

On a moment, any row showing whose `until` it is retires. Then each place that has a row for the moment is decided again: what showed there goes, and the first row in the table for that moment whose condition holds and that has showings left takes the place. Each showing is counted in the save (`Progress.hints`, id to count), so a hint shows only so many times in a save's life, and a new or reset save brings them all back. A hint due while another holds its place waits for the next time its moment comes.

**Showing hints on a screen.** A screen that hosts a place reads `Hints.text(place)` when it draws its line, and again when `Hints.changed` names that place:

```gdscript
Hints.changed.connect(_on_hints)        # in _ready: a method, so it goes with the screen
func _on_hints(place: StringName) -> void:
    if place == &"summary":
        _line.text = Hints.text(&"summary")
```

A placeholder in a row's text that the moment's `ctx` does not fill is left for the screen: the HUD fills `{line}` with its own first line, so a row whose text is `"{line}"` turns the line the screen already shows into primary text. The HUD (`hud.gd`, `_show_hint`) shows a hint in the `Lead` type, primary text, over one line of its own secondary text. The arena is the one place drawn every frame rather than on `changed`: `Fx.hint()` reads `Hints.text(&"arena")` as it draws the pop-ups, fills `{ability}` with the round's selected ability (or "IT" when none is unlocked), and puts the label over the drop in `Hints.context(&"arena")` or beside the charge waiting on the paddle.

A pulse needs no screen code: `Hints` swells every visible control whose name matches (`UiTheme.swell`) while the row shows and stops it (`UiTheme.unswell`) when the row goes. The names are the pattern, so the nodes a pulse points at are named for it: the tray's slots are `Slot_<kind>`, and the level panel's button is `PlayLevel`, because a pattern `Play` would also match the `Play` scene's root. Two screens adjust what `Hints` swelled: the hub (`_still()`) stops the pulse on any web node it can't buy now and keeps Buy's only while the seed is selected and its hint shows, and the web's `_layout` swells a node again after a zoom, from its new scale.

**Adding a hint** is adding a row under its bucket's comment in `rows`. If no moment fits, add a constant beside the others, call `Hints.moment` where it happens, and list it in the header. The checks for the table's rules are in `tests/cases/hints.gd`, which swaps `rows` for test rows. Each bucket of hints has its own case and shot list: `hints.gd` (the table, O1 and O5), `hints_level.gd` (Setup's tray, the combo line and the Summary), `hints_hub.gd` (the hub and its web) and `hints_arena.gd` (the arena labels and the pause line).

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
  kinds/      kind.gd  brick_kind.gd  placeable_kind.gd  ability_kind.gd  kinds.gd  and one script per kind
  content/    levels.gd  level_data.gd  upgrade.gd
  level/      level.tscn  level.gd  arena.gd  hud.gd  setup_ui.gd  summary.gd  play_log.gd
              fx/fx.gd  fx/fire.gd
  hub/        hub.tscn  web.tscn  upgrade_node.tscn  detail_panel.tscn  level_panel.tscn, each with its script
  menu/       main_menu.tscn  settings.tscn  end.tscn (the end of the demo), each with its script, cursor.gd and credits.gd (the credits text)
  ui/         palette.gd  theme.gd  glyph.gd  upgrade_icon.gd  coin.gd  price.gd  pips.gd  bar.gd  back_button.gd  top_bar.gd
              links.gd    `Links`: the wishlist and feedback URLs, the one place they are set, and `wire()`, which hides a button while its URL is empty
  debug/      admin.gd    the testing panel (` in a debug build): coins and keys, the web nodes owned (a count per upgrade owns its first nodes, joined to the seed or not; `HubWeb.own`), levels unlocked, presets for each level's three phases (`phases.gd`), Max abilities, Show all (`HubWeb.reveal`: locked nodes show as previews). A release export leaves debug/ out, so `Main` loads admin.gd by path
              phases.gd   `Phases`: the nodes owned at the start of each level's three phases (upgrades.md, "Mechanics by level"), read by the Admin presets and `bot phases`
data/
  balance.tres
  upgrades/   one .tres per upgrade
  kinds/      one .tres per kind
levels/       level_1.tscn  level_2.tscn  level_3.tscn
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
  shots/                  one shot list per lane with something to show, plus contracts, the two play-test lists, items, upgrade_icon, ending (the end of the demo and the link buttons, shown) and store
  balance.gd  balance.tscn   the bot
  clips.gd  clips.tscn    the clip harness: records a clip with the movie maker and encodes it (see Tests)
  clips/                  one clip per file, for the store page and the creators (docs/business/media/raw/)
  render.gd  render.tscn  the render harness: pieces through the real bloom, keyed to transparent PNGs at any scale (see Tests)
  renders/                one render list per file (docs/business/media/render/)
  layouts/                layouts the bot can be told to play (layout=), as JSON
  export.gd               the release check, added to the exported Linux build as an autoload
  out/                    what tests write; ignored by git and by Godot
build/        what `tests/run.sh export` writes; ignored by git and by Godot
```

The theme is built in code (`UiTheme.build()` in `src/ui/theme.gd`), because a theme saved with colours in it would be a second place that defines them. `build()` always returns the same `Theme`, and `Main` puts it on `Screen`. A theme only passes down through `Control` nodes, so text under a `Node2D` (the effects' pop-ups) takes its font from `UiTheme.numbers()` and its size from `UiTheme.number_size(px)`. The top of `theme.gd` lists the type variations and shared widgets by name. A screen picks a look with `theme_type_variation` and never restyles a control. The two pixel fonts only come in the sizes where every stem is the same width (see [art.md](art.md#type)), so lay out against the sizes `theme.gd` gives, not the ones a mockup shows.

A level scene's root is a `TileMapLayer` with `levels/level.gd` (`title`, `rows`, `target`, `keys`, the keys its first clear pays, read alone by `Levels.keys(n)`, and for a moving level `moves`, a list of `LevelMove` groups in `src/sim/level_move.gd`, and `repeat`) and the tile set `levels/bricks.tres`. A tile is one brick cell and its custom data `hp` is the brick's HP. The tile picture is white with the HP as a digit, and `level.gd` tints it with `Palette.hp` in the editor, so no colour is stored in `levels/`.

Godot's generated `.import` and `.uid` files are committed. `.godot/` is not.

## Tests

Everything runs through `tests/run.sh`, which moves `user://` inside the checkout (`tests/out/user`), so worktrees running at the same time share nothing. Tests and shots are scenes, not `godot -s` scripts, because a `-s` script cannot see the autoloads.

| Command | What it does |
|---|---|
| `tests/run.sh import` | Imports assets. Needed once in a new checkout and after adding files |
| `tests/run.sh test [case…]` | The headless self-check: plain checks with no test framework. It runs every file in `tests/cases/`, prints `ok` or `FAIL` lines and exits 1 on a failure. A Godot error while a case runs fails the case |
| `tests/run.sh boot` | Runs the main scene headless for 5 seconds and fails on any error |
| `tests/run.sh shots [list…]` | Boots the real `Main` under `xvfb-run` and saves PNGs to `tests/out/shots/<list>/`, bloom and CRT included. Each file in `tests/shots/` is a list of shots; a shot can start from a fresh, mid-game or maxed save and can capture a strip of frames. A shot's setup can also measure the picture and log an error, which fails the run: the `white_<n>` shots of the `contracts` list check that no brick on any level comes near the ball's white, at rest and at the top of the bloom |
| `tests/run.sh bot [mode] [key=value…]` | `tests/balance.tscn`: a bot plays the rules headless with a paddle that stands in for a person (it sees the ball late and aims with an error; better players aim at the cells a level marks), as a clumsy, average or good player. A drop from a Power Brick is one more thing arriving: the bot chases whichever ball or drop comes to the paddle's side first. It holds a charge on the paddle as insurance until no other ball is in play (`charges=hold`, the default) or fires it at once (`charges=launch`), and spends what it still holds in the round's last 3 s (`SPEND`); `ability=zap|blast|first` picks what every charge fires with (`first`, the default, is what the round selects: the first unlocked, Zap before Blast). Each batch line counts drops made and caught, charges fired and balls lost. With no arguments it reports every level on a fresh save and with every upgrade owned, then one campaign from a fresh save that buys the cheapest node the web offers (a key node costs no coins, so it goes first while the keys cover it; `key=zap|blast`, Zap by default, picks which when more than one is on offer) and ends by saying how many of the web's nodes it bought and which key node it took first. The campaign also probes each level it has reached, before every round, with its good and clumsy players, and prints where each level's three stages end against the goals in [design.md](design.md#progression). One campaign is noise: its level 3 clear moves by about 6 rounds from one seed offset to the next. `campaign bases=N` plays N campaigns one after another, at `base`, `base` + 100, + 200 ..., with no stage probes, and prints each one's first clears and the progression table: for each level's first round and first clear, the campaign's round, the rounds played on the level, the coins earned and the nodes owned, each as min, quartiles, max and mean, with the goal from the stages (the average player's clear inside stage 2, summed over the levels for the round) and a ! where the median misses it (each campaign takes about 3.5 minutes, so 20 take about an hour; `merge files=a.json,b.json` joins runs played at the same time in separate checkouts with their own `base`). `phases` plays each phase of a level as the phase table has it (`src/debug/phases.gd`, the one source the Admin presets read too; `key=valve,blast` swaps in the other key options; `phase=1`, 2 or 3 plays one stage alone) and prints, per phase and skill, the nodes owned, the coins a round pays, the clear rate and the rounds a clear takes at that rate. `batch`, `campaign`, `check` (the bot's own self-check: lost balls by skill on a test board, and caught drops by skill on a drop board, `level=-1`) and `trace` run one part; the keys are listed at the top of `tests/balance.gd`. The bot places items by search (`layout=auto`), which starts again whenever a number changes; `layout=res://tests/layouts/found.json` plays the same layouts every time, so two sets of numbers can be compared. Results also go to `tests/out/bot/` as JSON. It is the tool for the difficulty risk in [design.md](design.md#risks) |
| `tests/run.sh export [linux\|windows\|web\|all]` | Release builds from `export_presets.cfg` into `build/<platform>/` (all by default), with the official export templates the dev shell names, and beside each the licence texts a distributed build must carry: the engine's, written by `licences/godot.gd`, and each font's `OFL.txt`. Scripts are exported as compressed binary tokens (no comments), text resources become binary (behind `.remap` files, which `ResourceLoader.list_directory` sees through, so `Kinds` and `Progress` still find every file) and `tests/`, `docs/`, `src/debug/` and `licences/` are left out. It then runs the Linux build headless for 5 seconds and fails on any error: a release build ignores `-s`, so an `override.cfg` beside a copy of it adds `tests/export.gd` as an autoload, which checks that every kind and upgrade loads and that neither `src/debug/` nor a debug build (the Admin panel) got in. On NixOS the copy is pointed at the shell's glibc with patchelf. This check runs only on `export linux` or `export all`. The Web build, `build/web/index.html`, is for itch.io. It is single-threaded with no GDExtension, so the host needs no cross-origin isolation (SharedArrayBuffer), and it always runs the Compatibility renderer (see [Rendering](#rendering)). Nothing checks it automatically. To check it, serve `build/web/` (`nix shell nixpkgs#python3 -c python3 -m http.server`) and open it in a browser. The build saves to the browser's IndexedDB. Its AudioContext starts suspended and resumes on the first click |

A lane adds its own `tests/cases/<lane>.gd` and `tests/shots/<lane>.gd` and never edits another's. All the cases run in one process, so the runner gives each a fresh save, the default settings and only the kinds that have files (`Kinds.reset()`), whatever the case before it did. The cases cover the physics rules (constant speed, minimum angles, no tunnelling), the brick and hit counts of each level against [levels.md](design/levels.md), upgrade costs, the coin formula, a save round trip, the layer rules, the onboarding hints (see [Hints](#hints)), and each screen through the real `Main` with pushed input events.

`tests/cases/loop.gd` walks the whole game in one go, with the CRT on and through input events alone (only the coins for its two purchases are handed to it): the menu, the hub on a fresh save, a round with nothing placed, the Summary, two purchases, a round with a Splitter placed, Retry, the way back out, and the CRT toggle in Settings. After each step it checks the screen and the save file, and after Retry that the round just played has been freed. It belongs to no lane; it is the check that the lanes still fit together.

Four more cases and five shot lists belong to no lane. They overlap the lane cases on purpose and are kept apart from them:

- `tests/cases/fuzz_logic.gd` and `tests/cases/fuzz_physics.gd` play random rounds against the rules, with the docs as the oracle: the first checks what counts (hits, blasts, Zaps, the tally, coins), the second the ball and the sweep at every step. Both use fixed seeds, so a run always gives the same result. For a longer hunt, `FUZZ_N=500 FUZZ_SEED=7 tests/run.sh test fuzz_logic` and `FUZZ_ROUNDS=<n> FUZZ_FROM=<seed> tests/run.sh test fuzz_physics`.
- `tests/cases/play_level.gd` and `tests/cases/play_hub_menu.gd` are a first player's pass, with real input events, over the level screen on all three levels and over the hub, the menu, Settings and the joins between the screens. They hold the regressions for what the play tests found (a double click that crosses a change of screen, the panels' sizes, each node's text against [upgrades.md](design/upgrades.md)). `tests/shots/play_level.gd` and `tests/shots/play_hub_menu.gd` are their pictures.
- `tests/shots/items.gd` shows the later placeables and ball upgrades on levels 1 and 3: Setup with every item placed and each ghost, the Cannon and a charged shot, the Valve bounced and passed, the Black Hole's pull, hold and Wormhole exits, Catch, a pierce and a played round. `tests/shots/upgrade_icon.gd` shows every upgrade's icon.
- `tests/shots/store.gd` takes the store page's pictures ([demo-release.md](demo-release.md), item 17) from real play by the bot's good player at the mouse: a cash-out mid-flight, a busy level 3, Setup with items placed, the web at phase 3.3 and level 1 early, mostly as strips to pick a frame from. The picks go in `tests/out/shots/store/`.
- `tests/run.sh clip <name> [knob=value...]` records `tests/clips/<name>.gd` with Godot's movie maker (`tests/clips.gd`, whose top gives the contract): the real `Main` in a 1920 × 1080 window on the virtual display (or the clip's `size`), 60 fps fixed, bloom and CRT on, its own save and settings in `tests/out/clips/`. The clip's one function, `record(main)`, sets the save, leaves the menu before its first await (the menu shows the title, which is not final) and plays, usually with `tests/shots/store.gd` `play()`, the bot's good player at the mouse. `ffmpeg` (in the dev shell) encodes the AVI to `$MEDIA/<name>.mp4` (default `docs/business/media/raw/`, git-ignored): H.264 CRF 16, limited-range BT.709, AAC through a limiter that keeps the true peak under -1 dB, printed at the end. `size` reaches the movie maker through an `override.cfg` written for the run, since it takes its size from the project settings as Godot starts. `tests/clips/cash_out_l3.gd` plays level 3 with everything owned to its clear and the Summary (about 15 s).
- `tests/run.sh render [list...]` runs `tests/render.gd` (its top gives the contract): the real `Main` offscreen in a SubViewport sized 1280 × 720 times each scale (1, 2 and 4 by default), so `Main._fit` sets View and the glow levels as for a window that big, CRT off, View clear so the backdrop is black. A second SubViewport keys the picture: alpha is the brightest channel and the colour is divided by it, exact over black and close over the base colour. Each picture is cropped to what was drawn and saved to `docs/business/media/render/<list>/<name>@<scale>x.png` (committed). Each list in `tests/renders/` returns pieces, each a function building a fresh node for the Screen. Under Hyprland the window goes to the hidden special workspace `render` and the real GPU; elsewhere to xvfb.

A case that connects a lambda to a round's own signal must not read that round inside the lambda, or must disconnect it when done: the round then holds itself and is never freed, and Godot reports thousands of leaked objects when the run exits.

`tests/cases/contracts.gd` also holds the checks that cross lanes, for the ids typed by hand in more than one place: every kind's cue is a cue `Sfx` has a file for, every kind's colour is a `Palette` meaning, every upgrade's stat is a `Balance` property or the count of a kind that exists, every kind has an upgrade that counts it, and each Admin preset is a list of web nodes bought in order (each on offer once the ones before it are owned) that leaves the keys at 0 or more, and the key rule holds on the real levels and upgrades (each key option belongs to the first level the keys paid before it cover it, and for every k the keys levels 1 to k-1 pay cover the cheapest option of each of levels 2 to k, a level with none counting 0); it also checks that the Admin's count for an upgrade owns that upgrade's first nodes. It then plays every level to its end twice, on a fresh save and with every upgrade owned and one of each placeable placed through `Layout.fits`, saved through `Progress` and read back from the file, with `Sfx` wired to the round. A new kind, upgrade or level is covered without touching the case. The shots are for the check in [art.md](art.md#checking-an-asset).

## Left out on purpose

- An entity-component system
- A state machine library
- One node per brick
- A global event bus
- A general modifier system. The stat lookup is enough until an upgrade needs something it can't express.

## Build order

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
