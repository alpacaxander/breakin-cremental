---
id: 373
title: "Boss builds the level: level 6, Blocks"
status: done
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

- **The section:** one block: tall (24 columns) or short, by turns. As the owner said, build the big one, move, wait, then build the small one, move, wait.
- **Slide out.** Blocks move by shoving, so a block shoved out of the boss's face is its own motion.
(Since 379, Blocks is level 10, at level 10's place: round 1 measured it on level 6.)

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

### Round 2
Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (r/373-2-blocks-boss-builds.html, the `r:2` line beside round 1's under "Boss builds the level", "6, Blocks"; the file is in `plan/mockups-ball/r/`, not committed).

**What "keep its throws" meant:** round 1's third question asked whether today's boss throws (`Round.THROW_*`: one every 20 s, and one when a ball hits the boss) should stay alongside the laying. The owner answered that the laying replaces them, so this round has no throws.

**Where:** since 379, Blocks is level 10, so this round uses level 10's place: 48 rows, 180 columns, pace 2.614, length 354. That gives a 2-column shove every 0.765 s and a 0.38 s slide. Today the boss starts at column 354 and reaches the middle (column 90) on cycle 131's step.

**How the boss lays and moves:** one section is one block plus the space behind it. That is L = 24 + space columns: 34, 32, 30, 28 or 27 across the density ranks. Tall and short blocks alternate, as the owner described. The boss's cycle:
- It waits floor(L/2) cycles (17 at 25%, 13 s) while the field moves L columns away.
- When the wait ends, it slides the next block out of its face into the room. The block starts inside the boss and travels moat + L columns to its place, steadily, over 3.06 s (4 cycles).
- On the way the block is a ghost, drawn as a faint violet outline: the ball passes through it and it takes no damage. It is solid once in place.
- The boss then moves with the field for ceil(L/2) cycles, 2 columns a cycle with the boss stepping first as today. When L is odd (67%), the first step of each move is 1 column.

It covers L columns while the field covers 2L, so half the field's speed on average. It keeps laying past the middle all round. The cycle is phased so that the move landing it on the middle is the last cycle of a move. The section laid on that move ends at 350, today's pattern end, with the 4-column moat in front of the boss, as today.

**Starting point and up front:** the boss starts out of view at column 226 at 25% (225 to 234 across the ranks). It comes into view at 42 s (36 to 45 s; today 68 s) and reaches the loss line at 175 s (171 to 179 s; today 136 s).

Up front, today's pattern is laid in whole sections up to the first block the boss lays: columns 24 to 193 at 25%, 2,448 bricks against today's 4,728 (52%). The boss's first block lands at column 214, on cycle 13.

**The two times** (the boss's front on column 90, by the rules and in the page's own simulation, at every density): today **101.6 s**, the boss building **101.6 s**. The page checks this with `console.assert` at every rank. It also checks that every laid section ends 4 columns in front of the boss.

**Your call, as chosen:**
- **The seam.** With the moat fixed at 4 columns, every section the boss lays has a fixed place. Its sections must end at 350 for it to stand on the middle on today's cycle. But 350 − 24 = 326 is not a whole number of sections at any rank. So where the laid sections meet today's sections laid up front, one space is wider: 30 columns at 25% (14, 32, 22 and 5 at the other ranks), against the usual 10.
  - The alternatives were a wider moat all round (24 columns at 25%), or missing the middle time by 5 to 8 s.
- **The slide.** 4 shove cycles (3.06 s) for a block's slide out, steady, so it reads as a slide and not a jump. It is one constant, `SPAWN`, in the page.
- **The boss.** The boss's step glow shows only before a step it takes.

**Questions:**
1. Is one wider space per round, where the up-front field meets the laid one, acceptable? Or would you rather have a cut-short block there, as today's pattern ends with one?
2. Is a 3 s slide out of the boss right for a block, or should it slide faster or slower?

### Round 3
Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m373-3 (r/373-3-blocks-boss-builds.html, the `r:3` line beside rounds 1 and 2 under "Boss builds the level", "6, Blocks"; the file is in `plan/mockups-ball/r/`, not committed).

**Round 2's questions, now moot:**
- There is no wider space: the boss lays today's pattern column for column.
- There is no 3 s slide: a block comes out 2 columns a shove (below).

**How the boss lays and moves.** The place is level 10's, as in round 2: 48 rows, 180 columns, a 2-column shove every 0.77 s.

The boss starts with its front on column 176, 4 columns inside the back wall. Between it and the field is the 4-column moat. The field is today's pattern, laid up front to column 171: 2,184 of today's 4,728 bricks at 25% (46 to 48% at every rank). The section is a space, then a block, in the order they open behind the field (34 columns at 25%).
- **While it stands:** each shove moves the field 2 columns off. The 2 columns that open come out of the boss's face across the moat with that shove, as part of the back lane's own slide. On the way they are ghosts (violet outline: balls pass through, no damage); past the moat they are solid. So a block comes out of the boss 2 columns a shove as the field moves off.
- **Then it moves:** once the block's back column is out, the boss moves one section with the field, 2 columns a shove, and stands again. It covers a section for every two the field covers, so half speed on average.
- **The gap:** after every shove, the field's back is the moat, 4 columns, in front of the boss, at every density; the page checks this with `console.assert`. The nearest brick is further only while a block's space opens, during the first 2 to 5 shoves of each stand. Then it is at most one space further: 4 + 10 columns at 25%, 4 + 3 at 67%.
- **At the middle:** the boss reaches the middle during a move. Its last stand ends 2 to 26 columns before it. From there it moves on with the field and lays no more, as today's boss does.
- No throws.

**The two times.** Round 3 asks for three things: the front just in view at the start, the cycle from the start, and today's middle time. At level 10 they cannot all hold. From column 176, at half speed, the boss covers the 86 columns to the middle (column 90) in about 86 cycles, where today's boss takes 132 (264 columns from 354). So the page has a START switch:
- **On time** (the default, as 368 does for Columns):
  - The first stand runs on for 39 to 57 s, laying at the field's pace at the back wall. Then the cycle runs.
  - The last stand ends at today's last column, 349, on a short block, as today's field ends.
  - The middle: **101.6 s**, against today's **101.6 s**, at every density. The field there is today's, brick for brick. The line at 136.0 s, as today.
- **Cycle at once** (the cycle from 0 s):
  - The middle: **64.1 s** at 25% (59.5 to 71.8 s over the ranks), against today's **101.6 s**.
  - The field ends at column 239 to 271, with 69 to 77% of today's bricks.
  - The line at 94 to 106 s, against 136.

The rules and the page's own simulation agree at every density, to 0.01 s.

**Your call, as chosen:**
- **The laying runs during the stand, not after it.** With a small, fixed gap, the room cannot open first and fill later. So "build, move, wait" becomes "stand while building, move". The block comes out with the shove, so its motion is Blocks' own.
- **A ghost lasts one slide (0.38 s):** the time it takes to cross the moat from the boss's face to its place.
- **The section is a space, then a block.** That way the boss moves with a block's back right at its moat.
- **The boss shows 4 columns at the start**, as wide as the moat (`SHOW`).

**Questions:**
1. Which start do you want?
   - On time: the boss stands at the back wall, laying at the field's pace, for its first 39 to 57 s, then cycles. Today's middle time and today's field.
   - Cycle at once: half speed from 0 s. The middle 30 to 42 s early, with a quarter to a third fewer bricks.
   - Or start out of view (about column 222, as round 2) to keep both half speed and today's time.
2. Is the gap right? It is the moat (4 columns) behind every block, with the block's space opening in front of the boss before each block comes out.
