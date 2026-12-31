---
id: 440
title: Mockup of the upgrade web with 439's changes, and ways to show a node's resource
status: draft
kind: explore
parent: 439
---

## Original ask
> Give me a mockup of the upgrade tree with a few different ways to denote what resource unlocks the upgrade.

(The whole ask, with the upgrade changes, is 439's.)

## Intent
- The whole upgrade web as built (97 nodes), with 439's changes in place: the new brick-count damage node before Arena Size, the Boss Damage tiers changed, the new Shield damage node above the Shield, today's Boss Damage III and IV gone.
- A few different ways (3 or 4) for a node to show which resource buys it: coins, gold or a key. The owner switches between them on the page.
- The changed and new nodes are marked so the owner can find them.

## Done when
- A published Artifact, linked in Notes, laid out from the real web (`src/hub/web.tscn`), in the game's palette.
- 3 or 4 switchable ways to show a node's resource, each a line on what it is.
- Placeholder numbers for the new upgrades in their tooltips or a side panel, marked as placeholders, with the ones you would start from.
- Status is needs-input.

## Decided
- 439's.

## Your call
- The ways to show the resource (for example a frame or border colour, a corner badge with the glyph, the node's fill, or the price shown on the node).
- Placeholder numbers for the new upgrades.
- Whether to put it in the mockup gallery; if so, keep its STATUS map current.

## Pointers
- `plan/439-upgrade-changes.md` — the changes (Intent).
- `src/hub/web.tscn`, `src/hub/upgrade_node.gd` — the web's layout and how a node draws today.
- `src/content/upgrades/` or wherever the upgrade resources live (`src/content/upgrade.gd`) — each upgrade's cost, resource and effect.
- `docs/design/upgrades.md` — the 97 upgrades, keys, gold, "The web's layout".
- `docs/art.md` — "Upgrade screen".
- `docs/palette.md` — coins' amber, gold, keys.
- `plan/mockups-ball/index.html` — the gallery (232's web rounds).

## Feedback

## Notes
