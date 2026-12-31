---
id: 418
title: "The boss builds Scatter (level 4)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> Scatter having constant movement and constant generating bricks

## Intent
Scatter, level 4, built as its round 3 mockup (371). There is no section: the boss creeps steadily at half the field's pace. It prints the room that opens in front of its moat one column at a time, top to bottom, from the same noise. Each printed brick is a ghost for a moment, then solid.

## Done when
- The boss creeps and prints Scatter as on 371's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Scatter at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- Scatter moves steadily, and the boss lays its bricks steadily (the owner).

## Your call
- 414's, for Scatter.

## Pointers
- 414's, and what 415 built for every level.
- `plan/371-boss-builds-scatter.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/371-3-scatter-boss-builds.html`.
- `levels/scatter.tscn`, `levels/level_4.tscn`.

## Feedback

## Notes
- **Built:** `src/sim/laying/scatter.gd`, named by `levels/scatter.tscn`. As the round is built it takes off today's halftone past the room the boss starts with. It then prints those bodies back, cycle by cycle, as ghosts in their places, column by column and top to bottom (`Round.imprint`), so by the middle the field is today's level brick for brick. The boss creeps at half pace: a column every other cycle, each step sliding over two cycles (`Laying.slide`, a new hook that `Round._advance` reads). Round now lands a ghost before anything moves in a step. Without that, a ghost on a field that creeps never lands, because its slide ends just as the next step re-slides it; Jostle may hit the same. New case `tests/cases/lays_scatter.gd`. `levels.gd`'s 64-row Scatter fill is now measured on the laid-out board, since the round takes off what the boss prints. `middle.gd` passes for every level. Level 4 is at 70.25 s on every rank. `tests/run.sh test` and `boot` pass.
- **Your call, start:** being on time at exactly half pace means starting at column 82.5. Starting out of view would take at least 60% of the field's pace (371, round 2), so I kept Decided's half pace and on-time arrival. The boss starts at column 83, 7 columns inside the back wall. It creeps at exactly half pace to column 46, then takes the cycle into the middle at the field's pace. Overall that is 38/75 of the field's pace. I checked all 150 Density × Arena Size × Long Field combinations once against the same board with no laying: same tick at the middle, and the same bodies laid by then. Where the cycles to the middle are odd, it stands still for the first one. Scatter had no round 3 change to keep.
- **Your call, the print:** the Round calls a rule once a cycle, so the boss prints half a column a cycle, the top half and then the bottom. A body appears once its back column, plus its top's share of the height, is short of where the moat's front stood as the cycle began. It turns solid as the cycle's step ends, about 1.3 s later rather than the mockup's 0.5 s, and once solid it always has the moat in front of it. A finer print head or a shorter ghost would need a ghost hidden until its print time. That belongs with the animation presets (425), as do the mockup's violet print head and beam, which are not built.
- **For the user:** the boss is in view from the start, because half pace forces it (out of view means round 2's 61% pace). It can be hit from the first seconds, where before 414 it came into view at about 28 s: `contracts` with every upgrade now clears level 4 in 2.6 s.
