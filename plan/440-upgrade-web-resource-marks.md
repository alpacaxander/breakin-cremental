---
id: 440
title: Mockup of the upgrade web with 439's changes, and ways to show a node's resource
status: running
kind: explore
parent: 439
---

## Original ask
> Give me a mockup of the upgrade tree with a few different ways to denote what resource unlocks the upgrade.

(The whole ask, with the upgrade changes, is 439's.)

> 440, I changed my mind. Just pick a few upgrades to show the slight design changes with.

## Intent
- A few upgrade nodes, not the whole web, each drawn in 3 or 4 switchable ways of showing which resource buys it: coins, gold or a key, with the slight design differences between them.
- *(assumed)* Pick nodes that cover each resource and state (a coin node, a gold node, a key node, ones you can and cannot afford, owned), and include one or two of 439's new or changed nodes.

## Done when
- A published Artifact, linked in Notes, with the nodes drawn as the game draws them (`src/hub/upgrade_node.gd`), in the game's palette.
- 3 or 4 switchable ways to show a node's resource, each a line on what it is.
- Status is needs-input.

## Decided
- 439's.

## Your call
- The ways to show the resource (for example a frame or border colour, a corner badge with the glyph, the node's fill, or the price shown on the node).
- Whether to put it in the mockup gallery; if so, keep its STATUS map current.

## Pointers
- `plan/439-upgrade-changes.md` — the changes (Intent).
- `src/hub/web.tscn`, `src/hub/upgrade_node.gd` — the web's layout and how a node draws today.
- `data/upgrades/*.tres` and `src/content/upgrade.gd` — each upgrade's cost, resource and effect.
- `docs/design/upgrades.md` — the 97 upgrades, keys, gold, "The web's layout".
- `docs/art.md` — "Upgrade screen".
- `docs/palette.md` — coins' amber, gold, keys.
- `plan/mockups-ball/index.html` — the gallery (232's web rounds).

## Feedback

## Notes
