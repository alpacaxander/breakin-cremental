---
id: 374
title: "Boss builds the level: level 7, Teeth"
status: done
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

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m374-2 (`plan/mockups-ball/r/374-2-teeth-boss-builds.html`, gallery version `1798658170-fb76`; the page and its `r:2` line are in the gallery, the page in the working tree, not committed).

**How the boss lays and moves (round 2).** The field bites and trades walls as today. The repeat is two lanes: a floor tooth, a ceiling tooth and the 4-column gap behind each (14 columns at 25%, 18, 24, 24, 72 at 67%; one lane alone is a tooth on one wall, so the pattern repeats only every two). The boss starts at column 136, one past the back wall, out of view, and runs the cycle to the loss line: waits while the field (its floor comb, which the boss moves with as today) moves one repeat away; spawns the next repeat (its face flares; WAIT and MOVE are shown in the HUD); moves one repeat with the field, stopping mid-slide when the length is covered; and again. A repeat's two teeth grow out of the wall their lane switches to, at that lane's next switch (within a cycle of the spawn), over the comb's own quarter-cycle slide; while growing they are ghosts (the ball passes through, no damage, drawn as a faint outline) and solid once in place, pushing the ball out if it is inside. No throws.

**The two times.** The boss at the middle: 79.5 s building, 79.5 s today (79.47 against 79.47), at every density. In view: 1.4 s (25%) to 36.7 s (67%), today 36.7 s. At the loss line: 163 to 165 s building (it keeps laying), 119.7 s today. Up front: 429 of today's 759 bricks at 25%, 550 of 990, 672 of 1,248, 784 of 1,456, 896 of 1,792 at 67%; by the middle the boss has laid today's whole level, brick for brick; to the loss line it lays about half as much again (1,089 to 2,688).

**My calls.** The start: the boss's face at column 136 at every density, and where in its cycle it starts set so it crosses the middle when today's does (at 25% it is 1 column from the end of a wait, so it comes in at once; at 67% 57 columns into its 144-column cycle's wait, so it comes in at 36.7 s, as today). The standoff: in its moves the boss is tied to the back of its last repeat, so it can only cross the middle when today's does if that repeat ends where today's level ends (column 189 less the leftover). So it stands back from its last repeat by today's leftover room before the moat, plus the moat: 4, 3, 9, 9 and 21 columns at 25 to 67%. The alternative is to stand right behind each repeat and leave one wider gap, once, where the up-front teeth meet the first repeat it spawns.

Shortcuts as round 1: tooth columns drawn as 1-column 4-square bricks; a tooth never waits for the ball; the boss takes 400 hits.

Questions:
1. The standoff: the boss stands back from its last repeat by today's leftover room (4 to 21 columns, the most at 67% where the teeth are 32 wide). Fine, or stand right behind each repeat with one wider gap where the up-front teeth meet the first spawned repeat?
2. A spawned repeat grows at each lane's next switch, up to a cycle (2.5 s) after the boss spawns it, so the flare and the teeth are a moment apart. Fine, or grow at once from the walls when it spawns, outside the comb's rhythm?

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m374-3 (`plan/mockups-ball/r/374-3-teeth-boss-builds.html`, gallery version `1798661036-c80d`; the page and its `r:3` line are in the gallery, the page in the working tree, not committed).

**How the boss lays and moves (round 3).** As round 2 (the field bites and trades walls as today; the repeat is two lanes; spawned teeth grow out of the walls at their lane's next switch, ghosts while they grow; no throws), with: the boss's face starts at column 133, 2 columns inside the back wall, and runs its cycle from the start, partway into a wait (4, 6, 12, 12 and 60 columns of it left at 25 to 67%); it stands right behind every repeat it lays, so the gap in front of it is a lane's own 4 columns, as between any two teeth, at every density (checked in the page's engine: 4.00 in every move once the teeth have grown); at the middle it stops laying and moves on with the field, so from there it is today's boss.

**The two times.** The boss at the middle: 79.5 s building, 79.5 s today (79.47 against 79.47), at every density. In view: 0 s building, 36.7 s today. At the loss line: 119.7 s in both.

**My calls.** The gap: Teeth's lane already ends in a 4-column gap, so that is the moat; `Board.MOAT` on top would make it 8. The grid: with the gap fixed and the middle on time, the boss is at today's column 193 when it crosses, with its last repeat ending there, so every tooth sits on a grid ending at 193 rather than today's grid from column 24; the front tooth is cut at today's front, column 24 (whole from column 25 at 25, 42 and 50%; 3 of 5 columns at 33%; 21 of 32 at 67%). Up front 462, 583, 768, 896 and 1,190 bricks (today's whole level 759, 990, 1,248, 1,456, 1,792); the boss lays 5, 4, 3, 3 and 1 repeats (330 to 896 bricks), a little more in all than today, as the room before the boss shrinks from 12 to 29 columns to 4. Kept from round 2 (its question 2 went unanswered): a spawned repeat grows at each lane's next switch, up to 2.5 s after the flare.

Questions:
1. The gap is the lane's own 4 columns, the same as between teeth. Fine, or 4 more beyond it (`Board.MOAT` as the game counts it)?
2. The front: the teeth are set back to meet the boss at column 193, so the front tooth is cut at column 24 (21 of 32 columns at 67%). Fine, or shift the whole field back instead (front at column 25, 31, 25, 25, 49), or keep today's grid up front with one wider gap where it meets the first spawned repeat (5, 11, 5, 5, 29 columns)?
3. At 67% the repeat is 72 columns, so the boss waits 38 s at the back and lays one repeat all round. Fine, or make the repeat one lane there (36 columns, so it lays more often)?
