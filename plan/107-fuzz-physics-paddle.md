---
id: 107
title: Fix the physics fuzz failure: a ball's path goes into the paddle
status: done
kind: build
blocked_by: []
---

## Original ask
> (Runner, from 102's report.) `tests/run.sh test` fails on main: `fuzz_physics: a ball's path goes into a paddle: 1 times, first [" seed 8, 24 rows, 144/s: ball 1 at (-60.46823, 93.28316) (paddle)"]`. 102's implementer found it fails the same on the commit before 102.

## Intent
`tests/run.sh test` passes again, with the bug fixed at its cause rather than the check loosened, unless the check itself is wrong under the docs.

## Done when
- The commit that brought the failure in is named in Notes (suspects since 088: `c1846cb` 090, `d377808` 091, `c5c1909` 092, which lets a ball moving right pass through the paddle from behind, `2137ede` 102).
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Decided
- The docs are the spec (`docs/design/physics.md`): a ball moving left onto the paddle's face bounces; a ball moving right passes through the paddle from behind.

## Your call
- Whether the rules or the fuzz check is wrong, and the fix.

## Pointers
- `tests/cases/fuzz_physics.gd:208`, the check.
- `src/sim/collide.gd`, `src/sim/paddle.gd`, `src/sim/round.gd`.

## Feedback

## Notes
- The check was wrong, not the rules. Seed 8's ball was moving right (0.94, 0.34) through the paddle from behind with the Shield at 2 of 3 layers: the Shield had sent it back, which physics.md and Collide allow. `_inside`'s paddle test now skips a piece run moving right (`dirs[ball.id].x > 0`), as the sweep does.
- Brought in by `c5c1909` (092), which made the paddle pass a ball moving right while the check kept it solid; it showed up at `2137ede` (102), whose new `boss_rush.tres` changes the random upgrade draws, so seed 8 draws Shield. Checked in worktrees: fuzz_physics passes at `d377808`, `c5c1909` and `2e0737f` (094, the commit before 102), so 102's report that it failed before 102 was wrong.
- `tests/run.sh test`, `boot` and `bot check` pass.
