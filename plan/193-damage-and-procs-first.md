---
id: 193
title: "Bot: \"damage first\" becomes \"damage and procs first\", presets rerun"
status: running
kind: build
blocked_by: [192, 194]
---

## Original ask
> I think the damage first problem is an issue with catagorization of upgrades. I made a new ticket to change catagorization. Update damage first strategy to be damage and procs first and rerun after the changes.

The damage first problem (183's Notes, "Finding"): the "damage first" bot path never leaves level 1 phase 1 in 150 rounds. It bought Damage ×50, Boss Damage ×11, Arena Size and Brick Density (all in today's Damage category), and never Multiball, the Guide or Boss Slow, which every path that reached phase 2 had.

## Intent
After 192's new categories are in, the balance bot's "damage first" personality becomes "damage and procs first": it prefers copies from the Damage and Procs categories together, where today it prefers Damage alone. Then the bot's presets are rerun on the new categories and the new personality, so 183's presets and 184's Admin picker reflect them, and we see whether the stall is gone.

## Done when
- `tests/balance.gd`'s strategies have "damage and procs first" in the place of "damage first"; the other personalities are as 192 leaves them.
- `tests/run.sh bot presets` is rerun after 192 and `src/debug/phases.json` is regenerated, with "damage and procs first" in it.
- The Notes say how far each personality gets (its phase cuts per level), with "damage and procs first" against the old "damage first" (level 1 phase 1 only).
- `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- "Damage first" is replaced by "damage and procs first".
- The presets are rerun after 192's recategorisation.

## Your call
- How "damage and procs first" picks between the two categories (the cheapest copy of either is the obvious reading) *(assumed)*.
- Whether 192's other per-category personalities (hits, income, control first) and "procs first" stay as they are (they do unless something breaks).

## Pointers
- `tests/balance.gd`: `_strategies()` and THE PATHS comment (the strategy rules, SAVE).
- `src/debug/phases.json`, `src/debug/phases.gd` (`Phases.owned`), `tests/cases/contracts.gd` (walks every stored path).
- `plan/183-presets-by-personality-and-key-order.md` (Notes), `plan/184-admin-resources-and-preset-picker.md`, `plan/192-recategorize-upgrades-by-effect.md`.

## Feedback

## Notes
