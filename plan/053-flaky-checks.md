---
id: 053
title: The flaky test checks pass every time
status: running
kind: build
---

## Original ask
> Start the runner and do all this work in main.

(The redesign's tickets each keep `test`, `boot` and `bot check` green before committing; that rule needs checks that don't fail at random.)

## Intent
Some test checks have started failing at random and passing on a rerun, which costs every later ticket reruns and can hide real failures. Make each of them pass or fail for a reason, every time *(assumed: raised by the runner from the implementers' reports, not by the user)*.

## Done when
- The checks below pass on 10 runs in a row each, or each is fixed at its cause with the reason in Notes.
- No check is deleted or loosened just to pass: if one tests something that no longer exists, say so in Notes before removing it.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.

## Your call
- How to find each cause (seeds, frame timing, waits on wall-clock time, order between cases).

## Pointers
- Reported flaky so far:
  - A `play_level` HUD check, failing about half the runs since around ticket 036 (reported in 036 and 038's Notes).
  - The fx case's combo fire check (ticket 032's report: failed once, passed on two reruns).
- `tests/test.gd` — how cases run; `tests/cases/` — the case files; `tests/run.sh test <lane>` runs one lane.
- `plan/036-knockback-brick.md`, `plan/038-cannon-brick.md` — Notes may name the check.

## Feedback

## Notes
