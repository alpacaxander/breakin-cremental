---
id: 183
title: "Phase presets for every bot strategy and key order"
status: running
kind: build
parent: 133
cleanup: simplify
---

## Original ask
> Extend the dev tools. Able to add different resources and different kinds of presets for each phase for different personalities and different key upgrades.

Answers to the planner's questions: personalities are "Bot strategies" ("Use the balance bot's own strategies as personalities: best value, save up, each category first (Damage, Speed, Procs, Survival), cheapest. Each preset is cut from that strategy's path at each level's phase changes, so it's a save a player could really reach."); key upgrades are "Pick the key order" ("Choose which key node is taken first, second and so on. The preset comes from a bot path that took the keys in that order, so the nodes behind each key are bought too.").

## Intent
Today there is one set of phase presets: the copies owned at the start of each level's three phases, cut by hand from the bot's best-value path (`src/debug/phases.gd`). This ticket makes a set for every personality, meaning each of the bot's strategies, and for each order of the key nodes. Each preset is cut from a bot path that played that strategy and took the keys in that order, at its phase changes, so it is a save a player could reach. The Admin panel (184) and the bot's `phase=` key read them.

## Done when
- For each bot strategy and each key order, the copies owned at the start of every level's phases (and after the last clear) are stored where the game reads them, made from `bot paths` runs, not copied by hand.
- One command remakes them after a balance pass, and docs/devtools.md or the bot's header says which.
- Best value with the keys in today's order gives the presets of today's `phases.gd` (from the same run), and the bot's `phase=` still works, now able to name a strategy and key order.
- A check in `tests/cases/` fails if a stored preset can't be bought in its order through the web (as contracts.gd checks today's).
- `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- Personalities are the bot's strategies (the user's answer above).
- Key upgrades are picked as the order the key nodes are taken, from a bot path that took them in that order (the user's answer above).

## Your call
- Where the presets are stored and their format; how `bot paths` plays every strategy in every key order (today only the cheapest strategy varies the order) and how long the run takes; which strategies count (e.g. whether "cheapest" stays one personality whose key order is the axis).
- What a preset holds for a phase a path never reaches, or reaches on the same round as the one before.

## Pointers
- `src/debug/phases.gd` (today's table and `owned`), `tests/balance.gd` (THE PATHS, `_strategies`, `phase=`), `src/debug/admin.gd` (`_presets`).
- `tests/cases/` (contracts.gd checks the presets today), `docs/devtools.md` ("What exists today"), docs/design/upgrades.md (the phase table).

## Feedback
> Mark as ready.

## Notes
