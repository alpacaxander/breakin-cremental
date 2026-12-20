---
id: 185
title: "Retune upgrade costs so level 3's phase 1 is not too short"
status: running
kind: build
parent: 133
blocked_by: [183]
model: opus
---

## Original ask
> Write a new ticket to retune some upgrade costs to address the level 3 phase 1 being too short issue. Mark as ready.

## Intent
Since Brick Density (177, 178), level 3's phase 1 on the best-value path lasts 5 rounds, under the 6 to 12 wanted: the denser level 2 pays the way to level 3 faster. Retune some upgrade costs so it lands back in range.

## Done when
- On the best-value path (`bot paths`), level 3's phase 1 runs 6 to 12 rounds, and no phase that was in range before (178's run) is pushed out of it.
- Brick Density's rank 1 is still bought in level 2's phase 3 (178's Decided).
- The phase presets (183's) are remade from the new run, and the docs and tests that pin the changed prices follow.
- Notes give the phases before and after, and which costs moved and why.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- The fix is upgrade costs, not the levels or the arena.
- Brick Density rank 1 in level 2 phase 3 (178).

## Your call
- Which costs move, and by how much; whether to check the other strategies as well as best value.

## Pointers
- `plan/178-brick-density-balance.md` (Notes: the phases and why phase 1 got short), `plan/165-balance-pass-long.md` (Notes: how the long pass tuned).
- `data/upgrades/*.tres` (costs and growth), `tests/balance.gd` (`bot paths`), docs/design/upgrades.md (the list and its prices), docs/design.md ("Where it stands").
- Disk rule since the disk filled: stop under 20 GB free, cap long runs with `timeout`, leave nothing running.

## Feedback

## Notes
