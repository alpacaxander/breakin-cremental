---
id: 212
title: A level generator on rows, density and speed, with Columns, March and Checkerboard on it
status: done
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

- After it closed, on its question (Arena Size keeping columns a second or the seconds to cross), the user: "212, Use columns a second." As built; nothing to change.


## Notes
- Built: `Levels.read(n, rows, density, speed)` is the generator (0 = the level's own), and the bot takes `rows=`, `density=`, `speed=` (in the paths' cache fingerprint too). The painted scenes stay as the pattern it works on. Rows: `Board.grow` tiles down or cuts, clamped at `Board.MAX_ROWS` 64; docs' 32-row ceiling is now 64 (levels.md, art.md, design.md OQ 3). Bot samples (fresh, max, phase 2, mid ranks) are identical to before, JSON for JSON; `tests/run.sh test` passes.
- Density: each scene's `fills` gives the percent at each Brick Density rank (Columns 25/33.3/50, March 25/34.3/50, Checkerboard 25/33.3/50); a set density scales them, so ranks step up from it. A round packs to the scene's `density` layout whose fill is nearest; I added layouts (Columns repeat 12 to 4, 25-75%; March 30, 40, 57, 67%). Checkerboard keeps only its 3: a pair steps a square's width, so `repeat` must stay a multiple of 8, and 50% is the most a checkerboard holds.
- Speed: seconds from the back wall to the loss line on average; it scales the advance's `every` and `apart` (`by` stays, so the waves keep their shape). Current speeds: Columns 41 s, March 57 s, Checkerboard 73 s, all 1 column a second. It is set at the level's rows before Arena Size, so Arena Size keeps the columns a second (its rounds run longer, as now) rather than holding the seconds; say if Arena Size should hold the speed instead.
- Unchecked: the step effects (0.4 s glow, 0.12 s slide) at very fast speeds, where `every` gets short.
