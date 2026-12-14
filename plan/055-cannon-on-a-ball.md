---
id: 055
title: A Cannon never sets up on top of a ball
status: running
kind: build
parent: 027
---

## Original ask
> Start the runner and do all this work in main.

(Raised by the runner: ticket 039's implementer found that a Cannon (ticket 038) can set itself up on top of a ball, and made a fuzz check accept it rather than fix the game.)

## Intent
A Cannon that lands where a ball is should not trap, overlap or lose the ball, and the fuzz check that 039 loosened goes back to strict *(assumed: the runner's reading of a bug report, not the user's words)*.

## Done when
- A Cannon setting up where a ball is leaves the ball moving and free, in play and in the rules.
- The fuzz check 039 loosened for this case is strict again and passes.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.

## Your call
- The fix: the ball is pushed out, the Cannon waits or shifts, or the ball bounces off as it would off any solid.

## Pointers
- `plan/039-power-queue.md`, Notes — what 039 found and how it loosened the check.
- `src/sim/round.gd` — `_move_cannons` and the Cannon's setup.
- `tests/cases/fuzz_logic.gd`, `tests/cases/fuzz_physics.gd` — the loosened check.

## Feedback

## Notes
