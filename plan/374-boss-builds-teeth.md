---
id: 374
title: "Boss builds the level: level 7, Teeth"
status: running
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 7's Teeth as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 7, Teeth.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Teeth.

## Pointers
- 367's Pointers; `levels/teeth.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_7.tscn`, `docs/design/levels.md` ("Level n: teeth").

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

- **The section:** one lane: a floor tooth, a ceiling tooth and the 4-column gaps between them.
- **Neither, exactly: grow in from the edges.** The new lane's teeth rise from the floor and drop from the ceiling as their comb next moves, using the pattern's own up-and-down motion. A tooth sliding sideways out of the boss would be the only sideways tooth on the level.

> Add a sort of ghost mode where the bricks are pass through while they are moving from the boss into possition. Take no damage in ghost mode.
>
> Stairs should be a column of squares & gaps, not a full staircase because that takes up too much of the screen.
>
> Send it back to the mockup ticket. Include your descriptions and my response.

(Round 2, from the owner's answers, on top of round 1's page: the boss starts out of view (not in view from the start); it keeps laying past the middle; it makes no throws; it runs the cycle above, with this level's spawn section as described; a spawned section is a ghost while it moves from the boss into its place (balls pass through it and it takes no damage), solid once in place; the boss still reaches the arena's middle at today's time, its starting point set to make that hold.)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m374-1 (`plan/mockups-ball/r/374-1-teeth-boss-builds.html`, gallery version `1798579206-2a52`; the page and its `M` line are in the gallery, the page in the working tree, not committed).

Level 7 at its place (`levels/level_7.tscn` on `teeth.tscn`: 36 rows, 135 columns, pace 1.587, so a 4-column bite every 2.52 s, the floor's comb 0.09 s after the ceiling's, slides of 0.63 s; boss today at column 193). Numbers for today were measured in the game's rules (a scratch probe on `Round`, at each Brick Density rank): the boss's face reaches the arena's middle (column 67.5) at 79.5 s at every rank.

**How the boss lays and moves.** The field bites and trades walls exactly as today. The boss starts at column 130, at the arena's back and in view from the start, and steps 2 columns with the floor's comb each bite (half the field's 4, in steps, slid like every move). Each bite opens 2 columns of room in front of its moat. When a lane's comb switches walls (the Relay), the boss grows that lane's next tooth columns, front to back, as many as fit in front of its moat, out of the wall the lane is switching to, over the same slide, so a new tooth arrives with its comb (the boss's face flares as it lays). Gaps behind teeth are left empty, as today. Up front only what fits in front of the boss is laid: 495 of today's 759 bricks at 25%, 1,316 of 1,792 at 67% (65 to 74%). The laid pattern is today's own, so by the middle (laying ends at 63 to 71 s by density) the boss has laid today's whole level, brick for brick, and the field in front of it is today's.

**The two times.** The boss at the middle: 79.4 s building, 79.5 s today (at every density: the boss's place does not change with density). Past the middle, switchable: it joins the field at 4 columns a bite (my default: at the line at 119.9 s, today 119.7 s, so the round's length and its bricks match today too), or keeps building at half speed, laying the pattern on (at the line at 159.9 s, about 50% more bricks).

**My calls.** Up front: everything in front of the boss's starting moat. Laying: per column at its lane's switch, growing out of the wall. Half speed: steps, 2 a bite. Throws: none in the mockup; I'd drop the 20 s timed throw while it lays (the laying does its job) and keep the hit throw, or both, as today, once it has nothing left to lay.

Shortcuts in the mockup: each tooth column is drawn as 1-column bricks of 4 squares (the game refills into 1 to 4 square shapes); a tooth never waits for the ball (a slide pushes it out; the game's Teeth moves wait up to 2 s, which can make today's times a little later in play); the boss takes 400 hits and does not die in a normal watch.

Questions:
1. The boss is at the arena's back, hittable, from the first second (today it comes into view at about 37 s). Fine, or should it start just past the back wall, which would mean a later start for the laying or a faster first stretch?
2. Past the middle: join the field (round as long as today, same bricks) or keep building at half speed (40 s longer, more coin a round)?
3. Throws while it lays: keep the hit throw, drop the timed one, or drop both?
