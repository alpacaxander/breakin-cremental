---
id: 224
title: Jostle on the level generator
status: running
kind: build
parent: 211
blocked_by: [212]
cleanup: simplify
---

## Original ask
> C Rack is what I like most with mixed sized squares. But the bricks should come into the arena on the grid exactly. Right now there seems to be a little bit of varience in the placement. Lock this in.

## Intent
The pick of 223 as a level pattern on the generator: Rack, with mixed-size squares that come into the arena exactly on the grid, sit still until the ball knocks them loose, then rotate, move and bounce off each other and the walls, built from rows, density and speed so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and behaves as `plan/223-jostle-mockup.md`'s Decided section says.
- Every brick comes into the arena exactly on the grid.
- The ball, the procs and the loss line work with squares that are loose, moving and rotated.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`, `bot sweep level=jostle`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/223-jostle-mockup.md`'s Decided section.
- Each level decides its own way of meeting the size, density and speed parameters; 64 rows is the upper limit (209, 211).
- It is not added to the game's level list yet; the reorganization (211) decides where it goes, as for 213 to 217 and 222.

## Your call
- Whether squares grow with the arena, and what a broken square does (shrinks to the bricks left, as round 1 did, or splits into pieces), unless the user answers 223's questions 2 and 3 first.
- How collision with rotated squares is built (`docs/design/physics.md`), and how procs that find neighbours by grid cell treat a loose square.
- Its base rows, density and speed, its HP, tint and motif, and the boss's throw.

## Pointers
- `plan/223-jostle-mockup.md` (Decided, Feedback, Notes) and its round, `plan/mockups-ball/r/223-1-jostle.html` (design C).
- 213 to 217's and 222's Notes: how the other patterns were put on the generator (`src/content/levels.gd`, `src/sim/board.gd`, `src/sim/round.gd`, `src/sim/level_move.gd`, `levels/*.tscn`).
- See 211's Pointers.

## Feedback
- Approved: "Yes" (to building 224 after the 222 simplify pass).

## Notes
