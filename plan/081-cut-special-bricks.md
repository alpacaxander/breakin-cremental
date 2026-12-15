---
id: 081
title: Cut the special bricks and their placement
status: ready
kind: build
parent: 078
blocked_by: [080]
---

## Original ask
> Cut gold brick

> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

## Intent
The 072 list drops the special bricks: Gold, Tough, Splitter, Booster, Knockback, Black Hole (and the Wormhole), Cannon (and its shots and Booster Shot), the Bumper and Refresh left from Setup, the placeables, and the placing of kinds by counts and chances. Every level brick is plain. Their upgrades go with them. Split and Shove come back later as procs (ticket 091), so the knockback's push may stay if Shove can use it *(assumed)*.

## Done when
- No special brick kind, placement by count or chance, placeable or their upgrades are left in the game, the HUD, the effects, the cues, the hints, the Admin panel, the bot or the tests.
- The web holds no node for them and stays connected.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- What of the chain's delay (fuses, `CHAIN_DELAY`) and the knockback's push to keep for the procs and Shove.

## Pointers
- `src/kinds/`, `data/kinds/`, `data/upgrades/`.
- `src/sim/round.gd` (BUILDING step 2, CHAINS, BLACK HOLES, SHOTS, KNOCKBACK), `src/sim/layout.gd`.
- `src/level/arena.gd`, `src/level/fx/fx.gd`, `src/autoload/sfx.gd`, `src/autoload/hints.gd`.
- `src/hub/web.tscn`, `src/debug/admin.gd`, `src/debug/phases.gd`, `tests/balance.gd`.

## Feedback

## Notes
