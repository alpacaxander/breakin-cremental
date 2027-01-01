---
id: 443
title: Teeth grows closer, taller and thicker with Brick Density; Locks shuts 4 cycles, opens 2
status: running
kind: build
parent: 438
blocked_by: [442]
---

## Original ask
> Teeth at higher densities looks broken. You can make the teeth taller & closer instead of just thicker. The locks cycle opens and closes too frequently. It should lock for a few cycles then unlock for a few cycles.

> 7 teeth: Split the difference, the teeth can get closer, taller, and thicker. 9 locks: Shut for 4, open for 2. Add to plan

> 7. closer, taller & thicker looks good

## Intent
- On Teeth, Brick Density makes the teeth closer, taller and thicker together, as on 437's round 8 page (choice "c"), in place of only thicker as today.
- On Locks, the doors stay shut for 4 cycles, then open for 2, in place of switching every cycle.

## Done when
- Teeth lays something at 12 rows on every Brick Density rank (442 found it lays nothing at rank 4), and its and Locks' lays tests run at 12 rows again, as 442 moved them to 28 and 20.
- At Brick Density ranks 0 to 4, Teeth's teeth are 3, 3, 4, 4 and 7 columns wide, with gaps of 4, 3, 3, 2 and 2 columns, and are 58, 67, 73, 75 and 86% of the arena's height long, at every size from 12 to 32 rows.
- Locks' doors shut for 4 cycles, then open for 2, over and over, through the whole round.
- Teeth and Locks still have their boss's front reach the middle at 75 s (442's check passes for them).
- No environment-variable switch is left. The prototype's other choices (round 7's Teeth and Blocks, `R7_*`) are not carried over.
- levels.md's Teeth and Locks sections, and bricks or upgrades docs where Brick Density on Teeth is described, say the same.
- The docs no longer quote 64-row figures that 442 left (its Notes): every size figure is 12 to 32 rows.
- `tests/run.sh test` passes.

## Decided
- The numbers above (the owner, 437 round 8, choice "c"; Locks 4 shut, 2 open).

## Your call
- Whether to start from the prototype or write it fresh. The prototype is `R7_TEETH=c` in `Board._teeth` and `laying/teeth.gd`, and `R7_LOCKS` in `laying/locks.gd` and `Round._sort`'s Locks wave.
- Where a cycle of Locks starts in the 4/2 rhythm when a round begins.

## Pointers
- `plan/438-one-level-size.md` — the group's decisions.
- `plan/briefs/438-prototype.patch` — 437 rounds 7 and 8's uncommitted prototype (`git diff` of the old worktree), against c16138d.
- `plan/437-levels-overview-page.md` — Notes, rounds 7 and 8: what each choice does.
- `src/sim/board.gd` (`_teeth`), `src/sim/laying/teeth.gd`, `src/sim/laying/locks.gd`, `src/sim/round.gd` (`_sort`), `levels/teeth.tscn`, `levels/locks.tscn`.

## Feedback

## Notes
