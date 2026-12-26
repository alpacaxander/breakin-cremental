---
id: 224
title: Jostle on the level generator
status: done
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
- Built `levels/jostle.tscn` (read by name, the bot's `level=jostle`, title "Jostle") with a `JOSTLE` advance and a rigid body, `src/sim/crate.gd` (`Crate`, `Brick.crate`): `Board._jostle` racks strips of crates 4, 8 and 12 squares a side (small, medium, small, large, small, medium by turns, small strips filling the end), each exactly on brick cells, the strip widths picked for the density (26/39/53/68% laid at 25/40/55/70% asked); FILLING keeps every body inside one crate (`_fits`). Only the boss is sorted into the cycles; the whole field steps with it each cycle (`Round._drift`, queued, so a fast speed never skips one). A ball's hit knocks a crate loose at the point (`KNOCK` 420), a blast away from its centre (300); loose crates slide, spin, meet each other (racked ones go loose) and the top, bottom and moat walls with 223's separating-axes contacts, restitution 0.5 and friction. Docs: levels.md "Jostle", physics.md "Turned bricks", architecture.md.
- My calls: crates keep their sizes as the arena grows (the mockup's; a taller arena holds more); a broken crate shrinks to the box of its bricks left (round 1's). A loose crate's bodies leave `Board.squares` and keep their squares as its own frame: the ball meets them in that frame (`Collide.crates`, exact for the face, the ball as if turned with it), shards too (`Board.loose_at`); blasts, burn's spread and the loss line use their bounding boxes (ponytail); loose crates are found through 64-unit bins (`Board.file`, `crates_in`). Base 20 rows, 40/55/70%, 1 column a second (73 s to the line), HP 25 to 50 and a 9,000 boss at 104, sea, no motif; the boss throws a 4 x 4 crate on a brick row in front of the moat, flung loose at 180 units/s, spinning. The arena draws a loose crate's bricks turned (no slide or step glow).
- Verified: `tests/run.sh test` passes (new `_jostle` case: layout and fill at 25 to 70%, 12 and 64 rows; filling within crates; pacing; a hit knocks a crate loose and spinning; a 45-degree crate turns the ball and is never entered; a blast and a shard reach turned bodies; the field steps racked and loose together; a loose crate crosses the loss line; the throw; comes on at 20 and 64 rows/67%). `bot sample level=jostle` plays at default, `ranks=max` (8/8 cleared), `rows=64 density=67 speed=30 ranks=max` (4/8), `rows=12 density=25 speed=120`, `rows=40 density=10 speed=240 ranks=max` (8/8) and `rows=64 density=40 speed=120 ranks=max` (7/8); `bot sweep level=jostle rows=32 density=40 speed=60` runs. Not seen on screen.
- For balance: at 64 rows and 30 s, maxed, half the rounds lose the paddle in seconds, mostly to loose crates the balls and blasts knock over the loss line (129 of 157 crossings in one round); the 20-row field clears. The full suite's "28 ObjectDB instances leaked" warning predates this (it shows with the Jostle case off).
