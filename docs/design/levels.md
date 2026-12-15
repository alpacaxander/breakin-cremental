# Levels

## Rules

- The arena is horizontal, with the **paddle on the left edge** moving up and down. The back wall is on the right. Ball and paddle behaviour is in [physics.md](physics.md).
- The layout is a grid of cells. Each cell is twice as tall as it is wide.
- Each brick is **1 column wide × 2 rows tall**.
- A **square** is a block of 4 columns × 2 rows, which is 4 bricks side by side. Because cells are twice as tall as wide, a square really is square on screen.
- Bricks have **HP**, the number of hits needed to destroy them. The default is 1. HP shows as a hole in the brick that grows with each hit; a brick's colour is its kind, not its HP ([art.md](../art.md#level-screen)). The three levels paint only 1 HP bricks.
- Every brick is a standard brick unless the level says otherwise. The special bricks are placed as the round is built, across the whole level, by counts and chances ([bricks.md](bricks.md#placing-special-bricks)), again every round, a Retry included.
- **Painted in Godot:** each level is its own scene, `levels/level_<n>.tscn`, and you paint its bricks in the editor. The scene's root is a TileMapLayer with a `title` and a `rows` field. One tile is one brick, and the tile set has a tile for each HP, with the number on it. The grid's edge is outlined, because the columns follow from the rows. To add a level, duplicate a scene under the next number. The painted bricks are the level's phase 1 pattern; the round builds the rest from it (see "Building a level").
- **Painted special bricks:** a level can paint a special brick. The 1 HP tile's alternative 2 is a Gold Brick (`kind` `gold`). A painted one is there every round, at any rank, on top of the ones the round places, and the pattern's copies of it are standard bricks. Checkerboard paints 25 gold; Columns and Pairs paint standard bricks.
- **Aim marks:** a level can mark cells a skilled player aims the ball at, such as a gap that lets the ball behind a wall. Paint them with the tile set's fifth tile, the hollow one with a cross (`hp` 0, shown cyan in the editor), on empty cells. They are not bricks, and the game never shows them: only the balance bot reads them (`LevelData.aims`), and its better players aim at them instead of the middle of the bricks (`focus` in `tests/balance.gd`). No level marks any yet.
- **Winning:** killing the boss clears the level and unlocks the next one. Each level scene sets `keys`, what its first clear pays: 1, 3 and 5. A board with no boss (the bot's and the tests' own) clears when every level brick is broken. Phases and end conditions are in [overview.md](overview.md#level-phases).
- **Look:** a level scene also picks its `tint` (violet, sea or rust, [palette.md](../palette.md#level-tints)) and its backdrop's `motif` (columns, pairs or checker), which steps with its bricks at half their distance ([art.md](../art.md#level-screen), "Backdrop"). Columns is violet with columns, Pairs sea with pairs, Checkerboard rust with checker.

## Building a level

The whole level is built when the round starts, so every brick is known up front:

- **Phase 1** is the painted pattern, repeated: `repeat` (in columns) copies the level bricks in the painted pattern's last `repeat` columns every `repeat` columns further right, up to the end distance `length` (in painted columns). Copies are made as the field moves up, so new bricks keep coming into view at the back wall.
- **The moat:** the copies stop 4 columns (`Board.MOAT`) short of `length`, across the whole height, so nothing stands above, below or behind the boss.
- **Phase 2** is the boss: one brick at column `length` that spans every brick row, top wall to bottom wall, and is as wide as it is tall: `rows` × 2 columns (`Board.boss_size()`). That is 24 × 6 brick cells (384 units square) on Columns, 32 × 8 (512) on Pairs and 40 × 10 (640) on Checkerboard. Nothing gets past it above or below, and the field ends at its back: the back wall rides on it once that is nearer than the grid's edge.

## The advance

- **There is no timer.** The whole field, the boss included, steps one column (16 units) toward the paddle on a fixed beat set per level: Columns every 1.0 s, Pairs every 1.2 s, Checkerboard every 0.8 s. No upgrade changes it; only a Knockback Brick pushes the field back or pauses it ([bricks.md](bricks.md#special-bricks)). The field stands still while a ball waits on the paddle for its launch.
- In the scene this is `moves`: one `LevelMove` holding every brick, with `by` 1 column, `first` and `every` both the beat. The rules still take several groups, each its own bricks and beat, but no level uses more than one.
- **A step waits for balls.** While a ball is in the way of a brick about to move, or of the back wall riding on the boss, the step waits and goes as soon as the way is clear; the beat keeps its time. Once it has waited 2 s (`Round.ADVANCE_WAIT`) it goes anyway and carries the balls and shots in its way a column toward the paddle, so a round with hundreds of balls still ends.
- Each step is shown in three beats ([art.md](../art.md#effects), "Moving level"): the bricks' paddle-side faces glow for 0.4 s before it, the picture slides a column over 0.12 s, a little behind the rules, and it lands with a small shake, squares and a low thunk.
- **The loss line** is about 4 brick widths right of the paddle's face: on the first column boundary at least 64 units from it, so the advance brings a brick right onto it. A level brick, the boss included, whose paddle-side face stands on the line has touched it, and the round goes on; the step that would carry one past it crosses the line, and the round is lost. The line is danger red, 2 px wide, and fades in as the nearest level brick comes within 64 units of it.
- **The back wall** stays at the grid's edge until the boss's back face is nearer, then rides on it, knockbacks included. The top and bottom walls end at it, and the screen's tint shows behind it.

## The boss

- It joins the field like any brick and advances with it. It can be hit as soon as a ball reaches it: nothing has to be cleared first.
- Every kind of damage hurts it as it hurts a brick (ball hits, pierce, Zap, Blast, cannon shots), once per hit: a blast or a Zap over several of its cells hurts it once.
- It is drawn as one deep violet square; its HP shows only as its hole. It is never a special brick.
- Each scene sets `boss_hp`, the level's damage check and the main number to balance, and `boss_pay`, the lump sum in points its kill pays, flat, never multiplied by the combo (see [overview.md](overview.md#coins)). Its killing hit also scores 1 point as a hit. The HP is a guess, not measured: the lump sums are the old coin targets, so a win pays about double a loss.

| What | Level 1 Columns | Level 2 Pairs | Level 3 Checkerboard |
|---|---|---|---|
| Step (one column) | 1.0 s | 1.2 s | 0.8 s |
| Front starts at column | 34 | 24 | 48 |
| Pattern ends; moat; boss (columns) | 67; 68–71; 72–95 | 83; 84–87; 88–119 | 115; 116–119; 120–159 |
| Boss in view, at the line (untouched field) | ~28 s, ~68 s | ~35 s, ~101 s | ~37 s, ~93 s |
| Back wall on its back (untouched field) | ~52 s | ~73 s | ~69 s |
| Boss HP (`boss_hp`) | 25 | 125 | 150 |
| Lump sum (`boss_pay`, points) | 40 | 1,600 | 18,000 |

## Arena size

Levels come in different sizes. The arena keeps the same shape and the same place on screen (the grid is 1140 × 608 px at (110, 94)), and the view zooms to fit the level.

- **A level sets its row count.** The count is a multiple of 4.
- **Columns = rows × 3.75.** That keeps the grid's shape constant, and with rows a multiple of 4 it always comes out to a whole number of columns.
- **The base size is 16 rows**, which gives 60 × 16. At that size a full column holds 8 bricks.
- **Zoom = 1.1875 × 16 ÷ rows** screen pixels per unit (`Board.SCALE` is the 1.1875), so a 16-row level has whole-pixel 19 × 38 cells. Everything inside the arena zooms together: bricks, ball, paddle, items and effects. The HUD and the rest of the UI don't zoom. The pixel rules are in [art.md](../art.md#arena-zoom).
- **The smallest level is 12 rows.** The paddle lane keeps its width on screen (58 units at 16 rows) while the paddle and ball keep theirs in cells, so on a smaller level the ball no longer fits between the paddle and the grid. The number follows from the ball and paddle sizes and the paddle's inset in `data/balance.tres` (the inset went from 24 to 18 units so that level 1 could be 12 rows).
- **Bigger levels are harder to defend.** The paddle and ball keep their size in cells, so on a bigger level the paddle covers less of the open side and the ball takes longer to cross the board. Paddle size and ball speed upgrades are the answer to that.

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

Legend: `█` = 1 HP brick, `.` = empty, `|` = paddle; past the grid's right edge, what waits off screen. Each drawing is the painted pattern at the start of a round; it then repeats to the moat and the boss, which fills every row (see the table above).

## Level 1: columns

45 × 12 (zoom 1.58), the smallest a level can be. Full-height columns of bricks, each 2 wide, 6 empty columns apart: painted at columns 34–35, 42–43 and 50–51, so the third starts off screen, past the back wall, and `repeat` 8 copies the last of them every 8 columns further right, to column 67. 36 bricks painted, 24 on screen at the start, all 1 HP.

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
- 96 bricks painted, 72 on screen at the start, all 1 HP.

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
- A 10 × 10 checkerboard of squares (4 columns × 2 rows, 4 bricks each), alternating filled and empty, the top left one filled. It covers columns 48–87 and the full height, so columns 75–87 wait off screen at the start.
- In front of it, columns 0–47 are empty. `repeat` 8 copies its back two columns of squares, as standard bricks (the gold is not copied), every 8 columns further right, to column 115.
- 50 filled squares × 4 bricks = 200 bricks painted (135 on screen at the start), all 1 HP. The squares on brick rows 0, 2, 4, 6 and 8 each have their second brick painted gold (25 Gold Bricks, every round, before Gold Brick is bought), so a round there on arrival pays more than a late level 2 round.

```
   +---------------------------------------------------------------------------+   (the pattern goes on past the back wall)
   |................................................████....████....████....███|█....████.... ...
   |................................................████....████....████....███|█....████....
   |....................................................████....████....████...|.████....████
   |....................................................████....████....████...|.████....████
   |................................................████....████....████....███|█....████....
   |................................................████....████....████....███|█....████....
   |....................................................████....████....████...|.████....████
   |....................................................████....████....████...|.████....████
|  |................................................████....████....████....███|█....████....
|  |................................................████....████....████....███|█....████....
|  |....................................................████....████....████...|.████....████
|  |....................................................████....████....████...|.████....████
   |................................................████....████....████....███|█....████....
   |................................................████....████....████....███|█....████....
   |....................................................████....████....████...|.████....████
   |....................................................████....████....████...|.████....████
   |................................................████....████....████....███|█....████....
   |................................................████....████....████....███|█....████....
   |....................................................████....████....████...|.████....████
   |....................................................████....████....████...|.████....████
   +---------------------------------------------------------------------------+
```
