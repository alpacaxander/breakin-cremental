---
id: 222
title: Invaders on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
> A. Bigger arena should make squadrons taller to keep the rough density. 
> B. Good
> C. New, small squadron
> D. 4
>
> Mark this as decided / approved.

(Answers to 208's round 2 questions; the generator and its three parameters are 211's ask.)

## Intent
The pick of 208 as a level pattern on the generator: built from rows, density and speed, moving as 208 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/208-invaders-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`, `bot sweep level=<name>`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/208-invaders-mockup.md`'s Decided section.
- Each level decides its own way of meeting the size, density and speed parameters; 64 rows is the upper limit; a bigger arena keeps the columns-a-second rate (209, 212).
- It is not added to the game's level list yet; the reorganization (211) decides where it goes, as for 213 to 217.
- 220's density goals are undecided: use the densities 208's round 2 packs to.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- How the arena's added length is filled (more squadrons, or the same ones further apart), given taller squadrons keep the density.
- The new small squadron's size and where it lands.
- Anything else `plan/208-invaders-mockup.md` leaves open.

## Pointers
- `plan/208-invaders-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/208-2-squadrons-sizes.html`.
- 213 to 217's Notes: how the other patterns were put on the generator (`src/content/levels.gd`, `src/sim/level_move.gd`, `levels/*.tscn`).
- See 211's Pointers.

## Feedback
- Approved: "Mark this as decided / approved."

## Notes
- Built `levels/invaders.tscn` (read by name, the bot's `level=invaders`, title "Invaders") with a new `INVADERS` advance: `Board._invaders` lays squadrons of 4 files from column 44 in 208 round 2's three styles (the one whose own fill is nearest the density, then the squadron pitch that brings it nearest; ~50% at most), files as tall as the rows let them; Round's `_march` sweeps each squadron (`Squad`, `Brick.squad`) a square a tick and steps it 4 columns at the edge of its standing bricks, `every`/(room+1) a tick, up to 1.5x as it thins, waiting while it would come within a column of the one ahead; only the boss takes the cycles' steps, banking none. Docs: levels.md "Invaders", architecture.md, Round's INVADERS.
- My calls: 24 rows, 90 x 24, boss at 119 (208's mockup), 27/36/50% (round 2's), 4 columns every 4 s (1 column a second, 89 s to the line at 24 rows), HP 25 to 50 and a 9,000 boss as the siblings, rust, no motif. Bigger arenas add squadrons (the length grows by 15 columns a copy, as round 2) and re-pick the pitch to hold the density. The throw is a squadron of 2 files of half the aliens (rounded up), back column just in front of the moat, centred, sweeping against the rearmost, landing only a column clear of it (so it fills gaps the player opens at the back). A squadron never waits for the ball: a sweep shoves it out ahead (behind at a wall), a step carries it.
- Not done: no glow before a squadron's step and no slide (the arena's, when 211 places it; `ponytail:` in Round's INVADERS doc).
- Verified: `tests/run.sh test` passes (new `_invaders` case: layout by density, rank and rows, pacing, the sweep and step timings, the wait, the ball shove, the throw, comes-on at 24 and 64 rows/67%); `bot sample level=invaders` at default, `ranks=max`, `rows=64 density=67 speed=30 ranks=max` (8/8 cleared) and `rows=12 density=25 speed=120`, and `bot sweep level=invaders rows=32 density=40 speed=60`, all play. Not seen on screen.
