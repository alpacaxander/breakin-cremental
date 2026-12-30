---
id: 372
title: "Boss builds the level: level 5, Stairs"
status: done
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


> This building of the level replaces the other methods of the boss creating bricks.
>
> Most, not all, levels have a repeating pattern. The pattern for the boss should be, starting at the end of one instance of this pattern:
> - Stay still until the length of the repeating pattern passes
> - Spawn the pattern
> - Move with the rest of the level one length of the repeating pattern
> - Repeat
>
> There are exceptions to this like the alternating rows of march.
> Scatter having constant movement and constant generating bricks
> Blocks has sections of the pattern so it should build one big, move, wait, one small, move, wait
>
> Does this make sense?

(The planner's reading, which the owner then built on: with P one repeat of the pattern, the boss waits while the field moves P away, opening a gap one pattern long; lays one repeat into it; moves with the field for P; and repeats. It covers P for every 2P the field covers, so half the field's speed on average. No throws of either kind on any level.)

> It depends on the level on weather or not it should slide out or materialize in front. For each level give me a description of what the spawn section is / looks like and if you think it should slide out.

(The planner's description for this level, which the owner answered below:)

- **The section:** one diagonal band 8 wide plus its 8-wide channel (16 columns), running across every row at the 45° stagger.
- **Slide out, row by row, staggered.** Each row's piece comes out 4 columns after the row above's, so the diagonal unrolls from the boss like an escalator.
(The owner changed this below: the section is a column of squares and gaps, not a full staircase.)

> Add a sort of ghost mode where the bricks are pass through while they are moving from the boss into possition. Take no damage in ghost mode.
>
> Stairs should be a column of squares & gaps, not a full staircase because that takes up too much of the screen.
>
> Send it back to the mockup ticket. Include your descriptions and my response.

(Round 2, from the owner's answers, on top of round 1's page: the boss starts out of view (not in view from the start); it keeps laying past the middle; it makes no throws; it runs the cycle above, with this level's spawn section as described; a spawned section is a ghost while it moves from the boss into its place (balls pass through it and it takes no damage), solid once in place; the boss still reaches the arena's middle at today's time, its starting point set to make that hold.)

> Add better handling of different versions of the level movement mockups.
>
> I changed my mind, the boss should stop generating in the middle.
>
> March movement: Alternating rows should move together and move past the other alternating rows. They should ladder past each other.
>
> Stairs movement: You are not understanding the columns I am refering to. It looks like you are splitting multiple steps. It should generate a step for each stairecase each generation.
>
> There seems to be a too big gap with the boss and the bricks on some levels. There should be a gap, but a relatively small & consistant one.

(Asked how the boss should start out of view and still reach the middle on time, the owner chose "Show its front at the start": the boss starts with its front just in view and runs the half-speed cycle from the start. Asked what "better handling of different versions" should be, the owner chose "One combined page": all ten levels on one page with a level tab and a round switch, built as 381 once this round is in.)

(Round 3, on round 2's page: the boss starts with its front just in view and runs its cycle from the start; it stops laying when it reaches the arena's middle *(assumed: and from there moves on with the field, as today)*; the gap between the boss and the bricks it has laid is small and the same on every level and density *(assumed: the game's moat, 4 columns, `Board.MOAT`, unless that breaks the cycle)*; ghosts and no throws as in round 2; it still reaches the middle at today's time. March and Stairs have their own lines above.)

> 1. Boss should arive in the middle on time. The starting in view is just for visualization in mockup and can be thrown out when implemented.
> 2. The latest mockup for each level looks good.
>
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

(Closed. Built as 414's children, 415 to 424: one a level, from its round 3 mockup, with the boss's start free to leave the view.)

## Notes
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m372-1 (`plan/mockups-ball/r/372-1-stairs-boss-builds.html`, in the gallery under "Boss builds the level", "5, Stairs").
- How it lays: level 5's place (28 rows, 105 columns, 1.207 columns a second, 14 brick rows). The rows roll as today (each steps 1 column a cycle, top to bottom then bottom to top). The boss starts at column 95 (in view at the back, its back face off the grid until ~77 s) and steps 1 column every other cycle, with the last row of the upward sweep, sliding over the level's slide time like any step: exactly half the field's speed, in steps. Up front only the stairs to its moat are laid: columns 24 to 89, 66 of today's 110 (617 of 1,020 bricks at 25%). A row's next column is laid the moment that row stands 6 columns in front of the boss (the 4-column moat plus room for the boss's next step), so each row gets one new column every other cycle, rippling up the rows with the shear; the new bricks fly from the boss's face across the moat. By the middle the boss has laid exactly today's 110 columns.
- Times: the boss reaches the arena's middle (column 52.5) at 72.4 s, the same as today's 72.4 s, at every density; it reaches the line at 151.7 s against today's 112.0 s.
- Throws: dropped on this level; the laying replaces both the timed and the hit throws (a throw would land on the cells the boss is laying). The Today panel keeps them.
- Questions: (1) Past the middle, should the boss keep laying (the default; ~850 bricks laid by the line against ~400 by the middle at 25%, so more to break than today) or stop at today's pattern end ("To today's end" switch)? (2) Is the boss sitting in view from the first second fine, or should it start off the grid (it then has to move faster than half early on to still reach the middle at 72.4 s)? (3) The line now comes ~40 s later than today; is that wanted, or should the boss close up at the field's speed after the middle?

### Round 2
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m372-2 (`plan/mockups-ball/r/372-2-stairs-boss-builds.html`, in the gallery beside round 1 as `r:2`). Round 1's engine with the cycle, the column section and ghosts; the throws and the "To today's end" switch are gone.
- The section (my call): one column of the stairs, 4 columns wide (the slope), across every row. At 25% and 33% that is exactly a column of 64 × 64 squares with two squares' gap between them (each brick row's band is 4 wide, 4 columns right of the row above's), so P = 4 columns. At 42 to 67% the bands are wider than the slope, so a section holds parts of bands; it stays 4 wide.
- How it lays: up front, the stairs only to the boss's moat (columns 24 to 101, 78 of today's 110; 725 of 1,020 bricks at 25%). The boss starts at column 106, just off the grid (out of view; it shows at 2.6 s). It comes in with the field, a step a cycle with the last row of the sweep, for 22 columns, then runs the cycle for the rest of the round: still for 4 cycles while the field moves 4 columns away (a gap of 4 opens in front of the moat); at the last of them, each row's next 4 columns slide out of the boss's face into that gap, steadily over 0.8 s, as ghosts (a faint magenta outline: balls pass through, no damage), solid once in place; then 4 cycles moving with the field. Half the field's speed once it has come in. It lays 295 bricks by the middle and 743 by the line at 25%.
- Why it comes in first (my call): from out of view, half speed can't reach the middle at today's time (it covers ~43 columns in 72 s; the middle is 53 away). Coming in at the field's speed for 22 columns, then the half-speed cycle, puts its step onto the middle on the same cycle as today's boss, so both clocks read the same.
- Times: the boss reaches the arena's middle at 72.4 s, today 72.4 s, at every density. It reaches the line at 151.7 s, against today's 112.0 s.
- Questions: (1) Is it all right that it comes in at the field's speed for its first 22 columns (about 18 s, laying nothing) so it can start out of view and still reach the middle on time? The other way is to start it further back and come in for longer (from column 120 it would come in for 49 columns and lay about half as much by the middle). (2) Should the section be one band wide at every density (6, 8 or 16 columns at 42 to 67%, so a section is always a column of whole bricks) instead of 4?

### Round 3
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m372-3 (`plan/mockups-ball/r/372-3-stairs-boss-builds.html`, in the gallery beside rounds 1 and 2 as `r:3`). Round 2's engine with the boss started in view on its cycle, whole steps, and laying stopped at the middle.
- The section: the next whole step of every staircase, never part of one. Round 2 cut its 4-column sections 2 columns off the bands, so each one laid half of one row's square and half of the next; now a step is laid when its back edge passes the frontier. At 25% and 33% that is a column of squares and gaps, one square for each staircase (rows 1, 4, 7, 10, 13 and so on). At 42 to 67% it is the wider steps, still one for each staircase. A staircase's steps sit 4 columns apart, so the section is 4 columns at every density.
- How it lays: the boss starts with its front just in view (column 96, 9 columns inside the back wall) and runs its cycle from the start, two cycles into a wait. It stays still while the field moves 4 columns away. At the wait's last cycle the steps slide out of its face into the gap as ghosts over 0.8 s (balls pass through them, no damage) and are solid once in place. Then it moves 4 columns with the field. Up front: columns 26 to 89 (606 of today's 1,020 bricks at 25%, 1,090 of 2,059 at 67%). It lays 11 sections (406 bricks at 25%) up to today's last column, 133. When its step reaches the middle it stops laying and moves on with the field, as assumed.
- The gap: the moat, 4 columns (`Board.MOAT`), in front of the boss once a section is laid, at every density. It opens to 8 during each wait as the field makes room for the next section. At the start it is 6, because the boss starts two cycles into a wait. At 42% every other staircase's steps end 2 columns short (a gap of 6), because the 14-column repeat isn't a multiple of 4.
- My calls: (1) Column 96 is the furthest back the boss can start and still reach the middle at today's time with the cycle from the start. From 94 it would start at the beginning of a wait. (2) The stairs start at column 26, not today's 24. Today's timing fixes the frontier at column 134 by the middle, which on today's grid falls in the middle of a step. Moving the stairs back 2 columns makes every step end on the moat; at 24 the gap after each lay would be 6 columns (10 before it). The boss's times don't change.
- Times: the boss reaches the arena's middle at 72.4 s, today 72.4 s, at every density. It reaches the line at 112.0 s, the same as today.
- Questions: (1) Is it all right that the stairs start 2 columns further back than today (26, not 24) so the gap stays at the 4-column moat? (2) The gap opens from 4 to 8 columns during each wait, before the next steps slide out. Is that acceptable, or should the steps come out as the room opens, so the gap holds at 4 but the boss no longer waits, then lays?
