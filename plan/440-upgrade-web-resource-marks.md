---
id: 440
title: Mockup of the upgrade web with 439's changes, and ways to show a node's resource
status: done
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
- The owner: "Use D. Add the ticket and mark it as ready." Built by 446, with D as shown: coin nodes framed too.

## Notes
Mockup: https://claude.ai/artifact/BfPHLFe4ewhLeCWCKgN7sy (slug 565761a1-c44a-4f84-8eeb-39d7f6e0b09c; source not committed).

Eight nodes at 2x, drawn as `HubNode` draws them (tile, dashed/solid border, dim fill by share, glyph and badge cut-out, pulse), switchable A to D (buttons or keys 1 to 4):
- Chain Lightning (key, held), Arena Size (key, none), 439's Brick Count Damage (coins, new), Boss Damage II (coins, changed), Shield Damage (coins, new, part-owned), Overkill (gold, part-owned), Splitter Split (gold, short), Bounty (coins, maxed).
- **A, as built:** coins unmarked; gold the Stack top left; key a frame 9 px out, amber while a key is held.
- **B, corner glyph:** every node on offer wears its resource's glyph (coin, Stack, key) top left on the cut-out the Stack uses now; lit if buyable, secondary text if not; no key frame.
- **C, price tab:** a tab under the tile with the glyph and the next copy's price, coloured as the card's price. Breaks art.md's tile-has-no-text rule.
- **D, resource frame:** today's key frame for all three resources (amber, gold, violet), lit if buyable, dim if not, none once maxed.

My calls: 4 ways as above; in B to D a key node's mark turns to coins once its key copy is bought (it shows the next copy's resource); 439's new nodes use placeholder glyphs (Damage with a small combo badge; Shield with the hit badge) and a working name, Brick Count Damage; not added to the mockup gallery (a one-off look, not a round of 232's web).

Questions:
1. Which way (A, B, C or D), or a mix (e.g. B's corner glyph for gold and keys only, coins unmarked)?
2. If B or D: should coin nodes be marked at all, given nearly every node costs coins?
