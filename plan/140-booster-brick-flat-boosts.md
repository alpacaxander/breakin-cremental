---
id: 140
title: The booster brick, and flat boosts with no cap
status: ready
kind: build
parent: 133
blocked_by: [139]
---

## Original ask
> Lets bring back the booster brick for speed.

> Remove this rule. The boost & boss rush should be flat increases to the ball speed with no cap.

## Intent
The booster brick returns as a brick kind made by chance: a ball passes through it, gains a flat amount of speed and the brick loses 1 HP, breaking at 0. Boss Rush becomes a flat increase too, and neither has a cap any more.

## Done when
- Booster (the chance a brick is made a booster) and Booster Speed exist as upgrades, on today's web provisionally; a booster brick is made by its roll, lemon, passes the ball through, boosts it by a flat amount and loses 1 HP a pass.
- Boss Rush adds a flat amount a hit; `boost_cap` is gone; the Return Lane still caps an inbound ball.
- The arena and Fx draw the booster brick; a shot of it in `tests/shots/`.
- Rules checks in `tests/cases/`; `test`, `boot`, `bot check` pass; docs match.

## Decided
- See 133 (the booster brick and ball speed lines).

## Your call
- The flat amounts, how a pass-through resolves in the sweep, its look beyond being lemon (it is not yet seen by the user: list it in Notes).

## Pointers
- `git show 26bff0c` (035: the old gate booster) and `git show 75ef87c` (081: its cut) for what can be reused.
- `src/sim/round.gd` (`_make`'s kind rolls, ONE BOUNCE, `boss_boost`), `src/sim/collide.gd`, `src/sim/ball.gd`, `data/balance.tres`.
- `docs/palette.md`, `src/ui/palette.gd`, `docs/art.md`.
- `src/autoload/progress.gd` (`Progress.GONE` still lists the old `booster` and `booster_speed` ids for the save refund: reusing those ids clashes with it).
