---
id: 418
title: "The boss builds Scatter (level 4)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> Scatter having constant movement and constant generating bricks

## Intent
Scatter, level 4, built as its round 3 mockup (371). There is no section: the boss creeps steadily at half the field's pace. It prints the room that opens in front of its moat one column at a time, top to bottom, from the same noise. Each printed brick is a ghost for a moment, then solid.

## Done when
- The boss creeps and prints Scatter as on 371's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Scatter at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- Scatter moves steadily, and the boss lays its bricks steadily (the owner).

## Your call
- 414's, for Scatter.

## Pointers
- 414's, and what 415 built for every level.
- `plan/371-boss-builds-scatter.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/371-3-scatter-boss-builds.html`.
- `levels/scatter.tscn`, `levels/level_4.tscn`.

## Feedback

## Notes
