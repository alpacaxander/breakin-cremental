---
id: 222
title: Invaders on the level generator
status: running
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
