---
id: 375
title: "Boss builds the level: level 8, Invaders"
status: running
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 8's Invaders as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 8, Invaders.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Invaders.

## Pointers
- 367's Pointers; `levels/invaders.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_8.tscn`, `docs/design/levels.md` ("Level n: invaders").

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

- **The section:** one squadron of 4 files of aliens plus the gap behind it.
- **Slide out.** The squadron launches out of the boss like a mothership, then starts its sweep.

> Add a sort of ghost mode where the bricks are pass through while they are moving from the boss into possition. Take no damage in ghost mode.
>
> Stairs should be a column of squares & gaps, not a full staircase because that takes up too much of the screen.
>
> Send it back to the mockup ticket. Include your descriptions and my response.

(Round 2, from the owner's answers, on top of round 1's page: the boss starts out of view (not in view from the start); it keeps laying past the middle; it makes no throws; it runs the cycle above, with this level's spawn section as described; a spawned section is a ghost while it moves from the boss into its place (balls pass through it and it takes no damage), solid once in place; the boss still reaches the arena's middle at today's time, its starting point set to make that hold.)

## Notes
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery, "Boss builds the level", 8, Invaders; file `r/375-1-invaders-boss-builds.html`).
- **How it moves:** the squadrons sweep and step as today's INVADERS rules (ported tick for tick: a square a tick, 4 columns at the wall, close order, quicker as they thin). The boss steps 2 columns at each beat (the 2.15 s cycle), sliding over half of it, banking any step it cannot take: half the field's 1.86 columns a second, in steps on the field's beat. Its first step is held (2.2 s at 25%) so its last lands its front on the middle exactly at today's time.
- **How it lays:** up front, only the squadrons that fit in front of its moat (6 of today's 10 at 25%, 9 of 14 at 33 and 42%, 7 and 8 of 11 at 50 and 67%); the boss starts at column 153 (165 at 33/42%, 179 at 50/67%) in place of 234, so it is in view almost from the start at 25%. Each time a squadron's pitch (18, 13, 13, 17, 16 columns) opens behind the rearmost, it launches a whole new squadron out of its face, sliding into place over the slide time, in the phase of the squadron two ahead, so the alternation (neighbours sweeping opposite ways) carries on. By the middle it has laid about as many as today's level holds; it keeps laying after, as long as it lives.
- **Throws:** the timed throws (20 s, 10 s in rage) go, the laying is its timed output; a ball's hit (at most every 5 s) still throws today's small squadron into the room, which counts as the rearmost for the next laying.
- **The two times:** today's boss front at the middle, measured in the game (`Round`, level 8, fresh save, a huge paddle so the round runs on): 85.1, 97.0, 97.2, 113.3 and 112.1 s at 25 to 67%. The mockup's boss reaches it at exactly those times at every density (checked headless). Its own Today port lands within 1 to 3 s of the game at 25, 42, 50 and 67% (85.8, 98.7, 115.7, 113.8 s) and 109.5 s at 33%, as its ball breaks bricks and the jams near the loss line differ; above 25% today's boss is held up by the squadrons' close order, which is why those times are longer.
- Questions:
  1. The boss is in view from the round's start at 25% (its start is 3 columns past the back wall). Fine, or should less be laid up front and the boss wait off screen?
  2. Keep laying past the middle at half speed (the boss reaches the loss line later than today), or stop laying there and close up at the field's speed?
  3. Keep the hit throw of the small squadron, or drop throws entirely on Invaders?
