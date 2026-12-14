---
id: 053
title: The flaky test checks pass every time
status: done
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
- play_level's "level 3's HUD and footer sit exactly where level 1's do" was a real HUD bug: since special bricks are picked at random (032), a board with five or six coloured kinds made the legend wider than the footer's 1088 px, and the HBox grew to as much as 1319 (off screen). `LevelHud.show_round` now drops the special bricks' names (swatches alone) when the row would overflow and resets the footer to its rect; art.md's footer row says so.
- fx's combo fire check "at BLAZING it lights with its bottom rows alone" rested on the global RNG: at BLAZING a cell cools by U(0, 4) a row, and a cell surviving four rows came up in 18 of 1,000 runs of `ComboFire.Grid` alone. The case now calls `seed(3)` before the fire steps, so it passes or fails the same way every time; the fire itself is unchanged.
- Found by running each lane repeatedly with the legend's texts and the footer rect printed (play_level failed 5 of 8), and by sampling the fire grid headless. Both lanes then passed 10 runs in a row; `test`, `boot` and `bot check` pass.
- Left as is: fx's step-cost check is wall-clock (fastest of 5 at ~1.8 ms against 3 ms); it never failed in 28 runs, 6 at a time, but a busy machine could still trip it.
