---
id: 369
title: "Boss builds the level: level 2, March"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 2's March as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 2, March.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for March.

## Pointers
- 367's Pointers; `levels/march.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_2.tscn`, `docs/design/levels.md` ("Level n: march").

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

- **The section:** on each row, one group of 3 bricks plus its 3-column gap (6 columns). Rows step in turn, so each row spawns on its own step.
- **Slide out.** Each group marches out of the boss as its row steps, so the spawn is the march itself.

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
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m369-1 (`r/369-1-march-boss-builds.html` in the ball build gallery, its `M` line under "Boss builds the level", "2, March"). The page file is in the tree, not committed.
- **How the boss lays and moves on March:** the field marches as today (the zipper: bands 0, 2, 4 step 2 columns, then 1, 3 at 0.15 s, every 2 s, each step sliding over 1 s). The boss starts at column 64, just behind the back wall, so only what is on screen is laid up front: the pattern to column 60 (72 bricks at 25%, 90 / 114 / 135 / 135 at the other ranks, against today's 144 / 168 / 210 / 264 / 264 to column 94). It marches at half time: 2 columns every other cycle, with the zipper's second half (the odd bands), sliding over 1 s as they do, 0.5 columns a second. As the field pulls away from it, each band's next group of 3 is sent out of the boss's face (lit sky on that band's row) and slides across the moat to its place in the pattern over 0.6 s, the moment it fits in front of the moat; then it marches with its band. At 25% each band gets a group every 12 s, odd and even bands 6 s apart. The groups are the layout's own (repeat, band, shift at each rank), so the field as laid is the pattern as painted, with no gaps or overlaps (checked in node over every rank and switch).
- **The two times:** the boss's front reaches the arena's middle (column 30 of 60, dashed on screen) at **68.15 s**, today and as built by the boss, at every rank and either step; the page shows both, computed and as seen in the round. In the field's own columns the boss is at column 98 (today's start) at that moment, so by the middle it has laid exactly today's whole level (144 bricks at 25%).
- **Your call, made:** half speed in steps, 2 columns every other beat (a switch offers 1 column every beat: same times, a smoother boss). Up front: only the screen. The boss's throws (`Round.THROW_*`) are dropped: the laying is the boss's steady output, laid bricks are level bricks and pay as ever, and the field never runs dry while it lays, which was the throws' job; neither view on the page throws.
- **Questions:**
  1. After the middle: does the boss keep laying at half speed (it crosses the loss line at 127.7 s against 97.7 s today, and lays about 60 more bricks), or stop laying and close up at the field's speed (crosses at 97.7 s, as today, with today's brick count)? The page has both ("After the middle").
  2. The boss's step: 2 columns every other beat (marching at half time with the field's stride), or 1 column every beat?
  3. Is "the middle" the boss's front face at column 30 (used here), or its centre?
  4. Boss Slow holds the field's cycle today; with the boss on its own cadence, should it hold the boss's steps (and so its laying) too?
