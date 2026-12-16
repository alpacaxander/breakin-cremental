---
id: 116
title: The magenta brick that breaks into smaller bricks
status: running
kind: build
parent: 113
blocked_by: [115]
cleanup: simplify
---

## Original ask
> New enemy type that is unlocked with upgrades and increased spawn chance with upgrades. I am not sure what it would be called or what it would look like. It should have the same color as the normal brick but be visualy identifyable. But it would break apart when hit into smaller bricks and sub bricks would also pay when broken. Thus increasing the density of bricks.

## Intent
Build the brick 115's mockup settled: magenta like a plain brick but told apart at a glance, breaking into smaller bricks that pay too, so the field holds more to break. See 113.

## Done when
- An upgrade brings the brick in and upgrades raise its spawn chance; a level brick rolls to be one as it is made, as the other kinds do.
- It looks as 115's feedback picked, in magenta, and reads apart from a plain brick.
- Hit, it breaks into smaller bricks as 115's feedback decided, and the smaller bricks pay when broken.
- Its upgrades are on the web, with icons and cards.
- A rules test covers the roll, the break into pieces and the pieces' pay.
- `tests/run.sh shots level` shows it on the board; the docs say it (113's standing rules).

## Decided
- Same colour as the plain brick, but visually identifiable.
- It breaks apart when hit into smaller bricks; the smaller bricks also pay when broken.
- Unlocked with upgrades, its spawn chance increased with upgrades.
- From 115's Feedback (round 4 answers):
  - Look C (Fracture's look in `plan/mockups-ball/r/115-4-breaking-brick.html`): hairline seams. "Only its next break": a whole brick shows one break line, and each half shows one of its own once it breaks.
  - "One hole for each piece": the whole brick, then each half, then each quarter, has one damage hole sized to that piece.
  - It breaks apart "once its hp is gone". "The sub bricks have proportional hp. So half brick has half, quarter brick has a quarter."
  - "Each brick and sub brick pay according to its hp."
  - One break (halves) to start; the second break (quarters) is an upgrade, Fault Lines.
  - "Only normal bricks": it is never also explosive, a splitter or a shove brick.
- Its name: Fracture ("Fracture is good.").

## Your call
- Its upgrades beyond the unlock and Fault Lines, their category and the numbers (115's answer 13: "You decide").
- Whatever else 115's Feedback leaves open.
- How the pieces meet the procs (a blast over the pieces, Burn's spread, Chain Lightning's reach) and the explosion contract in `tests/cases/contracts.gd` (more bricks in a blast's reach).

## Pointers
- `plan/115-breaking-brick-mockup.md`: Feedback and Notes, and its gallery round.
- `src/sim/round.gd`: `_make` (the kind rolls) and the small splitters (`Brick.halves`, Splitter Split), the nearest thing built.
- `src/sim/brick.gd`, `src/sim/board.gd` (`brick_rect`), `src/sim/coins.gd`.
- `plan/104-splitter-brick.md`, `plan/110-shove-brick.md`: Notes on how the last two brick kinds were built.
- `src/level/arena.gd`, `src/ui/palette.gd`, `src/ui/upgrade_icon.gd`, `src/hub/web.tscn`.

## Feedback

## Notes
