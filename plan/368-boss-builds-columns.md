---
id: 368
title: "Boss builds the level: level 1, Columns"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 1's Columns as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 1, Columns.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Columns.

## Pointers
- 367's Pointers; `levels/columns.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_1.tscn`, `docs/design/levels.md` ("Level n: columns").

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

- **The section:** one full-height wall, 3 columns wide, plus the 9-column gap behind it (12 columns at rank 0).
- **Slide out.** A solid wall pushed out of the boss's face reads clearly, and the field already slides steadily.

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
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m368-1 (the gallery, "Boss builds the level", "1, Columns"; file `plan/mockups-ball/r/368-1-columns-boss-builds.html`, not committed).
- **How the boss lays and moves (Your call):** only the painted walls are laid up front (columns 29, 41 and 53: 54 painted bricks, half of today's 108), with the moat right behind them and the boss at column 60 in place of 96. The lanes step as today (2 columns every 2 s, front to back, 0.05 s apart, sliding over 1 s). The boss is the last lane and steps on every other cycle only, 2 columns every 4 s: exactly half the field's speed, in steps of the same shape, so it keeps Columns' rhythm rather than crawling. On a cycle it holds, if the room in front of it holds the next wall (its place in the pattern, `repeat` behind the last) plus the 4-column moat, it lays that wall out of its face: the wall's 3 columns, front column first, 0.05 s apart like the lanes, each sliding steadily from the boss's face to its place over the same 1 s, cut into bricks of 1 to 4 squares as they come. At 25% that is a wall every 24 s (23, 47, 71, 95 s); at the other densities a wall every 2 × `repeat` s. A laid wall takes its pattern column's HP, as a copy does today (back HP past column 91).
- **The two times (untouched field, no ball, from the mockup's rules):** the boss's front reaches the arena's middle (column 22.5) at 74.02 s with the boss building and 74.02 s today at 25%; 74.12, 74.22, 74.32 and 74.42 s in both at 33 to 67% (the lane delay grows with the lane count). The game itself, run headless on level 1 with today's rules, puts today's boss there at about 74.1 s. They match because the boss's place in the pattern at that time comes out at column ~97, against today's 96: by the middle it has laid today's whole level (6 walls at 25%, as today's 6), so the bricks a round meets by then are the same.
- **What becomes of the throws (Your call):** the timed throws (`THROW_EVERY`, `THROW_FAST`) go, as the laying is now the boss's own production on a clock; a ball's hit still throws 2 columns of wall in front of the moat, at most every 5 s, paying nothing, as today (so stalling the boss to farm still pays nothing). A wall laid onto a throw's squares lays round them.
- **Unmeasured:** the coins a round (the same bricks by the middle, more after it), any bot run; the mockup's ball, HP (1 to 4 hits) and boss (300 hits) are stand-ins.

### Questions
1. After the middle the boss keeps its half speed and keeps laying, so it reaches the loss line at ~101.8 s against today's ~87.8 s, with one more wall (95 s). Keep that, or should it close up at the field's speed once past the middle (back to ~88 s at the line)? The siblings (369, 371, 372) offer the same choice.
2. Up front is only the painted pattern, so the boss starts 15 columns past the back wall and comes into view at ~30 s (today ~51 s): its first two walls are laid out of sight, just past the wall ("Past the wall" view shows them). Fine, or should the boss start in view?
3. Keep the hit throw beside the laying, or drop the boss's throws on this level entirely?

### Round 2
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m368-2 (the gallery, "Boss builds the level", "1, Columns", round 2 beside round 1; file `plan/mockups-ball/r/368-2-columns-boss-builds.html`, not committed).
- **How the boss lays and moves (Your call, on the owner's cycle):** the lanes step as today (2 columns every 2 s, front to back, 0.05 s apart, sliding over 1 s). The boss starts out of view at column 60 (15 past the back wall; it comes into view at ~27 s, today ~51 s), behind only the walls at 29 and 41 and its moat (about half today's bricks up front: ~75 against ~150 at 25%), as if it had just laid the second. Then the cycle, with P = the repeat (12 columns at 25%, 9, 7, 6, 5 at the other ranks): it moves with the field for P (as the last lane, in the field's 2-column steps), holds while the field moves P away, and lays the next wall into its place in the pattern (P behind the last, so 9 columns of gap between them at 25%), just in front of its moat. The wall slides out of the boss's face column by column, 0.05 s apart like the lanes, over the same 1 s, cut into bricks of 1 to 4 squares, with its pattern column's HP. So the boss covers P for every 2P the field covers: half its speed (0.51 to 0.54 columns a second measured to the line, against 1). It keeps laying past the middle until it crosses the line (at 25%, walls at 23, 47, 71 and 95 s) and reaches the line at ~100 s (97 to 104 s over the ranks) against today's ~88 s.
- **Ghost:** a laid wall is a ghost from the boss's face to its place: balls pass through it, it takes no damage and pushes nothing, drawn as a faint outline; solid once in place.
- **No throws:** neither the timed nor the hit throws; the laying is the boss's only production. Today keeps both, as built.
- **The start (Your call):** the boss's start, its place in the cycle as the round opens and its moat are set per rank so the boss makes the very step that crosses the middle today: start at 60 at every rank; at 25, 33 and 50% it opens just after a lay (moving with the field), at 42 and 67% part way into its hold (6 of 7 and 4 of 5 columns open). The moat is today's 4 columns at 25, 50 and 67%; at 33% and 42% a 4-column moat does not land on the pattern's wall grid in step with today's crossing, so it is 10 and 8 there (with 4, the nearest is 1.75 s late at 33%).
- **The two times (untouched field, no ball, from the mockup's rules):** the boss's front reaches the arena's middle (column 22.5) at **74.02 s boss builds and 74.02 s today** at 25%; 74.12, 74.22, 74.32 and 74.42 s in both at 33 to 67%.
- **Unmeasured:** the coins a round, any bot run; the mockup's ball, HP (1 to 4 hits) and boss (300 hits) are stand-ins.

#### Questions
1. At 33% and 42% the moat is 10 and 8 columns (4 elsewhere) to keep the middle time exact. Keep that, or a 4-column moat everywhere with the boss up to ~2 s off today's time at those two ranks?
2. Laying on through the end, the boss reaches the loss line ~12 s later than today (~100 s against ~88 s). Fine?

### Round 3
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m368-3 (the gallery, "Boss builds the level", "1, Columns", round 3 beside rounds 1 and 2; file `plan/mockups-ball/r/368-3-columns-boss-builds.html`, not committed).
- **The three asks don't all fit:** with its front in view (column 44 of the arena's 45) and half the field's speed, the boss covers the 21.5 columns to the middle in about 40 s. Today's boss starts at column 96 and moves at the field's speed, so it takes 74 s. "Front in view", "the half-speed cycle from the start" and "the middle at today's time" can't all hold. A START switch shows both ways:
  - **Cycle from the start** (the ticket as written): middle at **37.87 s against today's 74.02 s** at 25% (41.42, 49.57, 44.07 and 44.12 s at 33 to 67%, against 74.12 to 74.42 s). It reaches the line at 51.6 to 63.3 s against today's 87.8 to 88.2 s and lays only 3 to 7 walls in all (today 6 to 13).
  - **On time** (the default; my call): the same cycle, but its first hold runs 3 to 6 repeats longer, depending on the density. The boss sits at the back wall for its first 32 to 40 s and lays a wall each repeat (4 to 7 walls) before it starts moving. After that it runs the half-speed cycle. Middle at **74.02 s in both** at 25%, and at 74.32 and 74.42 s in both at 50 and 67%. At 33 and 42% it is 77.62 and 77.77 s against 74.12 and 74.22 s: with the 4-column moat the hold can only change by whole repeats, and 3.5 s late is the nearest. The field at the middle is today's (6 walls at 25%), and it reaches the line at 87.8 to 91.5 s, about as today.
- **How the boss lays and moves:** the lanes step as today (2 columns every 2 s, front to back, 0.05 s apart, sliding over 1 s). The boss starts at column 44, with 1 column showing. Up front are only today's walls that fit in front of a 4-column moat: 1 wall at 25 and 33%, 2 at 42 to 67% (about 25 to 50 bricks against today's 145 to 334). It opens part way into a hold, its room already partly open behind the last wall. The cycle:
  - **Hold:** it waits while the field moves on, until the room in front of it fits the next wall (at its place in the pattern, one repeat behind the last) plus the moat.
  - **Lay:** the wall slides out of its face column by column, 0.05 s apart, over the same 1 s. It is a ghost on the way (balls pass through it, no damage) and turns solid in place. It is cut into bricks of 1 to 4 squares, with its pattern column's HP.
  - **Move:** it moves one repeat with the field, in the field's 2-column steps (a 1-column step where an odd repeat ends mid-step).

  Once its front reaches column 22.5 (the middle), it lays nothing more and steps with the field every cycle, as today.
- **The gap (my call; the planner's guess kept):** today's moat, 4 columns (`Board.MOAT`), at every density. It doesn't break the cycle. Measured: the gap in front of the boss is 4 columns on every move, and it grows by one repeat while the boss holds (that is the room opening). Round 2's 10 and 8 columns at 33 and 42% are gone.
- **Ghosts and no throws:** as in round 2.
- **Unmeasured:** the coins a round, any bot run. The mockup's ball, HP (1 to 4 hits) and boss (300 hits) are stand-ins.

#### Questions
1. Which start? **On time** (the boss sits at the back wall laying for its first 32 to 40 s, then the half-speed cycle; the middle at today's time), **Cycle from the start** (the middle about 30 s early, the round about 35 s shorter, the balance test dropped), or round 2's start just out of view?
2. If On time: is 3.5 s late at 33 and 42% fine, to keep the moat at 4 columns everywhere?
