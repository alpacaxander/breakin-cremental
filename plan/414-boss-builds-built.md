---
id: 414
title: The boss builds the level, in the game
status: ready
kind: group
parent: 288
blocked_by: []
---

## Original ask
> 1. Boss should arive in the middle on time. The starting in view is just for visualization in mockup and can be thrown out when implemented.
> 2. The latest mockup for each level looks good.
>
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> The implementers must make the boss reach the midpoint on schedule.

Earlier, in 367 and its rounds:

> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now.

> This building of the level replaces the other methods of the boss creating bricks.

> Add a sort of ghost mode where the bricks are pass through while they are moving from the boss into possition. Take no damage in ghost mode.

> I changed my mind, the boss should stop generating in the middle.

> There seems to be a too big gap with the boss and the bricks on some levels. There should be a gap, but a relatively small & consistant one.

## Intent
Build into the game what the ten boss-builds mockups (368 to 377, round 3) show. Less of each level is laid up front, and the boss lays the rest as it comes on, by its level's own rule, at half the field's speed on average. It stops laying when it reaches the arena's middle, and it reaches the middle at today's time. Its front starting in view was only for the mockups: in the game it starts wherever makes the middle time hold, out of view if need be. The bricks the boss lays are the level's own: its pattern's HP, rolled explosive, splitter, shove, booster, Vault or Gilded as any level brick is, and they pay when broken *(assumed)*.

## Decided
- The boss lays the level's bricks as it comes on, and less of the level is laid up front (the owner, 367).
- It moves at half the field's speed on average, and how it lays and moves depends on the level (the owner, 367).
- Laying replaces every other way the boss makes bricks: no throws on any level, timed or on a hit (the owner).
- A brick on its way from the boss to its place is a ghost: balls pass through it and it takes no damage. It is solid once in place (the owner).
- The boss stops laying when it reaches the arena's middle (the owner), and from there moves on with the field, as today (the mockups, which the owner approved).
- The gap between the boss and the bricks it lays is small and consistent: the mockups' 4 columns (`Board.MOAT`; on Teeth the lane's own 4-column gap) (the owner approved the mockups).
- The boss must reach the arena's middle on schedule, at today's time, at every density: the owner's balance test, and not something to leave as a miss for review (the owner). The mockups' start with its front in view is dropped (the owner).
- Each level lays and moves as its round 3 mockup shows, except for the start (the owner: "The latest mockup for each level looks good").
- Checkerboard's and Invaders' schedules are their times with no throws, since the throws are gone (the owner: "Yes, switch both to their no-throw times").
- One build ticket a level, in the game's level order. The first, 415 (Columns), also builds what every level shares.

## Your call (each child)
- Where the boss starts, and where in its cycle, so that it reaches the middle on time *(assumed: running its half-speed cycle from the round's start, now that it may start out of view)*.
- Round 3 made some changes only to start the boss in view: Columns' and Locks' long first wait, Locks' wider room, Blocks' long first stand, Invaders' shifted squadrons, March's On time start, Checkerboard's front at column 20, Stairs' at 26, and Teeth's grid with its cut front tooth. Keep each change, or move the start instead. Record which.
- How the rule holds at every Brick Density, Arena Size and Long Field rank. The mockups covered the five densities at the base place.
- The middle-time test's tolerance: as tight as the game's tick allows (most mockups matched to 0.01 s).

## Pointers
- Each child's mockup, `plan/mockups-ball/r/<ticket>-3-<pattern>-boss-builds.html`: its engine holds the level's rule. Its ticket's Feedback and its Notes, round 3. All ten levels are on one page at `plan/mockups-ball/r/381-1-boss-builds.html`.
- `docs/design/levels.md` ("Building a level", "The advance", "The boss", the level tables, each "Level n").
- Code: `src/sim/round.gd` (the throws, `THROW_*`), `src/sim/level_move.gd`, `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/collide.gd`, `src/level/arena.gd`.
- Levels: `levels/<pattern>.tscn`, `levels/level_<n>.tscn`. Tests: `tests/cases/levels.gd`, `tests/cases/rules.gd`.
- `docs/art.md` ("Moving level", "Boss throw"), `docs/palette.md` (for the ghost's look) and CLAUDE.md, whose lines on the boss's throws will need to change.

## Feedback

## Notes
