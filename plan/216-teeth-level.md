---
id: 216
title: Teeth on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 206 as a level pattern on the generator: built from rows, density and speed, moving as 206 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/206-teeth-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/206-teeth-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/206-teeth-mockup.md` leaves open.

## Pointers
- `plan/206-teeth-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/206-4-relay-grow.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built `levels/teeth.tscn` (read by name, the bot's `level=teeth`) with a `TEETH` advance: `Board._teeth` lays the lanes (tooth + 4-column gap, floor and ceiling by turns), `LevelMove.wave_at` steps the ceiling comb first and the floor's (and the boss) 0.15 s on, and Round's Locks machinery (`_lock(odd)`, `_snap`) now also switches the combs' walls, the ceiling-painted comb half a cycle in and the other a quarter cycle (1 s) after. Docs: levels.md "Teeth", architecture.md.
- My calls: 20 rows, 29% (Brick Density 29/39/50%), 4 columns every 4 s (73 s to the line), HP 25 to 50 and a 9,000 boss at 104 as Scatter and Locks, violet, no motif, named "Teeth". Density widens the teeth (4 to 8 columns), then lengthens them from 7/12 to 3/4 of the height (39 to 50%), then widens them on (34 at 67%, 70% at most); rows grow the length at 7/12, width kept. The 1 s relay gap is a quarter cycle, so it scales with speed.
- Verified: `tests/run.sh test` passes (new `_teeth` case in tests/cases/levels.gd: shapes by density and rows, pacing, the full cycle, comes-on at 20 and 64 rows/67%, throws); `bot sample level=teeth` runs at default, `rows=64 density=67 speed=30 ranks=max` and `rows=40 density=25 speed=120`. Unseen: the switches snap at once, with no slide drawn.
