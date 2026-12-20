---
id: 184
title: "Admin panel: every resource, and presets by personality and key order"
status: done
kind: build
parent: 133
blocked_by: [183]
---

## Original ask
See 183.

## Intent
The Admin panel can add each resource, not only coins, and apply a preset for any level and phase after choosing a personality (a bot strategy) and a key order, from 183's presets.

## Done when
- The panel adds and zeroes coins, gold and keys *(assumed: "different resources" means the game's three, coins, gold and keys)*.
- The panel picks a personality and a key order, then applies a level's phase (or Cleared) from 183's presets; best value in today's key order is the default.
- docs/devtools.md's "What exists today" follows.
- A check in `tests/cases/` fails if a resource button or the preset picker breaks. `tests/run.sh test` passes.

## Decided
- See 183.
- Debug builds only, and every change goes through `Progress` (devtools.md, "Rules for every tool").

## Your call
- How keys are added, since the save counts them from levels cleared less key copies owned (devtools.md's rules: a small hook the game itself could use).
- The panel's layout; whether to split admin.gd into one file per tool first, as devtools.md asks.

## Pointers
- `src/debug/admin.gd`, `src/autoload/progress.gd` (coins, gold, `keys()`), `docs/devtools.md`, `docs/architecture.md` (the save's format).

## Feedback
> Mark as ready.

## Notes
- **Built:** the panel adds and zeroes coins, gold and keys (one row each, `Admin.ADD`), and picks a personality (each `Phases.table` strategy) and a key order (titles joined by " > ") above the level/phase and Cleared buttons, which apply `Admin.preset(level, phase, strategy, keys)`; best value in today's order is the default, and a phase the picked path never reaches is disabled. `Admin.presets` (best value) stays for the shots and clips. contracts.gd checks each resource's add and Zero and that cheapest, Frag first, at Level 3.1 applies its own (different) copies; `test` and `boot` pass, and a shot of the panel over the hub looked right (not kept).
- **Keys (your call):** `Progress.key_bonus`, added into `keys()` (and `keys_unlocked()`, so keys granted on a fresh save show in the hub), zeroed by `reset()`, and not saved, as keys are not; a restart drops them. A game reward could use the same hook, once saved.
- **Layout (your call):** resources at the top, then levels, screens, the two pickers and the phase grid, then the upgrades. admin.gd was not split into one file per tool first: one tool grew, nothing collided, and the split is its own ticket.
