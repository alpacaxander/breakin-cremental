---
id: 214
title: Scatter on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 204 as a level pattern on the generator: built from rows, density and speed, moving as 204 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/204-scatter-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/204-scatter-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/204-scatter-mockup.md` leaves open.

## Pointers
- `plan/204-scatter-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/204-4-halftone-sizes.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built: `levels/scatter.tscn` (20 rows, column 24 painted as its front, `length` 104), read by name as Stairs is (`level=scatter` for the bot, with `rows=`, `density=`, `speed=`). Its `noise` (a FastNoiseLite: Perlin, 2 octaves, 16 columns a cell, seed 1) sends `Board.densify` to `Board._scatter`: one noise run, front column to the moat, ranked, a ramp 45% of the ranks wide risen (Rise) until the density averages the percent asked, an 8 × 8 Bayer dither, painted by square as runs of 1 to 4 squares in each brick cell, `repeat` the whole span so nothing is copied and the boss throws its columns. Grown rows run the noise on at the same scale. `Round._odd` rolls a painted brick shorter than 4 squares at its share and keeps its explosive within it (unchanged for 4-square bricks). Docs: levels.md "Scatter", architecture.md.
- My calls: 20 rows (the user's base of 20), 27.5% (round 4's 50% empty, 5% solid), 38.5 and 55% at ranks 1 and 2; the whole field a column every 1 s (73 s to the loss line); HP 25 to 50 and a 9,000 boss, as Stairs; sea, no motif; the bot names it `scatter`.
- Checked: `tests/run.sh test` passes (new Scatter checks in `tests/cases/levels.gd`); bot samples at max ranks at 20, 12, 40 and 64 rows, 25 to 67% and 30 to 120 s all play (64 rows 67%: 7 of 8 cleared). A headless ASCII dump of the layout reads as halftone noise; not seen on screen.
