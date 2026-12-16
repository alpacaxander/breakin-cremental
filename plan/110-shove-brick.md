---
id: 110
title: Shove becomes a green special brick, like the explosive brick
status: running
kind: build
blocked_by: [109]
---

## Original ask
> Change the knockback to be a green special brick like explosion brick.

## Intent
Shove (the cut Knockback's successor) stops being a chance on every break. Instead, like Explosion's explosive bricks, Shove copies give plain bricks a chance to be a green shove brick, and breaking one pushes the field back.

## Done when
- A plain brick has a chance per Shove copy to be a green shove brick, rolled the way explosive bricks are.
- Breaking a shove brick pushes the field, the boss with it, back as Shove does today; other breaks no longer roll Shove.
- A shove brick looks green and is told apart from the other special bricks at a glance.
- A rules test covers the roll and the push.
- The docs say it: `docs/design/bricks.md` (Shove), `docs/design/upgrades.md` (Shove's effect), `docs/palette.md` (the green), `docs/art.md` if it lists the special bricks.
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Decided
- Shove is a special brick, rolled like the explosive brick.
- It is green.

## Your call
- The chance per copy (today 2% a break; explosive bricks are 0.75% a copy) and whether Shove keeps 3 copies and its prices.
- Whether a brick can be both a shove brick and explosive or a splitter *(suggestion: never, as explosive and splitter are never both)*, and the order of the rolls.
- Whether a proc's break of a shove brick shoves (today every break does, whatever broke it).
- Which green: palette.md ties each hue to one meaning, and green is the Survival nodes' `99e65f`; Shove is a Survival upgrade, so that green may fit. Say what you picked in palette.md.
- Whether thrown bricks (103) and small splitters can be shove bricks.

## Pointers
- `src/sim/round.gd`: `_make` (where explosive and splitter bricks are rolled) and the Shove push added in 091.
- `docs/design/bricks.md`, the Shove row (line 64) and "Splitters"; `docs/design/upgrades.md`, the Shove row (line 127); `docs/palette.md`, the explosive brick and Survival rows.
- `plan/099-explosive-bricks.md` and `plan/091-split-and-shove.md`, Notes: how explosive bricks and Shove were built.

## Feedback

## Notes
