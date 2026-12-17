---
id: 144
title: Boss Damage on procs' hits, Deep Strike on the boss
status: ready
kind: build
parent: 133
blocked_by: [140]
---

## Original ask
> Procs damage should include damage to boss.
> Deep strike does apply to boss.
> Create a ticket to fix these and mark it ready.

(In reply to 139's Notes: "procs' base excludes Boss Damage", and "Execute and Opener also apply on the boss, Deep Strike not (depth 0)".)

## Intent
Two of 139's calls are reversed: a proc's hit on the boss gets Boss Damage as a ball's hit does, and Deep Strike applies on the boss as it does on bricks.

## Done when
- A proc's hit on the boss (Explosion, Chain Lightning, Frag, Burn) deals Boss Damage's extra share, tallied as Boss Damage's own damage.
- Deep Strike applies to hits on the boss, tallied as Deep Strike's own damage.
- Rules checks in `tests/cases/rules.gd` for both.
- `docs/design/bricks.md` (and wherever else 139 wrote the old rule) says so.
- `test`, `boot`, `bot check` pass.

## Decided
- Boss Damage applies to procs' hits on the boss.
- Deep Strike applies to the boss.

## Your call
- How deep the boss counts for Deep Strike (it stands at the field's far end).

## Pointers
- `plan/139-boss-and-conditional-damage.md` (Notes: how the bonuses and their tally were built).
- `src/sim/round.gd` (`_bounce`, `hit_brick`, `EXTRAS`, the procs' hits), `src/sim/brick.gd` (`depth`).
- `docs/design/bricks.md`, `tests/cases/rules.gd` (`_bonuses`).
