---
id: 131
title: Mockup of each level's wave movement
status: running
kind: explore
parent: 129
---

## Original ask
> Level 1 should have each column move one at a time right after each other instead of the entire arena at once. Level 2 should have alternating rows moving forward at a time. Level 3 should have rear bricks move up first and interlock with the column (of squares made up of bricks to make the chess pattern) in front of it before the column in front of it moves up.

See 129.

## Intent
Let the user see the three levels' new movement before it is built, and settle its timing.

## Done when
- A round in the gallery (`plan/mockups-ball/r/131-1-*.html`, linked from `plan/mockups-ball/index.html`) animates each of the three levels' patterns advancing in its new way under a ball, with the boss arriving.
- Some odd bodies are on the field in each: a 2×2 and a 4×4 explosive, a Vault, Moss squares, including in level 3's empty squares, so the user can see how they ride along.
- Notes describe each level's timing and ask the questions it raises.

## Decided
- From 129: level 1's column is the 2-wide wall; on level 3 a band moves about a square's width, which depends on the square size at that iteration of the level.

## Your call
- The gap between level 1's walls, level 2's offset between rows, level 3's band timing; how fast the field comes on overall; whether to start from 069's artifact, which already has a column wave and a row cascade.

## Pointers
- `plan/069-brick-movement-mockup.md` (its artifact), `plan/mockups-ball/index.html`.
- `docs/design/levels.md` ("The advance", the boss table, "Layouts"), `docs/art.md` ("Moving level").

## Feedback

## Notes
