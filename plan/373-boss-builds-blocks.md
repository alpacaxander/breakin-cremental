---
id: 373
title: "Boss builds the level: level 6, Blocks"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 6's Blocks as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 6, Blocks.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Blocks.

## Pointers
- 367's Pointers; `levels/blocks.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_6.tscn`, `docs/design/levels.md` ("Level n: blocks").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (r/373-1-blocks-boss-builds.html, line "6, Blocks" under "Boss builds the level"; the file is in `plan/mockups-ball/r/`, not committed).

**How the boss lays and moves.** Level 6's place: 32 rows, 120 columns, pace 1.373, so a 2-column shove every 1.457 s, lanes 0.146 s apart, each slide 0.728 s. The boss starts at column 111 instead of 162, in view at the back from the first second. It steps 1 column each cycle, at the cycle's start as the shove's first beat today, sliding over the same 0.728 s as the blocks' 2 columns, so it moves at exactly half their speed at every moment, not only on average. Each cycle opens one column of room behind the field, and the boss lays the pattern's next column into it (`Board._blocks`' rule: tall and short blocks 24 columns wide, the space and step from the density rank). The column comes out of the boss's face and slides 3 columns across the 4-column moat as the boss steps, so the moat stays clear and a block comes out of the boss column by column, then its space, then the next block. The lanes still shove back to front, each lane taking its own wave, the lanes sorted once a cycle (capped at half a cycle). A laid brick is a level brick, paying as one.

**Up front:** columns 24 to 106, 786 bricks at rank 0 (today's 24 to 157 has 1,152, so 68%), and 984 against 1,584 at 67%. From there the boss lays column 107 + k on cycle k, so on cycle 50, the step that lands it on the middle, it lays column 157: by the middle it has laid exactly today's field, brick for brick.

**The two times** (boss front on column 60, the arena's middle; by the rules and measured in the page's own simulation, both panels, every density): today **74.6 s**, the boss building **74.6 s**. They match by construction: 51 one-column steps from 111 land on the same cycle as 51 two-column steps from 162.

**Your call, as chosen:**
- The half speed is steady: 1 column each cycle, never in steps.
- The throws (`Round.THROW_*`): the laying replaces them on Blocks, the timed throws and the hit throws alike. The boss's bricks now come only from its laying, which already puts a column a cycle where a throw would land, in front of the moat. A throw there would also land on the column being laid. The mockup throws nothing.
- Kept from today: the moat, the shove's order (the boss first, then the lanes back to front), the heavy landing, and the glow before a step.

**Questions:**
1. After the middle. "Keeps laying" (the default) holds half speed and lays on all round, so the boss reaches the loss line at about 161 s instead of 118 s, with more bricks and coins in the late round. "Joins the field" stops laying at the middle and steps 2 columns with the field, so from the middle on the round is today's (line at 118 s, the same bricks). Which one? Or something in between, such as laying on at full speed?
2. The boss is in view from the start, its first 9 columns at the back wall, where today it comes into view at about 31 s. Is that wanted, as the boss is the one building? The only way to hide it is to start it further back and move it faster than half speed early on.
3. Should the throws go entirely on Blocks (as chosen), or should a hit on the boss still throw, for example by laying the next column at once?
