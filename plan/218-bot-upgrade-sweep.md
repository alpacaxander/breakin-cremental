---
id: 218
title: A bot sweep of end-of-round score against upgrades, at any rows, density and speed
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
A bot command that plays one level pattern at a given rows, density and speed with more and more upgrades, the brick and boss HP the same on every pattern, and records the end-of-round score at each step, so 219 can work out how fast the score grows with upgrades.

## Done when
- One command takes a pattern, rows, density and speed, and plays it at a rising series of upgrade sets, giving the median end-of-round coins (and its spread) at each.
- The HP is the same whatever the pattern, and the same series of upgrade sets is used for every pattern, so two patterns' results compare.
- It runs over several processes, as `bot sample` does, and has a check in `tests/run.sh bot check`.
- A new or updated level pattern can be swept with no change to the sweep itself.

## Decided
- See 211's Decided. Performance is the end-of-round score: the coins a round pays *(assumed)*.

## Your call
- The upgrade axis: how "more upgrades" is measured and stepped (coins spent along one fixed purchase order is the planner's suggestion, so every pattern sees the same upgrades in the same order).
- Which HP every pattern gets, and whether the level's number, which adds to every brick's pay, is held the same too.
- Seeds a step, and the output format.

## Pointers
- `tests/balance.gd` (the bot, its keys and modes), `src/sim/balance.gd`, `src/debug/phases.gd` (the phase table).
- CLAUDE.md "Commands" for `tests/run.sh bot ...`.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built: `tests/run.sh bot sweep level=<n or name> rows= density= speed=` (tests/balance.gd, THE SWEEP) plays `steps` (11) upgrade sets of `seeds` (20) rounds in one batch over the workers, printing and writing per set the copies, the coins and gold they cost, the ranks, each round's coins and the full summary (median, quartiles, min, max, kill share) to tests/out/bot/sweep.json. `bot check` sweeps level 1 at 2 sets; `Phases.path` is the new lookup `owned` now uses.
- Upgrade axis: the phase table's best-value path in today's key order (`strategy=`/`keys=` pick another), from fresh to after the last clear (101 copies), less Arena Size and Brick Density, which would change the rows and density being swept; set k owns the first k/(steps-1) of it, evenly in copies, with coins spent recorded so 219 can use either axis. It ends where the path ends; going past it to max ranks waits on a reason.
- HP: every pattern takes level 2's (March: front 25, back 50, boss 9000, what the five new patterns already have) and its number too, so a brick pays the same everywhere (`hp=<level>`, a general bot key, changes it). At it a fresh save scores 0 and the full order kills the boss on most patterns; `hp=1` gives a non-zero fresh score if 219 wants a log scale.
- Verified: `bot check` passes, `tests/run.sh test` passes, sweeps of level 1, stairs and teeth at rows 40 / density 50 / speed 40 run in a few seconds each.
