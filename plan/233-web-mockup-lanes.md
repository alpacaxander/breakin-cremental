---
id: 233
title: "10-level web, layout C: Lanes (mockup)"
status: done
kind: explore
parent: 229
blocked_by: [230]
---

## Original ask
See 229.

## Intent
A mockup of the 10-level upgrade web drawn from 230's node plan in one layout, so the user can see the tree's shape and step through phase 1, 2 and 3 of every level.

## Done when
- A gallery round (`plan/mockups-ball/r/233-1-*.html`, linked from `plan/mockups-ball/index.html`) draws every node of `plan/mockups-ball/r/230-nodes.json` in this layout: a tech tree read left to right: the root at the left, the four branches as horizontal lanes, the levels as columns, and the key nodes as walls across their lane.
- A control steps through the 30 phase starts (level 1 phase 1 to level 10 phase 3); at each, the web shows what is owned (with its copies), what is on offer, and what is still hidden or a preview, and the copies bought since the last step stand out.
- The four branches, the 9 key nodes and the fun upgrades can each be told apart at a glance.

## Decided
- See 229's Decided. This round is layout C: Lanes; 231 to 233 are the other layouts, each its own agent.

## Your call
- Everything about the drawing within this layout's concept: spacing, how the bands or walls look, the stepping control, how a node shows its copies, a legend.

## Pointers
- See 229's Pointers. `plan/mockups-ball/r/230-nodes.json` and `230-nodes.md` (the node plan; draw it as it is, don't change it).
- Rounds 231, 232 and 233 go into the gallery at about the same time: add your `M` line inside the `M` list of `plan/mockups-ball/index.html`, before its `];`, and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- Round 1: "232 is the closest." Closed.
- Approved: "Ready and set up a /runner loop"

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery, "10-level web, C Lanes"; file `plan/mockups-ball/r/233-1-lanes.html`, 230's JSON inlined, trimmed to the fields drawn).
- My calls: x is the node's offer phase (31 columns: the root, then L1 P1 to L10 P3, levels in alternating bands); y is a grid packing of each lane's subtrees, so a parent sits at the top of its children. The root (Damage) is centred at the left, one edge into each lane. A key node's subtree claims its rows from the key's column to the end, so its wall (a violet bar at the key, the rows behind it hatched) blocks exactly what it gates; it turns amber when buyable and a dashed outline once opened. Procs and Arena have side paths that run past their walls (Burn and the new proc past Splitter's and Explosion's; Booster and the Vault past Arena Size's), so those walls cover only part of the lane. States: owned (filled, copies bar, "max"), on offer (outline, currency glyph), preview (parent owned, band not reached: slate), hidden (dashed, unnamed unless "Name hidden"). The copies bought since the last step are ringed and tagged +N, NEW or KEY, and listed by branch in the header. Fun nodes carry a diamond and a second frame. Columns past the current phase are dimmed. Fit scales the whole web to the window; at full size it scrolls to the current phase.
- Questions: does the lane-and-wall shape read as the tree you want, or should the walls span the whole lane (which would wall off the side paths too)? Is placing nodes by offer phase useful, or would depth from the root be clearer?
