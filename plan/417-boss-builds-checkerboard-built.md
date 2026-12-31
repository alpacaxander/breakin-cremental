---
id: 417
title: "The boss builds Checkerboard (level 3)"
status: done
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

> Yes, switch both to their no-throw times

(Asked whether level 3's middle times may be the times its laid boss gets now that the throws are gone, 0.05 to 0.15 s off the recorded times with throws, or held to those by a deliberate delay.)

## Notes
- **Built:** `src/sim/laying/checkerboard.gd`, named by `levels/checkerboard.tscn`, reusing Columns' cycle and start. `columns.gd` is split into `_walk` and `_lay` so Checkerboard can override them. The boss lays each pair in its last hold: the front column of squares slides out of its face at that hold's front beat, and the rear column waits at the face until the next rear beat's step slides it into the front column's holes. `Round.haunt` gained a start time and a stagger for this. New `tests/cases/lays_checkerboard.gd`; `tests/cases/levels.gd`'s Checkerboard cells and counts and levels.md's Level 3 section and table follow the pattern's move.
- **The owner's answer:** level 3's line in `tests/middle.json` is now its laid, no-throw times, 70.25, 70.5, 70.45, 70.45 and 70.45 s, and level 3 is out of `unlaid`. At 33% that line says 70.5, not the old `unlaid` 70.35. The pattern's move to column 20 causes it, not the laying: the lone last column holds the boss's step 0.15 s, the same with or without laying, and no front that keeps the 4-column moat gives 70.35.
- **Your call, the start:** column 72, with the boss's front 3 columns in view at every density. Today's middle time leaves 8 cycles, and at half speed the boss holds 4 of them, which puts it at 72. Starting out of view would need it to come on faster than half speed. It walks back from the middle as Columns does, but reaches `length` as late as lets it hold no more than half the field's columns. At 33%, whose last copy needs only 2 holds, that means starting a cycle into a hold.
- **Your call, round 3's front:** kept at 20, and not only for the start in view. The middle time fixes the boss at columns ≡ 0 mod 8 after each step, so a 4-column moat needs pair fronts ≡ 4 mod 8, and only 20 keeps the last pair whole at 25% and from 42%. 33%'s 36 is dropped (one painted front serves every density), so its last copy is a lone front column, 92–99.
- **Your call, every place:** checked once over 150 combinations (5 densities, Arena Size 0 to 4, Long Field 0 to 5). The laid boss reaches the middle on the same tick as the same board unlaid, with the same squares made, and the gap after its steps is never less than the moat. Where the pattern ends short of `length`, the last hold opens that room. The tolerance is the test's own, half a tick.
