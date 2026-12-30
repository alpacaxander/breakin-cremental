---
id: 376
title: "Boss builds the level: level 9, Locks"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 9's Locks as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 9, Locks.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Locks.

## Pointers
- 367's Pointers; `levels/locks.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_9.tscn`, `docs/design/levels.md` ("Level n: locks").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (Boss builds the level, "9, Locks"; file `r/376-1-locks-boss-builds.html`, the source at `plan/mockups-ball/r/376-1-locks-boss-builds.html`).
- **How it lays and moves.** Level 9 at its place: 44 rows, 165 columns, pace 2.193 (a field step of 2 columns every 0.912 s), length 286. Today's Locks cycle is kept: close, move, open, move. On the move after a close (the doors shut) the boss holds while the field steps, and pushes the next 2 columns of the pattern (A frame, B door or room, by `Board.slab`'s rule) out of its face across the moat, sliding steadily over the step's slide (6 columns in 0.456 s) to land just in front of the moat. On the move after an open it steps with the field. So its half speed is in steps: 2 columns every other field step, 1.10 columns a second against the field's 2.19. A door's later columns are laid in the door's current state (shut if it is shut), and a new door joins the next cycle's front-to-back spread.
- **How much up front.** The boss starts at column 184, not 286: half today's way to the middle, so at half speed it gets there in today's time. The field is laid to the moat in front of it: 84 of today's 132 slab columns at 25% (7 of 11 units), 108 of 168 at 33%, 111 of 180 at 42%, 134 of 216 at 50%, 156 of 252 at 67%. It follows (L - mid) / 2: the boss holds 51 times before the middle, laying exactly the 102 columns from 184 to 286, so the level it has laid when it reaches the middle is today's level, to the column. The boss appears at the back wall at about 18 s instead of about 56 s.
- **The two times.** The boss's face crosses the arena's middle (column 82.5) at **1:33.9 in both**, by the rules and measured in the page (93.91 s; every density, as the density changes the slabs, not the cycle). Past the middle, by default, it has nothing left to lay and comes on at the field's speed, so it crosses the loss line at 2:11 in both too. No Boss Slow and no shoves in either.
- **Throws (my call).** While it lays, it makes no timed or hit throws (`THROW_*`): the laying is its throw, the pattern's next columns in front of the moat. Once the level is laid, today's throws go on as they are. Laid bricks pay as painted bricks do (they are the level); thrown ones still pay nothing. Not drawn in the page.
- Questions:
  1. Past the middle: should the boss come on at the field's speed once the level is laid (default; the round ends at 2:11 as today), or keep half speed and go on laying the pattern ("Half, laying on"; it crosses the loss line at 2:49 and lays 40 to 88 columns more than today)?
  2. Is laying on the shut beat right for Locks, the boss filling in while the doors are closed, or should it lay on the open beat?
  3. The laid columns slide out of the boss 6 columns over the field's 2-column slide, so they move 3 times as fast as the field. Is that fine, or should the moat close up so they come out at the field's speed?
