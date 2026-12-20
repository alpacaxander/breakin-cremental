---
id: 184
title: "Admin panel: every resource, and presets by personality and key order"
status: running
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
