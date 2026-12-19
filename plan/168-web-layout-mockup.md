---
id: 168
title: Mockup of tighter web layouts with better flow, same tree
status: done
kind: explore
parent: 133
---

## Original ask
> Give me some mockups some possible layouts of the upgrade tree where the upgrades are closer together and have better flow. Do not change the upgrade tree, just the location of the nodes.

## Intent
A few layouts of today's upgrade web where the nodes sit closer together and the web reads with better flow. The tree stays the same: every node and every link as built. Only where the nodes are placed changes.

## Done when
- A gallery round (`plan/mockups-ball/r/168-1-*.html`, linked from the index) shows today's layout and a few new ones, at the game's tile size and grid, each with its size and the zoom it fits the game's view at.
- Each layout keeps every node and link of `src/hub/web.tscn` (a check on the page says so), with no node overlapping and no line over a node.
- Notes describe each layout and ask the questions it raises.

## Decided
- The tree is not changed: nodes, links, gates, prices.

## Your call
- The layouts, and what "better flow" means in each (by category, by level, by price, along the paths a player takes).

## Pointers
- `src/hub/web.tscn` (cells and links), `data/upgrades/`, `src/debug/phases.gd` (when each node is bought).
- `plan/141-pacing-web-mockup.md` and `plan/mockups-ball/r/141-1-pacing-web.html` (141's layouts and checks), `plan/mockups-ball/r/147-1-web-as-built.html` (the web as it was built).
- `docs/art.md` ("Upgrade screen": tiles, grid, zoom), `docs/palette.md`.

## Feedback
> 168:
> 1. Use "B Quarters"
> 4. Yes, slots

Questions 2 (gaps between groups) and 3 (keep pan and zoom) were not answered; 176 builds B as shown and keeps pan and zoom. Closed into 176.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m168-1 (`plan/mockups-ball/r/168-1-web-layouts.html`, gallery version `1797645942-4c6e`; `index.html` lists it). Both left in the tree, not committed. The page is built by a script from web.tscn, data/upgrades/ and phases.gd at db97bd1 and holds only cells per layout. Every link is drawn from web.tscn's, so no layout can change the tree. Its script ran against a stubbed DOM for every layout, phase and view. Nobody has looked at it in a browser yet.

The web has 51 nodes and 50 links today (the docs still say 48 and 47). In B to D every node sits on a slot of 2 × 2 steps (104 px, today's within-group spacing), one slot across, down or diagonal from the node it hangs off. So every line is 2 or 2.8 steps long, against today's 199 steps in all, the longest 24. None of the layouts has a line crossing another.

| Layout | Flow | Size at zoom 1 | Fits the view at | Opening zoom L1·1 / L2·1 / L3·1 |
|---|---|---|---|---|
| A Today | as built | 2776 × 1320 | 0.44 | 1.00 / 0.54 / 0.44 |
| B Quarters | by category: Speed along the top, Survival bottom left, Damage on the line right of the seed, procs below it | 1216 × 800 | 0.76 | 1.00 / 0.84 / 0.73 |
| C Rings | by level: level 1's nine nodes in a block round the seed, level 2 around them, level 3 and later at the edge | 1112 × 696 | 0.87 | 1.00 / 0.99 / 0.84 |
| D Tight | packed into 11 × 6 slots | 1112 × 592 | 1.03 (opens at 1) | 1.00 / 1.00 / 0.99 |

Questions:
1. Which layout, or which mix? For example, C's by-level rings packed as tight as D.
2. B to D drop art.md's rule that groups sit 3 or more steps apart. Groups meet at a corner or an empty slot, and only the category colours tell them apart. Is that readable enough, or should groups keep a gap (B is closest to that)?
3. D fits whole at zoom 1, so pan and zoom would almost never be needed. Keep pan and zoom anyway, for a bigger web later?
4. All the new layouts put every node on the even grid (2-step slots). Should web.gd's comment and art.md's spacing say slots, if one is picked?
