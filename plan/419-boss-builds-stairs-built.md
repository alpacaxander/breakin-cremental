---
id: 419
title: "The boss builds Stairs (level 5)"
status: running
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
