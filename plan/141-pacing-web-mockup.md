---
id: 141
title: Mockup of the upgrade web for the new pacing
status: done
kind: explore
parent: 133
blocked_by: [134]
---

## Original ask
> When I say a key upgrade my be for a certain phase through cost, what I mean is the keyed upgrade sits behind another upgrade which is cost balanced for a certain phase.

See 133.

## Intent
Show the user layouts of the upgrade web for 134's list, where the web itself does the pacing: zap and Splitter behind nodes priced for level 2, Explosion and Frag behind nodes priced for early phase 3 of level 3, gold upgrades off their keyed nodes, Burn off Combo, every upgrade at its level by price.

## Done when
- A round in the gallery (`plan/mockups-ball/r/141-1-*.html`, linked from `plan/mockups-ball/index.html`) shows a few layouts of the full web, each node with its price and level, the gates marked.
- Notes describe each layout and ask the questions it raises.

## Decided
- See 133 ("Upgrades and resources").

## Your call
- The layouts to show, and whether to start from 077's mockup.

## Pointers
- `docs/design/upgrades.md` (134's list), `plan/077-ball-build-web-mockup.md`, `plan/mockups-ball/r/077-1-upgrade-web.html`, `src/hub/web.tscn`.
- `docs/art.md` ("Upgrade screen"), `docs/palette.md`.
- `plan/mockups-ball/index.html` (add 141 to its STATUS map).

## Feedback
- Round 1: "C, Gates 1. Any other questiosn or can you write the implementation ticket as ready?" Questions 3 to 6 left unanswered; closed into 142, which leaves them to its implementer with the mockup's recommendations.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m141-1 (`plan/mockups-ball/r/141-1-pacing-web.html`). The full web of 134's 48 upgrades, one node each, at the game's tile size and spacing (72 px tiles, 104 px pitch, snapped to the 52 px grid). Each tile shows its name, its level and phase (top left) and its first price (amber coins, gold, or 1 key). Gates carry an amber **G**. Key nodes have the amber key frame, and the line from a gate to its key node is dashed amber. **Open to** L1, L2 or L3 turns later levels into previews. A hover card gives the ladder, the effect, what the node hangs off and the dearest node on its way. **Zoom** Fit or 1× (drag pans). Under the web are the size, the zoom the web fits the game's 1232 × 608 view at, a check for overlaps, lines over a node and crossings (all three layouts are clean in both gate sets), and the nodes that open later than their price says.

Not built from 077's page: its pinwheel lays out categories, and this web lays out a tree that crosses categories. The tree is the same in every layout. Each layout is computed from it: a contour-packed tree, so no line runs over a node or crosses another, with the four arms given their directions to fit the view best. Today's web.tscn shape is kept: four arms off Paddle Speed (Damage, Combo, Ball Speed and the paddle).

**The tree (my call):**
- Paddle: Paddle Size → Regen → Recovery → Shield; Paddle Size → Boss Slow → Shove.
- Damage: Damage → Boss Damage → Damage %. Off Damage % hang Fracture (→ Arena Size → Vault, and → Fault Lines), Crit → Crit Damage, and Opener → Execute → Deep Strike (the conditional damages chained by price).
- Combo (off the seed, as today): Combo Window, Burn (→ Kindling, Burn Damage), Combo Damage.
- Ball Speed: Return Lane → Booster → Booster Speed; Multiball; Boss Rush.
- The key nodes' own extensions and gold are as upgrades.md says. Arcs hangs off Chain Lightning, Splitter Split off Splitter Health, Payload off Cluster, and Shards off Frag.

**Gates (switch I/II):**
- **I:** Chain Lightning behind Combo Window (800), Splitter behind Multiball (1,000), Explosion behind Fault Lines (30,000), Frag behind Combo Damage (50,000).
- **II:** Chain Lightning behind Return Lane (600), Splitter behind Fracture (1,500), Explosion behind Combo Damage, Frag behind Fault Lines.
- Fault Lines and Combo Damage are the only coin nodes priced 30,000 to 50,000 outside the key nodes' own extensions. So level 3's two key nodes take those two, in one order or the other.

**Layouts:**
- **A Road both ways:** the seed in the middle, the arms running left and right. Each column out doubles the first price, so distance is price, and the level bands are dashed edges (600, 8,000). It is 3,296 × 1,528 px and fits at zoom 0.37 (0.36 with II).
- **B Pinwheel by price:** the same columns, each arm in its own direction, so each level is a square band round the seed. It is 3,296 × 2,360 px and fits at zoom 0.25.
- **C Pinwheel by hops:** each node one column past its parent, packed tight. It is nearest today's look, and only the labels say the level. It is 2,152 × 1,424 px and fits at zoom 0.41 (2,568 wide with II).

**What it shows:**
- **No layout fits the game's zoom floor.** The game zooms out to 0.45 and opens at 0.5 at least (art.md); today's 41 nodes fit at 0.58. 48 nodes laid out by price are long, because one column is a doubling and the prices run from 5 to 50,000. 142 needs a lower floor (about 0.35), a hand pass to tighten the pick, or both.
- **The 50,000 gate holds back its key node's extensions.** With I, Magazine and Frag Damage (30,000) open only after Combo Damage (50,000). With II, Explosion Damage (30,000) and Explosion Size (40,000) do.
- **Cheap level 2 mechanics are priced inside level 1's band.** Combo (400), Damage % (500) and Return Lane (600) cost less than a level 1 round pays (up to 600). The web can only hold them back by hanging them off a dearer node: Damage % sits behind Boss Damage (250) here, but Combo hangs off the seed.

Questions:
1. Layout: A (road, price as distance), B (pinwheel by price) or C (pinwheel by hops, nearest today's)?
2. Gates: I or II? Or should a price move so that each level 3 key node gets a gate nearer 30,000 than 50,000? For example, Combo Damage to 35,000, or a 30,000 to 50,000 node off Burn.
3. The 50,000 gate's key node extensions are priced 30,000 to 40,000 and wait behind it. Reprice them up, or fine as is?
4. Should Combo (400) and Return Lane (600) wait behind a late level 1 node (Boss Damage or Boss Slow), so they come at level 2 as the table says, or may a player buy them on level 1?
5. Zoom: lower the floor to about 0.35 so the whole web fits, or keep 0.45 and let the opening view show only part of a full web?
6. Is the tree right: Shield after Recovery, Boss Slow → Shove, Fracture under Damage %, the conditional damages chained, Boss Rush off Ball Speed?
