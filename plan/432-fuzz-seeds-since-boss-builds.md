---
id: 432
title: "The five physics fuzz seeds failing since the boss builds"
status: running
kind: build
parent: 414
blocked_by: []
---

## Original ask
> Yes and mark it as ready.

That answers the planner's question: "Do you want me to draft a ticket to look into those five failing seeds?" The seeds are the ones 430 found: 71, 134 and 44 on Teeth, 115 on Checkerboard, 174 on Blocks with Arena Size. They fail on main but not on 0c7f770, the commit before 414.

## Intent
Find out why physics fuzz seeds 71, 134, 44, 115 and 174 fail on main when they passed before 414. 430 found they fail the same three checks seen before 414 ("a ball's path goes into a brick", "bounces off a face another brick covers", and the rates mismatch), and none involves a landed ghost. One explanation is that 414's laying changed what the random draws produce, so other seeds now reach the faults that were already there *(assumed)*. Fix any fault that 414's work caused *(assumed)*.

## Done when
- For each of the five seeds, Notes say what goes wrong and whether 414's work caused it or only moved the random draws onto a fault that is older than 414.
- Each fault that 414's work caused is fixed, and its seed passes.
- `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- The seeds and how they fail are as 430 found them (its Notes).

## Your call
- How to reproduce each seed alone.
- Whether a seed that only reaches a fault older than 414 is fixed here, or is listed with the known exceptions as seeds 36, 114 and 281 are.

## Pointers
- `plan/430-boss-builds-validation.md` (Notes, "Checks": the runs, the seeds and the failures on 0c7f770 for comparison).
- `tests/cases/fuzz_physics.gd` (`FUZZ_ROUNDS`, `FUZZ_FROM`, `FUZZ_ONLY`).
- CLAUDE.md, "Open issues": the step tie in Round's TICK RATE (seeds 36 and 114) and the float rounding (281).
- `src/sim/laying/` (one rule a pattern), `src/sim/round.gd`.

## Feedback

## Notes
