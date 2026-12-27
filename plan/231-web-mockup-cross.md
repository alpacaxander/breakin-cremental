---
id: 231
title: "10-level web, layout A: Cross (mockup)"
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
- A gallery round (`plan/mockups-ball/r/231-1-*.html`, linked from `plan/mockups-ball/index.html`) draws every node of `plan/mockups-ball/r/230-nodes.json` in this layout: four straight arms from the root in the four directions, one branch each, with the levels as bands of distance from the root and the key nodes sitting on the band lines they open.
- A control steps through the 30 phase starts (level 1 phase 1 to level 10 phase 3); at each, the web shows what is owned (with its copies), what is on offer, and what is still hidden or a preview, and the copies bought since the last step stand out.
- The four branches, the 9 key nodes and the fun upgrades can each be told apart at a glance.

## Decided
- See 229's Decided. This round is layout A: Cross; 231 to 233 are the other layouts, each its own agent.

## Your call
- Everything about the drawing within this layout's concept: spacing, how the bands or walls look, the stepping control, how a node shows its copies, a legend.

## Pointers
- See 229's Pointers. `plan/mockups-ball/r/230-nodes.json` and `230-nodes.md` (the node plan; draw it as it is, don't change it).
- Rounds 231, 232 and 233 go into the gallery at about the same time: add your `M` line inside the `M` list of `plan/mockups-ball/index.html`, before its `];`, and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- Round 1: "232 is the closest." Closed.
- Approved: "Ready and set up a /runner loop"

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#231-1 (gallery round `r/231-1-cross.html`, its `M` line added to `index.html`; both are in the tree, not committed).
- My calls:
  - Arms: Damage up from the root, Procs right, Health down, Arena left. Along an arm a node sits at its offer phase, three rows a level, and a key node on a fourth row: the line that ends its level, drawn as a violet bar across the arm. The level lines are squares around the root, so one level reads at the same distance on every arm; the current level's band is tinted sky.
  - Across an arm each subtree gets its own lanes (a tidy tree), so lines rarely cross; a node whose row and lane are taken moves to the nearest free lane (Health's level 1 chain, all on offer at 1.1, spreads sideways). The arms start out from the root by the widest arm's half-width, so the middle is an empty square with the root and four links to the arm heads.
  - What shows follows art.md "What shows": owned (fills by its share of copies, maxed solid), on offer (230's `on_offer`, pulsing), available but out of reach (its parent owned but its price past this phase, or its key not paid; dashed dim), preview (one link past an available node, or up to 3 links behind an available or owned key node), hidden (faint ghosts, or off with Ghosts). Key nodes stay hidden until the first key.
  - Each node shows owned/copies; the copies bought since the last step get an amber ring and a +N. Key nodes get a violet frame with their key number; fun upgrades are bigger, with a glow in their branch's colour and corner marks, and are always named. Gold-priced nodes get a gold mark. Colours: Damage coral, Procs sky, Health green (Control's), Arena lemon (Hits'), keys violet.
  - Controls: 30 chips (a violet corner where a key is spent, amber where a fun upgrade comes on offer), previous and next, Play, the arrow keys. The view follows what shows (Follow), Whole fits the full cross, the wheel zooms and a drag pans. A side panel gives the phase's rounds and copies a round, copies and nodes owned, keys, fun upgrades owned, the buys since the last step and each branch's copies.
- Seen in headless Chrome at three steps, not in the gallery.
- Questions:
  1. The cross is sparse: the arms run 40 rows, so fitted whole (from about level 7) the nodes are about 8 px and you zoom in to read them. Is that shape worth keeping, or does it count against this layout?
  2. Arena lemon: Arena mixes income (Combo, Bounty, the Vault) and the booster. Keep it, or use gold?