- **Round 2 page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m369-2 (`r/369-2-march-boss-builds.html` in the ball build gallery, its `r:2` line beside round 1's under "Boss builds the level", "2, March"). The page file is in the tree, not committed.
- **How round 2 lays and moves:** the field marches as today (even bands step 2 columns, odd bands 0.15 s later, every 2 s, each step sliding over 1 s). The section is one repeat of the pattern, a group of 3 and its gap on each band: 6 columns at 25%, 4 at 50 and 67%. The boss steps with the zipper's second half, as today's does, and runs the owner's cycle in beats: it holds while the field marches a section away (3 beats at 25%, 2 at 50/67%), then on its next beat each band's next group marches out of its face with that band's own step (the even bands' 0.15 s before the odd), a ghost while it slides from the face to its place over that step's 1 s (dim, outlined, unlit: balls pass through it, it takes no damage, it pushes nothing), solid once there; and the boss marches with the field for a section. Then it holds again. Each spawn lays exactly one group a band (checked in node at every rank: no gaps, no overlaps, groups in the pattern's order). It lays the whole round, past the middle; no throws of either kind; it starts out of view, behind the back wall.
- **The two times:** the boss reaches the middle (its front at column 30) at **68.15 s** as built by the boss and **68.15 s** today, at every density (as seen in the round: 68.16 s at a 20 ms tick). It starts at column 62 (25%, 33%, 42%) or 64 (50%, 67%); by the middle it has laid today's whole level (144 / 168 / 210 / 264 / 264 bricks), up front 72 / 84 / 105 / 135 / 135. Past the middle it keeps laying and crosses the line at 127.7 s (25 to 42%) or 125.7 s (50/67%), against today's 97.7 s.
- **Your call, made:** at 33% and 42% the repeat is 5 columns, which the field's 2-column steps cannot cover in whole beats, so the section there is two repeats (10 columns: hold 5 beats, lay two groups a band, march 5). To land on the middle with today's boss, its last step to the middle must be a march beat, so where a whole first hold would not put it there, the round starts partway into the first hold (1 beat in at 50/67%, 2 at 33/42%; the first spawn then lays fewer groups, out of view). The ghost's slide is its band's step (1 s, the field's slide time), not round 1's 0.6 s. Round 1's switches for the boss's step and for after the middle are gone, as both are now decided.
- **Questions:**
  1. At 33% and 42%, is a two-repeat section (10 columns, a 10 s hold) right, or would you rather the 5-column repeat be changed (to 4 or 6) so every rank's section is one repeat?
  2. Starting partway into the first hold (so the middle lands on today's time): fine, or should every level start at the very start of a hold and the start column alone be tuned (which here would miss today's time by up to 4 s at some ranks)?
- **Round 3 page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m369-3 (`r/369-3-march-boss-builds.html` in the ball build gallery, its `r:3` line beside rounds 1 and 2 under "Boss builds the level", "2, March"). The page file is in the tree, not committed.
- **How round 3 lays and moves:** the bands ladder. One set (even or odd bands) steps one repeat (6 columns at 25%, 5 at 33/42%, 4 at 50/67%), each of its groups jumping past the group ahead of it on the next band; then the other set does the same. Each set steps every 2 beats; a beat is half a repeat's seconds (3, 2.5 or 2 s), so each band still averages 1 column a second; a step slides over half a beat; the first step comes at 1 s. The boss starts with its front just in view (column 59: 1 column showing) and runs its cycle from beat 0. It holds 2 beats while the field ladders a repeat away, and as each set steps, each of its bands' next group slides out of the boss's face into the room the step opens (a ghost until it is in place). Then it moves 2 beats with the field, half a repeat with each set's step (3 + 3, 2 + 3 or 2 + 2). The set that leads is the one whose last group starts right at the moat, which keeps the boss from ever stepping onto a group. Because laying happens on each step, the gap never opens beyond the pattern's own stagger: the nearest solid brick is 4 columns (`Board.MOAT`) from the boss's face at rest at every density and start, and 4 to 7 while a set steps (checked in node: no brick ever inside the moat). At the middle it stops laying and moves on with the field, half a repeat every beat, keeping the same gap. No throws. Today's view is round 2's (the zipper, all laid up front).
- **The two times** (boss's front at column 30): with its **front in view**, **59.00 s** at 25%, **59.33 s** at 33/42% and **61.50 s** at 50/67%, against **today's 68.15 s**. It crosses the line at 88.5 to 91.0 s (today 97.65) and has laid 126 / 150 / 189 / 240 / 240 bricks by the middle (today's level: 144 / 168 / 210 / 264 / 264). The two Decided items don't both hold on March: at half speed from the start, it takes a start 2 to 4 columns past the back wall to reach the middle on time. A **BOSS STARTS** switch shows that: "On time" starts it at column 62 (25%), 64 (33/42%) or 63 (50/67%), reaching the middle at **68.00 / 69.33 / 69.50 s** and the line at 97.5 to 99.0 s, having laid 144 / 174 / 219 / 270 / 270. It can't land exactly at 68.15 s, because the cycle runs from the start and each set steps on whole beats.
- **Your call, made:** the ladder's step is one repeat, so the pattern looks as painted after every pair of steps. This also removes round 2's two-repeat section at 33/42%: the boss moves 2 + 3 there. The slide is half a beat, as today's step slides over half its cycle. The gap is the game's moat, 4 columns, as the planner assumed, since it doesn't break the cycle. "Front just in view" is 1 column of boss showing. Round 2's questions are settled: the ladder removes Q1, and "runs its cycle from the start" answers Q2.
- **Questions:**
  1. On March, which start: front in view (reaches the middle 6.7 to 9.2 s early), "On time" (starts 2 to 4 columns out of view), or front in view with a longer first hold so it reaches the middle on time (the cycle then doesn't run from the start)?
  2. Is this the ladder you meant: each set stepping a whole repeat past the other (6 columns over 1.5 s at 25%, then resting 1.5 s)?
