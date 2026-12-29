---
id: 232
title: "10-level web, layout B: Quadrants (mockup)"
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
- A gallery round (`plan/mockups-ball/r/232-1-*.html`, linked from `plan/mockups-ball/index.html`) draws every node of `plan/mockups-ball/r/230-nodes.json` in this layout: each branch packs its own quarter of the screen round the root, as 141's layout C packs its arms, with the mechanics as side shoots off each branch's spine.
- A control steps through the 30 phase starts (level 1 phase 1 to level 10 phase 3); at each, the web shows what is owned (with its copies), what is on offer, and what is still hidden or a preview, and the copies bought since the last step stand out.
- The four branches, the 9 key nodes and the fun upgrades can each be told apart at a glance.

## Decided
- See 229's Decided. This round is layout B: Quadrants; 231 to 233 are the other layouts, each its own agent.

## Your call
- Everything about the drawing within this layout's concept: spacing, how the bands or walls look, the stepping control, how a node shows its copies, a legend.

## Pointers
- See 229's Pointers. `plan/mockups-ball/r/230-nodes.json` and `230-nodes.md` (the node plan; draw it as it is, don't change it).
- Rounds 231, 232 and 233 go into the gallery at about the same time: add your `M` line inside the `M` list of `plan/mockups-ball/index.html`, before its `];`, and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- "Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity. Also mark 232 as needs input, not complete." (the upgrades go in through 287)
- Round 5: "Give me 3 variations of each of the other 3 directions. Allow me to swap between these options in the mockup" Continued in 234 to 237. (Round 5's questions 1 and 2 not answered: keep its choices.)
- Round 4: "Lets rework the procs order. Lets make a single line going down which unlocks the non key procs. Each unlock will have two branches branching off of the main line. One is upgrades for the non key proc and another is a keyed proc unlock with its upgrades." Then, to the planner's proposal (line steps Burn | Chain Lightning, Frag | Splitter, New proc | Explosion; questions: 1 where the new splitter-like brick goes, 2 keeping the key procs' levels, 3 Burn needing Combo): "Swap burn and frag in the order. 1. See 3 2. The levels will need reshuffling so do not stick to the previously decided level order. 3. Move burn to arena instead."
  - Read as *(assumed)*: the Procs line runs down from the root as Frag (its upgrades one side, Chain Lightning and its upgrades the other), then the new splitter-like brick (placeholder) in the place Burn left (Splitter and its upgrades), then the new proc (placeholder) (Explosion and its upgrades). Burn, Kindling and Burn Damage move to Arena, off Combo. Each proc's gold upgrade stays in its own side branch.
  - Offer levels, phases and the key order may be reshuffled to fit; redo the copies owned at each phase start by 230's arithmetic (`plan/mockups-ball/r/230-nodes.md`). The round carries its own copy of the plan; 230's files stay as they are. Keep round 4's zoom, editing and export.
