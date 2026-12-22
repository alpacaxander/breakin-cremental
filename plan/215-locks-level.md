---
id: 215
title: Locks on the level generator
status: done
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 205 as a level pattern on the generator: built from rows, density and speed, moving as 205 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/205-locks-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/205-locks-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/205-locks-mockup.md` leaves open.

## Pointers
- `plan/205-locks-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/205-4-slabs-sizes.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
- Built: `levels/locks.tscn` (20 rows, column 24 painted, `length` 104), read by name as Stairs and Scatter are (`level=locks` for the bot, with `rows=`, `density=`, `speed=`). A new `LevelMove` LOCKS advance lays it out (`Board._locks`: whole 6-column slabs, A and B by turns from A, a block of half the density at each wall, the lane between) and moves it (`Round._lock`, `_snap`): the B halves snap shut in the middle at each cycle's start, open on the next, and the field steps half a cycle on, so the beats are close, move, open, move. `Round._fits` cuts no body across two slabs. A ball in a lock's way holds it up to 2 s, then is put out of the way toward the paddle. Docs: levels.md "Locks", architecture.md.
- My calls: base 50% (25/50/25), 60 and 70% at ranks 1 and 2 (round 4's); 4 beats of 1 s, 2 columns a step (73 s to the loss line at 20 rows); the slabs stay 6 wide at any rows, and only the blocks and lane scale; HP 25 to 50 and a 9,000 boss, as Stairs and Scatter; rust, no motif; B looks like A at rest. Shut, B leaves a strip at each wall half the lane tall, so below 50% those strips open onto the A lanes.
- Not done: the 0.4 s snap is a picture, and the rules snap at once (`shifted` with 0 columns, so the arena redraws at once). The arena's slide is left for when 211 puts Locks in the game (`ponytail:` in Round's LOCKS doc).
- Checked: `tests/run.sh test` passes (new Locks checks in `tests/cases/levels.gd`). Bot samples at max ranks at 12, 20, 40 and 64 rows, 25 to 67% and 30 to 120 s all play and clear, and a fresh save loses every round. An ASCII dump of the cycle shows the B halves meeting in the middle. Not seen on screen.
