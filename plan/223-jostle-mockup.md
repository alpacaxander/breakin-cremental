---
id: 223
title: Jostle mockup (squares of bricks that rotate and bounce)
status: running
kind: explore
parent: 202
---

## Original ask
> Right now bricks are on a pretty strict grid. Give me some ideas where that is not true and bricks can move and rotate differently.

> Give me a mockup of a level where squares of bricks can rotate, move side to side, and bounce off each other and walls. Pick a name for this level.

## Intent
A mockup of a level off the strict grid: squares of bricks that rotate, move side to side, and bounce off each other and the walls.

## Done when
- A gallery round (`plan/mockups-ball/r/223-1-*.html`, linked from `plan/mockups-ball/index.html`) shows the level running through its movement, with a ball playing itself.

## Decided
- The level is named Jostle (the planner's pick, as the user asked).
- Its bricks come in squares that rotate, move side to side, and bounce off each other and the walls.
- Each mockup shows its movement, not a still layout (202).
- Every level takes Arena size (rows, up to 64), Density (%) and Speed (seconds from entering to the loss line); each level decides how it meets them (209, 211).

## Your call
- What "side to side" is in the horizontal arena (toward and away from the paddle, up and down, or free) *(assumed: free drift while the field comes on toward the paddle)*.
- The squares' sizes, how fast they spin and drift, what a ball's hit does to them, and how they come on toward the loss line.
- How it meets Arena size, Density and Speed, and whether the page offers controls for them.
- How many designs to show.

## Pointers
- `docs/design/levels.md` (the grid, the advance, the loss line, the boss) and `docs/design/physics.md` (collision today: swept, against one edge of an upright brick).
- Earlier level rounds for the gallery's look and a self-playing ball: `plan/mockups-ball/r/207-4-shove-sizes.html`, `r/208-2-squadrons-sizes.html`.
- Gallery rules: `plan/mockups-ball/index.html` (round line in `M`, STATUS map).

## Feedback

## Notes
