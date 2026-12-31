# Levels

## Rules

- The arena is horizontal, with the **paddle on the left edge** moving up and down. The back wall is on the right. Ball and paddle behaviour is in [physics.md](physics.md).
- The layout is a grid of cells. Each cell is twice as tall as it is wide.
- Each painted brick is **1 column wide × 2 rows tall** (4 grid squares, a brick cell); in play the round cuts the painted bricks into bricks of 1 to 4 squares (see "Building a level").
- A **square** is a block of 4 columns × 2 rows, which is 4 bricks side by side. Because cells are twice as tall as wide, a square really is square on screen.
- Bricks have **HP**, the damage needed to break them, which grows deeper into the field and with each level ([bricks.md](bricks.md#brick-hp)). HP shows only as a hole in the brick, sized by the share of its HP lost; a brick's colour is its kind, not its HP ([art.md](../art.md#level-screen)). The patterns paint only 1 HP bricks, which the round multiplies by its column's HP.
- Every painted brick is plain: nothing places special bricks. The other kinds, Vaults included, come by chance into the pattern's squares as they are filled ([bricks.md](bricks.md#brick-shapes)).
- **Painted in Godot:** each pattern is its own scene, `levels/<name>.tscn` (such as `columns.tscn`), and you paint its bricks in the editor; each level, `levels/level_<n>.tscn`, is a place that names the pattern it plays (see "The boss"). The scene's root is a TileMapLayer with a `title` and a `rows` field. One tile is one brick, and the tile set has a tile for each HP, with the number on it; a painted HP multiplies the column's HP. The grid's edge is outlined, because the columns follow from the rows. To add a pattern, duplicate a scene under a new name; to add a level, add the next place. The painted bricks are the level's phase 1 pattern; the round builds the rest from it (see "Building a level").
- **Aim marks:** a level can mark cells a skilled player aims the ball at, such as a gap that lets the ball behind a wall. Paint them with the tile set's fifth tile, the hollow one with a cross (`hp` 0, shown cyan in the editor), on empty cells. They are not bricks, and the game never shows them: only the balance bot reads them (`LevelData.aims`), and its player aims at them instead of the middle of the bricks (`FOCUS` in `tests/balance.gd`). No level marks any yet.
- **Winning:** killing the boss clears the level and unlocks the next one. Each level scene sets `keys`, what its first clear pays ([upgrades.md](upgrades.md#rules), "Keys"). A board with no boss (the bot's and the tests' own) clears when every level brick is broken. Phases and end conditions are in [overview.md](overview.md#level-phases).
- **Look:** a level scene also picks its `tint` ([palette.md](../palette.md#level-tints)) and its backdrop's `motif`, which steps with its bricks at half their distance ([art.md](../art.md#level-screen), "Backdrop"). Columns is violet with columns, March sea with pairs, Checkerboard rust with checker, and levels 4 to 10 play the owner's picks from 362 (378): Scatter moss with halftone, Stairs olive with stripes, Jostle drab with braces, Teeth teal with battlements, Invaders indigo with tracks, Locks sea green with hazard and Blocks umber with frames.

## Building a level

The whole level is built when the round starts, so every brick is known up front:

- **Phase 1** is the painted pattern, repeated: `repeat` (in columns) copies the level bricks in the painted pattern's last `repeat` columns every `repeat` columns further right, up to the end distance `length` (in painted columns). Copies are made as the field moves up, so new bricks keep coming into view at the back wall; on a level whose boss lays it (every level since 414: 415 to 424), the boss makes them, a copy at a time out of its face (see "The boss"). Each time bricks are made (the painted ones as the round opens, each copy just before it comes into view at the back wall or as the boss lays it), their squares are filled again in three passes: first the odd kinds each painted brick rolls (explosive, splitter, shove, booster and Vault), then normal bricks of 4, 3 and 2 squares, mostly 3, upright, flat or 2 × 2, and last 1 × 1 bricks in the squares left ([bricks.md](bricks.md#brick-shapes)). So the painted pattern keeps its outline, but no two rounds cut it alike.
- **The moat:** the copies stop 4 columns (`Board.MOAT`) short of `length`, across the whole height, so nothing stands above, below or behind the boss.
- **Long Field** stretches the field: each copy adds 10% of `length` to it, rounded, as a round is built, after Arena Size, so the pattern runs that much longer before the moat and the boss comes that much later, with more bricks to pay a round.
- **Phase 2** is the boss: one brick at column `length` (on a level whose boss lays it, further in, where its laying starts it: "The boss") that spans every brick row, top wall to bottom wall, and is as wide as it is tall: `rows` × 2 columns (`Board.boss_size()`). That is 24 × 6 brick cells (384 units square) on level 1, 32 × 8 (512) on level 2 and 40 × 10 (640) on level 3. Nothing gets past it above or below, and the field ends at its back: the back wall rides on it once that is nearer than the grid's edge.
- **HP:** each scene sets the HP at its pattern's front column and at its last; every brick, the copies included, takes its column's HP times its painted HP ([bricks.md](bricks.md#brick-hp); the values are in the table under "The boss").

## The advance

- **There is no timer.** The field, the boss included, comes on toward the paddle in waves, each level its own way, all at 1 column a second on average (see "Designing a level"). A cycle begins every `every` s, and each wave steps `by` columns at its own time in it:
  - **Columns**, by lane: a lane is a wall and the 9-column gap behind it (12 columns from the pattern's front). The lanes step front to back, 0.05 s apart, 2 columns each, every 2 s.
  - **March**, by band, a ladder (416): a band is a brick row and the empty row under it. The bands of brick rows 0 and 4 step a whole repeat, 6 columns, and those of rows 2 and 6 half a cycle later (which goes first is its boss's laying's), every 6 s, so each set's groups pass the other's. It was a zipper (2 columns, rows 2 and 6 0.15 s after 0 and 4, every 2 s).
  - **Checkerboard**, by column of squares (8 columns wide from the pattern's front), in pairs from the front: in each pair the rear column steps a square's width into the front column's holes, which makes a solid band, and the front column follows half a cycle later. The pairs ripple from the back to the front, 0.1 s apart. 8 columns each, every 8 s.
- **A body's wave comes from where it is**, never from a group of its own: each cycle sorts every body by where it stands in the pattern once it has made the steps it owes, so the bricks the boss laid, Vaults, cut pieces and the boss move with the wave their place puts them in. A body across two waves moves with the later, so whatever is in front of it has gone. Two upgrades change the advance. Boss Slow: a ball's hit on the boss holds the field's current cycle 0.1 s longer a copy, at most once a cycle, so the waves still to step that cycle step that much later. And a broken shove brick pushes the whole field back a column ([bricks.md](bricks.md#shove-bricks)), at the end of the step it lands in, sliding back as a step slides and pushing a ball in its way ahead of it. The field stands still while a ball waits on the paddle for its launch.
- In the scene this is `advance`: one `LevelMove` with `waves` (lanes, bands, pairs or rows; one wave of the whole field for the bot's and the tests' boards), `by`, `size` (a lane's or square's width in columns, a band's height in squares), `apart`, `first` and `every`.
- **A blocked body waits alone.** It moves as far as it can and owes the rest, going on the moment it is clear, while the rest of its wave goes on. A body in a Checkerboard hole it cannot interlock with waits for the column in front, half a cycle, then catches up. A body never waits for a ball in its way (305; it waited up to 2 s before): its slide pushes the ball ahead of it, so a round with many balls still ends. Locks' and Teeth's moves to their places still wait for a ball, 2 s at most (`Round.ADVANCE_WAIT`). No arrangement of bodies stops the field for good.
- **Nothing jumps: every move slides** (305; `Round`, SLIDES). A body takes its new squares at once, so what blocks what is by squares, and slides onto them from where it stood, steadily (at one speed, no easing), over the level's slide time: half the cycle (`LevelMove.glide` 0.5), a quarter on March and Teeth and for a Locks door (`Round.DOOR_BEAT`), an Invaders squadron's tick on Invaders, and the whole cycle on Scatter and Jostle (`glide` 1), whose fields so creep on and never stop. A move made while a body slides starts from where it stands. The slide is in the rules, not only the picture: a ball meets a body where it has slid to, it crosses the loss line from there and it is drawn there; a ball a slide moves onto is pushed out ahead of it, or behind it at a wall. The slide moves on at whole 60ths of a second of the round's clock (`Brick.TICK`), so a round plays the same at any step rate. A proc's reach (a blast, an arc, a shard, the Black hole, a cannon's shot) still finds bodies by their squares, at most a slide off.
- Each wave's step is shown in three beats ([art.md](../art.md#effects), "Moving level"): its bodies' paddle-side faces glow for 0.4 s before it, held while they wait, they slide, and they land as the slide ends with a small shake, squares and a low thunk. A field that creeps neither glows nor lands.
- **The loss line** is about 4 brick widths right of the paddle's face: on the first column boundary at least 64 units from it, and one column into the grid at least (Arena Size; see "Arena size"), so the advance brings a brick right onto it. A brick whose paddle-side face stands on the line has touched it, and the round goes on; the step that would carry one past it crosses the line. A level brick that crosses breaks, pays nothing, counts as no break and sets nothing off, and the field goes on; each brick that crosses takes its share of the paddle's length ([physics.md](physics.md#paddle)). They break in danger-red squares, a danger-red ring marks the paddle, and ball lost plays. The boss crossing loses the round. The line is danger red, 2 px wide, and fades in as the nearest level brick comes within 64 units of it.
- **The back wall** stays at the grid's edge until the boss's back face is nearer, then rides on it, Shoves included. The top and bottom walls end at it, and the screen's tint shows behind it.

## The boss

- It joins the field like any brick and advances with it. It can be hit as soon as a ball reaches it: nothing has to be cleared first.
- Every kind of damage hurts it as it hurts a brick (a ball's hits, crits and every proc), once per hit: an explosion over several of its cells hurts it once. A ball's hit on it can set off Chain Lightning, spend a Frag charge and set it burning, as on a brick; it is never explosive.
- It is drawn as one deep violet square; its HP shows only as its hole.
- Each scene sets `boss_hp`, the level's damage check and the main number to balance. The boss pays no coins, for its HP or its kill: its first kill pays only the level's key (see [overview.md](overview.md#coins)). It is set by arithmetic, not measured: the boss is each level's late check, so once the field can be held it decides phase 2 against phase 3 ([design.md](../design.md#progression)).
- **It builds its level** (414; one ticket a level, 415 to 424, checked together by 430). Every pattern names a laying rule (`LevelMove.lays`, one script a pattern in `src/sim/laying/`): less is laid up front and the boss lays the rest as it comes on, by the pattern's own rule, as each level's round-3 mockup on the boss-builds page shows (368); those bricks are the level's own, with their column's HP, their odd kinds rolled and paying when broken, and the boss makes no others. It comes on at half the field's speed on average, keeping the moat in front of it, and lays nothing more once its front reaches the arena's middle (half its columns): from there it moves with the field as before. It starts where its rule brings it to the middle at the time it got there before 414 (on Checkerboard and Invaders that time with the throws taken out: 417, 431), on an untouched field, at every Brick Density, Arena Size and Long Field (the times are `tests/middle.json`, held by `tests/cases/middle.gd`); on March it also sets when the field's first step comes and which bands take it. On a board whose pattern names none (the tests' boards with laying turned off), it stands at column `length` from the start, as before 414.
- **A brick on its way is a ghost** (`Brick.ghost`): it slides out of the boss's face over the level's slide time (on Columns front column first, `apart` s apart; on March as its band steps; on Teeth it grows out of a wall instead, "Level 7: teeth", and on Scatter it is printed in its place, "Level 4: scatter"), drawn hollow ([art.md](../art.md#effects), "Boss lays"). A ball passes through it, it takes no damage from anything, procs included, and no slide, sweep or chain finds it; in its place, as its slide ends, it is solid, a level brick like any.
- **It throws nothing** (414): the throws, timed or on a hit, are gone on every level, with their effect.


Every level is a place (298, 300): its scene names a pattern scene (`pattern`, `levels/<name>.tscn`) and gives the place's numbers, so a pattern moves to another place with nothing to retune (`Levels.read`). The levels play the ten patterns in the owner's order by how interesting they are, least interesting first (316, then 379 swapping Blocks and Jostle): 1 Columns, 2 March, 3 Checkerboard, 4 Scatter, 5 Stairs, 6 Jostle, 7 Teeth, 8 Invaders, 9 Locks and 10 Blocks, so the demo, the first 3 levels, plays the three it was built on. It replaced 300's order by upgrade factor (299, lowest first: Invaders, March, Stairs, Locks, Teeth, Jostle, Checkerboard, Scatter, Columns, Blocks); the factors now run 1.11, 0.74, 1.10, 1.07, 0.95, 1.02, 1.09, 0.73, 0.91 and 1.27 on levels 1 to 10 (314's run 2, by pattern), so a level's factor no longer rises with it.

Levels 1 to 3 come on at 1 column a second (`pace` 1). The pattern ends, the moat and the boss are the place's; the front column is the pattern's, as painted.

| What | Level 1 Columns | Level 2 March | Level 3 Checkerboard |
|---|---|---|---|
| Cycle: waves, step | 2 s: lanes front to back, 2 columns | 6 s: bands by turns, 6 columns (a ladder) | 8 s: pairs back to front, 8 columns |
| Front starts at column | 29 | 22 | 20 |
| Pattern ends; moat; boss (columns) | 91; 92–95; 96–119 | 93; 94–97; 98–129 | 99; 100–103; 104–143 |
| Boss in view, at the line (untouched field) | ~28 s (laying; it starts at column 60), ~93 s | ~8 s (laying; it starts at column 62), ~91 s | from the start (laying; it starts at column 72), ~101 s |
| Back wall on its back (untouched field) | ~75 s | ~71 s | ~69 s |
| Boss HP (`boss_hp`) | 900 | 25,000 | 450,000 |
| Brick HP, front to back | 2 to 25 | 45 to 100 | 120 to 360 |

Levels 4 to 10 play the place's numbers 295 set for Columns there. The pattern is built at its own rows and tiled down to the place's (`Board.grow`, as Arena Size), its front column as painted; the place gives its rows, its HP (296, then 301: the table below), its back 3 × its front, its `length`, and its pace, the columns a second (`pace`) to which the pattern's `every` and `apart` are scaled with its `by` kept, so the bricks arriving a second grow ×1.3 a level and the boss reaches the line at about 85 + 5 × level seconds (see "Designing a level"). A pattern's rhythm quickens with its place: Teeth's 4-column bite comes every 4 s at its own 1 column a second and every 2.52 s at level 7, Blocks' shove every 0.77 s at level 10.

| What | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|
| Pattern | Scatter | Stairs | Jostle | Teeth | Invaders | Locks | Blocks |
| Columns a second (`pace`) | 1.08 | 1.21 | 1.37 | 1.59 | 1.86 | 2.19 | 2.61 |
| Cycle (`every`) | 0.92 s | 0.83 s | 0.73 s | 2.52 s | 2.15 s | 0.91 s | 0.77 s |
| Pattern ends; moat; boss (columns) | 115; 116–119; 120–167 | 133; 134–137; 138–193 | 157; 158–161; 162–225 | 188; 189–192; 193–264 | 229; 230–233; 234–313 | 281; 282–285; 286–373 | 349; 350–353; 354–449 |
| Boss in view, at the line (untouched field) | from the start (laying; it starts at column 83), ~105 s | 0 s (laying; it starts at column 96, 94 at 42%), ~110 s | ~8–19 s (laying; it starts at column 122–128), ~115 s | ~1 to ~36 s (laying; it starts at the back wall), ~120 s | ~12–32 s (laying; it starts at column 167–182), ~126 s | ~10–15 s (laying; it starts at column 174–180), ~131 s | ~30 s (laying; it starts at column 222), ~135 s |
| Boss HP (`boss_hp`) | 12M | 5B | 4.98B | 120B | 960B | 8.6T | 52T |
| Brick HP, front to back | 1,440 to 4,320 | 34,560 to 103,680 | 138,240 to 414,720 | 1.66M to 4.98M | 19.9M to 59.7M | 119M to 358M | 717M to 2.15B |

## Arena size

Levels come in different sizes. The arena keeps the same shape and the same place on screen (the grid is 1140 × 608 px at (110, 94)), and the view zooms to fit the level.

- **A level sets its row count.** The count is a multiple of 4.
- **Columns = rows × 3.75.** That keeps the grid's shape constant, and with rows a multiple of 4 it always comes out to a whole number of columns.
- **The base size is 16 rows**, which gives 60 × 16. At that size a full column holds 8 bricks.
- **Zoom = 1.1875 × 16 ÷ rows** screen pixels per unit (`Board.SCALE` is the 1.1875), so a 16-row level has whole-pixel 19 × 38 cells. Everything inside the arena zooms together: bricks, ball, paddle, items and effects. The HUD and the rest of the UI don't zoom. The pixel rules are in [art.md](../art.md#arena-zoom).
- **The smallest level is 12 rows.** The paddle lane keeps its width on screen (58 units at 16 rows) while everything in it keeps its size in units. Since 291 the paddle stands 98 units in from the open side (`paddle_inset`), past the lane and over the grid's first columns on a small level, to leave room behind the Shield for the cannons ([physics.md](physics.md#the-cannon)); no brick stands there, as the loss line is 64 units further in still. Paid for with 5 columns, not a smaller zoom: the arena keeps its place and size on screen and every level loses the 5 columns in front of the line, so the boss reaches the line 5 steps sooner.
- **Bigger levels are harder to defend.** The paddle and ball keep their size in cells, so on a bigger level the paddle covers less of the open side and the ball takes longer to cross the board. Paddle size and ball speed upgrades are the answer to that.
- **Arena Size makes every level bigger.** Each copy (3 at most; [upgrades.md](upgrades.md#the-list)) adds 4 rows to every level as a round is built (`Board.grow`), so 15 columns too, and the view zooms to fit as for a bigger level. The painted pattern tiles down into the new rows by its own period, the fewest brick rows it repeats by (4 on March and Checkerboard, whose 10 rows are not a multiple of it), so it goes on whole and a column holds 2 more bricks a copy at 25% fill; the columns as painted keep their place, so first contact comes 1 to 3 beats sooner as the lane, fixed on screen, grows in units; `length` grows by the columns added, so the boss still comes in as far past the back wall and the round runs that many beats longer. The boss spans every row and grows with them, with the same HP. Owned copies always apply: undoing one is the way back to a smaller arena. The level dialog's pictures and the Summary show the level at its own size, the pictures laid out at its own density.
- **Brick Density packs every level tighter.** Each copy (4 at most; [upgrades.md](upgrades.md#the-list)) raises the level's density, the share of its pattern that is bricks, as a round is built (`Board.densify`), after Arena Size, so more bricks come on in a round, longer combos and procs that find more to hit. Every pattern has the same goals (220), but Blocks, which keeps 207-4's (306; its section): 25, 33, 42, 50 and 67% at ranks 0 to 4, the four goals with 42% between 33 and 50 so each of the four copies adds something; each pattern lays out as near each as its idea allows, its own way, and the table below gives what it lays. Each level's scene gives its density at each rank (`fills`, in percent, the first as painted) and, on a pattern of layouts (Columns, March, Checkerboard), the layouts it packs to (`density`, a repeat, band, shift and advance `size` each, the first as painted); a round packs to the layout whose fill is nearest its density, a layout's fill being the painted fill times the painted repeat × band over its own. The pattern is bands of rows from the top, each band's bricks set every `repeat` columns from the pattern's front and every other band shifted back; a layout lays each band out again on its own numbers and adds bands down while they fit, and the advance's `size` takes the layout's so the waves follow the new spacing. The other patterns are generators that lay out at the density asked (each below). The length stays, so the boss comes in as far away; the moat, the boss's laying (the pattern as packed) and Arena Size work as ever.
- **The generator.** Every level is built from three numbers (`Levels.read`; the bot's `rows=`, `density=` and `speed=`), each the level's own unless set: its **rows**, which tile the painted pattern down (or cut it) as Arena Size does; its **density** in percent, which scales its `fills`, so Brick Density's ranks step up from it; and its **speed**, the seconds a brick takes on average from coming into view at the back wall to the loss line, which scales the advance's `every` and `apart` (`Board.pace`; `by` stays, so the waves keep their shape). Speed is set at the level's rows, before Arena Size, so Arena Size keeps the columns a second and its rounds run longer, as ever. The patterns' own speeds are 36 s (Columns, 12 rows), 52 s (March, 16 rows) and 68 s (the rest, 20 rows; Invaders 89 s at 24 rows), all 1 column a second (5 s each less since 291 moved the loss line in for the cannons). Levels 1 to 3 cross in 36, 52 and 68 s and levels 4 to 10 in 78, 83, 85, 83, 80, 75 and 68 s (295), whatever pattern they play (298). The painted scene is the pattern the three work on.
- **The ceiling is 64 rows** (`Board.MAX_ROWS`, a hard cap; 240 × 64, zoom 0.30: a brick draws 4.2 × 18.4 px and the ball 3.6 px). Level 10 is 48 rows, 64 with Arena Size maxed. The demo's largest is level 3 with Arena Size maxed (120 × 32, zoom 0.59): a brick draws 8.3 × 36.8 px and the ball 7.1 px. From 48 rows the lane would put the loss line on or left of the grid's edge, so it sits one column into the grid at least (`Round.loss_line`), and from 20 rows the combo's fire grows its cells with the field so a step costs no more (`ComboFire.MOST_HEIGHT`).

| Level | Name | Rows | Grid | Zoom |
|---|---|---|---|---|
| 1 | Columns | 12 | 45 × 12 | 1.58 |
| 2 | March | 16 | 60 × 16 | 1.19 |
| 3 | Checkerboard | 20 | 75 × 20 | 0.95 |
| 4 to 10 | Scatter, Stairs, Jostle, Teeth, Invaders, Locks, Blocks | 24 to 48, +4 a level | 90 × 24 to 180 × 48 | 0.79 to 0.40 |

```
 paddle   loss line           brick grid (rows × 3.75 columns wide)               back wall
   │          :  ┌──────────────────────────────────────────────────────────┐   │
   ▼          :  │                                                          │   ▼
  ║           :  │                                                          │
  ║ o         :  │                                                          │
                 └──────────────────────────────────────────────────────────┘
```

**Each pattern's fill at each density goal** (220): the share of the pattern that is bricks as a round lays it out, counted over its whole periods from its front column, at its own rows and, after the slash where it differs, at 64 rows. A shortfall is the pattern's limit; its section says why.

| Pattern | 25% (rank 0) | 33% (rank 1) | 42% (rank 2) | 50% (rank 3) | 67% (rank 4) | Limit |
|---|---|---|---|---|---|---|
| Columns | 25 | 33.3 | 42.9 | 50 | 60 | walls 3 wide: 60 or 75%, 60 nearer |
| March | 25 | 29.6 / 29.9 | 37.1 / 39.2 | 46.5 / 49.1 | 46.5 / 49.1 | 50% at most: groups 1 column apart |
| Checkerboard | 25 | 33.3 | 50 | 50 | 50 | 50% at most: one checkerboard |
| Stairs | 33.3 | 33.3 | 42.9 | 50 | 66.7 | 33% at least: bands no narrower than the slope |
| Scatter | 25.1 / 25 | 33.7 / 33.3 | 41.8 / 41.7 | 50.1 / 49.9 | 66.5 / 66.6 | none |
| Locks | 25 | 33.3 | 42.4 / 40.8 | 51.4 / 49.6 | 65 / 67.2 | 311's Airlock (315): rooms between the doors shrink first, as a shut door needs blocks of 25% at least, then the blocks thicken in whole squares |
| Teeth | 24.6 / 25.1 | 34.5 / 32.6 | 41.7 | 50 | 66.7 | teeth in whole columns |
| Blocks | 46.3 / 62.6 | 53.7 / 68.5 | 61.1 / 72.6 | 65.3 / 78.8 | 67.4 / 81.5 | 207-4's ranks (306): 47.1, 53.1, 60, 64.3 and 66.7% at 24 rows, the spacing kept as the rows stretch the blocks |
| Invaders | 25 | 33.3 / 33.9 | 38.9 / 41.1 | 50 / 47.9 | 50 / 56.2 | about 50% at most at 24 rows: aliens and squadrons keep their gaps and sweep room |
| Jostle | 26.1 / 24.6 | 33.1 / 33.4 | 38.4 / 41.5 | 47.5 / 49.3 | 67.9 / 66.6 | crates in whole strips |

## Designing a level

Guidelines for a level's size, density, advance and HP, so the pay grows steadily from level to level. All of them are guidance, not hard rules: a level may miss one for a reason, and the bot's report shows where it does ([design.md](../design.md#progression)). The numbers are for an untouched field, nothing broken and nothing shoved.

- **Round length:** the boss reaches the loss line at about 85 + 5 × level seconds: level 1 90 s, level 2 95 s, level 3 100 s, and so on. (Since 291 moved the loss line 5 columns in, every level falls 5 s short of it until 296 retunes the pacing.)
- **Steady pay:** pay a round and total pay each grow by about the same factor every level, with no drop from one level to the next.
- **The arithmetic:** round length = the boss's distance to the line ÷ the advance's columns a second; pay a round ≈ bricks broken × (size + the level) (× the combo), a brick paying its 1 to 4 squares plus the level, so a painted brick pays about 4 + 1.4 × the level once cut (into 1.4 bricks of 2.8 squares on average, measured on the three levels) ([overview.md](overview.md#coins)).
- **Rows** (arena size): about 12, 16, 20, then +2 a level, levelling out near 28, which leaves headroom for Arena Size's +4 a copy.
- **Bricks a column** (rows ÷ 2 × the pattern's fill): grow about ×1.2 to ×1.3 a level; the fill stays under about 50 to 60%.
- **The advance:** set its columns a second (`by` ÷ `every`) so bricks arriving a second (bricks a column × columns a second) grow about ×1.3 a level; then the boss's distance (`length`, less the line's column) = round length × columns a second.
- **Brick HP** sets how tough a level is, not what it pays. Each level's front HP picks up at or a little above the last level's back HP.

| Level | Rows | Fill | Bricks a column | Columns a second | Bricks a second | Boss at the line |
|---|---|---|---|---|---|---|
| 1 Columns | 12 | 25% | 1.5 | 1 | 1.5 | ~93 s |
| 2 March | 16 | 25% | 2 | 1 | 2 | ~91 s |
| 3 Checkerboard | 20 | 25% | 2.5 | 1 | 2.5 | ~101 s |
| 4 to 10 (316's order, 379's swap) | 24 to 48 | 25% (Stairs 33%, Blocks 47%) | 3 to 6 | 1.08 to 2.61 | 3.25 to 15.7 (×1.3 a level) | ~105 to ~135 s |

The brick HP is 2 to 25, 45 to 100 and 120 to 360 on levels 1 to 3 (164, 165, 296, then 301), and from level 4 each front ×2 to ×33 the last level's, its back 3 × its front, set by 301 on 300's order (the table above) and kept by the place when 316 and 379 moved the patterns: 301 sized each step to the pattern then there, as Teeth (then 5) and Checkerboard (then 7) opened to a cascade that Jostle (then 6) and Scatter (then 8) held off, and the steps are not yet retuned for 316's and 379's patterns; HP grows faster than ×3 a level as the web's multipliers stack faster than ×3 a level: since 148 a brick pays its size, not its HP, so a level's HP sets only how many hits a ball needs, and the ball's damage grows slowly across a level. Measured (165, the best-value path, on Columns, March and Checkerboard, at their HP then): a round pays a median of about 450, 5,500 and 27,000 coins on levels 1 to 3, ×12 then ×5 a level rather than a steady ×6: Combo, bought late in level 1's phase 2, multiplies level 2's pay from its first rounds, and level 3 is played for only 9 rounds.

## Layouts

Legend: `█` = a brick (painted 1 HP), `.` = empty, `|` = paddle; past the grid's right edge, what waits off screen. Each drawing is the painted pattern at the start of a round; it then repeats to the moat and the boss, which fills every row (see the table above).

## Level 1: columns

`levels/columns.tscn`, level 1 (`levels/level_1.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and read by name (`Levels.read_named`, the bot's `level=columns`) at its own numbers, given below.

45 × 12 (zoom 1.58), the smallest a level can be. Full-height walls of bricks, each 3 wide, 9 empty columns apart: painted at columns 29–31, 41–43 and 53–55, so the third waits off screen, past the back wall, and `repeat` 12 copies the last of them every 12 columns further right, to column 91. 54 bricks painted, 36 on screen at the start, all 1 HP painted; their HP runs from 2 at column 29 to 25 at column 91.

The first column walls off the others: the ball reaches them only through a hole it has broken.

**The boss builds it** (415, 368's round 3; `src/sim/laying/columns.gd`). As the round opens only the painted walls stand, with the boss out of view at column 60 (59 at 42% and 60%) and its moat in front of them. It holds while the field comes on, until the room in front of it holds the next wall at its place in the pattern and the 4-column moat; lays it out of its face, front column first, 0.05 s apart, ghosts sliding in over the 1 s slide; and moves one repeat with the field, in the field's own steps. So it comes on at half the field's speed, 12 columns every 24 s at 25%, the moat in front of it after every wall. Its last wall is the pattern's last before the moat, as before 415 (89–91 at 25%), and once it has laid it, its place in the pattern is column 96, where it used to come in: it reaches the arena's middle at ~74 s, as it did then, lays nothing more and steps with the field. At 33% and 42% (`repeat` 9 and 7) its last hold is cut short, as the pattern ends 10 and 8 columns short of it.

**Brick Density** moves the walls closer: 6 empty columns apart at rank 1 (`repeat` 9), 4 at rank 2 (`repeat` 7), 3 at rank 3 (`repeat` 6) and 2 at rank 4 (`repeat` 5), so 108, 126, 162, 198 and 234 bricks to the moat at ranks 0 to 4 (25, 33, 43, 50 and 60%; 67% is out of reach, the walls being 3 wide, and 60% is nearer it than 75%). The lanes are a wall and its gap. Its layouts run from `repeat` 12 down to 4, one column at a time (25% to 75%).

```
   +---------------------------------------------+   (at the start: the third wall waits off screen, and the pattern goes on)
   |.............................███.........███.|........███.........███ ...
   |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
|  |.............................███.........███.|........███.........███
|  |.............................███.........███.|........███.........███
|  |.............................███.........███.|........███.........███
|  |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
   |.............................███.........███.|........███.........███
   +---------------------------------------------+
```

## Level 2: march

`levels/march.tscn`, level 2 (`levels/level_2.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and read by name (`Levels.read_named`, the bot's `level=march`) at its own numbers, given below.

- 60 × 16 (zoom 1.19), the base size: 8 brick rows.
- Groups of 3 1 HP bricks side by side, 3 columns of empty between groups, on every other brick row from the top: brick rows 0, 2, 4 and 6 (rows 1 to 4 below), with an empty brick row under each. A band is a group row and the empty row under it.
- Brick rows 0 and 4 start at column 22; rows 2 and 6 are shifted 3 columns and start at column 25. Each row is painted with 6 groups, to column 54 or 57, and goes on from there: `repeat` 6 copies the last group of each row every 6 columns further right, to column 93, as the boss lays them (below).
- Columns 0–21 are empty.
- 72 bricks painted, all on screen at the start, all 1 HP painted; their HP runs from 25 at column 22 to 50 at column 93.
- **It ladders** (416, 369's round 3; `LevelMove.ladder`): the even bands (brick rows 0 and 4) and the odd (2 and 6) step by turns, half a cycle apart, each set a whole repeat, so each of its groups passes the group ahead of it on the next band and the pattern is as painted after every pair of steps. A cycle is a repeat's seconds at 1 column a second (6 s at 25%), and a step slides over a quarter of it (1.5 s).
- **The boss builds it** (416; `src/sim/laying/march.gd`). Its cycle is two of the field's. In the first it holds, and as each set steps it lays each of that set's bands' next group out of its face, a ghost sliding over the step's slide into the room the step opens; in the second it moves the repeat with the field, half with each set (3 + 3 columns at 25%, 2 + 3 at 30 and 40%, 2 + 2 at 50 and 67%), and lays nothing. So it comes on at half the field's speed, and at rest the set that steps first stands the 4-column moat from it, the other half a repeat further (rounded up). It starts out of view, at column 62 (65 at 50 and 67%), with the pattern laid to the moat in front of it, and its laying sets which set steps first and when (`apart`'s sign and `first`: the odd bands at 1.15 s at 25% and 1.9 s at 30 and 40%, the even at 1.65 s at 50 and 67%), so that its front reaches the arena's middle at 68.15 s, as March's zipper brought it there before 416, at every density, Arena Size and Long Field. By then it has laid the pattern to the moat, all but the stub of a group the pattern ends on at 30 to 67%; it lays nothing more and moves on with the field.
- **Brick Density**: the layouts make the empty rows shorter (4, 3, then 2 squares, never less) and the gaps between groups narrower (3, 2, then 1 column), the groups keeping their 3 × 4 squares, every other group row shifted 3 columns (`repeat` 5, the half rounded up) or 2 (`repeat` 4). Ranks 0 to 4 take `repeat` 6, 5, 5, 4 and 4 with bands 8, 8, 6, 6 and 6 squares (the scene's `fills`, 25, 30, 40, 50 and 67%, pick them: at 33% the nearest layout would be bands 7, which on 16 rows lays 37% as bands 6 does, so rank 1 takes 30%, nearer 33, and rank 2 bands 6), so 144, 172, 216, 268 and 268 bricks to the moat (25, 30, 37, 47 and 47% laid on 16 rows, the spare square rows at the bottom), of which the boss lays 144, 168, 210, 264 and 264 by the middle. 50% is the most March holds (220): with groups 3 columns apart (`repeat` 3) its groups would merge into stripes, so those layouts are gone. Its layouts also hold 34% (`repeat` 5, bands 7). Each layout's step is its `repeat` (`Board.densify`).

```
   +------------------------------------------------------------+   (at the start: the boss waits just past the back wall, and lays the rest)
   |......................███...███...███...███...███...███.....|
   |......................███...███...███...███...███...███.....|
   |............................................................|
   |............................................................|
   |.........................███...███...███...███...███...███..|
   |.........................███...███...███...███...███...███..|
   |............................................................|
|  |............................................................|
|  |......................███...███...███...███...███...███.....|
|  |......................███...███...███...███...███...███.....|
|  |............................................................|
   |............................................................|
   |.........................███...███...███...███...███...███..|
   |.........................███...███...███...███...███...███..|
   |............................................................|
   |............................................................|
   +------------------------------------------------------------+
```

## Level 3: checkerboard of squares

`levels/checkerboard.tscn`, level 3 (`levels/level_3.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and read by name (`Levels.read_named`, the bot's `level=checkerboard`) at its own numbers, given below.

- 75 × 20 (zoom 0.95), the biggest level: 10 brick rows.
- Pairs of columns of squares: each pair is a checkerboard of squares 8 columns wide and 2 brick rows tall (16 bricks each), 2 columns of squares by 5 rows, alternating filled and empty, the top left one filled, so 80 bricks a pair. The pairs stand 16 columns apart (a quarter of the field is bricks, "Designing a level"): painted at columns 20–35 and 52–67 (24–39 and 56–71 until 417, which moved them 4 columns in so that the moat stands between the boss and the pairs it lays: "The boss builds it").
- In front of them, columns 0–19 are empty. `repeat` 32 copies the last pair and the gap in front of it every 32 columns further right, to column 99, so the last pair, 84–99, is whole.
- 2 pairs × 80 bricks = 160 bricks painted, all on screen at the start, all 1 HP painted; their HP runs from 120 at column 20 to 360 at column 99.
- It comes on in pairs of columns of squares from the front (see "The advance"): each pair's rear column steps into the holes of the front one, then the front one steps.
- **The boss builds it** (417, 370's round 3; `src/sim/laying/checkerboard.gd`, with Columns' cycle). As the round opens only the painted pairs stand, with the boss at column 72, its front 3 columns in view at the back wall, the moat between it and the second pair. It moves one repeat with the field, 8 columns at each front beat; holds while the field comes on, until the room in front of it holds the next pair at its place in the pattern and the 4-column moat; and lays the pair in that last hold, the front column of squares sliding out of its face at the hold's front beat and the rear column at the next rear beat, into the front column's holes, each a ghost for its 4 s slide. So it comes on at half the field's speed, the moat in front of it after each of its steps, opening to 12 while the pair's rear column is a step ahead, as the pattern breathes. At 25% it moves 4 cycles, holds 4 and lays the last pair (84–99) from 61 s; from 42% (`repeat` 16) it moves 2 cycles and holds 2 twice, laying 68–83 from 29 s and 84–99 from 61 s. The last pair is the pattern's last before the moat, and once the boss has laid it, its place in the pattern is column 104, where it used to come in: it reaches the arena's middle as it did then (at 70.25 s at 25% and 70.45 s from 42%), lays nothing more and steps with the field, so it reaches the line when it did. At 33% (`repeat` 24) the last copy is a front column alone (92–99), a pair's rear column falling past the moat: the boss holds 2 cycles for it, not 3, so to come on at half the field's speed to the middle it starts a cycle into a hold, laying 68–83 from 13 s and 92–99 from 53 s; with no rear column a step ahead, the lone column holds the boss's steps up 0.15 s, its beat being a pair further forward, and it reaches the middle at 70.5 s.
- **Brick Density** narrows the gap between pairs from 16 columns to 8 at rank 1 (`repeat` 24) and to none at rank 2 and up (`repeat` 16), one checkerboard all the way: 240, 288 and 400 bricks to the moat (25, 33 and 50%). The pairs still come on as pairs, one every `repeat` columns, rippling 0.1 s for every pair's width between them. It has no other layouts: a pair steps by the width of a square, so `repeat` stays a multiple of 8, and 50% is the most a checkerboard holds, so ranks 2 to 4 (42, 50 and 67% asked) all lay 50%.

```
   +---------------------------------------------------------------------------+   (at the start: `▒` the boss, its front at column 72; it lays the rest)
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
|  |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
|  |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
|  |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
|  |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |............................████████........................████████....▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   |....................████████........................████████............▒▒▒|▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
   +---------------------------------------------------------------------------+
```

## Level 5: stairs

`levels/stairs.tscn`, 203's pick, level 5 (`levels/level_5.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and still read by name (`Levels.read_named`, the bot's `level=stairs`) at its own numbers, given below. 75 × 20 (zoom 0.95). Diagonal bands 8 columns wide, each brick row's 4 columns right of the row above's (45°), with channels 8 wide between them, so a channel runs on into the row below through an opening of 4 columns, which the ball can take diagonally down the steps. Painted at columns 24–71, cut straight at the front, and `repeat` 16 copies it to the moat at column 100; 240 bricks painted, all 1 HP, their HP from 25 at the front to 50 at the back, a boss of 9,000 at column 104 (March's numbers, until 211 sets one HP for every pattern); olive, with stripes. It is painted at 50% (drawn below); the channels stay 8 wide, as painted (`repeat` less the top row's band), and its `slope` widens or narrows the bands instead (`Board._stairs`), so the opening is 4 columns at every density. A band is never narrower than the 4-column slope, so it holds 33% at the least (220: a narrower band would part the steps and widen the opening): 4, 4, 6, 8 then 16 columns at Brick Density ranks 0 to 4 (33, 33, 43, 50 and 67%). It comes on by rows (`waves` rows), 1 column a cycle, every 1 s: each cycle rolls over the brick rows, one stepping every cycle over their count (0.1 s on 10 brick rows), so the shear never stops, top to bottom, then bottom to top the next cycle, the boss with the last; 68 s from the back wall to the loss line. Each line below is a brick row:

```
   +---------------------------------------------------------------------------+
   |........................████████........████████........████████...........|
   |............................████████........████████........████████.......|
   |................................████████........████████........████████...|
   |........................████........████████........████████........████...|
|  |........................████████........████████........████████...........|
|  |............................████████........████████........████████.......|
   |................................████████........████████........████████...|
   |........................████........████████........████████........████...|
   |........................████████........████████........████████...........|
   |............................████████........████████........████████.......|
   +---------------------------------------------------------------------------+
```

**The boss builds it** (419, 372's round 3; `src/sim/laying/stairs.gd`). A section is the next step of every staircase, the steps whose backs fall in the next 4 columns (the slope, a staircase's steps being that far apart): at 25% and 33% a column of squares and gaps, a square for each staircase, and at 42 to 67% the wider steps, still one a staircase. As the round opens the stairs stand from their painted front at column 24 to column 91 (89 at 42%), with the boss in view at column 96 (94), its front 9 columns inside the back wall: from out of view, at half the field's speed, it could not reach the middle on time (372's round 2). It holds while the field comes on, until the room in front of it holds the next section and the 4-column moat; lays it, each step a ghost sliding out of its face whole, its front first, over the 0.41 s slide, at the boss's turn in the cycle; and moves 4 columns with the field, a column a cycle with the last row. So it comes on at half the field's speed, the moat in front of its rearmost step after every section (at 42%, the 14-column repeat not being a multiple of 4, every other staircase's steps end 2 columns short of it). It lays 11 sections, up to the pattern's end at column 133 as before 419, the last holding what steps the end cuts, as its place in the pattern reaches column 138, where it came in before: it reaches the arena's middle at ~72.1 s, as it did then, lays nothing more and steps with the field.

## Level 4: scatter

`levels/scatter.tscn`, 204's pick (C Halftone), level 4 (`levels/level_4.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and still read by name (`Levels.read_named`, the bot's `level=scatter`) at its own numbers, given below. 75 × 20 (zoom 0.95). One run of fractal Perlin noise (the scene's `noise`: 2 octaves, 16 columns to a cell, by square) over the whole pattern, from column 24 (the one column the scene paints) to the moat at column 100, with nothing tiled: a square's density is 0 on the noise's lowest ranks and rises evenly to 1 over the next 45% of them (`Board.SCATTER_RAMP`), and an 8 × 8 Bayer dither paints the squares whose density beats their threshold, so holes open one square at a time. It is painted by square: each run of painted squares in a brick cell is a painted brick of that many, with its share of the HP, and rolls the odd kinds at its share. Its density is 25%; Brick Density and the generator's density rise the whole curve (Rise), so the cores spread and the edges fill in: 25, 33, 42, 50 then 67% at ranks 0 to 4, each laid within a point (204's round 4 was 27.5%: 50% empty and 5% solid). Arena Size and the generator's rows run the noise on into the new rows at the same scale. HP 25 to 50 and a boss of 9,000 at column 104 (March's numbers, until 211 sets one HP for every pattern); moss, with halftone. The whole field comes on as one (`waves` field; the boss at half its pace until the middle, below), 1 column every 1 s, each step sliding over the whole second (`glide` 1), so it creeps on at one slow rate with no steps, never waiting for a ball: 68 s from the back wall to the loss line.

**The boss builds it** (418, 371's round 3; `src/sim/laying/scatter.gd`). The noise has no repeat, so there is no section. As the round opens the halftone stands from its front to the moat in front of the boss, which starts at column 83 at level 4's place, its front 7 columns inside the back wall (columns 24 to 78: 396 of the level's 650 bodies at 25%), and creeps on steadily at half the field's pace, a column every other cycle, each step sliding over two cycles (0.54 columns a second). It prints the room that opens in front of its moat from the same halftone, column by column from the front and down each: as each cycle is sorted, the bodies the print has reached by where the moat's front stood as the cycle began (a body's back column, and its top's share of the height) appear in their places as ghosts, drawn hollow, half a column a cycle (the top half, then the bottom), go on with the field and are solid as the cycle's step ends, about 1.3 s on, the moat in front of each. The bodies it prints are today's level, brick for brick, their HP, kinds and shapes rolled as the round is built. It starts where its half pace brings it to column 46, where the boss stood before 414 as the cycle that takes it to the middle began (where the cycles to there are odd it stands the first); it steps that cycle with the field and reaches the middle on the same tick as before (~70 s), at every density, Arena Size and Long Field, having printed the whole level to the moat. It prints nothing more and comes on with the field from there, at the line at ~105 s as before.

## Level 9: locks

`levels/locks.tscn`, 205's Slabs rebuilt as 311's pick (C Airlock; 315), level 9 (`levels/level_9.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and still read by name (`Levels.read_named`, the bot's `level=locks`) at its own numbers, given below. 75 × 20 (zoom 0.95). From column 24 (the one column the scene paints) to the moat, as many whole units as fit, each an A frame and a B door 6 columns wide each and a room of empty columns behind them, the last unit flush to the moat, the room in front of it taking the columns left over (`Board._locks`, `Board.slab`; 3 units on 20 rows at 25%, the last at 88–99 behind a room of 28; nothing tiled). Every column of a frame or a door has a block against each wall: 4-square bricks from the wall in and what is left as one smaller brick at the block's inner face, with its share of the HP. No brick is cut across two slabs. A never moves but with the field. Shut, a door's halves meet in the middle and cover the frame's lane, so a frame and its shut door are a solid wall and the room between two shut doors (with the next frame's lane) is sealed: a ball there is locked in. That needs each wall's block at 25% of the height at least, so the least density comes from the rooms: Brick Density and the generator's density (the rank nearest it) shrink the rooms first, then thicken the blocks (`Board.AIRLOCK`): blocks of 25, 25, 29, 29 and 33% of the height and rooms of 12, 6, 5, 2 and 0 columns at ranks 0 to 4 (blocks of 10, 10, 12, 12 and 13 squares on 20 rows; 3 to 6 doors). Arena Size and the generator's rows keep the shares, so a bigger arena has thicker blocks and a taller lane; the slabs stay 6 wide and the rooms keep their columns, so it has more doors (10 at 64 rows and 25%). HP 25 to 50 and a boss of 9,000 at column 104 (laying, it starts at 62: below), as Scatter; sea green, with hazard. It moves in four equal beats (the `LOCKS` advance, 2 columns every 2 s, so 68 s from the back wall to the loss line): close, move, open, move. On the close the doors shut one after another, front to back, their starts spread evenly over the beat's first half (`Round.DOOR_BEAT`, a quarter of the cycle) and each door's halves sliding steadily half the lane over half a beat, so the last is shut as the beat ends (`Round._lock`); the whole field steps 2 columns; on the open they slide back the same way, back to front; the field steps again. A door with a ball in its way waits for it, 2 s at most, then puts the ball out of the way toward the paddle, into the frame in front. The field's steps slide over half a cycle (1 s), as every level's (305). Nothing marks a locked-in ball or a sealed room: the shut doors are the cue.

**The boss builds it** (423, 376's round 3; `src/sim/laying/locks.gd`). It lays the level a unit at a time out of its face: an A frame and a B door, with the room in front of them. As the round opens only the units in front of its start stand: at level 9's place 6, 8, 9, 11 and 12 of the 11, 14, 15, 18 and 21 at ranks 0 to 4 (to column 155 at 25%), the boss out of view at column 180 (174 at 33%, 176 at 42%), coming into view at 10 to 15 s; at its own numbers 1 to 3 of them, the boss at column 57 to 66, in view. The rest are built and filled with the round and wait off the board. It holds while the field comes on, the room in front of it opening, until that room holds the next unit and the 4-column moat; then it moves a unit's length with the field, in the field's steps, and holds again: half the field's speed (a unit every 48 field columns at 25%, ~22 s at level 9), the moat behind the last door whenever it moves. The unit comes out at the next beat, a close or an open, while the field stands: as one, a ghost sliding 16 columns (frame, door and moat) out of the boss's face over a quarter of the cycle (`Round.DOOR_BEAT`), to its place as the beat began, and it lands, solid, before the field's step half a cycle on. On a close its door shuts with the others as it comes out, a ghost until it is shut. At 42% (units of 17 columns) a hold ends halfway through a step, so the units come out on a close and an open by turns. The last unit stands flush to the moat, the room in front of it wider by the columns the level leaves over (6, 12, 8, 8 and 6 at level 9's place by rank), so once it fits, the boss's place in the pattern is the level's length (286 at level 9), where it came in before 414: it reaches the arena's middle at ~94 s, as it did then, lays nothing more and steps with the field, the moat behind its last door to the end (the loss line at ~131 s, as before). It starts where running that cycle from the round's start brings it there on the step before its front reaches the middle, so it holds to the tick at every Brick Density, Arena Size and Long Field rank.

```
   Open (25%, scaled to 8 squares tall)                     Shut
   ######++++++....######++++++                   ######..........######......
   ######++++++....######++++++                   ######..........######......
   ............................                   ......++++++..........++++++
   ............................                   ......++++++..........++++++
   ............................                   ......++++++..........++++++
   ............................                   ......++++++..........++++++
   ######++++++....######++++++                   ######..........######......
   ######++++++....######++++++                   ######..........######......
   A     B     room A    B                        A     B     room A    B
```

## Level 7: teeth

`levels/teeth.tscn`, 206's pick (C Molars moving as Relay), level 7 (`levels/level_7.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and still read by name (`Levels.read_named`, the bot's `level=teeth`) at its own numbers, given below. 75 × 20 (zoom 0.95). Lanes on a grid ending at the boss (421), each a tooth and a 4-column gap behind it, so the last lane's gap is the moat, as many as reach column 24 (the one column the scene paints), the front tooth cut there, the teeth against the floor and the ceiling by turns from the front lane's floor (`Board._teeth`; on 20 rows, 10 lanes from column 24 to the boss at 29%, 11 from column 27 at 25%; `repeat` two lanes, and the boss lays all but the lanes in front of it as it comes on, below): 4-square bricks from the wall in and what is left as one smaller brick at the tip, with its share of the HP. A tooth is 7/12 of the height long, so the tips overlap by 1/6 of it. Its density is 25% (teeth 3 wide); Brick Density and the generator's density widen the teeth (Density widens the teeth), to 8 columns at 39%, then lengthen them to 3/4 of the height at 50%, then widen them on (34 columns at 67%; over 70% lays 70%); the gap stays 4, the step. Brick Density's ranks are 25, 33, 42, 50 and 67% (teeth 3, 6, 8, 8 and 32 wide; 25, 35, 42, 50 and 67% laid). Arena Size and the generator's rows grow the teeth with the walls (7/12 of the height); the teeth keep their width. HP 25 to 50 and a boss of 9,000 at column 104, as Scatter; teal, with battlements. It moves on an 8 s cycle of two 4 s halves (the `TEETH` advance, 4 columns every 4 s, so 68 s from the back wall to the loss line): the comb on the ceiling steps 4 into the gap, closing onto the tooth in front (the bite), and the floor's 0.15 s after it, the boss with the floor's; 2 s on, the comb painted on the ceiling switches to the other wall, and the other a second after it (Relay: for that second one wall is an open lane), so the combs trade walls every half (`Round._lock`, as Locks' locks). A tooth with a ball in its way waits for it, 2 s at most, then puts the ball out of the way toward the paddle, into the gap in front. Each step and switch slides steadily over a quarter of a cycle (1 s; `glide` 0.25), so it is done before the next.

**The boss builds it** (421, 374's round 3; `src/sim/laying/teeth.gd`, on Columns' cycle). The repeat is two lanes, a tooth on each wall (14, 18, 24, 24 and 72 columns at level 7's ranks 0 to 4). As the round opens only the lanes in front of the boss stand, and the boss's face is on the back wall, just out of view (column 135 at level 7), partway into a hold. It holds while the field comes on, until the room in front of it holds the next two lanes; lays them; and moves a repeat with the field, in the floor comb's steps, so it comes on at half the field's speed and stands right behind each repeat it lays, the last lane's own 4-column gap in front of it (the moat, with no 4 more). Each tooth it lays grows out of the wall its lane switches to at that lane's next switch (half or three quarters of a cycle on), over the switch's slide, so a new tooth arrives with its comb; a ghost while it grows (`Round.sprout`), solid on its comb's wall. Its last repeat ends at column 193, where it came in before 414: it reaches the arena's middle at ~79.5 s at every density, as it did then, lays nothing more and steps with the field. At level 7 it lays 5, 4, 3, 3 and 1 repeats at ranks 0 to 4, coming into view at ~1, ~4, ~6, ~6 and ~36 s (at 67% it holds at the back wall until it lays its one repeat), and crosses the line at ~120 s, as before. Where holding from the back wall would bring it to the middle late (Long Field) it starts further back, out of view; it never starts in front of the lanes painted.

```
   Start (29%, 20 rows drawn 10 tall)       2 s: the ceiling comb dropped    3 s: the floor comb rose
   ........####............                ........................         ####............####....
   ........####............                ........................         ####............####....
   ........####............                ........................         ####............####....
   ........####............                ........................         ####............####....
   ####....####....####....                ####....####....####....         ####....####....####....
   ####....####....####....                ####....####....####....         ####....####....####....
   ####............####....                ####....####....####....         ........####............
   ####............####....                ####....####....####....         ........####............
   ####............####....                ####....####....####....         ........####............
   ####............####....                ####....####....####....         ........####............
   floor   ceil    floor                   (columns as painted: the steps left out)
```

## Level 10: blocks

`levels/blocks.tscn`, 207's pick (C Shove), level 10 (`levels/level_10.tscn` plays it at that place's rows, HP, boss, length and pace; 379's swap), and still read by name (`Levels.read_named`, the bot's `level=blocks`) at its own numbers, given below. 75 × 20 (zoom 0.95). From column 24 (the one column the scene paints) to the moat, blocks 24 columns wide, tall and short by turns from tall, the last cut at the moat (`Board._blocks`; nothing tiled). A tall block leaves a gap of 2 rows (4 squares) at each wall, for the ball to get behind it; a short one steps in further at each wall. 4-square bricks from a block's top down and what is left as one smaller brick at its foot, with its share of the HP. Its density is 47% (306: 207-4's rank 0, where 220's 25% put the blocks 22 columns apart with short blocks slivers a brick tall); Brick Density and the generator's density bring the blocks closer and fill out the short blocks together along 207-4's ranks, a space and a step in at each wall: 10 columns and 8 squares (4 rows), 9 and 7, 8 and 6, 7 and 5, 6 and 4, then 5, 4 and 3 columns with 4, laying the point whose fill on the mockup's 24 rows is nearest the density asked: 47.1, 53.1, 60, 64.3 then 66.7% at ranks 0 to 4 (10 and 8, 8 and 6, 6 and 4, 4 and 4, 3 and 4: 207-4's three ranks are ranks 0, 2 and 4). Below 47% it lays rank 0's, the pattern's least. As the point is picked at 24 rows, a place's rows and Arena Size keep its spacing and stretch the blocks taller (Stretch): the gaps keep their 2 rows, the blocks their 24 columns, the space its columns and the step its squares, so the fill grows with the rows (46, 54, 61, 65 and 67% laid on 20 rows, where its run is short; 63, 69, 73, 79 and 82 at 64). A short block is half a tall one at the least, so below 20 rows it steps in less (4 squares at 12 rows, 6 at 16). HP 25 to 50 and a boss of 9,000 at column 104, as Scatter; umber, with frames. It moves as a shove (the `SHOVE` advance, 2 columns every 2 s, so 68 s from the back wall to the loss line): the boss steps first, then each block's lane (a block and the space behind it) back to front, 0.2 s apart (less if the lanes would take over half a cycle, from about 40 rows), so each block lands as if knocked on by the one behind. Its steps slide steadily over half a cycle, as every level's (305), and are drawn heavy (306, `LevelMove.heavy`): 207-4's weight, the advance's own effects pushed harder ([art.md](../art.md), "Moving level"); the mockup's eased slide is left out, as 305 made every move steady.

**The boss builds it** (424, 373's round 3; `src/sim/laying/blocks.gd`). It lays the pattern by its sections, each a space and then a block (a lane: 34 columns at rank 0, 27 at rank 4), standing while it lays one and moving one with the field, by turns, so it comes on at half the field's speed. As the round opens only the sections up to its moat stand, about 60% of the field (to column 217 at rank 0 at level 10), with the boss out of view at column 222 (220 to 232 over the ranks), partway through a move. While it stands, each shove moves the field 2 columns off it, and it lays what opens: each brick, once its back column is open, comes out of its face as a ghost with its lane's own step, crossing the moat over that step's slide (0.38 s at level 10), and is solid in its place. So after every shove the field's back is the moat, 4 columns, in front of it, and further only by the columns of a block's space while that opens. Once a block's back column is laid it moves one section with the field, 2 columns a shove (1 on a shove that ends a stand or a move partway, where a section is odd), and stands again. Its last stand lays to the pattern's end, the cut block at column 349, on the step before its front reaches the arena's middle; its place in the pattern is then column 354, where it used to come in, so it reaches the middle at 101.6 s at every density, Arena Size and Long Field, as it did then, with that field brick for brick, lays nothing more and steps with the field (at the line at ~135 s, as before). It comes into view at 27 to 44 s, where it used to at ~67 s. Round 3's long first stand, there only to start it in view, is dropped. At its own numbers (20 rows, the boss at column 104) it starts in view, at columns 65 to 72.

```
   rank 0 at 20 rows, 46% (each line 2 rows, each character 2 columns): from column 24 to the boss
   ........................................BBBBB
   ############......................####..BBBBB
   ############......................####..BBBBB
   ############.....++++++++++++.....####..BBBBB
   ############.....++++++++++++.....####..BBBBB
   ############.....++++++++++++.....####..BBBBB
   ############.....++++++++++++.....####..BBBBB
   ############......................####..BBBBB
   ############......................####..BBBBB
   ........................................BBBBB
   tall        space short       space cut moat boss
   The shove: the boss steps, then the cut tall block 0.2 s on, then the short, then the front tall block, 2 columns each
```

## Level 8: invaders

`levels/invaders.tscn`, 208's pick (C Squadrons), level 8 (`levels/level_8.tscn` plays it at that place's rows, HP, boss, length and pace; 316's order), and still read by name (`Levels.read_named`, the bot's `level=invaders`) at its own numbers, given below. 90 × 24 (zoom 0.79), as 208's mockups. From column 44 (the one column the scene paints) to the moat, squadrons of 4 files of aliens, an alien a painted brick tall (`Board._invaders`; nothing tiled): its styles are 208's round 2: aliens 2 columns wide every 6 squares, a file every 3 columns, 6 aliens a file leaving 14 squares to sweep, a squadron every 15 columns (27%); the aliens closer (every 5 squares) and the squadrons too (every 13 columns, 36%); and the aliens 3 wide, a file every 4 columns, leaving at least 9 squares to sweep (every 16 columns, 50%). The generator's density picks the style whose own fill is nearest, then the squadrons' pitch (a column apart at the least) that brings it nearest: from 2 squadrons 40 columns apart at 10% to about 50% at most. Brick Density's ranks 0 to 4 (25, 33, 42, 50 and 67%) lay the first style every 16 columns (25%), the second every 14 (33%) and every 12 (39%), and the third every 16 (50%) twice: 67% would need aliens touching or no room to sweep (220). Arena Size and the generator's rows make each file taller (as many aliens as fit leaving the style's least room) and the length grows by the columns added, so a copy adds a squadron: 6 squadrons of 7 aliens at 28 rows, 12 of 19 at 64 rows (at 18 columns, to hold 27%). HP 25 to 50 and a boss of 9,000 at column 119; indigo, with tracks.

It moves as invaders (the `INVADERS` advance, Round's INVADERS): each squadron ticks a square down or up, neighbours opposite ways from the middle of their room, and at the wall (the edge of its bricks still standing, so clearing a squadron's top or bottom aliens lets it sweep further and step less often) its tick is a step of 4 columns toward the paddle instead, and it sweeps back. A tick is the 4 s cycle over its room + 1, so a whole squadron comes on 1 column a second (89 s from the back wall to the loss line at 24 rows), and it ticks a little quicker as it thins, up to 1.5× at its last square. A squadron at the wall whose step would bring it within a column of the one ahead waits there, so at 36%, 2 columns apart, squadrons step in close order. Each tick slides steadily over the tick, so a squadron sweeps on without a stop. A squadron never waits for the ball: its slide pushes the ball out of its way. The boss never sweeps; it steps in the cycles alone (below). ponytail: no glow before a squadron's step (`step_in`).

**The boss builds it** (422, 375's round 3; on its schedule with no throws since 431; `src/sim/laying/invaders.gd`). As the round opens only the squadrons a pitch or more in front of where it launches its first stand, with the boss out of view; the rest wait, as laid out, for it to launch them. It starts with its moat just behind the first's back, choosing the first so that it launches as many as leave today's rearmost 20 columns of its way to the middle after the last (`LEAD`), the field coming on about two pitches a launch: at level 8, column 167, 176, 176, 182 and 175 at Brick Density ranks 0 to 4, so 6, 9, 9, 7 and 7 of the 10, 14, 14, 11 and 11 squadrons up front, and the boss in view at ~12, 31, 31, 32 and 25 s. Once the next fits in front of its 4-column moat at its place in today's formation, a pitch behind the rearmost, it launches it there: out of its face whole, a ghost sliding to its place over the slide time (1.08 s at level 8) and sweeping in step with the squadron two ahead, and solid as its slide ends, so by the middle the field is today's squadron for squadron. After each launch the boss moves a pitch, up to 4 columns a cycle and never into the moat in front of the rearmost's back, then holds while the field comes on: the squadron it launched comes on two pitches meanwhile, so the boss comes on at half the field's speed. It is never behind where the boss with no laying stands at the least (the field's steps from its column `length`, and while it has more to launch a pitch behind the rearmost's back for each, and the moat), and comes on with it once it catches up; with none left to lay it holds till that boss comes, then steps with the field, as before 422, and it launches nothing once its front is at the arena's middle. So it reaches the middle when the board with no laying has it there (85.8, 94.05, 94.17, 113.8 and 104.3 s, `tests/middle.json`: 3.7 to 8.5 s earlier than before 414, when the squadrons it threw held it up), at every Brick Density, Arena Size and Long Field rank (431 checked all 150 once), and the loss line at ~126, 142, 142, 171 and 163 s, as with no laying. Where the squadrons jam at the loss line, today's boss falls behind the field's steps and the rule cannot see by how much: it falls in with it on a later jam, which `LEAD` leaves time for.

```
   27% at 24 rows as laid out (each line a row, each character a column): from column 44 to the boss, before it takes off those it launches
   ...........................................................................BBBB
   ...........................................................................BBBB
   ...........................................................................BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....##.##.##.##....BBBB
   ...........................................................................BBBB
   ...........................................................................BBBB
   ...........................................................................BBBB
   squadron 0     1              2              3              4          moat boss
   0, 2 and 4 sweep down first, 1 and 3 up; each has 14 squares (7 rows) to sweep, then steps 4 columns
```

## Level 6: jostle

`levels/jostle.tscn`, 223's pick (C Rack, with mixed sizes), level 6 (`levels/level_6.tscn` plays it at that place's rows, HP, boss, length and pace; 379's swap), and still read by name (`Levels.read_named`, the bot's `level=jostle`) at its own numbers, given below. 75 × 20 (zoom 0.95). From column 24 (the one column the scene paints) to the moat, strips of crates (`Board._jostle`, `Crate`; nothing tiled): a crate is a square of painted bricks 4, 8 or 12 columns a side (1, 2 or 3 bricks tall), a strip's crates all one size, the strips small, medium, small, large, small, medium by turns, and small strips fill what is left at the end. A strip holds as many crates as bring it to the density at a column wider than they are (at most 92% of the height), spread evenly down it on whole brick rows and at its back edge (377, for the boss's laying, below), and is as wide as brings its fill nearest the density; every strip stands as far early as the first one's crates would stand behind its front (a column on level 6), so the first one's stand at column 24. Every crate stands exactly on the grid: no variance in their places. Its density is 25%, then 33, 42, 50 and 67% at ranks 1 to 4 (26, 33, 38, 48 and 68% laid at 20 rows, its strips being whole), from about 10% to 70% at the generator's. The crates keep their sizes as the arena grows (Arena Size and the generator's rows), so a taller one holds more of them, the density kept. HP 25 to 50 and a boss of 9,000 at column 104, as Scatter; drab, with braces.

It moves as a rack (the `JOSTLE` advance, Round's JOSTLE): the field and the boss creep on a column a second together, steadily, each step sliding over the whole second (`glide` 1; 68 s from the back wall to the loss line), and every crate stands still on the grid until something knocks it loose. A ball's hit on a crate knocks it at the point it hit, against the face: it slides and spins off, slowed by friction till it stops, off the grid, and meets the crates it runs into (separating axes, an impulse with spin, restitution 0.5), knocking a racked one loose in turn, and the top and bottom walls and the moat's front. A blast knocks every crate it reaches away from its centre. A ball meets a turned crate's bricks on their faces turned with it (physics.md, "Turned bricks"); a blast, a burn's spread and a shard reach them, and the loss line breaks them, by their bounding boxes. A crate that loses bricks shrinks to the box of the bricks it has left (round 1's), and loose crates creep on at the field's pace.

**The boss builds it** (420, 377's round 3; `src/sim/laying/jostle.gd`). The boss lays the last strips of the field, one a cycle of its own, and the rest stand up front: as many as leave it out of view at the start with its last stand short of the arena's middle (on level 6, 4, 5, 6, 4 and 5 strips at ranks 0 to 4, so it starts at column 128, 124, 122, 128 and 124), the moat behind the field up front. For a strip w columns wide it stands still while the field creeps w on, opening the strip's room in front of its moat; pushes the strip's crates out of its face, each a ghost sliding whole into its place over the slide time (a cycle); and moves w with the field. A strip's crates stand at its back edge, so those it has just laid stand the 4-column moat in front of it, and it comes on at half the field's speed. What the field ends short of the moat (as before, and the column its strips start early) is a seam in front of the last strip up front, so its last strip ends at the moat: once it has laid it, it stands at column 162 in the field, where it used to come in, and it reaches the middle at 75.3 s, as before, at every density, Arena Size and Long Field, then moves on with the field. It comes into view earlier than before (8 to 19 s against 31 s) and reaches the line at the same time. A ghost crate passes through loose crates, as every level's ghosts do (377's question 3, still open), and may land over one that has slid into its room; they part when either is knocked.

```
   40% at 20 rows as built (each line a brick row, 2 rows; each character a column): from column 24 to the boss
   # stands up front, o the boss lays; it starts at column 75 and stands at 104 in the field once it has laid them
   ................................................................................BB
   ####....########.####......############....####....oooooooo.oooo....oooooooo....BB
   ........########...........############............oooooooo.........oooooooo....BB
   ####.............####......############....####.............oooo................BB
   ........########...................................oooooooo.........oooooooo....BB
   ####....########.####......................####....oooooooo.oooo....oooooooo....BB
   ...........................############.........................................BB
   ####....########.####......############....####....oooooooo.oooo....oooooooo....BB
   ........########...........############............oooooooo.........oooooooo....BB
   ####.............####......................####.............oooo................BB
   small   medium   small     large           small   medium   small   medium moat boss
   5 small crates a strip, 5 columns; 3 medium, 12 columns; 2 large, 18 columns: each 40% of its strip
```
