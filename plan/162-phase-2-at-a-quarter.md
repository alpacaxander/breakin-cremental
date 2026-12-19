---
id: 162
title: Phase 2 starts when a round deals 25% of the boss's HP
status: ready
kind: build
parent: 133
---

## Original ask
> Lets change phase 2 to the point when the player can deal damage at least 25% of the bosses max health.

## Intent
Phase 2 ("the boss is reached") no longer starts at the first round that damages the boss at all. It starts at the first round that deals at least 25% of the boss's max HP. Phase 1 lasts until then.

## Done when
- The bot (`tests/balance.gd`: the sampler's tally, the paths' phase changes, the flags) starts phase 2 at a round's median damage to the boss of at least 25% of its max HP, and the report shows it.
- `docs/design.md` ("Progression") and `docs/design/overview.md` ("Level phases"), plus any other doc that defines phase 2, give the new rule.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- 25% of the boss's max HP in one round.

## Your call
- Whether the phase table's comments or the pace bands need words changed (the bands' numbers stay: no balance in this ticket).

## Pointers
- `tests/balance.gd` (phase 2 "from the first that damages the boss", `boss_damaged`), `src/debug/phases.gd` (its header).
- `docs/design.md`, `docs/design/overview.md`, `docs/devtools.md`.

## Feedback

## Notes
