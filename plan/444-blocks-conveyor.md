---
id: 444
title: Blocks as a conveyor of square blocks, each in the arena for two cycles
status: running
kind: build
parent: 438
blocked_by: [443]
cleanup: simplify
---

## Original ask
> Blocks should be only squares. The movement cycle should also be much longer staying still then moving slowly but a lot all at once. The boss should also generate a full square at once.

> 10 blocks: Blocks and the boss should stop just short of the loss line. You can adjust the speed / lenght of the level to accomplish this but ideally the blocks and bosses are in the arena for 2 cycles. One cicle they are at the back of the arena, then they move to just before the end line, then the move fully past the end line.

> 10. It looks like there is a gap in between the boss and the last block. Make sure that is fixed in the implementation but otherwise it looks good at 60% still.

> That pace should be good

## Intent
- Blocks becomes 437 round 8's conveyor. Every block is a square, in a lane half the arena wide, from the loss line to the back wall.
- The field moves a whole lane each cycle and stands still for 60% of it.
- Each block stands a cycle at the back of the arena, then a cycle with its front just short of the loss line, then moves over it.
- The boss lays each square whole, out of sight past the back wall. Once every square is laid, it comes on the same way as a block.
- No gap between the last block and the boss: the boss follows a lane behind the last block, as each block follows the one before.

## Done when
- At every size from 12 to 32 rows and every Brick Density rank, Blocks lays only square blocks, which grow with Brick Density as on round 8. Each block, and the boss, stands one cycle at the back and one cycle 1 column short of the loss line, then moves past it.
- The field moves at twice 442's pace (2 × rows ÷ 12 columns a second, averaged over the cycle) and stands still 60% of each cycle. 5 to 7 blocks come before the boss.
- The boss lays each square out of sight in one go, never piece by piece, and is never seen laying.
- The boss comes a lane behind the last block, with no extra empty lane between them.
- The length is the whole number of blocks that brings the boss's front to the middle nearest 75 s. 442's middle check accepts Blocks' time, and Notes give it for each size.
- No environment-variable switch is left, and round 7's Blocks (`R7_BLOCKS`) is not carried over.
- levels.md's Blocks section, and anything else that describes Blocks' shove or brick shapes (bricks.md, CLAUDE.md), say the same.
- Blocks' lays test runs at 12 rows again (442 moved it to 32).
- `tests/run.sh test` passes.

## Decided
- Round 8's conveyor: square blocks, a lane each, half-arena lanes, a whole lane a move, 2 cycles in the arena, the boss laying whole squares out of sight and coming on the same way (the owner, 437 round 8).
- 60% still; twice 442's pace, giving 5 to 7 blocks (the owner: "That pace should be good").
- Fix the gap between the last block and the boss (the owner).

## Your call
- Whether to start from the prototype (`Board._blocks_r8`, `_r8_start` and `_r8_step` in `laying/blocks.gd`, behind `R8_BLOCKS`) or write it fresh.
- How Blocks' shove and 306's heavy slide carry over: whatever keeps a ball pushed ahead, never caught.
- Where Blocks' odd bricks (explosive, splitter, shove, booster) and its HP by depth fall inside a square.

## Pointers
- `plan/438-one-level-size.md` — the group's decisions.
- `plan/briefs/438-prototype.patch` — the prototype (`git diff` against c16138d).
- `plan/437-levels-overview-page.md` — Notes, round 8: the layout, the boss, the pace and what stood out (the page: https://claude.ai/artifact/3Qhwwm56iv34uPhwPanw9k).
- `src/sim/board.gd`, `src/sim/laying/blocks.gd`, `src/sim/round.gd`, `levels/blocks.tscn`, `levels/level_10.tscn`.
- `docs/design/levels.md` ("Level 10: Blocks").

## Feedback

## Notes
