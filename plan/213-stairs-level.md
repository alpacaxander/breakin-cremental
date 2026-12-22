---
id: 213
title: Stairs on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 203 as a level pattern on the generator: built from rows, density and speed, moving as 203 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/203-stairs-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/203-stairs-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/203-stairs-mockup.md` leaves open.

## Pointers
- `plan/203-stairs-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/203-3-wide-bands-opening.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built: `levels/stairs.tscn` (20 rows, 45° bands 8 wide, channels 8, 4-column opening, front cut at 24, `repeat` 16, length 104), read by name with `Levels.read_named` as the level after the last (pay as level 4), so `Levels.count()` and the game's list are unchanged; the bot takes `level=stairs` with `rows=`, `density=`, `speed=`. Its density is a `slope` on the scene: `Board._stairs` keeps the channel and widens the band to any percent (50/60/67% at ranks 0-2), never narrower than the slope, so the opening stays 4 columns and Stairs holds 33% at the least (asked 25% it lays 33%). The advance is a new `LevelMove` ROWS wave: 1 column every 1 s, the cycle rolled over the brick rows, down then up by turns, the boss with the last (`wave_at` now takes the grid's height and the cycle). Docs: levels.md "Stairs", architecture.md.
- My calls: base 50% and 1 column a second (73 s to the loss line at 20 rows); HP 25 to 50 and a 9,000 boss (March's, until 211 sets one HP for all); violet, no motif (a stairs backdrop would be new art).
- Checked: `tests/run.sh test` passes (new Stairs checks in `tests/cases/levels.gd`); bot samples at max ranks at 12, 20, 40 and 64 rows, 25 to 67% and 30 to 120 s all play and clear. Not seen on screen.
