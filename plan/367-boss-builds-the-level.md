---
id: 367
title: The boss builds the level as it comes, mockups for each level
status: ready
kind: group
parent: 288
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
On every level the boss lays the level's bricks as it advances, instead of the whole level being built up front. The field moves on as its pattern does; the boss follows at half the field's speed on average, and the room that opens between them is where it lays the next section, in a way that suits each level's pattern. Less of the level is laid at the start. The boss still reaches the middle of the arena when it does today. One mockup per level (368 to 377) shows how.

## Shared brief (every child)
- One live page, `plan/mockups-ball/r/<id>-1-<pattern>-boss-builds.html`, in the ball build gallery: its `M` line in `plan/mockups-ball/index.html` with `g:"Boss builds the level"` and `gr:"<level>, <Pattern>"` (read the live version first and keep every line, since the sibling tickets edit it too; on a version conflict, re-read and retry). No separate artifact.
- The level at its place in 316's order (`levels/level_<n>.tscn`: its rows, pace and length; 316 may still be committing it), a ball playing itself, from the round's start until the boss has crossed the middle of the arena and well after.
- The boss moving forward at on average half the speed of the rest of the bricks, laying the pattern's next section into the room behind the field, in a way that fits the pattern's own motion.
- A "Today" switch for the level as built now, and for each, the time the boss reaches the arena's middle, so the balance test can be checked on screen: the two times match.
- Every move slides steadily (305). Switches for the Brick Density ranks (25, 33, 42, 50, 67%) and for speed.
- Its ticket's Notes: the link, how the boss lays and moves on this level, the two times, and questions. Status needs-input; commit only the ticket file, as `<id>: ready for input`.

## Decided
- The boss generates the level's bricks as it moves forward, and moves forward (the owner).
- The boss moves on average at half the speed of the rest of the bricks, which leaves room for it to generate the next section (the owner).
- How the movement and the laying work depends on the level (the owner).
- Less of the level is generated up front (the owner).
- Balance test: the boss reaches the middle of the arena at the same time as now (the owner).
- One agent per level (the owner's rule: one agent per creative variant).

## Your call (each child)
- How much is laid up front, how the boss lays each section (row by row, in waves, as throws, by its pattern's rule), and whether its half speed is steady or in steps.
- What becomes of today's boss throws (`Round.THROW_*`) beside the laying.

## Pointers
- `docs/design/levels.md` ("Building a level", "The advance", "The boss", each "Level n"); `src/sim/level_move.gd`, `src/sim/board.gd`, `src/sim/round.gd` (the advance, the boss's throws); `levels/<pattern>.tscn`, `levels/level_<n>.tscn`.
- Today's motion: `plan/mockups-ball/r/304-3-movement.html` and its clips in `plan/mockups-ball/r/304-3/`; `plan/briefs/318-field.gd` and `plan/briefs/318-field/<n>.json` (the first 12 s of each level, recorded from the game's rules).
- A mockup engine to start from: `plan/mockups-ball/r/311-1-airlock.html` (a level, a ball and the boss in JS).

## Feedback

## Notes
