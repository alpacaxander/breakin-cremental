---
id: 153
title: Bricks of 1 to 4 squares, with the odd kinds placed into the pattern
status: done
kind: build
parent: 133
blocked_by: [148, 150, 154]
cleanup: simplify
---

## Original ask
> We need a way to make bricks iregular and fit some odd bricks which are currently allowed outside the normal bricks to be put into the normal brick pattern. I figure we have the squares that bricks are made of should be populated with all the brick types that can spawn in them & normal bricks size 4, 3, 2 with a bias for size 3, then fill remaining squares with size 1 bricks. This means we should make a brick pay 1 per size.

## Intent
Bricks become irregular. The odd kinds that today sit outside the normal bricks are placed into the pattern itself. The pattern's squares are filled in three passes:
1. every brick kind that can spawn in them;
2. normal bricks of size 4, 3 and 2, mostly size 3;
3. size 1 bricks in whatever squares are left.

A brick pays its size plus its level (148).

## Done when
- A level is built by those three passes, and a test checks that every square of the pattern is filled once.
- A normal brick is 4, 3, 2 or 1 squares, size 3 the most common of the first three.
- A brick pays its size plus its level, under 148's rule.
- `docs/design/bricks.md` and `docs/design/levels.md` describe it, and the shots show the three levels.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Pay is size + level, times the combo (148).

## Your call
- The bias numbers, and how HP divides among a brick's squares *(assumed: by share, as an explosive brick's HP is today)*.

## Pointers
- `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/round.gd` (how bricks are made and rolled), `levels/level.gd`, `levels/level_*.tscn`.
- `docs/design/bricks.md` ("Brick HP", "Explosive bricks", Vaults), `docs/design/levels.md`, `docs/art.md` (brick drawing).

## Feedback

## Notes
- **Changed:** `Round._fill` fills the squares of the painted bricks made at once (build, each `_repeat`, each throw) in three passes: `_odd` (each painted brick, paddle side first, rolls explosive, splitter, shove, booster, then Vault; a splitter, shove or booster is its own 1 x 4, an explosive or Vault reaches toward the paddle), `_normal` (sizes from `Round.NORMAL` = [4, 3, 3, 2], falling to the next smaller where none fits; shapes `Round.SHAPES`: 1x4, 2x2, 4x1 / 1x3, 3x1 / 1x2, 2x1, top left corner on the first free square), then 1 x 1s. Removed `_cut`, `_cuts`, `_plain`, `_open`, `_place`, `_now`. Pay was already squares (at most 4) + level from 148, so a cut brick pays its size + level.
- **Your call:** HP by share, a quarter of the painted brick's a square, so the field's HP is what was painted. Shapes are rectangles only, upright or flat, so drawing and collision are unchanged; L/T shapes would need `LevelArena._draw_bricks` to draw by rect. The odd kinds still roll per painted brick at their old chances; the Vault now rolls per painted brick (4%) instead of per column and sits in the pattern, which on the 3-wide groups of levels 1 and 2 only the back column has room for. Thrown bricks are cut too, but bring no Vault.
- **Hand-built boards:** a new `Board.cut` (set by `Levels.read` only) cuts; a board built by hand keeps every brick no kind took whole, so the rules tests' 1 x 4 cells hold. Measured on the three levels: bricks average 2.8 squares, about 1.4 to a painted brick, so pay a round rises (levels.md's arithmetic line). No bot rerun.
- **Checks:** `tests/cases/levels.gd` `_filled` (every square filled once vs. the uncut build, HP conserved, sizes 1 to 4 with 3 the most common, a size-3 break pays 3 + level, every odd kind in the pattern); the throws check is now by square; `rules` explosive and Vault checks go through `_odd`/`_vault`. `test`, `boot`, `bot check` and `shots level` pass; the shots of the three levels (`play_fresh`, `play_mid_2`, `play_arena_3_1`, `play_explosives`, `play_vault`) show the cut bricks. Also updated architecture.md and art.md's brick rows.
