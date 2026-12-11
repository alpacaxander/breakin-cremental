# Levels

## Rules

- The arena is horizontal, with the **paddle on the left edge** moving up and down. The back wall is on the right. Ball and paddle behaviour is in [physics.md](physics.md).
- The layout is a grid of cells. Each cell is twice as tall as it is wide.
- Each brick is **1 column wide × 2 rows tall**.
- A **square** is a block of 4 columns × 2 rows, which is 4 bricks side by side. Because cells are twice as tall as wide, a square really is square on screen.
- Bricks have **HP**, the number of hits needed to destroy them. The default is 1. A brick's colour shows the hits it has left and changes each time it is hit (see [palette.md](../palette.md#brick-hp)). The three levels here use only 1 HP. 2, 3 and 4 are further colour steps, 4 the top one, a deep violet, and no level uses them yet.
- Every brick is a standard brick unless the level says otherwise.
- **Editable in Godot:** each level is its own scene, `levels/level_<n>.tscn`, and you paint its bricks in the editor. The scene's root is a TileMapLayer with a `title` and a `rows` field. One tile is one brick, and the tile set has a tile for each HP, with the number on it. The grid's edge is outlined, because the columns follow from the rows. To add a level, duplicate a scene under the next number.
- **Painted special bricks:** a level can paint a special brick. The 1 HP tile's alternatives in the tile set are a Power Brick (orange, `kind` `power`) and a Gold Brick (alternative 2, `kind` `gold`). A painted one is there every round, at any rank, on top of the ones the round rolls. Checkerboard paints 25 gold; Columns and Pairs paint standard bricks.
- **Aim marks:** a level can mark cells a skilled player aims the ball at, such as a gap that lets the ball behind a wall. Paint them with the tile set's fifth tile, the hollow one with a cross (`hp` 0, shown cyan in the editor), on empty cells. They are not bricks, and the game never shows them: only the balance bot reads them (`LevelData.aims`), and its better players aim at them instead of the middle of the bricks (`focus` in `tests/balance.gd`).
- A round whose score reaches the level's target clears it and unlocks the next level. Phases and end conditions are described in [overview.md](overview.md#level-phases).
- **Moving levels:** a level scene's `moves` lists groups of its bricks (`LevelMove`: the brick cells it holds, none meaning every brick an earlier group didn't take) and, for each, how many columns it steps toward the paddle (`by`), when first (`first`, in seconds of play) and how often after (`every`). A brick in no group stands still. A moving level may paint bricks right of the grid, off screen, to come into view. `repeat` (in columns) makes its pattern go on for ever: the bricks in the last `repeat` columns are copied every `repeat` columns further right as the level moves, so new bricks keep coming into view. All three levels move, and all three repeat. How a step plays is in `Round`'s MOVING LEVELS.
- **Look:** a level scene also picks its `tint` (violet, sea or rust, [palette.md](../palette.md#level-tints)) and its backdrop's `motif` (columns, pairs or checker), which steps with its bricks at half their distance ([art.md](../art.md#level-screen), "Backdrop"). Columns is violet with columns, Pairs sea with pairs, Checkerboard rust with checker.
- **Special bricks are rolled only on the grid:** on every level the special bricks a round picks go on level bricks in the arena at the start, never on one waiting off screen or a copy a repeating pattern makes later.
- Each level scene sets its `target`, set with the balance bot against the stages (see [design.md](../design.md#progression)) and not yet by hand: 40, 1,600 and 18,000 (2026-12-02 and 03, level 3's raised on 2026-12-10, `bot phases` and campaigns; see [upgrades.md](upgrades.md#the-demos-web), "What the bot measured"). Each level scene also sets `keys`, what its first clear pays: 1, 3 and 5.

## Arena size

Levels come in different sizes. The arena keeps the same shape and the same place on screen, and the view zooms to fit the level.

- **A level sets its row count.** The count is even, so 2-row bricks fill it.
- **Columns = rows × 4.** That keeps the grid's shape constant, and it always comes out to a whole number of columns.
- **The base size is 16 rows**, which gives 64 × 16. At that size a full column holds 8 bricks.
- **Zoom = 16 ÷ rows.** Everything inside the arena zooms together: bricks, ball, paddle, placeables and effects. The HUD and the rest of the UI don't zoom. The pixel rules are in [art.md](../art.md#arena-zoom).
- **The smallest level is 12 rows.** The paddle lane keeps its width on screen while the paddle and ball keep theirs in cells, so on a smaller level the ball no longer fits between the paddle and the grid. The number follows from the ball and paddle sizes and the paddle's inset in `data/balance.tres` (the inset went from 24 to 18 units so that level 1 could be 12 rows).
- **Bigger levels are harder to defend.** The paddle and ball keep their size in cells, so on a bigger level the paddle covers less of the open side and the ball takes longer to cross the board. Paddle size and ball speed upgrades are the answer to that.

| Level | Name | Rows | Grid | Zoom |
|---|---|---|---|---|
| 1 | Columns | 12 | 48 × 12 | 133% |
| 2 | Pairs | 18 | 72 × 18 | 89% |
| 3 | Checkerboard | 20 | 80 × 20 | 80% |

```
 paddle                 brick grid (rows × 4 columns wide)             back wall
   │  ┌────────────────────────────────────────────────────────────────┐ │
   ▼  │                                                                │ ▼
  ║   │                                                                │
  ║ o │                                                                │
      └────────────────────────────────────────────────────────────────┘
   HUD:  ⏱ 20.0   ● 0
```

## Layouts

Legend: `█` = 1 HP brick, `▓` = 2 HP brick, `.` = empty, `|` = paddle.

## Level 1: columns

48 × 12 (zoom 133%), the smallest a level can be. Full-height columns of bricks, each 2 wide, 6 empty columns apart, that go on for ever: painted at columns 34–35, 42–43 and 50–51, so the third starts off screen, past the back wall, and `repeat` 8 copies the last of them every 8 columns further right as the level moves. 36 bricks at the start.

Every brick is 1 HP. Target 40, a few more than the 36 bricks at the start, so a fresh save with no combo needs the third column too; set with the bot.

The first column walls off the others: the ball reaches them only through a hole it has broken.

The level moves as one group (`moves` in the scene: 1 column, first at 3 s, every 3 s): every level brick steps one column toward the paddle, so the third column comes into view on the third and fourth steps, and a new column every 8 steps after. A step pushes a placed item in its way (a placed brick, or a free-form item other than a Booster, and whatever that one then touches) a column too; Boosters stay. A step waits while a ball is in the way, and the level stops for good when a step would push anything into the paddle lane. Each step is shown in three beats (`docs/art.md`, "Moving level"): its bricks' paddle-side faces glow for 0.4 s before it, the picture slides a column over 0.12 s, a little behind the rules, and it lands with a small shake, squares and a low thunk. Not yet tuned: one column per 3 s was a first reading of "shift them forward".

```
   +------------------------------------------------+   (at the start: the third column waits off screen, and the pattern goes on)
   |..................................██......██....|██......██......██ ...
   |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
|  |..................................██......██....|██......██......██
|  |..................................██......██....|██......██......██
|  |..................................██......██....|██......██......██
|  |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
   |..................................██......██....|██......██......██
   +------------------------------------------------+
```

## Level 2: pairs

- 72 × 18 (zoom 89%): 9 brick rows, one more than the 16-row base, to fit a fifth row of pairs.
- Pairs of 1 HP bricks side by side, 2 columns of empty between pairs, on every other brick row from the top: brick rows 0, 2, 4, 6 and 8 (rows 1 to 5 below), with an empty brick row between each.
- Brick rows 0, 4 and 8 start at column 24; rows 2 and 6 are shifted 2 columns and start at column 26. Each row runs to the back wall (12 pairs) and on past it for ever: `repeat` 4 copies the last pair every 4 columns further right as the rows move.
- Columns 0–23 are empty.
- 120 bricks at the start, all 1 HP. Target 1,600, set with the bot: combos pay most of it.
- The rows move in two groups, each 4 columns (one pair) toward the paddle per step, every 5 s: rows 2 and 4 (brick rows 2 and 6) first at 3 s (3, 8, 13, 18 ...), rows 1, 3 and 5 (brick rows 0, 4 and 8) first at 5 s (5, 10, 15, 20 ...). A new pair comes into view at the back wall with each step.

```
   +------------------------------------------------------------------------+   (and on past the back wall for ever)
   |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
   |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
   |........................................................................|
   |........................................................................|
   |..........................██..██..██..██..██..██..██..██..██..██..██..██|..██
   |..........................██..██..██..██..██..██..██..██..██..██..██..██|..██
|  |........................................................................|
|  |........................................................................|
|  |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
|  |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
|  |........................................................................|
|  |........................................................................|
   |..........................██..██..██..██..██..██..██..██..██..██..██..██|..██
   |..........................██..██..██..██..██..██..██..██..██..██..██..██|..██
   |........................................................................|
   |........................................................................|
   |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
   |........................██..██..██..██..██..██..██..██..██..██..██..██..|██..
   +------------------------------------------------------------------------+
```

## Level 3: checkerboard of squares

- 80 × 20 (zoom 80%), the biggest level: 10 brick rows.
- A 10 × 10 checkerboard of squares (4 columns × 2 rows, 4 bricks each), alternating filled and empty, the top left one filled. It covers columns 48–87 and the full height, so it starts 8 columns past the back wall: its back two columns of squares wait off screen, and on screen it is square.
- In front of it, columns 0–47 are empty. It goes on for ever: `repeat` 8 copies its back two columns of squares, as standard bricks (the gold is not copied), every 8 columns further right as it moves, each copy stepping with the column it was copied from, so a new column of squares comes into view every 4 s.
- 50 filled squares × 4 bricks = 200 bricks at the start (160 on screen), all 1 HP. The squares on brick rows 0, 2, 4, 6 and 8 each have their second brick painted gold (25 Gold Bricks, every round, before Gold Brick is bought), so a round there on arrival pays more than a late level 2 round: without them it paid a quarter as much. Target 18,000, set with the bot: combos pay most of it.
- It moves a column of squares at a time (ten groups, one per column of squares), each 4 columns (one square) toward the paddle: the back one at 0.4 s, the next at 0.8 s, and so on to the front one at 4 s; then each again every 4 s. A column of squares that has stepped sits over the empty squares of the one in front, so the two never meet, until that one steps too; a column that would land on another's bricks (once the front ones stop at the paddle side) waits until they break. Set with the balance bot's phases: the first timing (every 11 s, the back one at 1 s) kept most of the board out of reach in a 20 s round, and every 4 s about doubles what a round pays on arrival.

```
   +--------------------------------------------------------------------------------+   (at the start: two columns of squares wait off screen, and the pattern goes on)
   |................................................████....████....████....████....|████.... ...
   |................................................████....████....████....████....|████....
   |....................................................████....████....████....████|....████
   |....................................................████....████....████....████|....████
   |................................................████....████....████....████....|████....
   |................................................████....████....████....████....|████....
   |....................................................████....████....████....████|....████
   |....................................................████....████....████....████|....████
|  |................................................████....████....████....████....|████....
|  |................................................████....████....████....████....|████....
|  |....................................................████....████....████....████|....████
|  |....................................................████....████....████....████|....████
   |................................................████....████....████....████....|████....
   |................................................████....████....████....████....|████....
   |....................................................████....████....████....████|....████
   |....................................................████....████....████....████|....████
   |................................................████....████....████....████....|████....
   |................................................████....████....████....████....|████....
   |....................................................████....████....████....████|....████
   |....................................................████....████....████....████|....████
   +--------------------------------------------------------------------------------+
```
