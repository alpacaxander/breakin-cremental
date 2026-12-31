---
id: 420
title: "The boss builds Jostle (level 6)"
status: done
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
- **Built:** `src/sim/laying/jostle.gd`, named by `levels/jostle.tscn`. As the round is built, it takes the last strips of `Board._jostle`'s field off the board. It then lays them one strip a cycle: it stands for the strip's width, pushes the crates out of its face as ghosts that slide out whole, and moves the strip's width. `Board._jostle` now racks each strip's crates at its back edge, every strip a column early, so the front crates still stand at 24. The leftover becomes a seam in front of the last strip up front, so the gap is 4 columns at the start and after every push. Round now lands ghosts before anything moves in a step: on Jostle a ghost's slide ends just as the next drift starts, and drifting first restarted the slide, so on the bare pattern's 1 s cycle it never landed. New case `tests/cases/lays_jostle.gd`. `middle.gd` holds level 6 at 75.283 s at every density. A one-off check of all 150 Brick Density × Arena Size × Long Field combinations matched today's time with the boss out of view.
- **Your call, the start:** I dropped round 3's in-view start. The boss lays the most strips that leave it out of view at the start with its last stand before the middle: 4 to 6 strips on level 6, starting at columns 122 to 128, against round 3's 5 to 7 strips from 109 to 117. I kept round 3's back-edge crates and its seam. It comes into view at 8 to 19 s (31 s before) and reaches the line at the same ~115 s.
- **Your call, ghosts and loose crates:** a ghost passes through loose crates, as every level's ghosts touch nothing. If a loose crate has slid into the strip's room, the strip lands over it and they part when either is knocked (a `ponytail:` note in jostle.gd). A strip's crates slide out together, not rippled 0.06 s top to bottom as on the mockup, since `haunt` staggers by column only. Middle-time tolerance: `middle.gd`'s half a tick, unchanged.
