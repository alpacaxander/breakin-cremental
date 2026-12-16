---
id: 116
title: The magenta brick that breaks into smaller bricks
status: done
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
- Built: `Brick.fracture` (breaks left), rolled last in `Round._make` (never with another kind); once a piece's HP is gone `Round._fracture` puts its two halves (`Brick.pieces`, `Brick.span` in quarters) of half its HP in its place, so every tier pays the brick's HP again. One `Brick` holds the cell (hp = its pieces'); `Board.brick_rects` is what stands for the sweep and `bricks_in`. `hit_brick`'s `half` became `at` (the ball's hit point), shared with small splitters. Arena draws look C: a 1-unit (at least 1 px) hairline in `Palette.BASE` for the next break only, one hole per piece. Rules test `_fracture`; docs (bricks.md, upgrades.md, art.md, palette.md, architecture.md, design.md, CLAUDE.md: 37 upgrades, 116 copies).
- My calls: two Damage upgrades, Fracture (+4% a copy, 4 copies, 1,500 ×3) and Fault Lines (1 copy, 20,000), on the web left of Damage % at (-3, -9) and (-5, -9); icon a tall brick with a hairline and two chips (plus / pair badges). A piece's break is a `brick_hit` (as small splitters'), only the last a `brick_broken`, so the cell counts one break and its burn spreads then. Procs hit the cell once and take its top piece (blast, arc, shard, burn tick); Chain Lightning strikes the cell once. It is never explosive, so the blasts-die-out contract is unchanged. Not in `src/debug/phases.gd` yet: the next campaign cut places it.
- Test helpers: `soften` (tests/shots/fx.gd) now also clears `fracture` and sets `worth` 1, so a softened brick breaks on one hit and pays 1 (a softened splitter kept its column's worth, which the extra roll exposed in level.gd's cash-out).
- Checked: `tests/run.sh test`, `boot`, `bot check` pass; `shots level` shows the hairlines on maxed levels 1 and 3. Not seen by the user: the brick in the game, its pieces, the icon. Skipped: the seam opening over 0.12 s and the break's chips per piece (a piece's break shows a hit's flash and chips). At level 3's zoom, under the CRT, the hairline is faint, as 115 warned.
