---
id: 139
title: Boss Damage, Boss Slow, Execute, Opener and Deep Strike
status: done
kind: build
parent: 133
blocked_by: [138]
---

## Original ask
> Some later upgrades in this level are plus a percent damage against bosses (25%) and hitting a boss slows it down by a small amount (slow the entire field by ~0.1s for the current wave / cycle).

> Execute, openner, deep strike are good.

## Intent
Five new upgrades: Boss Damage (+25% damage to the boss a copy), Boss Slow (a ball's hit on the boss delays the field's current cycle by about 0.1 s, at most once a cycle), and three conditional damages, Execute (bricks below half HP), Opener (the first hit on an undamaged brick) and Deep Strike (grows with how far into the field the brick stands). Each tallies its own damage.

## Done when
- The five upgrades exist as files in `data/upgrades/` with 134's numbers, as nodes on today's web (placed provisionally; 142 lays the web out), and work in a round as 134's docs say.
- Their extra damage shows in the round's damage by source.
- A rules check for each in `tests/cases/`.
- `test`, `boot`, `bot check` pass; docs match.

## Decided
- See 133 ("Upgrades and resources").

## Your call
- How Boss Slow delays the cycle in `LevelMove`/`Round`; where the five sit on today's web until 142.

## Pointers
- `src/sim/round.gd` (hits, the advance, `_sort`), `src/sim/level_move.gd`, `src/sim/balance.gd`, `data/balance.tres`.
- `src/hub/web.tscn`, `tests/cases/contracts.gd` (the web's pairs).

## Notes
- Five upgrade files at 134's numbers, five Balance stats, `Brick.depth` (set in `_make`, the HP's clamped column). A ball's hit (`Round._bounce`) deals base × (1 + Execute + Opener + Deep Strike) × crit, × (1 + Boss Damage) on the boss; `hit_brick` takes a dictionary of extra shares (replacing `crit_share`), tallied under `Round.EXTRAS` (crit, execute, opener, deep_strike, boss). Rules checks in `rules.gd` `_bonuses`.
- Decided: procs' base excludes Boss Damage (bricks.md lists only crit, conditional bonus and Combo Damage as carried); Execute and Opener also apply on the boss, Deep Strike not (depth 0).
- Boss Slow (`Round._hold`): on a ball's boss hit, once per cycle (flag reset in `_sort`), every pending `next_at`, `_advance_at` and `_cycle_at` move back `boss_slow` s; `LevelMove` untouched. A hit before the first cycle holds that one.
- Web (provisional): Boss Damage (-3, 2) off Ball Speed, then Opener (-3, 4), Execute (-3, 6), Deep Strike (-3, 8) in a column; Boss Slow (-9, -4) off Recovery. Icons reuse glyphs as placeholders.
- `bot check`'s damage-by-source verdict now unions seeds 7–10: with 40 Boss Damage copies seed 7 kills the boss before any explosive brick breaks.
