---
id: 446
title: Every upgrade node framed in the colour of the resource that buys it
status: done
kind: build
parent: 439
---

## Original ask
> Give me a mockup of the upgrade tree with a few different ways to denote what resource unlocks the upgrade.

> Use D. Add the ticket and mark it as ready.

## Intent
- The web shows which resource buys each node with 440's way D, the resource frame. Today's key frame is given to all three resources, each in its own colour: coins, gold and keys. It is lit when the node is buyable, dim when it isn't, and gone once the node is maxed.

## Done when
- In the upgrade web, every node not maxed has a frame 9 px out from its tile, as the key frame is drawn today, in its next copy's resource colour. Coin, gold and key nodes are each framed.
- The frame is lit when the node can be bought now, dim when it cannot, and absent when maxed.
- A key node's frame turns to coins once its key copy is bought, since it shows the next copy's resource.
- Today's other resource marks that D replaces are gone: gold's Stack badge and the key frame's amber-while-held rule. Nothing else on the node changes.
- docs/art.md ("Upgrade screen") and, if a colour is new, docs/palette.md say the same.
- `tests/run.sh test` passes, and `tests/run.sh shots hub` shows the frames (checked by eye).

## Decided
- Way D, as on 440's mockup, coin nodes included (the owner).
- *(assumed)* D's mockup colours: coins amber, gold gold, keys violet. Check them against the mockup; the mockup wins.

## Your call
- The exact lit and dim shades, from palette.md's existing hues where one fits. If violet for keys is not in palette.md, add it there with its one meaning.

## Pointers
- `plan/440-upgrade-web-resource-marks.md` — Notes: what each way is. The mockup is https://claude.ai/artifact/BfPHLFe4ewhLeCWCKgN7sy (way D, key 4).
- `src/hub/upgrade_node.gd` — how a node draws today, the key frame and the Stack badge included.
- `docs/art.md` ("Upgrade screen"), `docs/palette.md`.

## Feedback

## Notes
- `HubNode` draws the old key frame (renamed `FRAME`, 9 px out) on every node not maxed, in its next copy's resource: `Palette.KEYS` while the key copy is unowned, else `GOLD` for `in_gold`, else `COINS`; lit when on offer and buyable, dim otherwise (previews included). The Stack badge, `GOLD_MARK`/`GOLD_UNIT` and the now unused `UiCoin.draw_stack` are gone. The card now always sits past the frame (was key nodes only).
- Shades (my call, matching the mockup): lit `Palette.lit()` of amber `ffa214`, gold `ffc825`, violet `7a09fa`; dim `8a4836` (COINS_DIM), `5d2c28` (GOLD_DIM), `2a2f4e` (WALL, as the old key frame's). No new colour: violet is already `Palette.KEYS`; palette.md's rows say the new uses.
- Docs: art.md's Key nodes and Gold-priced node bullets merged into one "Resource frame" bullet; palette.md and upgrades.md (which named the Stack on gold nodes) follow.
