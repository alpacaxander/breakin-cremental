---
id: 202
title: Level concepts for levels 4 to 10, mocked up with their movement
status: done
kind: group
---

## Original ask
> Lets commit to 10 different levels.
>
> Right now we have 3 levels with 3 different design concepts. I need to think of many new ones. Can you give me some ideas?

Then, on the planner's list of ideas (Stairs, Chevrons, Scatter, Blocks, Corridor, Teeth, Cells, Tide, Medley):

> Lets make some mockups including the movement cycle

## Intent
The game will have 10 levels, so 7 more after Columns, March and Checkerboard. Each level is a concept: a shape for its bricks and a way the field comes on toward the paddle. The user picks the concepts from mockups, so each child ticket mocks up one concept, several designs of it, and every design shows its movement cycle running.

## Done when
- Every child ticket is closed.

## Decided
- The game has 10 levels.
- Each mockup shows its movement cycle, not a still layout.

## Your call (applies to every child)
- How many designs a round shows, and the controls.
- The field's size for each design: levels 4 to 10 have no row counts yet. The guidelines in levels.md ("Designing a level") are a starting point; rows must be a multiple of 4.
- Whether a ball plays the field, and whether a boss and its moat show.
- Whether to start from 131's wave movement mockup or write the page fresh.

## Pointers
- `docs/design/levels.md`: "Rules" (the grid, a painted brick is 1 column × 2 rows), "The advance" (how the three levels move today), "Arena size", "Designing a level" (rows, fill, columns a second), "Layouts" (the three levels as drawings).
- `src/sim/level_move.gd`: the four wave kinds the game has (FIELD, LANES, BANDS, PAIRS). A concept may need a new one; the mockup doesn't have to fit these.
- `plan/mockups-ball/r/131-2-wave-movement.html`: the last mockup of the advance, live on all three levels.
- `docs/art.md`: "Level screen" and the "Moving level" effect (glow, slide, land). `docs/palette.md`: level tints and brick colours.
- `plan/mockups-ball/index.html`: the gallery. Add the round to `M`, inside the list, before `];`.

## Feedback

- "Use your suggestions." (in planning 288; closed: 203 to 210 are done, and the picked concepts are built on the generator; their place in the game is 288's stage 4.)

## Notes
- 2026-12-26: every child is closed (203 to 208 and 223, Jostle). The 10 levels are designed and built (211). Open for the user: close 202?
