---
id: 423
title: "The boss builds Locks (level 9)"
status: done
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
- **Built:** `src/sim/laying/locks.gd`, named by `levels/locks.tscn`: the boss holds until the next unit (frame, door and the room in front) fits with the moat, moves a unit's length with the field, and holds again; each unit comes out at the next beat as one ghost sliding 16 columns over a quarter cycle (`Round.haunt_as_one`), at its place as the beat began, stepping with the field half a cycle on. The units past its start are built and filled with the round and taken off until laid. A door laid on a close shuts with the spread as a ghost (`Round._snap` now moves ghosts, which no ball holds). New `tests/cases/lays_locks.gd`; the Locks pattern tests in `levels.gd` check only the units laid up front and lock a ball in on level 9's place (door 1 is laid up front there). `test` (all but the two Locks checks, then fixed and rerun alone), `middle` (93.917 s at every rank) and `boot` pass.
- **Your call, start:** round 3's long first wait and start in view are dropped, as 415 did: the boss runs its half-speed cycle from the round's start, placed by walking it back from column 286 on the step before its front reaches the middle, so it starts out of view at 180, 174, 176, 180 and 180 by rank and comes into view at 10 to 15 s (6 to 12 units up front). On time at every Brick Density; checked once at the Arena Size and Long Field corners (0 and 3 copies, 0 and 5 ranks, ranks 0, 2 and 4) against the same board with no laying: the same tick in all 9 (at 3 copies of Arena Size it can start 2 columns in view).
- **Your call, the wider room:** kept, but moved to the last room: the last unit stands flush to the moat (`Board._locks`, with `Board.slab` knowing it), 6, 12, 8, 8 and 6 columns wider by rank, so the layout does not hang on the boss's start, the last hold is that much longer, and the moat stands behind the last door past the middle too. The level laid by the middle is today's unit for unit.
- **Known edge:** the last unit comes out on the crossing cycle's beat, an open at level 9's own size; where Arena Size or Long Field make it a close, its door's turn to shut comes on the tick it lands, so it lands first (420's landing order, merged in) and shuts solid, not as a ghost.
