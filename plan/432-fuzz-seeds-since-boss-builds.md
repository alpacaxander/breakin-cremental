---
id: 432
title: "The five physics fuzz seeds failing since the boss builds"
status: done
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
- **None was caused by 414.** Each seed reproduces alone with `FUZZ_ROUNDS=1 FUZZ_FROM=<seed> tests/run.sh test fuzz_physics` (my call). In every one the brick at fault is a level brick built with the round, never a ghost, and the code at fault (`_split`, `_hit`'s split, `_nudge`, the fuzz's seam check) is unchanged since 0c7f770. 414 changed what stands where and the round's draws, so other seeds reach these faults.
- **What went wrong:** 71 (Teeth) and 174 (Blocks): a splitter broken by a proc let its ball out at the centre of its squares, not where it stood as it slid, so the ball came out inside the next body. 134 (Teeth): a split's room check read squares, not where bodies stand, so a ball came out inside a sliding tooth; with that fixed, `_nudge` pushed a ball out of one half of a tooth into the other. 44 (Teeth) and 115 (Checkerboard): the fuzz's false alarm. The "covering" brick had moved onto its squares but still stood off them, so the face was really open.
- **Fixed, all older than 414 (my call, as each fix is a few lines):** `_split` and a proc's split read where bodies stand (`Brick.place`), clamped to the grid. `_nudge` looks again while a push moves the ball, 8 looks at most. The seam check skips a covering body that is sliding. All five seeds pass, and so does 124, which failed on main too.
- **Checks:** `boot` passes. `test` passes every case but `zz429_looks`, an untracked case of 429 in progress that fails the same way on main. The hunt as 430 ran it (`FUZZ_ROUNDS=30` from 1, 31 … 151) leaves the rates mismatch at 33, 36 and 138, as on main, and a new seed, 173 (Jostle): a field knocked back (Shove) against the back wall pushes a ball into the wall, and `_nudge` clamps it there, still inside the body. That push is unchanged since 0c7f770, so the fault is older. My call: list 173 with the known exceptions (36, 114, 281) rather than fix it here.
