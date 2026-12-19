---
id: 176
title: "Web layout B, Quarters, on slots"
status: ready
kind: build
parent: 133
---

## Original ask
> Give me some mockups some possible layouts of the upgrade tree where the upgrades are closer together and have better flow. Do not change the upgrade tree, just the location of the nodes.

> 168:
> 1. Use "B Quarters"
> 4. Yes, slots

## Intent
Move the upgrade web's nodes to 168's layout B, Quarters: Speed along the top, Survival bottom left, Damage on the line right of the seed, the procs below it. Every node sits on a slot of 2 × 2 steps, one slot across, down or diagonal from the node it hangs off. The tree is not changed. The web's comment and art.md describe node spacing as slots.

## Done when
- In game the web shows layout B as 168-1's page draws it: same cells, no node overlapping, no line over a node.
- Every node, link, gate and price is as before.
- `src/hub/web.gd`'s comment and art.md's "Upgrade screen" describe the spacing as slots.
- `tests/run.sh test` passes, and a web screenshot shows the new layout.

## Decided
- Layout B, Quarters ("Use B Quarters", 168).
- Slots in the docs and comments: "Yes, slots".
- The tree is not changed: nodes, links, gates, prices (168).

## Your call
- Gaps between groups: as B draws them (question 2 went unanswered) *(assumed)*.
- Pan and zoom stay as they are (question 3 went unanswered) *(assumed)*.
- How each level's opening zoom follows. The docs' node counts (48 and 47; 51 and 50 now).

## Pointers
- `plan/mockups-ball/r/168-1-web-layouts.html`: layout B's cells (key `B`, "Quarters"), built by its script from web.tscn.
- `src/hub/web.tscn`, `src/hub/web.gd`, `docs/art.md` ("Upgrade screen"), `plan/168-web-layout-mockup.md` (Notes).

## Feedback
> yes

## Notes
