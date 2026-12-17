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
- See 133.
- From 141 ("C, Gates 1"): layout **C, Pinwheel by hops** and **gate set I**: Chain Lightning behind Combo Window, Splitter behind Multiball, Explosion behind Fault Lines, Frag behind Combo Damage. The tree is 141's (its Notes, "The tree"), as drawn in `plan/mockups-ball/r/141-1-pacing-web.html`.

## Your call
141's questions 3 to 6, which the user left open. The mockup's recommendations, to follow unless the code shows a reason not to (record what you chose in Notes):
- Frag's extensions (Magazine, Frag Damage at 30,000) wait behind Combo Damage (50,000): reprice them above it.
- Combo (400) and Return Lane (600) are cheaper than a level 1 round pays: hang them behind a late level 1 node (Boss Damage), so they come at level 2.
- No layout fits the 0.45 zoom floor (C needs 0.41): lower the floor to about 0.35 so the whole web fits (`docs/art.md`, "Upgrade screen").
- The tree's choices (Shield after Recovery, Boss Slow → Shove, Fracture under Damage %, Opener → Execute → Deep Strike, Boss Rush off Ball Speed) stand unless one breaks a price band.
- Where 139 and 140 placed their nodes provisionally, move them to 141's tree.

## Pointers
- `data/upgrades/`, `src/content/upgrade.gd`, `src/hub/web.tscn`, `src/hub/web.gd`, `src/hub/card.gd`.
- `levels/level_*.tscn` (keys paid), `tests/cases/contracts.gd`.
- `docs/design/overview.md` ("Save data", refunds).
- `plan/141-pacing-web-mockup.md` (Notes: the tree, the gates, the zoom), `plan/mockups-ball/r/141-1-pacing-web.html` (the layout to copy).
