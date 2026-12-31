---
id: 419
title: "The boss builds Stairs (level 5)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> Stairs should be a column of squares & gaps, not a full staircase because that takes up too much of the screen.

> Stairs movement: You are not understanding the columns I am refering to. It looks like you are splitting multiple steps. It should generate a step for each stairecase each generation.

## Intent
Stairs, level 5, built as its round 3 mockup (372). Each section is the next whole step of every staircase, which at low density is a column of squares and gaps. It slides out of the boss's face as ghosts after a wait, and then the boss moves one section with the field.

## Done when
- The boss lays a step of every staircase each section, as on 372's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Stairs at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- Each time, the boss lays one step of every staircase: at low density, a column of squares and gaps (the owner).

## Your call
- 414's, for Stairs.

## Pointers
- 414's, and what 415 built for every level.
- `plan/372-boss-builds-stairs.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/372-3-stairs-boss-builds.html`.
- `levels/stairs.tscn`, `levels/level_5.tscn`.

## Feedback

## Notes
- **Built:** Stairs' boss lays the next step of every staircase (`src/sim/laying/stairs.gd`, named by `levels/stairs.tscn`): each section is every step whose back falls in the next 4 columns (the slope), picked by a new optional filter on `Round.lay`. It holds until the room in front of it holds the section and the moat, lays it as ghosts, each step sliding out whole with its front at the boss's face (round 3's look, rather than the shared column-by-column extrusion), then moves 4 columns with the field. That makes 11 sections up to column 133 at every density. New `tests/cases/lays_stairs.gd`; `tests/run.sh test` (with `middle`) and `boot` pass.
- **Your call, Stairs:** the half-speed cycle runs from the round's start, placed by walking it back from column 138 as Columns' is. So the boss starts in view at column 96 (94 at 42%), as round 3 did: from out of view, half speed can't reach the middle on time (round 2's finding). With Long Field it starts out of view, up to 25 columns past the wall. Round 3's move of the stairs to column 26 is dropped. The sections follow the steps' own backs, so the gap stays the moat with the painted front at 24, and the last section holds the 2 columns the pattern's end cuts at 25%. Checked once at all 150 Brick Density × Arena Size × Long Field combinations against the same board laying nothing: the same tick every time. Tolerance: the middle test's half tick.
- **Shared fix in `Round._sort`:** level 5's schedule (72.067 s) is 2 ticks ahead of its no-throw time at 25 to 42%. The cause: a step still owed when the next cycle is sorted waited for the next wave to fire, unless some body was blocked (the throws happened to keep one blocked). `_sort` now marks such a step owing, so it is taken at the sort, as MOVING LEVELS describes. Laid and unlaid, level 5 now hits 72.067 at every rank; every other level's middle time and the rest of the suite are unchanged.
- The backward walk in `start` mirrors Columns'. Once all ten levels are in (430), it could move to `Laying` as a shared helper.
