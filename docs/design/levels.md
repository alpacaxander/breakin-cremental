# Levels

## Rules

- The arena is horizontal, with the **paddle on the left edge** moving up and down. The back wall is on the right. Ball and paddle behaviour is in [physics.md](physics.md).
- The layout is a grid of cells. Each cell is twice as tall as it is wide.
- Each brick is **1 column wide × 2 rows tall**.
- A **square** is a block of 4 columns × 2 rows, which is 4 bricks side by side. Because cells are twice as tall as wide, a square really is square on screen.
- Bricks have **HP**, the number of hits needed to destroy them. The default is 1. A brick's colour shows the hits it has left and changes each time it is hit (see [palette.md](../palette.md#brick-hp)). The three levels here use only 1 HP. 2, 3 and 4 are further colour steps, 4 the top one, a deep violet, and no level uses them yet.
- Every brick is a standard brick unless the level says otherwise.
- **Editable in Godot:** each level is its own scene, `levels/level_<n>.tscn`, and you paint its bricks in the editor. The scene's root is a TileMapLayer with a `title` and a `rows` field. One tile is one brick, and the tile set has a tile for each HP, with the number on it. The grid's edge is outlined, because the columns follow from the rows. To add a level, duplicate a scene under the next number.
- **Painted special bricks:** a level can paint a special brick. The tile set's orange alternative of the 1 HP tile is a Power Brick (the tile's `kind` is `power`). A painted one is there every round, at any rank, on top of the ones the round rolls. No level uses this now; the three demo levels paint standard bricks.
- **Aim marks:** a level can mark cells a skilled player aims the ball at, such as a gap that lets the ball behind a wall. Paint them with the tile set's fifth tile, the hollow one with a cross (`hp` 0, shown cyan in the editor), on empty cells. They are not bricks, and the game never shows them: only the balance bot reads them (`LevelData.aims`), and its better players aim at them instead of the middle of the bricks (`focus` in `tests/balance.gd`).
- A round whose score reaches the level's target clears it and unlocks the next level. Phases and end conditions are described in [overview.md](overview.md#level-phases).
- Each level scene sets its `target`, to be set with the balance bot's campaign against the stages (see [design.md](../design.md#progression)) and then by hand. The three layouts are new and their targets untuned: level 1 is 36 (its brick count), level 2 is 64 (its brick count) and level 3 is 600 (three times its 200 bricks). Every bot measurement in the docs was taken on earlier layouts.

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
| 1 | Three Columns | 12 | 48 × 12 | 133% |
| 2 | Pairs | 16 | 64 × 16 | 100% |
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

## Level 1: three columns

48 × 12 (zoom 133%), the smallest a level can be. Three full-height columns of bricks, each 2 wide, 6 empty columns apart: columns 34–35, 42–43 and 50–51, so the last starts off screen, past the back wall. That is 3 × 2 × 6 = 36 bricks.

Every brick is 1 HP. That is 36 hits to clear. Target 36, not yet tuned.

The first column walls off the other two: the ball reaches them only through a hole it has broken.

The level moves: every 3 s of play (`shift_every` in the scene) every level brick steps one column toward the paddle, so the last column comes into view on the third and fourth steps. A step pushes a placed item in its way (a Wall Segment, a Splitter or a placed brick, and whatever that one then touches) a column too; Boosters and areas stay. A step waits while a ball is in the way, and the level stops for good when a step would push anything into the paddle lane. Each step is shown in three beats (`docs/art.md`, "Moving level"): its bricks' paddle-side faces glow for 0.4 s before it, the picture slides a column over 0.12 s, a little behind the rules, and it lands with a small shake, squares and a low thunk. Not yet tuned: one column per 3 s was a first reading of "shift them forward".

```
   +------------------------------------------------+   (at the start: the last column waits off screen)
   |..................................██......██....|██
   |..................................██......██....|██
   |..................................██......██....|██
   |..................................██......██....|██
|  |..................................██......██....|██
|  |..................................██......██....|██
|  |..................................██......██....|██
|  |..................................██......██....|██
   |..................................██......██....|██
   |..................................██......██....|██
   |..................................██......██....|██
   |..................................██......██....|██
   +------------------------------------------------+
```

## Level 2: pairs

- 64 × 16. 8 brick rows.
- Pairs of 1 HP bricks side by side, 2 columns of empty between pairs, on every other brick row from the top: brick rows 0, 2, 4 and 6, with an empty brick row under each.
- Brick rows 0 and 4 start at column 24; rows 2 and 6 are shifted 2 columns and start at column 26. Each row has 8 pairs, so the pattern covers columns 24–55.
- Columns 0–23 are empty, and so are 56–63 at the back wall.
- 64 bricks, all 1 HP: 64 hits to clear. Target 64, not yet tuned.

```
   +----------------------------------------------------------------+
   |........................██..██..██..██..██..██..██..██..........|
   |........................██..██..██..██..██..██..██..██..........|
   |................................................................|
   |................................................................|
   |..........................██..██..██..██..██..██..██..██........|
   |..........................██..██..██..██..██..██..██..██........|
|  |................................................................|
|  |................................................................|
|  |........................██..██..██..██..██..██..██..██..........|
|  |........................██..██..██..██..██..██..██..██..........|
   |................................................................|
   |................................................................|
   |..........................██..██..██..██..██..██..██..██........|
   |..........................██..██..██..██..██..██..██..██........|
   |................................................................|
   |................................................................|
   +----------------------------------------------------------------+
```

## Level 3: checkerboard of squares

- 80 × 20 (zoom 80%), the biggest level: 10 brick rows.
- A 10 × 10 checkerboard of squares (4 columns × 2 rows, 4 bricks each), alternating filled and empty, the top left one filled. It covers columns 30–69 and the full height, so on screen it is square.
- In front of it, columns 0–29 are empty; behind it, columns 70–79.
- 50 filled squares × 4 bricks = 200 bricks, all 1 HP: 200 hits to clear. Target 600, not yet tuned.

```
   +--------------------------------------------------------------------------------+
   |..............................████....████....████....████....████..............|
   |..............................████....████....████....████....████..............|
   |..................................████....████....████....████....████..........|
   |..................................████....████....████....████....████..........|
   |..............................████....████....████....████....████..............|
   |..............................████....████....████....████....████..............|
   |..................................████....████....████....████....████..........|
   |..................................████....████....████....████....████..........|
|  |..............................████....████....████....████....████..............|
|  |..............................████....████....████....████....████..............|
|  |..................................████....████....████....████....████..........|
|  |..................................████....████....████....████....████..........|
   |..............................████....████....████....████....████..............|
   |..............................████....████....████....████....████..............|
   |..................................████....████....████....████....████..........|
   |..................................████....████....████....████....████..........|
   |..............................████....████....████....████....████..............|
   |..............................████....████....████....████....████..............|
   |..................................████....████....████....████....████..........|
   |..................................████....████....████....████....████..........|
   +--------------------------------------------------------------------------------+
```
