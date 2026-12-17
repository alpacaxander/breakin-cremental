---
id: 142
title: Rebuild the web and the upgrades to the new list
status: ready
kind: build
parent: 133
blocked_by: [140, 141]
cleanup: simplify
---

## Original ask
> Upgrades only cost 1 type of resource (hard design rule) so key upgrades are only keys.

> Lets move gold to phase 2 of level 2.

> use your best guess for what needs a lot of upgrades and what needs a few.

See 133.

## Intent
Make the game's upgrades match 134's list and the layout the user picks in 141: one resource per upgrade, key nodes at 1 key each behind their phase-priced gates, Explosion and Frag keyed, Splitter keyed, Burn off Combo, the Vault and the gold upgrades on level 2, Arena Size in coins, and every rank, growth and price as listed.

## Done when
- `data/upgrades/` and `src/hub/web.tscn` match `docs/design/upgrades.md` and 141's picked layout; no upgrade costs two resources.
- Each level's first boss kill pays 1 key; the key rule in `tests/cases/contracts.gd` holds for the new key nodes.
- The upgrade screen shows the new web, prices and gold and keys correctly; a shot of it.
- Old saves load (removed or changed upgrades refunded as overview.md says).
- `test`, `boot`, `bot check` pass; docs match.

## Decided
- See 133, and the user's pick in 141's Feedback.

## Your call
- Anything 141's pick leaves open.

## Pointers
- `data/upgrades/`, `src/content/upgrade.gd`, `src/hub/web.tscn`, `src/hub/web.gd`, `src/hub/card.gd`.
- `levels/level_*.tscn` (keys paid), `tests/cases/contracts.gd`.
- `docs/design/overview.md` ("Save data", refunds).
