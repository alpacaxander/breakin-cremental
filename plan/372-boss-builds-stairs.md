---
id: 372
title: "Boss builds the level: level 5, Stairs"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 5's Stairs as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 5, Stairs.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Stairs.

## Pointers
- 367's Pointers; `levels/stairs.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_5.tscn`, `docs/design/levels.md` ("Level n: stairs").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m372-1 (`plan/mockups-ball/r/372-1-stairs-boss-builds.html`, in the gallery under "Boss builds the level", "5, Stairs").
- How it lays: level 5's place (28 rows, 105 columns, 1.207 columns a second, 14 brick rows). The rows roll as today (each steps 1 column a cycle, top to bottom then bottom to top). The boss starts at column 95 (in view at the back, its back face off the grid until ~77 s) and steps 1 column every other cycle, with the last row of the upward sweep, sliding over the level's slide time like any step: exactly half the field's speed, in steps. Up front only the stairs to its moat are laid: columns 24 to 89, 66 of today's 110 (617 of 1,020 bricks at 25%). A row's next column is laid the moment that row stands 6 columns in front of the boss (the 4-column moat plus room for the boss's next step), so each row gets one new column every other cycle, rippling up the rows with the shear; the new bricks fly from the boss's face across the moat. By the middle the boss has laid exactly today's 110 columns.
- Times: the boss reaches the arena's middle (column 52.5) at 72.4 s, the same as today's 72.4 s, at every density; it reaches the line at 151.7 s against today's 112.0 s.
- Throws: dropped on this level; the laying replaces both the timed and the hit throws (a throw would land on the cells the boss is laying). The Today panel keeps them.
- Questions: (1) Past the middle, should the boss keep laying (the default; ~850 bricks laid by the line against ~400 by the middle at 25%, so more to break than today) or stop at today's pattern end ("To today's end" switch)? (2) Is the boss sitting in view from the first second fine, or should it start off the grid (it then has to move faster than half early on to still reach the middle at 72.4 s)? (3) The line now comes ~40 s later than today; is that wanted, or should the boss close up at the field's speed after the middle?
