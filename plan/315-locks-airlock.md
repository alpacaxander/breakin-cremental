---
id: 315
title: Locks rebuilt as C, Airlock
status: done
kind: build
parent: 288
blocked_by: []
---

## Original ask
> Lock fixes, Use C, Airlock pattern.

(The owner's pick among 308's four Locks fix mockups, 309 to 312: C, Airlock, `plan/mockups-ball/r/311-1-airlock.html`.)

## Intent
The built Locks plays as 311's Airlock: doors that slide shut one after another, so the pair of an A frame and a shut B door is a solid wall, and a ball between two shut doors is locked in.

## Done when
- `levels/locks.tscn` plays 311 round 1's Airlock: A frames and B doors with rooms between, each door's halves sliding steadily to meet in the middle, the doors closing front to back and opening back to front, and a shut door sealing the lane (no gap at the walls) at every Brick Density rank and every Arena Size up to 64 rows, at whatever place Locks plays (316 moves it to level 9).
- A ball can be locked in during play, and the round's rules still hold for it (a door that meets a ball, a field that never waits, 305).
- `tests/run.sh test`, `boot` and `bot check` pass.
- `docs/design/levels.md` (Locks, its density row) and `docs/art.md` say what changed.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- C, Airlock, as 311 round 1 shows it (the owner).
- 308's Decided, as 311 bent them: a shut door needs each wall's block at 25% at least, so at low density the rooms between doors shrink first, and the blocks thicken from rank 2.
- Every move slides steadily (305).
- No balance-bot runs (288's middle path); `bot check` still runs.

## Your call
- 311's four open questions, defaulting to round 1's choices unless the build shows a reason: rooms between doors and how big at rank 0 (12 columns, 26% laid, traps little); the stagger between doors (spread over half a beat, 77 to 154 ms at 24 rows; or a fixed time a door); whether a sealed room holding a ball is tinted in play; and round 2's question of a fixed stagger at big arenas.
- Whether locked-in time needs anything in play beyond the doors, given UI text stays minimal.

## Pointers
- `plan/311-locks-fix-airlock.md` (its Notes: the layout table, timing, the lock rule), `plan/mockups-ball/r/311-1-airlock.html` (the page's engine), `plan/mockups-ball/r/311-2-airlock-sizes.html` (every rank and size at once).
- `plan/308-locks-fixes.md` (what went wrong); `levels/locks.tscn`, `src/sim/board.gd`, `src/sim/level_move.gd`.

## Feedback

## Notes
Locks is now 311 round 1's Airlock. `Board._locks` lays units of an A frame, a B door (6 columns each) and a room, picking block share and room from `Board.AIRLOCK` (311's table: 25/25/29/29/33% blocks, rooms of 12/6/5/2/0 columns) by the nearest density. `Board.slab` names a column's frame, door or room. `Round._lock` moves one door per lock, front to back as they shut and back to front as they open, spread over `Round.DOOR_BEAT` (a quarter cycle), and each door slides over that same quarter cycle. Wait-for-ball (2 s, then the ball goes into the frame in front) and the field that never waits (305) are as before. New checks in `tests/cases/levels.gd`: at every rank and every size from 12 to 64 rows, each shut door and its frame cover the whole height, and a moving ball placed between two shut doors stays between them until they open. levels.md (the Locks section, its density row, slide times), art.md (Moving level) and architecture.md (densify) are updated. `test`, `boot` and `bot check` pass. Nobody has seen it in motion: no shots or clips were made.

### For review
- Rank 0's rooms are 12 columns (26% laid, traps little), as in round 1. The other choices were 6-column rooms (33%) or shorter rooms near the front. Round 1's choice stands because nothing in the build argued against it, and the owner can change one number in `Board.AIRLOCK`.
- The stagger is spread over half a beat (77 to 154 ms at 24 rows, about 24 ms at 64 rows and 67%), as in round 1. The other choice was a fixed time a door (say 0.3 s), with the close beat running longer at big arenas. This keeps the four equal beats (205's Decided), and `Round.DOOR_BEAT` is the one knob.
- A sealed room is not tinted and a locked ball is not ringed. The other choice was round 1's faint sky tint. The shut doors already show the lock, the owner wants minimal UI, and a tint would mean a flood fill every frame plus a new draw layer. Add it if play shows locks go unnoticed.
- Nothing else marks time spent locked in during play (round 1's LOCKED counter and share line were there to judge the mockup).
- Density between the ranks (the generator's `density=`) lays the nearest Airlock rank, not a blend.
