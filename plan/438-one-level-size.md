---
id: 438
title: One level size for every level, 12 rows, grown to 32 by upgrades
status: ready
kind: group
---

## Original ask
> I am planning a few changes with this mockup that I want all figured out before starting to implement so note them somehow.
>
> Lets remove the scaling per level and add another level size upgrade to compensate. Set the max size to 32 rows.
>
> Include the in game movement pattern into this mockup for each level. Allow me to play / pause / speed up. The animations do not need to be exact, just the movement patterns should be accurate.

Asked, the owner picked: every level starts at **12 rows**; **Arena Size keeps its 4 ranks of +4, then a new tier (Arena Size II, like the other stat tiers) adds the rest** later in the web.

## Intent
- Levels no longer grow in size from one to the next: every level is 12 rows (45 columns), as level 1 is today.
- Size comes only from upgrades: Arena Size's 4 ranks (+4 rows each, to 28), then a new Arena Size II tier (+4, to 32).
- 32 rows is the largest any level can be (`Board.MAX_ROWS` today is 64).
- Built by 442 (size, pace, length, Arena Size II), 443 (Teeth, Locks), 444 (Blocks) and 445 (the phase table).

## Decided
- 12 rows for every level; Arena Size 4 × +4; Arena Size II takes it to 32; cap 32 (the owner).
- Every level, at every size and density, has its boss's front reach the middle at **75 s** (about 90 s at the line): one constant length in arena widths for all ten levels, scaled in columns with the size, as the pace is (rows ÷ 12 columns a second). The owner: "Add the 75s as a constant level boss time to midline to the 438 plan."

## Owner's asks since (437 rounds 5 and 6)
- The boss's front should reach the middle at the same time at every size: "For the different sized levels, the time for the boss to reach the midpoint should be the same". To be picked on 437's player from 60 to 180 s in 15 s steps, a level reaching it by its length, at today's pace (the owner's pick).

- Speed: "The speed (average) should be 1 column a second on the lowest arena size and scale up with the arena size as well as the length to match." Pace = rows ÷ 12 columns a second, length to the boss scaled the same, so the middle time is the same at every size (on 437 round 6).

- Patterns (437 round 7): Teeth grows taller and closer with Brick Density, not thicker; Locks stays shut a few cycles, then open a few; Blocks is squares only, stands still long then moves slowly a long way at once, and its boss lays a whole square at once. In the owner's words: "Teeth at higher densities looks broken. You can make the teeth taller & closer instead of just thicker." / "The locks cycle opens and closes too frequently. It should lock for a few cycles then unlock for a few cycles." / "Blocks should be only squares. The movement cycle should also be much longer staying still then moving slowly but a lot all at once. The boss should also generate a full square at once."

- Locks (the owner): "9 locks: Shut for 4, open for 2. Add to plan". The doors shut for 4 cycles, then open for 2.
- Teeth and Blocks, from 437 round 7 (round 8 shows them): "7 teeth: Split the difference, the teeth can get closer, taller, and thicker." / "10 blocks: Blocks and the boss should stop just short of the loss line. You can adjust the speed / lenght of the level to accomplish this but ideally the blocks and bosses are in the arena for 2 cycles. One cicle they are at the back of the arena, then they move to just before the end line, then the move fully past the end line."

- Teeth and Blocks settled on 437 round 8 (the owner: "7. closer, taller & thicker looks good" / "10. It looks like there is a gap in between the boss and the last block. Make sure that is fixed in the implementation but otherwise it looks good at 60% still."):
  - **Teeth:** Brick Density makes the teeth closer, taller and thicker together: widths 3, 3, 4, 4, 7 columns; gaps 4, 3, 3, 2, 2; lengths 58, 67, 73, 75, 86% of the height (round 8's choice "c").
  - **Blocks:** round 8's conveyor: square blocks, one a half-arena lane, each standing a cycle at the back and a cycle 1 column short of the loss line, then over it; the boss lays each square out of sight past the back wall and comes on the same way once all are laid; still 60% of the cycle. At twice 438's pace, 5 to 7 blocks a level (the owner: "That pace should be good"). Fix: no gap between the last block and the boss.
  - **Locks:** shut 4 cycles, open 2 (above).
- The owner: "I think that covers all the changes I want for this."

## Settled at the ticketing (were open)
- Arena Size II: its rank count (one rank of +4 fills 12 + 16 + 4 = 32), its price, its resource and its place in the web.
- Length and pace are settled (one pace, rows ÷ 12, and 75 s to the middle on every level); still open: whether anything else per level, beside HP, boss and pattern, keeps the climb from level 1 to 10 (today the rows and pace carry part of it: bricks a second grows ~1.3× a level).
- What happens to 437's flagged numbers that hang on size (Blocks' 37.6 bricks a second, Invaders' slowdowns, the density cuts), and to patterns painted taller than 12 rows.
- The knock-ons: zoom (every level at 1.58 at base), the balance (phases.json, 296 to 301's tuning), the docs (levels.md's tables, upgrades.md, CLAUDE.md), the shots and clips.

## Feedback
- The owner: "HP, boss, and patter are the only difficulty changes in later levels. That pace should be good. Write out all the tickets and mark them as ready." So no other per-level knob; Blocks at twice 438's pace; Arena Size II's price and place, the tall patterns and the size-bound numbers go to 442's implementer as Your call, with placeholders for the owner's pass.

## Notes
- The prototype is also saved as `plan/briefs/438-prototype.patch` (`git diff` against c16138d). 437 round 7's prototype of the Teeth, Locks and Blocks changes (and its recorder) is kept uncommitted in `.claude/worktrees/agent-a7d1d63fc0b122f4c` (src/sim/board.gd, laying/teeth.gd, locks.gd, blocks.gd, round.gd; r7/), for the build to start from.
