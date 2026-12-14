---
id: 055
title: A Cannon never sets up on top of a ball
status: done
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
- Call: the Cannon waits. In `Round._move_cannons` a Cannon at its set-up spot that overlaps a ball (its rect grown by `Collide.SKIN`) stays in `falling`, not solid, and is checked again each step; it sets up once no ball overlaps it. Adding hits to a standing Cannon on its line doesn't wait (nothing new turns solid). Recorded in redesign.md as (055).
- The fuzz_physics `under_cannon` exemption from 039 is gone; the check is strict again. A rules case covers the wait (`_cannon`, after "gone as it fires its last").
- Gap: shots in flight aren't checked; a shot could still start inside a new Cannon and be let out. The fuzz doesn't check shots for this, and a shot is short-lived.
- The full `test` run printed GDScript backtraces under play_level: they're the "test_save.json cannot be read" warnings from state.gd `_bad_saves` (called from play_level.gd:33), expected bad-save warnings; the run still ends ok.
