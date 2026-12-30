---
id: 416
title: "The boss builds March (level 2)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> There are exceptions to this like the alternating rows of march.

> March movement: Alternating rows should move together and move past the other alternating rows. They should ladder past each other.

## Intent
March, level 2, built as its round 3 mockup (369). Its bands ladder: each set of alternating bands steps a whole repeat past the other, which changes today's March motion too. As each set steps, the boss lays each of its bands' next group into the room the step opens, as a ghost.

## Done when
- March's bands ladder and the boss lays them as on 369's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for March at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- March's alternating bands move together and ladder past each other (the owner).

## Your call
- 414's, for March.

## Pointers
- 414's, and what 415 built for every level.
- `plan/369-boss-builds-march.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/369-3-march-boss-builds.html`.
- `levels/march.tscn`, `levels/level_2.tscn`.

## Feedback

## Notes
