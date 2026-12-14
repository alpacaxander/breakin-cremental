---
id: 064
title: A round with every upgrade always ends
status: done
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
- Built: `Round._shift` waits for balls in its way at most `Round.ADVANCE_WAIT` (2 s, counted from the step's due time); after that the step goes and carries the balls and shots in its way, reusing the knockback's carry. Other waits (a brick landing on another group's, a pushed brick landing on one that stays) are unchanged. Logged as (064) in redesign.md.
- Your call: wait-then-carry, not a ball cap or always pushing, so a normal round (a ball clears a step's way in well under 2 s) plays the same; a cap would only make a jam rarer.
- Checks: rules.gd `_moving_groups` holds a still ball in a step's way and sees the step wait, then go at 2 s carrying it 16 units. contracts.gd's maxed rounds are back on seed `n`, ponytail gone; level 1 maxed also ended on seeds 2 to 7 (run by hand). `test`, `boot` and `bot check` pass.
- One full `test` run failed fx's "at HOT it lights with its bottom rows alone (4)"; fx alone passed twice and the next full run passed, so it looks like the fire's ~2% flake that its `seed(3)` was meant to pin, not this change.
