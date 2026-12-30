---
id: 421
title: "The boss builds Teeth (level 7)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Teeth, level 7, built as its round 3 mockup (374). The repeat is two lanes. The boss stands right behind each repeat it lays, and the teeth grow out of the walls at their lane's next switch, ghosts while they grow. The gap is the lane's own 4 columns.

## Done when
- The boss lays Teeth's lanes as on 374's round 3 page, with a lane's 4-column gap in front of it. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Teeth at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Teeth.

## Pointers
- 414's, and what 415 built for every level.
- `plan/374-boss-builds-teeth.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/374-3-teeth-boss-builds.html`.
- `levels/teeth.tscn`, `levels/level_7.tscn`.

## Feedback

## Notes
