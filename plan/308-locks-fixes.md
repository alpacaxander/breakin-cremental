---
id: 308
title: Locks' intent back, mockups of fixes
status: done
kind: group
parent: 288
blocked_by: []
---

## Original ask
> Level 4 Locks also did not keep its intent durring implementation. The point is that doors slide closed to lock balls behind. Give me some mockups of some fixes for the design.

## Intent
Locks, as built, lost the point of its design: doors slide closed and lock balls in behind them. Several mockups, one concept each (309 to 312), of fixes that bring that back.

What went wrong, from 304's report: at the built level's 25% start each wall's block is 1/8 of the height and the lane 3/4, where 205-4's pick had 25/50/25. Shut, a B slab is a short plug in the middle of the lane, open at both walls, so nothing seals and no ball is ever locked in. And the slabs snap (they jump) where the mockup's moved in 0.4 s.

## Shared brief (every child)
- One live page, `plan/mockups-ball/r/<id>-1-<name>.html`, in the ball build gallery: add its `M` line to `plan/mockups-ball/index.html` with `g:"Locks fixes"` and `gr:"<letter>, <concept>"` (re-read the file just before editing it, since the sibling tickets edit it too), and update the gallery artifact (c17cd350-d2bc-4689-8b25-a43735ea50ad; on a version conflict, re-read and retry).
- Locks at level 4's place: 24 rows, 1.08 columns a second, a ball playing itself and the boss. Switches for each Brick Density rank (25, 33, 42, 50 and 67%) and Arena Size up to 64 rows, as 205-4 showed them.
- Doors slide steadily, never jump (the owner's ask on 305). A ball locked in is marked, and a count of time spent locked in shows, so the concept can be judged by whether it actually traps balls.
- A "Today" switch draws the built Locks beside it for comparison.
- Its ticket's Notes: the link, the concept's numbers, and questions. Status needs-input; commit only the ticket file, as `<id>: ready for input`.

## Decided
- The point of Locks: doors slide closed to lock balls behind (the owner).
- 205's Decided still stand unless a concept says why it bends one: the cycle close, move, open, move; slabs 6 columns wide; four equal beats; density narrows the lane that locks; Arena Size scales everything.

## Pointers
- `plan/205-locks-mockup.md` (its rounds, Feedback and Decided), `plan/mockups-ball/r/205-2-locks.html` (B Rooms), `plan/mockups-ball/r/205-4-slabs-sizes.html` (the pick).
- The built level: `levels/locks.tscn`, `src/sim/level_move.gd`, `src/sim/board.gd`; `plan/220-density-goals.md` Notes (its density ranks); `plan/304-levels-vs-mockups.md` Notes, `plan/mockups-ball/r/304-1-levels-vs-mockups.html`, `plan/mockups-ball/r/304-2-movement.html` (`r/304-2/l4.mp4`).

## Feedback

> Lock fixes, Use C, Airlock pattern.

(C, Airlock, is built as 315.)

## Notes
