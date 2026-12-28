---
id: 303
title: The physics fuzz's failures on big levels and with the tiers, fixed
status: done
kind: build
parent: 288
---

## Original ask
> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

(The planner added this ticket under that instruction: 294 and 295 found physics fuzz failures and left the fuzz drawing only levels 1 to 3 and no tiers, each behind a `ponytail:` comment, so the suite passes. The balance pass (296) plays the bigger levels, so they are fixed first.)

## Intent
Find and fix what makes the physics fuzz fail once it draws all 10 levels and the new upgrades, then let it draw them again.

## Done when
- The cause of each failure is found and fixed at its root: seed 13, a ball going into the paddle on 64 rows; seed 18, a round playing out differently at different tick rates on 40 rows (295 Notes); the two seeds that fail with the stat tiers and 293's upgrades drawn (294 Notes).
- `tests/cases/fuzz_physics.gd` draws all 10 levels and the tiers and new upgrades again; both `ponytail:` shortcuts are gone.
- `tests/run.sh test` passes, and a `FUZZ_ROUNDS=300` run of the physics hunt passes or its remaining failures are listed with their causes in Notes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Fix the rules, not the test: a failure is a bug unless it is shown to be the fuzz's own mistake.

## Your call
- Whether a failure is a game bug or the fuzz's, and the fix for each.

## Pointers
- `tests/cases/fuzz_physics.gd` (the two `ponytail:` comments, near lines 66 and 77); `plan/295-ten-levels-on-columns.md` and `plan/294-web-scene.md` Notes.
- `docs/architecture.md` "Tests"; `src/sim/round.gd`, `src/sim/board.gd`; `docs/design/physics.md`.

## Feedback

## Notes
- **Causes and fixes.** 295's seed 13 (into the paddle, 64 rows): the fuzz counted a paddle of length 0 as solid; it catches nothing (Collide), so the fuzz now skips it. 295's seed 18 (tick rates, 40 rows): rules bugs. The field's times only line up with step boundaries on levels 1 to 3 (2 s, 0.05 s), and level 8's 1.077 s / 0.027 s don't. Now `Round.step` splits a step at each time in `_due` (a body's step, a cycle's sort, locks, the timed throw, a Shield layer back, the paddle starting to grow back) and moves the paddle once a step as before. A combo's window counts from the hit (`Combo.add(stats, gone)`), not from the step's start. A body blocked by another goes on at the ball's break that clears its way. And the paddle grows only for the time past its delay. 294's seed 3 (into a brick): the fuzz's own random boards started at column 8, under the ball at rest since 291 moved the paddle in; they now start past `Round.launch_path`. 294's seed 11 (back with no Multiball): Second Wind, which the fuzz did not model; it does now.
- **Also found by the 300-seed hunt and fixed.** Rules: a delayed proc hit (a burn tick, mostly) landed on a brick a Shove had pushed off the grid, and a splitter there let a ball out past the back wall. `Round._hit` now skips bricks not `in_view`. Fuzz: "over 200 contacts" counted proc hits as contacts, so it now counts bounces only. A Shove's carry was checked as a path, so `at` now resets there.
- **Tests.** `tests/run.sh test`, `boot` and `bot check` pass, and so does the suite's own physics hunt over all 10 levels, the tiers and 293's upgrades. Both `ponytail:` shortcuts are gone. `fuzz_logic`'s combo-window check allows the step's time before the hit. `play_level`'s level-3 HUD check failed once in a full run by 2 px and passed alone and on the next full run; looks flaky.
- **`FUZZ_ROUNDS=300`, what is left (2 of 300+ checks).** (1) Tick rates on seeds 36 and 114. Both trace to a body a ball holds, which goes on at the end of the step the ball has left its way. That is the documented step tie in Round's TICK RATE, the CLAUDE.md open issue. (2) Seed 281: speed × time is 6e-6 s off at a boost of 11,050 (0.07 units against 0.02 slack), float rounding at an extreme speed. It also fails on HEAD's rules.

### For review
- Remaining rates failures from held bodies are listed, not fixed or masked. Other options: make the fuzz stop comparing at the first hold (hides a real step tie), or compute each hold's release time from the ball's line (complex, and redone at every bounce). Chose to list, because the tie is documented and rare (2 in 300).
- The paddle's length while it grows back is treated like its position: a ball meets it as the last step left it. This is now written in TICK RATE, and the rates check sets `paddle_regen` to 0. The other option was the exact length at each contact (more code for a sub-step difference).
- Proc chain timing (blasts, arcs, burn ticks landing at the end of a step) stays step-tied as documented. It was not added to `_due`; doing so would change how every chain plays.
