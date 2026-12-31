---
id: 430
title: "Validate the ten built levels together, on main"
status: running
kind: build
parent: 414
blocked_by: [415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 431]
---

## Original ask
> Add a validation after all the levels are in. Merge everything to main and clean up / remove old worktrees when done.

> The implementers must make the boss reach the midpoint on schedule.

## Intent
415 to 424 were built side by side in separate worktrees and merged into main one after another. This ticket checks, on main, that the ten levels work together after those merges. It fixes whatever the merges broke, so nothing is left half-merged before the owner plays.

## Done when
- On main, the full checks pass, and Notes give each result:
  - `tests/run.sh test`
  - `tests/run.sh boot`
  - `tests/run.sh bot check`
  - a longer logic and physics fuzz run over all ten levels (`docs/architecture.md`, "Tests")
- The middle-time test holds the boss to today's time on all ten levels, at every density. A spot check at the top Arena Size and Long Field ranks also holds.
- On every level, a played round shows the boss laying its sections as ghosts that turn solid. There are no throws, and nothing is laid past the middle. Check it with `tests/run.sh shots` or a short clip, and say in Notes which levels were looked at.
- `docs/design/levels.md`, `docs/art.md`, `docs/design.md` and CLAUDE.md agree with the code and with each other on how the boss lays each level.
- Anything a merge broke or left half-done is fixed in this ticket's commit, and Notes list each fix.

## Decided
- 414's.

## Your call
- How long the fuzz runs.
- Which levels get a clip and which a still.

## Pointers
- 414's, and the Notes of 415 to 424 (their calls, and the misses or risks they flagged).
- `docs/architecture.md` ("Tests"), `tests/run.sh`.
- Check level 3's new schedule in `tests/middle.json` (70.25, 70.5, 70.45, 70.45, 70.45 s, from 417) against the board with no laying at each density, since 417 recorded its laid times after moving the pairs to column 20. Notes say how far apart they are.
- `tests/run.sh test` now takes over 15 minutes (417). Say in Notes how long it takes. If one case dominates, it may move behind an opt-in, as the long fuzz runs are.
- Known failure on main since 57aef81 (418 meeting 428): `tests/cases/fx.gd`'s check "on level 4 ... one unfolds into view" fails, since Scatter prints its ghosts in place. Teeth (421) had the same mismatch and fixed it in its merge.

## Feedback

## Notes
