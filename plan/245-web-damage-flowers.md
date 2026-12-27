---
id: 245
title: "Damage concept: Flowers"
status: done
kind: explore
parent: 229
blocked_by: [243]
---

## Original ask
> None of these are really speaking to me. Give me some brand new concepts for laying out the damage section.

> Mock up each of these and remove all previous mockups for the damage section

(Said of Damage's layouts in round 6 of the compass web; "these" are six concepts the planner gave, of which this ticket is one.)

## Intent
Mock up the Flowers concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Flowers") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Each key is a hub, with its tier's upgrades in a small cluster round it. There would be three clusters along the axis: the root's (levels 1 to 3), Damage II's (4 and 5), and Damage III's (6 to 10). Each key visibly opens a new cluster of damage."
- Keeps the Damage II and III keys, the Damage tiers, and plain and conditional upgrades mixed throughout the levels (229; 235's Feedback, round 1: "I would like these different kinds to be mixed throughout the damage progression").

## Your call
- Everything within the concept and 234's rules. Offers: *(assumed)* start from Stairs' offers, which already mix the kinds (its 7 moved ones; `git show 9b851c7:plan/mockups-ball/r/232-6-damage.js`, the Stairs object, and `plan/235-web-damage-variations.md` Notes, round 2); move more if the concept needs it, giving `owned` by 234's rules, and say so.
- If the concept can't fit the wedge as described, the nearest version that does, said in Notes.

## Pointers
- `plan/243-web-damage-clear.md` Notes: which file this ticket writes.
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/235-web-damage-variations.md` Notes, round 2: the scale of plain, lightly conditional and conditional upgrades, and Stairs' offers by level.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "Move the health fun line lane & wind to be connected to shield. Arena generations is good but move combo closer to seed. Damage braid is good but move closer to seed. Procs make the branches off of main more diagonal down and move closer to seed." Closed; follow-ups 260 to 263.

## Notes
**Flowers** is in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-245.js`, gallery version `1798410583-4af8`, only that file sent; the file is in the working tree, not committed). Checked in headless Chrome with Flowers chosen: all 16 Health × Arena mixes draw with no `232-6:` warning or error; screenshots at level 4 P3 (Damage II owned, its first two petals on offer, the rest previews) and level 10 P3 look right.

What I chose:
- **Position:** three clusters along the axis, a column of empty slots between them. The root's is a fan east of it (the root sits at the wedge's point, so a full ring round it would leave the wedge: the nearest version), 3 slots then 5. Damage II at [6, 0] and Damage III at [10, 0] each sit in a 3 × 3 flower, their petals in the 8 slots round them, the slots west and east of the hub on the axis left open for the stem. Petals run clockwise from the stem (north-west, north, north-east, east, south-east, south) in offer order, so a flower fills clockwise as the levels pass. Damage III has 10 upgrades, more than its ring holds: its last three sit in a second ring of 3 east of it.
- **Parent:** in a flower every petal hangs off its hub (the key), so the key visibly opens it; Damage III's outer three hang off the petal west of each. In the root's fan, the inner 3 hang off the root and the outer 5 off the inner ones (Crit Damage off Crit, Execute off Opener, Boss Rush off Ball Speed, as round 5). The thick stem runs on the axis: root, Damage %, Crit, Damage II, Damage III. Lines are straight between the two slots (diagonals cross at the gap between tiles).
- **Offers:** Stairs' 7 moves kept, plus 3 so no tier's upgrade comes before its key: Boss Damage II and Deep Strike L4 P1 to L4 P3, Execute II L6 P1 to L6 P3. So levels 4 and 6 offer nothing new in Damage until their P3, then three and two nodes at once.
- **Copies owned:** 230's rule redone for the branch (each phase's buys, round 5's branch total, go to new nodes first, then the copy due soonest at the node's pace as Stairs' counts give it; a key's rank 1 lands at its offer). The same script run on Stairs' own offers gives Stairs back within 4 copies a node; for Flowers, nodes shift from Stairs by up to 6. Every parent is owned by its child's offer.

Nodes level by level (cluster: id at its slot):
- **L1:** root `damage` [0, 0]; Boss Damage [2, 1] (P2).
- **L2:** Damage % [2, 0] (P2); Ball Speed [2, -1], Opener [3, 1] (P3).
- **L3:** Crit [3, 0] (P1); Crit Damage [3, -1], Execute [3, 2], Boss Rush [3, -2] (P2). End of the root's fan.
- **L4:** Damage II, key, [6, 0] (P3), with Boss Damage II [5, -1] and Deep Strike [6, -1] (P3).
- **L5:** Damage % II [7, -1] (P1); Crit Damage II [7, 1], Combo Damage [6, 1] (P2). [5, 1] stays empty.
- **L6:** Damage III, key, [10, 0] (P3), with Execute II [9, -1] (P3).
- **L7:** Boss Damage III [10, -1] (P1); Opener II [11, -1] (P2); Boss Rush II [11, 0] (P3).
- **L8:** Damage % III [11, 1] (P1); Combo Damage II [10, 1] (P2).
- **L9:** Damage IV [9, 1] (P1); Deep Strike II [12, -1] (P2, off Opener II).
- **L10:** Boss Damage IV [12, 0] (off Boss Rush II) and Overkill [12, 1] (off Damage % III), both P1.
- Kinds by level are Stairs' (plain, lightly conditional and conditional mixed through levels 2 to 9).

Questions:
1. Do the clusters read as each key opening its own flower, or should the flowers be looser (petals 2 slots out, longer lines) at the cost of width?
2. The root's cluster is a fan, not a ring, because the root sits at the point of the wedge. Acceptable?
3. Keeping every tier's upgrades behind its key empties levels 4 and 6 until P3. Keep the 3 extra moves, or let Boss Damage II, Deep Strike and Execute II sit in the cluster before?
