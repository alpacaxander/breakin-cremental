---
id: 153
title: Bricks of 1 to 4 squares, with the odd kinds placed into the pattern
status: draft
kind: build
parent: 133
blocked_by: [148, 150]
cleanup: simplify
---

## Original ask
> We need a way to make bricks iregular and fit some odd bricks which are currently allowed outside the normal bricks to be put into the normal brick pattern. I figure we have the squares that bricks are made of should be populated with all the brick types that can spawn in them & normal bricks size 4, 3, 2 with a bias for size 3, then fill remaining squares with size 1 bricks. This means we should make a brick pay 1 per size.

## Intent
Bricks become irregular. The odd kinds that today sit outside the normal bricks are placed into the pattern itself. The pattern's squares are filled in three passes:
1. every brick kind that can spawn in them;
2. normal bricks of size 4, 3 and 2, mostly size 3;
3. size 1 bricks in whatever squares are left.

A brick pays 1 per square of its size.

## Done when
- A level is built by those three passes, and a test checks that every square of the pattern is filled once.
- A normal brick is 4, 3, 2 or 1 squares, size 3 the most common of the first three.
- A brick pays 1 per square, under 148's rule.
- `docs/design/bricks.md` and `docs/design/levels.md` describe it, and the shots show the three levels.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Pay per size, as above (see 148 for how it combines with the level).

## Your call
- The bias numbers, and how HP divides among a brick's squares *(assumed: by share, as an explosive brick's HP is today)*.

## Pointers
- `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/round.gd` (how bricks are made and rolled), `levels/level.gd`, `levels/level_*.tscn`.
- `docs/design/bricks.md` ("Brick HP", "Explosive bricks", Vaults), `docs/design/levels.md`, `docs/art.md` (brick drawing).

## Feedback

## Notes
