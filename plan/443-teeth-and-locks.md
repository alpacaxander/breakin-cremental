---
id: 443
title: Teeth grows closer, taller and thicker with Brick Density; Locks shuts 4 cycles, opens 2
status: done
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
- Teeth: `Board.BITES` (width, gap by density, nearest `percent`, as `AIRLOCK`) and a length that fills the density asked of the lane (7/12 to 11/12 of the height), the last tooth ending the moat before the boss; measured at 12 to 32 rows: 3/3/4/4/7 wide, gaps 4/3/3/2/2, 58-59, 66-68, 72-75, 75 and 84-88% long (whole squares; 12 rows rounds 73% to 75% and 86% to 88%). Since gaps can be under the 4-column step, `Round.sprout` now queues its lay for when both combs have stepped (`_lay_at`, the lays queue now holds callables); laying it pre-step as the prototype did started the ghost's grow early, so I wrote it fresh.
- Locks: `Round.SHUT_CYCLES` 4 / `OPEN_CYCLES` 2 (`_turns`); a cycle with no lock only moves. Your call: the rhythm starts shut at the round's first cycle, as before. A unit laid while the doors hold shut comes out shut (`Round.shut_laid` places its doors shut, no early slide).
- Tests: lays_teeth and lays_locks back at 12 rows (where a unit's front or a comb's last mate is over the line, those bodies are skipped); levels.gd checks the 4/2 rhythm over a whole round and Teeth's width, gap and length. middle passes; full `tests/run.sh test` passes.
- Docs: levels.md's Teeth and Locks sections, table and fill table (now at 32 rows, not 64; Locks analytic, the rest measured; March's and Jostle's 32-row figures by a method that reproduces their own-row figures only to ~1 point), Invaders' and Blocks' 64-row figures. upgrades.md and bricks.md say nothing Teeth-specific. Left: Blocks' "from about 40 rows" (444's).
