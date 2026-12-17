---
id: 140
title: The booster brick, and flat boosts with no cap
status: done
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

## Notes
- Built: `Ball.boost` is now flat units/s (speed = `ball_speed + boost`, no cap; `boost_cap` and `Round.set_boost` gone); Boss Rush adds 10 a copy. Booster (`booster_chance`, 2%/copy) and Booster Speed (`booster_boost`, 25 base + 25/copy) are new ids, not the old `booster`/`booster_speed` in `Progress.GONE`; prices from upgrades.md (10,000 / 15,000, ×8, 5 copies); Boss Rush keeps its old price until 142. Provisional web nodes: Booster (2, 6) off Boss Rush, Booster Speed (4, 6) off it; the hub's Right-from-BossRush check now lands on Booster. Icons are placeholders (the Booster glyph with grow and fast badges).
- Flat amounts: the docs' (Boss Rush 10, booster 25 + 25); a booster has 3 HP (`Round.BOOSTER_HITS`), worth its column's HP over 3, rolled after shove and before Fracture.
- Pass-through: in `_move`, a sweep hit on a booster advances the ball to the face it met, adds the boost, calls `hit_brick` (Cause.BALL, 1 HP) and continues on the same line, with no bounce, proc, crit or Frag spend; `Ball.through` (cleared by `put`) keeps the sweep from meeting it again until the ball turns. The physics fuzz now treats boosters as passable.
- Look (not yet seen by the user): lemon (`Palette.BOOSTER` = SPEED) with its HP hole and a dashed line down its middle in the background colour (`LevelArena.BOOSTER_DASH`, 6 units); Fx picks up the lemon through `Palette.brick`. Shot: `tests/shots/level.gd` `play_boosters`; the white checks pass with boosters on maxed saves.
- `test`, `boot`, `bot check` and `shots level contracts fx` pass.
