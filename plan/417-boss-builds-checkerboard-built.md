---
id: 417
title: "The boss builds Checkerboard (level 3)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Checkerboard, level 3, built as its round 3 mockup (370). The boss holds while the field moves one repeat away. Then it lays the next pair: the front column of squares slides out of its face at a wait's last beat, and the rear column at the next rear beat, each a ghost for its slide. Then it moves one repeat with the field.

## Done when
- The boss lays Checkerboard's pairs as on 370's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Checkerboard at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Checkerboard.

## Pointers
- 414's, and what 415 built for every level.
- `plan/370-boss-builds-checkerboard.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/370-3-checkerboard-boss-builds.html`.
- `levels/checkerboard.tscn`, `levels/level_3.tscn`.

## Feedback

## Notes
