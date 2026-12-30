---
id: 420
title: "The boss builds Jostle (level 6)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Jostle, level 6, built as its round 3 mockup (377). The boss lays the last of today's strips: for each one it stands still while the field makes room, pushes the strip's crates out of its face as ghosts, then moves with the field. Each strip's crates stand at the strip's back edge, so the crates it has just laid sit 4 columns from its face.

## Done when
- The boss lays Jostle's strips as on 377's round 3 page, keeping the 4-column gap after every push. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Jostle at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Jostle.
- Whether a ghost crate shoves loose crates aside, as on the mockup, or passes through them (377's question 3, not answered).

## Pointers
- 414's, and what 415 built for every level.
- `plan/377-boss-builds-jostle.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/377-3-jostle-boss-builds.html`.
- `levels/jostle.tscn`, `levels/level_6.tscn`.

## Feedback

## Notes
