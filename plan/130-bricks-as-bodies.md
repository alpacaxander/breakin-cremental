---
id: 130
title: Bricks as bodies on a square grid
status: running
kind: build
parent: 129
blocked_by: [128]
cleanup: simplify
---

## Original ask
> There are a lot of new work related to new types of bricks [...] We currently don't handle this with the different brick shapes & the boss.

See 129.

## Intent
Make a brick of any shape a first-class thing in the rules, so the shapes in flight and on the backlog (128's 1×1, 2×2 and 4×4 explosives, Vault squares, Fracture pieces, the boss, later Moss squares and the diagonal brick) are each one body, not pieces sharing a brick or one brick stored in many cells. Play is unchanged.

## Done when
- The board holds bodies addressed on 16 × 16 squares; each body has its own footprint (squares), HP and kind, and the boss, a Vault's squares, a Fracture piece and each of 128's explosive sizes are each one body.
- The ponytails this retires are gone: "a cell holds one Brick, so its pieces share one" (`src/sim/brick.gd`), and Fracture/Vault `pieces` and `span` as a stand-in for smaller bricks.
- A body can have a footprint that isn't a rectangle (a rules test builds one, as 127's diagonal would, and a ball bounces off it and breaks it).
- Play is the same as before: `tests/run.sh test` (rules, contracts, both fuzzes), `boot`, `bot check` and `shots level` pass, and a bot batch on each level pays and clears within noise of before.
- `docs/architecture.md` and the "Every `cell`" contract in `src/sim/board.gd` describe the new addressing.

## Decided
- From 129: bodies of any shape must be able to sit anywhere on the field, the gaps of a level's pattern included.

## Your call
- Whether signals and the view take squares, bodies or both; how a footprint is stored; whether `Brick` is renamed.
- How hits, blasts and sweeps find a body (`bricks_in`, `brick_rects`, `Collide`).
- Whether moving-level groups (`Brick.group`) stay as they are for now; 132 replaces them.

## Pointers
- `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/collide.gd`, `src/sim/round.gd` (FRACTURE, VAULTS, THE BOSS, `_make`, `_vault`, `_piece`, `_fracture`, `bricks_in` callers).
- `src/level/arena.gd`, `src/level/fx/fx.gd`: draw bricks from the board.
- `plan/128-explosive-brick-sizes.md` Notes: how its sizes were fitted onto the cell model.
- `tests/cases/rules.gd`, `tests/cases/contracts.gd`, `tests/cases/fuzz_logic.gd`, `tests/cases/fuzz_physics.gd`.

## Feedback

## Notes
