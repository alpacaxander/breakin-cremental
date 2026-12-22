---
id: 217
title: Big blocks on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 207 as a level pattern on the generator: built from rows, density and speed, moving as 207 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/207-big-blocks-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/207-big-blocks-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/207-big-blocks-mockup.md` leaves open.

## Pointers
- `plan/207-big-blocks-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/207-4-shove-sizes.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built `levels/blocks.tscn` (read by name, the bot's `level=blocks`, title "Blocks") with a new `SHOVE` advance: `Board._blocks` lays 24-column blocks, tall and short by turns, a 2-row (4-square) gap at each wall at every size (Stretch), and `LevelMove.wave_at` steps the boss first, then the lanes back to front 0.2 s apart (squeezed to fit half a cycle on big arenas). Docs: levels.md "Blocks", architecture.md.
- My calls: 20 rows, 47% (Brick Density 47/60/67%, 207's ranks), 2 columns every 2 s (73 s to the line), HP 25 to 50 and a 9,000 boss at 104 as the siblings, sea, no motif. Density moves along one way, space 24 to 3 columns and the short blocks' step in from "a brick tall" to 0, and lays the point nearest the asked fill (about 23% to 71% at 20 rows; 25% asked lays 24.8%); rows re-pick it, so a bigger arena keeps the density with taller blocks. Rows and gaps are in game rows (2 squares a row), as 207's mockup counts them. The last block is cut at the moat, as in 207.
- Not done: 207's weight (the advance's effects pushed harder) is visual and left to the arena when 211 puts Blocks in the game; today it shows the normal advance effects.
- Verified: `tests/run.sh test` passes (new `_blocks` case: shapes by density and rows, pacing, the shove order, comes-on at 20 and 64 rows/67%, throws); `bot sample level=blocks` runs at default, `rows=64 density=67 speed=30 ranks=max` (cleared 8/8) and `rows=40 density=25 speed=120`.
