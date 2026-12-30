---
id: 423
title: "The boss builds Locks (level 9)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Locks, level 9, built as its round 3 mockup (376). Each section is a room: an A frame and a B door. It slides out of the boss's face as ghosts over a beat's first quarter, and the door shuts as round 2 had it. When it moves, the boss stands the 4-column moat behind its last door.

## Done when
- The boss lays Locks' rooms as on 376's round 3 page, keeping the 4-column gap whenever it moves. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Locks at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Locks.

## Pointers
- 414's, and what 415 built for every level.
- `plan/376-boss-builds-locks.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/376-3-locks-boss-builds.html`.
- `levels/locks.tscn`, `levels/level_9.tscn`.

## Feedback

## Notes
