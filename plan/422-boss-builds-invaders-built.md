---
id: 422
title: "The boss builds Invaders (level 8)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Invaders, level 8, built as its round 3 mockup (375). Once the next squadron fits in front of its moat, the boss launches it out of its face as a ghost. It then moves a pitch, up to 4 columns a beat, never into the moat.

## Done when
- The boss launches Invaders' squadrons as on 375's round 3 page, keeping the 4-column gap through each move. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Invaders at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Invaders.

## Pointers
- 414's, and what 415 built for every level.
- `plan/375-boss-builds-invaders.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/375-3-invaders-boss-builds.html`.
- `levels/invaders.tscn`, `levels/level_8.tscn`.

## Feedback

## Notes
