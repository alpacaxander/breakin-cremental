---
id: 193
title: "Bot: \"damage first\" becomes \"damage and procs first\", presets rerun"
status: done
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
Built in 54d4ea3 (`tests/balance.gd` +15 −12, `src/debug/phases.json` regenerated).

- **What:** a category path holds a list of categories; "damage and procs first" takes the cheapest copy of either Damage or Procs within the same reach (SAVE rounds of pay), else the cheapest, and stands third in the table, where "damage first" stood. Hits, income and control first are 192's, unchanged; there is no separate "damage first" and "procs first" is gone from the bot too, as its one category is now half of the new one.
- **Your call:** the cheapest copy of either (as assumed). The other personalities stay as they are.
- **Ran:** `bot presets` (168 paths, 2,770 s at 16 workers) after 192 and 194. `test` and `bot check` pass.
- **How far each gets** (today's key order, chain_lightning > explosion > frag > splitter_chance): the round each phase starts, per level, and in brackets the cut (copies owned as it starts); "x" is never reached in 150 rounds.

| Personality | L1 phases 1 / 2 / 3 | L2 phases 1 / 2 / 3 | L3 phases 1 / 2 / 3 | Last clear | Over the 24 key orders |
|---|---|---|---|---|---|
| best value | 1 / 16 / 19 (0 / 41 / 46) | 20 / 28 / 36 (49 / 70 / 88) | 37 / 43 / 47 (91 / 122 / 146) | round 47 (150) | all clear L3 |
| save up | 1 / 67 / 68 (0 / 74 / 79) | 69 / 69 / 71 (88 / 88 / 97) | 72 / 74 / 80 (99 / 115 / 148) | round 80 (155) | all clear L3 |
| **damage and procs first** | 1 / 58 / 58 (0 / 49 / 49) | 59 / x / x (49 / x / x) | x | x | 18 stop in L2 phase 1; the 6 that take Splitter first reach L2 phase 2 at 99, phase 3 at 106 and L3 phase 1 at 107 |
| *old damage first* | *1 / x / x (0 / x / x)* | *x* | *x* | *x* | *all 24 in L1 phase 1* |
| hits first | 1 / 17 / 21 (0 / 41 / 43) | 22 / 41 / 61 (45 / 58 / 90) | 62 / 81 / 98 (92 / 115 / 152) | round 98 (157) | all clear L3 |
| income first | 1 / 16 / 20 (0 / 45 / 47) | 21 / 29 / 37 (51 / 70 / 89) | 38 / 47 / 53 (92 / 119 / 148) | round 53 (160) | all clear L3 |
| control first | 1 / 45 / 54 (0 / 45 / 52) | 55 / 90 / 106 (53 / 74 / 96) | 107 / 133 / x (96 / 125 / x) | x | 16 reach L3 phase 2 without the kill; the 8 that take Splitter first clear it (round 139 or 140) |
| cheapest | 1 / 17 / 28 (0 / 41 / 52) | 29 / 36 / 45 (54 / 68 / 88) | 46 / 51 / 56 (91 / 112 / 142) | round 56 (147) | all clear L3 |

- **The stall:** half gone. Damage and procs first now kills level 1's boss in round 58 (phases 2 and 3 start together: the first round to reach the boss kills it), with Damage ×50, Boss Damage ×12, Damage % ×4, Crit, Execute, Opener, Burn and also Multiball, the Guide, Boss Slow and Return Lane (bought as the cheapest when no Damage or Procs copy was in reach). It then sits in level 2's phase 1 from round 59 to 150 in 18 of 24 orders: its 49 copies don't reach level 2's boss, and it keeps buying Damage. A balance matter for 164/165, as before.
- **For the owner:** control first no longer clears level 3 in 16 of its 24 orders (survival first, its old self, did in today's order at 155 copies); 194's 5% explosives came in between, so it isn't 192 alone. `Phases.owned(..., strategy="procs")` now matches "damage and procs first" (the first name holding it); there is no procs-first preset left. design.md's "Where it stands" still says damage first never reaches level 1's boss; it is 165's measurement and was left as is.
