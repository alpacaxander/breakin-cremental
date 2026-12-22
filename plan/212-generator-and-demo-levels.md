---
id: 212
title: A level generator on rows, density and speed, with Columns, March and Checkerboard on it
status: running
kind: build
parent: 211

---

## Original ask
See 211.

## Intent
A level is built from three parameters: rows, density as a percentage, and speed, the seconds a brick takes from coming into view at the back wall to the loss line *(assumed)*. Columns, March and Checkerboard are built this way. Rows stop at 64.

## Done when
- Columns, March and Checkerboard are each built from rows, a density percentage and a speed, and any of the three can be set for a round (for the bot and the tests at least).
- At their current values they build and play as they do now *(assumed)*: `tests/run.sh test` passes and a bot sample of each level matches its numbers before the change.
- Rows can be set up to 64 and no further; the docs' 32-row ceiling becomes 64.
- Arena Size and Brick Density still work, through the generator's rows and density.

## Decided
- See 211's Decided.

## Your call
- How the generator is organized, and whether the painted scenes stay as its input or go.
- How Brick Density's ranks map to the density percentage, and Arena Size's copies to rows.
- How speed becomes the advance's timing, and what each level's current speed is.

## Pointers
- See 211's Pointers.
- `docs/design.md` open question 3 and `docs/art.md` "Small sizes" (the ceiling, to change to 64).

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