- Round 3: "Add the ability to zoom" (Round 3's questions 1 to 3 not answered: keep its choices.)
- Round 2: "Can you reorient the zones & upgrades to be like ordinal directions where damage is east, procs are south, etc." (Read as the four compass directions, keeping round 1's clockwise order: Damage east, Procs south, Health west, Arena north *(assumed)*. Keep round 2's editing and export.)
- Round 1: "232 is the closest. Update this artifact to allow me to move, rename, and customize some things. Then let me export it somehow so I can share it with you to describe changes I want." (Questions 1 to 3 not answered: keep round 1's choices.)
- Approved: "Ready and set up a /runner loop"

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-1 (gallery round 232-1, `plan/mockups-ball/r/232-1-quadrants.html`, gallery version `1798336647-0364`; the round and its gallery line are in the working tree, not committed). `#l4p2` and the like open the round on a phase start. Checked in headless Chrome at 1400 × 820 and 1000 × 700; a layout check found no overlapping tiles, no line over a tile and no shared line.

What I chose:
- **Pinwheel, as 141's C:** Damage top right, Procs bottom right, Health bottom left, Arena top left, each in a box tinted its branch's dim with its name and nodes owned (e.g. DAMAGE 13/26) outside the corner. Colours are the game's: Damage coral, Procs sky, Health Control's green; Arena takes Hits' lemon, so gold stays the currency's.
- **Spine:** from each branch's head, the path through the most key nodes, then the deepest. It is drawn thick: Damage runs Damage > Damage % > Crit > Crit Damage > Damage II > III > Damage % III > IV > Boss Damage IV, Procs through Chain Lightning, Splitter, Explosion to Frag, Health through Multiball, Shield, Shove to Paddle Size II, Arena through Bounty, Arena Size, Brick Density. A long spine folds back on itself, at most twice, each run above the last run's shoots, so the branch fills its quarter. The folds are the ones that let the whole web fit the view largest (20 × 14 slots, from 28 × 21 unfolded).
- **Side shoots:** every other node hangs off its parent on square elbow lines: down to the gap between rows, along, and into the child. The tree is packed so that no line crosses a tile or another line. The game's rule of one slot across or diagonal holds only for the spine's first steps.
- **States** follow art.md's table: owned fills from the bottom by its share of copies, dashed and pulsing while copies are left, MAX when full; on offer with none owned is dashed; a preview is slate with no count; hidden nodes are off, or ghosts with "Hidden nodes" on. Previews use art.md's rule cut down: linked to an owned or offered node, or up to 3 links behind an owned or offered key node, with key nodes hidden until the first key. Coins and affordability aren't modelled, so "on offer" never reads as "can't afford".
- **Marks:** key node: a violet frame (the keys' colour) with a K1 to K9 tag. Fun upgrade: a bigger tile with a white-grey diamond on its corner. Gold-priced: a gold bar top left. Copies bought since the last step: an amber ring and +N, also listed in the side panel.
- **Labels:** the game's glyphs aren't in a page, so each tile shows a short name (DMG, ZAP, P SPD), its tier under it, and its copies. Hover gives the full card.

Questions:
1. Is the folded spine readable, or would you take a longer, unfolded web that pans (28 × 21 slots) for a straight spine?
2. Should the key nodes sit on the spine as they do here, so each branch reads as a ladder of keys, or be free to sit where their parent puts them?
3. Arena in lemon: fine, or should it take gold (its Bounty and Vault nodes are income)?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-2 (gallery round 232-2, `plan/mockups-ball/r/232-2-editable.html`, gallery version `1798338018-028a`; the round and its gallery line are in the working tree, not committed). Round 1 as it was, with editing on top. Checked in headless Chrome: a drag, a rename, a branch change, an add, a delete, a branch rename, export, loading it back (same text), undo.

What I chose:
- **Edit** (header) shows every node, hidden ones as labelled ghosts, and a panel. Drag a node to another slot (whole slots, the game web's grid); with **Drag subtree** on, what hangs off it comes too. Pick a node to change its name, tile label, effect, branch, parent, copies, rank 1 and later-rank costs, key number, offer level and phase, fun mark, and a note of your own. **Add child** puts a new node in the nearest free slot; **Delete** hands its children to its parent. The four branches can be renamed and recoloured. **Undo** (or Ctrl+Z) and **Reset** to round 1.
- Lines: round 1's where neither end moved and the parent is the same, else a square elbow. Branch boxes are drawn round wherever their nodes now are.
- Copies owned at each phase start are still 230's arithmetic: an edit holds a node back until its offer and caps it at its copies, but doesn't re-run the buys. A new node is on offer from its offer phase with none owned.
- **Export** (header): a notes box for anything general, then the changes as JSON: a `summary` line for each change (e.g. "Crit: moved [3,0] -> [5,1]", "Opener: removed"), then `branches`, `changed`, `added` and `removed` by node id, positions in slots from the root. Copy puts it on the clipboard to paste into the chat; the box under it loads an export back.
- Edits are kept in this browser only (they survive a reload and a republish, not another device); the export is what carries them.

Question:
1. Paste an export into the chat with the changes you want, or name anything else you want to be able to change in the page.

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-3 (gallery round 232-3, `plan/mockups-ball/r/232-3-compass.html`, gallery version `1798345555-daef`; the round and its gallery line are in the working tree, not committed). Round 2 with a new layout. Checked in headless Chrome at 1400 × 820 (level 1 P1, 5 P2, 10 P3) and an edit smoke test (a move, a branch change, an add, export). A layout check found no shared slot, no line over a tile, no line shared between two parents, and every arm in its own wedge.

What I chose:
- **Compass:** Damage east, Procs south, Health west, Arena north, as assumed in Feedback. Each arm's spine (picked as before: most key nodes, then deepest) runs straight out along its axis. Side shoots now grow outward beside the spine on both sides, depth running out along the axis like the spine, instead of hanging across it; a tie goes to the emptier side.
- **Wedges:** each arm keeps between the diagonals through the root (a node v slots off the axis sits at least v + 1 slots out), so arms never meet. A shoot that doesn't fit runs further out on a long straight line; if it still doesn't, the spine from there on moves a slot out (the gaps on the Damage and Arena spines near the root). Procs, Health and Arena start 2 slots out so the root's own Damage shoots (Boss Damage, Ball Speed) have room.
- **No folds:** the web is 23 × 20 slots (round 2: 20 × 14), so at Fit the tiles are about three quarters round 2's size. 1:1 still scrolls.
- **Ground:** each arm sits on a tinted hull drawn round its nodes (the root stands alone), which follows a drag; its name and count sit past its far end on the axis.
- **Editing:** as round 2, starting from this layout. Round 3 keeps its edits under its own browser key, so round 2's saved edits don't carry over, and an export's positions are from this layout.

Questions:
1. Is this the compass you meant (cardinal points), or did you want the arms on the diagonals (NE, SE, SW, NW), as "ordinal" strictly means?
2. Side shoots on both sides of the spine, as here, or all on one side, as rounds 1 and 2 had them?
3. The web is bigger with no folds. Fine, or fold the long arms (Procs, Health) back inside their wedge?

Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-4 (gallery round 232-4, `plan/mockups-ball/r/232-4-zoom.html`, gallery version `1798345834-5f72`; the round and its gallery line are in the working tree, not committed). Round 3 with zoom, nothing else changed. Checked in headless Chrome at 1400 × 820: Fit, a wheel zoom (the point under the pointer stays put), +, 1:1, a pan, stepping a phase and turning Edit on keep the zoom, Fit again, the 15% floor.

What I chose:
- **Zoom:** the mouse wheel, or a trackpad pinch, zooms about the pointer; **-** and **+** in the header (or the - and + keys) step by 25% about the view's centre, with the level shown between them; 15% to 300%. **Fit** (or 0) fits the whole web and refits when the window changes; **1:1** is full size. Stepping phases, Hidden nodes and Edit keep the zoom.
- **Pan:** drag the background (or a tile outside Edit) to pan; the scrollbars still work. In Edit, dragging a tile still moves it, at any zoom.
- Round 3's saved edits carry over (same browser key, same layout); an export now says round `232-4`, its positions as round 3's.
- Not done: a touch-screen pinch zooms the whole page, as the browser does; say if you want the web itself to pinch on a phone or tablet.

Question:
1. Anything else to change, or an export to work from?

Round 5: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-5 (gallery round 232-5, `plan/mockups-ball/r/232-5-procs-line.html`, its own plan `plan/mockups-ball/r/232-5-nodes.json`, gallery version `1798346559-8b45`; the round, its plan and its gallery line are in the working tree, not committed). Round 4 with the Procs line as read in Feedback; Damage, Health and Arena keep round 4's layout (Arena gains Burn). Checked in headless Chrome at 1400 × 820 at level 1 P1, 5 P1 and 10 P3.

What I chose:
- **The line:** Frag, the new brick, the new proc run straight south from the root, drawn thick. Off each, its own upgrades hang **west** and its keyed proc with that proc's upgrades **east** (Chain Lightning off Frag, Splitter off the new brick, Explosion off the new proc), each side a tidy tree with depth running across the line and siblings down it. Frag sits 5 slots out so Chain Lightning's side (4 deep) keeps out of the Damage and Health wedges; a free row parts each unlock's block from the next.
- **Parents:** Frag < Damage; Chain Lightning and the new brick < Frag; Splitter and the new proc < the new brick; Explosion < the new proc; Burn < Combo (Arena), Kindling and Burn Damage under it as before. Every other parent as 230.
- **Offers that moved** (level and phase): Frag 1.2; Magazine and Frag Damage 2.1; Shards 3.1; Frag Damage II 4.2; Static and Lightning Damage 2.2; Capacitor and Arcs 2.3; Lightning Damage II 7.2; the new brick 3.2, its ladder 4.1, its gold 5.2; the new proc 5.1, its damage 5.2, its gold 6.2. Chain Lightning, Splitter, Explosion and their upgrades, and Burn's, keep 230's offers. The key order is unchanged (K1 Chain Lightning, K3 Splitter, K5 Explosion), since each unlock now comes before its key in the same level. Gold nodes all come after the Vault.
- **Fun by level now:** 1 Multiball, Combo, Frag, Chain Lightning; 2 Vault; 3 Booster, the new brick, Splitter; 4 Shield, Burn; 5 the new proc, Splitter Split, Explosion; 6 Cluster; 7 Shove; 8 One-Way; 9 none; 10 Payload. Levels 9 and 10 offer 4 new nodes each.
- **Copies owned** are redone over the whole web by 230's rule (each phase's buys, new nodes first, then the copy due soonest). 230 didn't record each node's pace, so each node keeps the pace its own 230 counts give it (that reproduces 230 to within about 12 copies a phase start out of some 235, with the same 22 maxed), and a moved node takes the pace of the unmoved node with its copies whose offer is nearest its new one. So Damage, Health and Arena counts shift a little from round 4. 19 nodes are maxed by level 10 P3.
- Edits are kept under a new browser key, so round 3 and 4's saved edits don't carry over; an export says round `232-5` and plan `232-5-nodes.json`.

Questions:
1. Own upgrades west and keyed procs east: right way round, or the other?
2. Level 9 now has no fun upgrade (Frag and the new proc left it). Fine, or move something there?
