---
id: 370
title: "Boss builds the level: level 3, Checkerboard"
status: running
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
