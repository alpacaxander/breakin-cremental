---
id: 064
title: A round with every upgrade always ends
status: running
kind: build
parent: 027
---

## Original ask
> Start the runner and do all this work in main.

(Raised by the runner from 061's report: "on a maxed save, level 1 never ends on some seeds (1 and 2 here, 5 before this ticket), because hundreds of Splitter balls keep the advance waiting forever.")

## Intent
With every upgrade owned, some rounds never end: the field's advance waits for balls in its way, and with hundreds of Splitter balls there is always one, so the field stops for good. Every round must end, however many balls are in play *(assumed: raised by the runner, not by the user)*.

## Done when
- Level 1 with every upgrade ends on seeds 1, 2 and 5, and on the seed contracts.gd's `_levels` used before 061 (`n`); the check goes back to seed `n` and its ponytail comment is gone.
- The advance never waits forever, whatever the ball count; a check covers it.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.

## Your call
- How: push balls along with the wall, cap the ball count, stop waiting after a time, or something else. Prefer the fix that keeps a normal round playing the same.

## Pointers
- `tests/cases/contracts.gd` `_levels` (the ponytail comment from 061).
- `src/sim/round.gd`: the advance and its wait for balls ("MOVING LEVELS"); 061 added a wait for balls under the moving back wall.
- CLAUDE.md "Open issues" already names a related one: a step that waits for a ball retries on step boundaries.
- `plan/061-boss-moat-wall.md` Notes.

## Feedback

## Notes
