# Levels

## Rules

- The arena is horizontal, with the **paddle on the left edge** moving up and down. The back wall is on the right. Ball and paddle behaviour is in [physics.md](physics.md).
- The layout is a grid of cells. Each cell is twice as tall as it is wide.
- Each brick is **1 column wide × 2 rows tall**.
- A **square** is a block of 4 columns × 2 rows, which is 4 bricks side by side. Because cells are twice as tall as wide, a square really is square on screen.
- Bricks have **HP**, the damage needed to break them, which grows deeper into the field and with each level ([bricks.md](bricks.md#brick-hp)). HP shows only as a hole in the brick, sized by the share of its HP lost; a brick's colour is its kind, not its HP ([art.md](../art.md#level-screen)). The three levels paint only 1 HP bricks, which the round multiplies by its column's HP.
- Every painted brick is plain: nothing places special bricks. The one other kind, the explosive brick, comes from Explosion: each level brick rolls its chance once as it is made ([bricks.md](bricks.md#procs)).
- **Painted in Godot:** each level is its own scene, `levels/level_<n>.tscn`, and you paint its bricks in the editor. The scene's root is a TileMapLayer with a `title` and a `rows` field. One tile is one brick, and the tile set has a tile for each HP, with the number on it; a painted HP multiplies the column's HP. The grid's edge is outlined, because the columns follow from the rows. To add a level, duplicate a scene under the next number. The painted bricks are the level's phase 1 pattern; the round builds the rest from it (see "Building a level").
- **Aim marks:** a level can mark cells a skilled player aims the ball at, such as a gap that lets the ball behind a wall. Paint them with the tile set's fifth tile, the hollow one with a cross (`hp` 0, shown cyan in the editor), on empty cells. They are not bricks, and the game never shows them: only the balance bot reads them (`LevelData.aims`), and its better players aim at them instead of the middle of the bricks (`focus` in `tests/balance.gd`). No level marks any yet.
- **Winning:** killing the boss clears the level and unlocks the next one. Each level scene sets `keys`, what its first clear pays: 1 on every level *(planned, 142; today 1, 3 and 5)*. A board with no boss (the bot's and the tests' own) clears when every level brick is broken. Phases and end conditions are in [overview.md](overview.md#level-phases).
- **Look:** a level scene also picks its `tint` (violet, sea or rust, [palette.md](../palette.md#level-tints)) and its backdrop's `motif` (columns, pairs or checker), which steps with its bricks at half their distance ([art.md](../art.md#level-screen), "Backdrop"). Columns is violet with columns, Pairs sea with pairs, Checkerboard rust with checker.

## Building a level

The whole level is built when the round starts, so every brick is known up front:

- **Phase 1** is the painted pattern, repeated: `repeat` (in columns) copies the level bricks in the painted pattern's last `repeat` columns every `repeat` columns further right, up to the end distance `length` (in painted columns). Copies are made as the field moves up, so new bricks keep coming into view at the back wall. With Explosion, each brick rolls to be explosive as it is made: the painted ones as the round opens, each copy just before it comes into view at the back wall.
- **The moat:** the copies stop 4 columns (`Board.MOAT`) short of `length`, across the whole height, so nothing stands above, below or behind the boss.
- **Phase 2** is the boss: one brick at column `length` that spans every brick row, top wall to bottom wall, and is as wide as it is tall: `rows` × 2 columns (`Board.boss_size()`). That is 24 × 6 brick cells (384 units square) on Columns, 32 × 8 (512) on Pairs and 40 × 10 (640) on Checkerboard. Nothing gets past it above or below, and the field ends at its back: the back wall rides on it once that is nearer than the grid's edge.
- **HP:** each scene sets the HP at its pattern's front column and at its last; every brick, the copies included, takes its column's HP times its painted HP ([bricks.md](bricks.md#brick-hp); the values are in the table under "The boss").

## The advance

- **There is no timer.** The field, the boss included, comes on toward the paddle in waves, each level its own way, at the speed it always had: Columns 1 column a second, Pairs 1 every 1.2 s, Checkerboard 1 every 0.8 s. A cycle begins every `every` s, and each wave steps `by` columns at its own time in it:
  - **Columns**, by lane: a lane is a wall and the 6-column gap behind it (8 columns from the pattern's front). The lanes step front to back, 0.05 s apart, 2 columns each, every 2 s.
  - **Pairs**, by band: a band is a brick row and the empty row under it. The bands of brick rows 0 and 4 step, then those of rows 2 and 6 right after (0.15 s), 2 columns each, every 2.4 s: a zipper.
  - **Checkerboard**, by column of squares (8 columns wide from the pattern's front), in pairs from the front: in each pair the rear column steps a square's width into the front column's holes, which makes a solid band, and the front column follows half a cycle later. The pairs ripple from the back to the front, 0.1 s apart. 8 columns each, every 6.4 s.
- **A body's wave comes from where it is**, never from a group of its own: each cycle sorts every body by where it stands in the pattern once it has made the steps it owes, so thrown bricks, Vaults, cut pieces and the boss move with the wave their place puts them in. A body across two waves moves with the later, so whatever is in front of it has gone. Two upgrades change the advance. Boss Slow *(planned, 139)*: a ball's hit on the boss holds the field's current cycle 0.1 s longer a copy, at most once a cycle, so the waves still to step that cycle step that much later. And a broken shove brick pushes the whole field back a column ([bricks.md](bricks.md#shove-bricks)), at the end of the step it lands in, carrying with it a ball the field's way back overlaps. The field stands still while a ball waits on the paddle for its launch.
- In the scene this is `advance`: one `LevelMove` with `waves` (lanes, bands or pairs; one wave of the whole field for the bot's and the tests' boards), `by`, `size` (a lane's or square's width in columns, a band's height in squares), `apart`, `first` and `every`.
- **A blocked body waits alone.** It moves as far as it can and owes the rest, going on the moment it is clear, while the rest of its wave goes on. A body in a Checkerboard hole it cannot interlock with waits for the column in front, half a cycle, then catches up. While a ball is in the way of a body about to move, or of the back wall riding on the boss, the body waits; once a ball has held it 2 s (`Round.ADVANCE_WAIT`) it goes anyway and carries the balls in its way its step toward the paddle, so a round with many balls still ends. No arrangement of bodies stops the field for good.
- Each wave's step is shown in three beats ([art.md](../art.md#effects), "Moving level"): its bodies' paddle-side faces glow for 0.4 s before it, held while they wait, the picture slides them over 0.12 s, a little behind the rules, and they land with a small shake, squares and a low thunk.
- **The loss line** is about 4 brick widths right of the paddle's face: on the first column boundary at least 64 units from it, and one column into the grid at least (Arena Size; see "Arena size"), so the advance brings a brick right onto it. A brick whose paddle-side face stands on the line has touched it, and the round goes on; the step that would carry one past it crosses the line. A level brick that crosses breaks, pays nothing, counts as no break and sets nothing off, and the field goes on; each brick that crosses takes 12 units of the paddle's length (`Round.CROSS_TAKE`), down to 0 *(planned, 135; today a quarter of the full length a cycle, to 64 units at least, `Round.PADDLE_FLOOR`)*; see [physics.md](physics.md#paddle). They break in danger-red squares, a danger-red ring marks the paddle, and ball lost plays. The boss crossing loses the round. The line is danger red, 2 px wide, and fades in as the nearest level brick comes within 64 units of it.
- **The back wall** stays at the grid's edge until the boss's back face is nearer, then rides on it, Shoves included. The top and bottom walls end at it, and the screen's tint shows behind it.

## The boss

- It joins the field like any brick and advances with it. It can be hit as soon as a ball reaches it: nothing has to be cleared first.
- Every kind of damage hurts it as it hurts a brick (a ball's hits, crits and every proc), once per hit: an explosion over several of its cells hurts it once. A ball's hit on it can set off Chain Lightning, spend a Frag charge and set it burning, as on a brick; it is never explosive.
- It is drawn as one deep violet square; its HP shows only as its hole.
- Each scene sets `boss_hp`, the level's damage check and the main number to balance, and `boss_pay`, the lump sum in coins its kill pays, flat, never multiplied by the combo (see [overview.md](overview.md#coins)). HP taken off the boss pays nothing. Both are set by arithmetic, not measured: the boss is each level's late check, so once the field can be held it decides phase 2 against phase 3 ([design.md](../design.md#progression)).
- **It throws bricks.** While it lives it throws every 6 s, and every 3 s once it is below a third of its HP (`Round.THROW_EVERY`, `THROW_FAST`, `THROW_RAGE`; the first 6 s into the round). A throw is the level's own pattern carried on: the next 2 columns of the pattern scene that hold bricks, from where the pattern ended before the moat, wrapping round its `repeat` columns, so Columns throws walls, Pairs throws its pairs a row apart in turn and Checkerboard throws a quarter of a square's width of its checkerboard. They land side by side in the 2 columns just in front of the moat, which stays clear, and advance with the field: until the next cycle sorts them by where they are, they step with the boss. A thrown brick is a level brick with the pattern's back HP, rolling to be explosive as it lands; its hits grow the combo and set off procs as any brick's, but its HP pays nothing, as the boss's does not, so stalling the boss to farm them earns no coins. None lands off the grid, on a brick or a ball, or within 6 columns of the loss line (`THROW_CLEAR`), so a throw never crosses the line by itself. They arrive flying from the boss ([art.md](../art.md#effects), "Boss throw").

| What | Level 1 Columns | Level 2 Pairs | Level 3 Checkerboard |
|---|---|---|---|
| Cycle: waves, step | 2 s: lanes front to back, 2 columns | 2.4 s: bands, 2 columns | 6.4 s: pairs back to front, 8 columns |
| Front starts at column | 34 | 24 | 48 |
| Pattern ends; moat; boss (columns) | 67; 68–71; 72–95 | 83; 84–87; 88–119 | 115; 116–119; 120–159 |
| Boss in view, at the line (untouched field) | ~27 s, ~69 s | ~35 s, ~102 s | ~36 s, ~94 s |
| Back wall on its back (untouched field) | ~51 s | ~73 s | ~68 s |
| Boss HP (`boss_hp`) | 125 | 6,000 | 80,000 |
| Lump sum (`boss_pay`, coins) | 100 | 2,000 | 30,000 |
| Brick HP, front to back | 1 to 5 | 8 to 32 | 75 to 300 |

## Arena size

Levels come in different sizes. The arena keeps the same shape and the same place on screen (the grid is 1140 × 608 px at (110, 94)), and the view zooms to fit the level.

- **A level sets its row count.** The count is a multiple of 4.
- **Columns = rows × 3.75.** That keeps the grid's shape constant, and with rows a multiple of 4 it always comes out to a whole number of columns.
- **The base size is 16 rows**, which gives 60 × 16. At that size a full column holds 8 bricks.
- **Zoom = 1.1875 × 16 ÷ rows** screen pixels per unit (`Board.SCALE` is the 1.1875), so a 16-row level has whole-pixel 19 × 38 cells. Everything inside the arena zooms together: bricks, ball, paddle, items and effects. The HUD and the rest of the UI don't zoom. The pixel rules are in [art.md](../art.md#arena-zoom).
- **The smallest level is 12 rows.** The paddle lane keeps its width on screen (58 units at 16 rows) while the paddle and ball keep theirs in cells, so on a smaller level the ball no longer fits between the paddle and the grid. The number follows from the ball and paddle sizes and the paddle's inset in `data/balance.tres` (the inset went from 24 to 18 units so that level 1 could be 12 rows).
- **Bigger levels are harder to defend.** The paddle and ball keep their size in cells, so on a bigger level the paddle covers less of the open side and the ball takes longer to cross the board. Paddle size and ball speed upgrades are the answer to that.
- **Arena Size makes every level bigger.** Each copy (3 at most; [upgrades.md](upgrades.md#the-list)) adds 4 rows to every level as a round is built (`Board.grow`), so 15 columns too, and the view zooms to fit as for a bigger level. The painted pattern tiles down into the new rows, so a column holds 2 more bricks a copy; the columns as painted keep their place, so first contact comes 1 to 3 beats sooner as the lane, fixed on screen, grows in units; `length` grows by the columns added, so the boss still comes in as far past the back wall and the round runs that many beats longer. The boss spans every row and grows with them, with the same HP and lump sum. Owned copies always apply: undoing one is the way back to a smaller arena. The level dialog's pictures and the Summary show the level at its own size.
- **The ceiling is 32 rows**, level 3 with Arena Size maxed (120 × 32, zoom 0.59): a brick draws 8.3 × 36.8 px and the ball 7.1 px. From 28 rows the lane would put the loss line on or left of the grid's edge, so it sits one column into the grid at least (`Round.loss_line`), and from 20 rows the combo's fire grows its cells with the field so a step costs no more (`ComboFire.MOST_HEIGHT`).

| Level | Name | Rows | Grid | Zoom |
|---|---|---|---|---|
| 1 | Columns | 12 | 45 × 12 | 1.58 |
| 2 | Pairs | 16 | 60 × 16 | 1.19 |
| 3 | Checkerboard | 20 | 75 × 20 | 0.95 |

```
 paddle   loss line           brick grid (rows × 3.75 columns wide)               back wall
   │          :  ┌──────────────────────────────────────────────────────────┐   │
   ▼          :  │                                                          │   ▼
  ║           :  │                                                          │
  ║ o         :  │                                                          │
                 └──────────────────────────────────────────────────────────┘
```

## Layouts

Legend: `█` = a brick (painted 1 HP), `.` = empty, `|` = paddle; past the grid's right edge, what waits off screen. Each drawing is the painted pattern at the start of a round; it then repeats to the moat and the boss, which fills every row (see the table above).

## Level 1: columns

45 × 12 (zoom 1.58), the smallest a level can be. Full-height columns of bricks, each 2 wide, 6 empty columns apart: painted at columns 34–35, 42–43 and 50–51, so the third starts off screen, past the back wall, and `repeat` 8 copies the last of them every 8 columns further right, to column 67. 36 bricks painted, 24 on screen at the start, all 1 HP painted; their HP runs from 1 at column 34 to 5 at column 67.

The first column walls off the others: the ball reaches them only through a hole it has broken.

```
   +---------------------------------------------+   (at the start: the third column waits off screen, and the pattern goes on)
   |..................................██......██.|.....██......██......██ ...
   |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
|  |..................................██......██.|.....██......██......██
|  |..................................██......██.|.....██......██......██
|  |..................................██......██.|.....██......██......██
|  |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
   |..................................██......██.|.....██......██......██
   +---------------------------------------------+
```

## Level 2: pairs

- 60 × 16 (zoom 1.19), the base size: 8 brick rows.
- Pairs of 1 HP bricks side by side, 2 columns of empty between pairs, on every other brick row from the top: brick rows 0, 2, 4 and 6 (rows 1 to 4 below), with an empty brick row under each.
- Brick rows 0 and 4 start at column 24; rows 2 and 6 are shifted 2 columns and start at column 26. Each row is painted to column 71 (12 pairs, the last 3 off screen) and goes on from there: `repeat` 4 copies the last pair every 4 columns further right, to column 83.
- Columns 0–23 are empty.
- 96 bricks painted, 72 on screen at the start, all 1 HP painted; their HP runs from 8 at column 24 to 32 at column 83.

```
   +------------------------------------------------------------+   (the pattern goes on past the back wall)
   |........................██..██..██..██..██..██..██..██..██..|██..██..██.. ...
   |........................██..██..██..██..██..██..██..██..██..|██..██..██..
   |............................................................|
   |............................................................|
   |..........................██..██..██..██..██..██..██..██..██|..██..██..██
   |..........................██..██..██..██..██..██..██..██..██|..██..██..██
   |............................................................|
|  |............................................................|
|  |........................██..██..██..██..██..██..██..██..██..|██..██..██..
|  |........................██..██..██..██..██..██..██..██..██..|██..██..██..
|  |............................................................|
   |............................................................|
   |..........................██..██..██..██..██..██..██..██..██|..██..██..██
   |..........................██..██..██..██..██..██..██..██..██|..██..██..██
   |............................................................|
   |............................................................|
   +------------------------------------------------------------+
```

## Level 3: checkerboard of squares

- 75 × 20 (zoom 0.95), the biggest level: 10 brick rows.
- A checkerboard of squares 8 columns wide and 2 brick rows tall (16 bricks each), 4 columns of squares by 5 rows, alternating filled and empty, the top left one filled. It covers columns 48–79 and the full height, so columns 75–79 wait off screen at the start.
- In front of it, columns 0–47 are empty. `repeat` 16 copies its back two columns of squares every 16 columns further right, to column 115, so the last column of squares, 112–115, is half a square wide.
- 10 filled squares × 16 bricks = 160 bricks painted (140 on screen at the start), all 1 HP painted; their HP runs from 75 at column 48 to 300 at column 115.
- It comes on in pairs of columns of squares from the front (see "The advance"): each pair's rear column steps into the holes of the front one, then the front one steps.

```
   +---------------------------------------------------------------------------+   (the pattern goes on past the back wall)
   |................................................████████........████████...|.....████████ ...
   |................................................████████........████████...|.....████████
   |................................................████████........████████...|.....████████
   |................................................████████........████████...|.....████████
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
|  |................................................████████........████████...|.....████████
|  |................................................████████........████████...|.....████████
|  |................................................████████........████████...|.....████████
|  |................................................████████........████████...|.....████████
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
   |........................................................████████........███|█████........
   |................................................████████........████████...|.....████████
   |................................................████████........████████...|.....████████
   |................................................████████........████████...|.....████████
   |................................................████████........████████...|.....████████
   +---------------------------------------------------------------------------+
```
