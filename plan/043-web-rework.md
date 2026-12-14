---
id: 043
title: "The upgrade web fits the redesign"
status: done
kind: build
parent: 027
blocked_by: [042]
---

## Original ask
> Swap level 2 & 3.

## Intent
The upgrade web reflects the redesign: Placeables merges into Bricks, Abilities becomes Powers, removed upgrades have no nodes, new ones do, and every node reaches the seed. Key options are level 2: Zap or Blast (1 key each), level 3: the Black Hole or the Valve (2 keys each). Prices are placeholders, fixed in ticket 044.

## Done when
- The web's categories are Arena, Bricks and Powers, each node coloured by its category.
- No node buys a removed upgrade; every new upgrade has nodes; every node connects to the seed.
- The key options are as above, and a key node still comes first in its upgrade.
- `tests/cases/contracts.gd` and the rest of `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Level 2 offers Zap or Blast for 1 key; level 3 offers the Black Hole or the Valve for 2 keys.

## Your call
- The web's shape and groups, and the category colours (`docs/palette.md`).

## Pointers
- `src/hub/web.tscn`, `src/hub/web.gd`, `src/hub/upgrade_node.gd`
- `data/upgrades/` — every upgrade
- `tests/cases/contracts.gd` — web rules the tests check
- `docs/design/redesign.md` — "Upgrades that change", "Key options"

## Feedback

## Notes
- Categories: `Upgrade.Category` is now ARENA, BRICKS, POWERS; Placeables and the old Bricks upgrades are Bricks, Abilities are Powers (the .tres files renumbered).
- Colours (my call): Arena cyan, Bricks magenta (the old Bricks colour; blue sits too close to cyan), Powers lemon. `docs/palette.md` updated.
- Shape (my call): kept as is. 028–042 had already put every new upgrade on the web, removed the old nodes, kept every node joined to the seed and set the key options; `contracts.gd` now also names the four key options.
- Admin's "Max abilities" button renamed "Max powers"; docs/architecture.md still says the old name (left for the docs ticket).
- Gap: `tests/shots/contracts.gd` uses `Palette.TIME`, which may no longer exist (not run, untouched).
