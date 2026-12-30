---
id: 370
title: "Boss builds the level: level 3, Checkerboard"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 3's Checkerboard as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 3, Checkerboard.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Checkerboard.

## Pointers
- 367's Pointers; `levels/checkerboard.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_3.tscn`, `docs/design/levels.md` ("Level n: checkerboard").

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

- **The section:** one pair of columns of squares (8 columns, 80 bricks) plus the 16-column gap behind it (32 columns).
- **Slide out, in the pattern's own steps.** The pair comes out one column of squares at a time, the way the rear column steps into the front column's holes today.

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
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui, "Boss builds the level", "3, Checkerboard" (`plan/mockups-ball/r/370-1-checkerboard-boss-builds.html`). Level 3's place: 20 rows, 75 columns, pace 1, the 8 s pair cycle (the rear column steps into the front one's holes at the rear beat, the front one follows at the front beat, each sliding 4 s). Today is shown beside it on the same clock.
- **How the boss moves:** in steps, a square's width (8 columns) every other cycle (cycles 0, 2, 4, ...), on the front beat, sliding 4 s like every other move. 8 columns every 16 s is exactly half the field's 1 column a second.
- **How it lays:** the boss acts as the pattern's endless rear. In the cycles when it does not step (1, 3, 5, ...), on the rear beat, the pattern's next column of squares slides out of its face into the 8 columns in front of it, the way a rear column steps. A front column slides into the room the last rear column has just left. A rear column slides into its front column's holes, making a solid band, and the front column then steps on as usual. A laid column's slide counts as its move for that cycle; after that it moves with the field. Each 16 s the field opens a column of squares of room in front of the boss, so the boss lays the pattern on with no gap and no overlap (checked over 140 s at every density: never two bricks on one square, nothing behind the boss's face). At 25% and 33% some of its turns fall on the pattern's empty columns, and it lays nothing on those turns.
- **Up front:** only the two painted pairs, columns 24 to 71, exactly what is on screen at the start today (160 bricks at 25%, 240 at 50%). Today's copies at columns 72 to 99 and the moat are gone. The boss starts at column 72, so 3 of its columns show at the back wall from the first second (today it comes into view at ~31 s).
- **The two times:** the boss's front reaches the arena's middle (column 37.5) at **70.25 s built and 70.25 s today**, at every density. The start column, 72, is chosen so the crossing falls on the same slide. It reaches the loss line at 136.5 s, against 104.5 s today: 32 s later. These are slide times; levels.md's ~101 s comes from the old jumps.
- **Bricks made:** by the middle, 240 / 288 / 400 (at 25 / 33 / 50%) against today's 224 / 264 / 384. By the line, 320 / 400 / 560; today's stay 224 / 264 / 384.
- **Throws:** dropped on this level. The laying is how the boss makes the pattern's bricks now, and a throw (2 columns of the pattern in front of the moat) would only lay early what the boss lays next. Today's panel does not draw its throws.
- **Left out of the mockup:** the 0.1 s back-to-front ripple between pairs, cutting bricks into 1 to 4 squares, Boss Slow, shoves, and the boss's HP (it takes no damage, so every round runs to the line). Laid columns past column 99 would take the back HP (360); the mockup's holes show only 1 to 3 hits.

Questions:
1. The boss now reaches the line 32 s later (136.5 s against 104.5 s), because it stays slow after the middle too. Is that wanted, or should the boss keep half speed only as far as the middle and then come on with the field?
2. More bricks come in before the line (320 against 224 at 25%), so a round that holds the field pays more. Keep that, or should the boss stop laying once it is past the middle? It would then lay 240 / 288 / 400, close to today.
3. With no moat the boss is in view from the start, 3 columns of it at the back wall. Is that fine, or should it start just off screen? That would push its middle time off by a cycle, unless the boss moves faster than half speed at first.
4. Throws are dropped on Checkerboard: agreed, or should a ball's hit on the boss still throw (for example by laying its next column early)?

Round 2:
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui, "Boss builds the level", "3, Checkerboard", r:2 (`plan/mockups-ball/r/370-2-checkerboard-boss-builds.html`). Today is beside it on the same clock, as in round 1.
- **Up front:** only the painted pairs, whole pairs only: columns 24 to 71 (24 to 63 at 33%), 160 bricks at 25% and 33%, 240 from 42%. Today lays 224 / 264 / 384 to column 99.
- **The boss:** starts at column 80, just behind the back wall (75), so it is out of view at the start and comes into view at 7.5 s (today 31.5 s). It comes in with the field for one repeat (4 cycles at 25%, 3 at 33%, 2 from 42%, one 8-column step at each front beat). Then it runs the owner's cycle to the end of the round: it waits while the field moves one repeat away (32 / 24 / 16 columns), lays the repeat, and moves one repeat with the field. Its first wait is one cycle short (whole at 33%). After coming in it moves at half the field's speed. No throws of either kind.
- **The spawn:** the pair comes out of the boss's face one column of squares at a time, the front column first and the rear column into its holes 4 s later, at the pattern's own beats. Each column is a ghost for its 4 s slide to its place (a faint violet outline; balls pass through it and it takes no damage; it pushes no ball), then solid. A brick the ball is inside when it lands stays a ghost until the ball is out. A column comes out only once its place is clear of the boss's face and will stay clear through the boss's next step, and a front column waits for its rear one. Checked over the whole round at every density: the boss never overlaps a laid brick, and the pattern is laid with no gap.
- **The two times:** the boss reaches the arena's middle at **70.25 s built and 70.25 s today**, at every density. It reaches the line at 136.5 s (152.5 s at 33%), against 104.5 s today. Bricks made by the middle: 240 / 240 / 400 (25 / 33 / 50%), against today's 224 / 264 / 384.
- **Why the start is 80 and the first wait is short:** the boss moves 8 columns at a front beat, so to cross the middle 1.25 s into the 69 s slide (today's crossing) it must start at 40 plus 8 for each step before it. From off screen (80) that is 5 steps in the first 8 cycles, one more than a strict half-speed cycle allows. Coming in with the field and then a wait one cycle short gives that one step. A search over start column, come-in length and first wait (`START` in the page) found this the smallest start out of view that gives today's time with no overlap. At 33% no start out of view reaches today's time exactly unless the boss steps right behind a front column. There it waits with that column's rear column still inside, and lets the pair out together during its next wait, so its pairs come out of a 16-column room.
- **Left out:** the same as round 1 (the 0.1 s ripple, 1 to 4 square bricks, Boss Slow, shoves, the boss's HP).

Questions:
1. The boss comes into view at 7.5 s while it comes in with the field. Is that fine, or should it stay out of view longer? Starting at 88 brings it in at 15.5 s with the same middle time, but lays one more pair up front (off screen).
2. Is a ghost that lands on the ball fine staying a ghost until the ball is out, as drawn?
3. At 33% the line comes 16 s later than at the other densities (152.5 s against 136.5 s), because of where the cycle falls. Fine for a mockup, or should every density end at the same time?

Round 3:
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui, "Boss builds the level", "3, Checkerboard", r:3 (`plan/mockups-ball/r/370-3-checkerboard-boss-builds.html`). Today is beside it on the same clock.
- **The boss:** starts at column 72, 3 of its columns in view, and runs its cycle from the start: it stays still while the field moves one repeat away (32 columns at 25%, 24 at 33%, 16 from 42%), lays the next pair, then moves one repeat with the field, 8 columns at each front beat, as today's boss does. Where it starts in its cycle is set so it reaches the middle at today's time: at 25% and from 42% it starts on the last step of a move, at 33% on the last beat of a wait. Once it reaches the middle it stops laying and moves at every beat, as today.
- **The spawn:** as in round 2. At the last beat of a wait the front column of squares slides out of the boss's face to its place, and at the next rear beat the rear column slides into its holes. Each is a ghost for its 4 s slide (balls pass through it and it takes no damage), then solid. Then the boss moves on.
- **The gap:** after each of the boss's steps, the pair it laid last stands 4 columns in front of it (`Board.MOAT`), at every density. It opens to 12 while that pair's rear column is a step ahead of the boss, the same breathing as today's level. The page measures it after every step: 4 in both views. To get 4, the built pattern starts at column 20 (36 at 33%) instead of today's 24. The boss's positions are fixed by its start (72) and the middle time, and today's grid from 24 would leave a gap of 0 (16 at 33%). At 33% the boss starts mid-wait, so for the first 13 s the gap is the room for the pair it lays first (20 columns).
- **Up front:** the pattern up to the boss's moat. That is 160 bricks at 25%, 80 at 33% and 240 from 42%, against today's 224 / 264 / 384.
- **Laid:** 1 pair at 25% (at 37 s) and 2 at the other densities (at 5 and 53 s at 33%, at 21 and 53 s from 42%). Bricks made by the middle: 240 / 240 / 400, against today's 224 / 264 / 384.
- **The two times:** the boss reaches the arena's middle at **70.25 s built and 70.25 s today**, at every density. Because it moves with the field after the middle, it reaches the line at **104.5 s in both**. From the middle on, its path is today's.
- **Checked** (a script over the page's engine, at every density, to the line): the middle and line times match, the gap is 4 after every step, no two bricks ever share a square, nothing is ever behind the boss's face, and the laid pairs carry on the pattern one repeat apart.
- **Left out:** as in rounds 1 and 2 (the 0.1 s ripple, 1 to 4 square bricks, Boss Slow, shoves, the boss's HP). A ghost that lands on the ball stays a ghost until the ball is out, as in round 2.

Questions:
1. The 4-column gap moves the built pattern's front to column 20 (36 at 33%) from today's 24. Is that fine? The other way is to keep the front at 24 and let the boss's pairs meet the up-front ones at one odd space: 12 instead of 16 at 25%, 20 instead of 8 at 33%, and a 12-column hole in the solid board from 42%.
2. The gap breathes from 4 to 12 because the boss steps with the front column, as today's boss does. Is that consistent enough? If the boss stepped with the rear column instead, the gap would hold at 4, but its middle time would move 1.5 s off today's (68.75 s against 70.25 s).
3. With its front in view and laying stopping at the middle, the boss has 32 columns to cover, so it lays only 1 pair at 25% and 2 at the other densities. Is that enough of the level built by the boss?
