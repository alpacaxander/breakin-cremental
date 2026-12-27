---
id: 244
title: "Damage concept: Rings"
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
Mock up the Rings concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Rings") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Distance from the root means time: each arc round the root is a level, and every node sits on the arc for the level it comes on offer. The keys sit on the axis where you cross from one arc to the next. You'd read your progress like a radar sweep."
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
**Rings** is the first option in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-244.js`, gallery version `1798410588-45fb`; only that file was published, and it is in the working tree, not committed). Checked in headless Chrome: all 16 mixes with Health's and Arena's four choices step every phase start with no `232-6:` warning or error. A script also checked the wedge, no two tiles closer than 0.95 slots, no line within 0.6 slots of a tile it doesn't join, and no crossing between lines of different parents. Fits at about 43%, where Stairs needed 33%.

What I chose:
- **Position:** the distance from the root is the level. Ring L has radius 0.6 + 1.4 × L slots (ring 1 at 2, ring 10 at 14.6), and each node sits on the ring of the level it comes on offer. The angle is the node's place on its arc: the axis (0°) is the spine, conditional upgrades lean north (up to 33°) and boss and speed upgrades south. The slots are fractional, so the nodes sit on true circles.
- **Parent and line:** the axis is the spine, with one node on every ring (Boss Damage, Damage %, Crit, Damage II, Damage % II, Damage III, Boss Damage III, Damage % III, Damage IV, Boss Damage IV). Each axis node's parent is the axis node one ring in. Off the axis, a node is either an **arc** child, whose parent is its ring's axis node and whose line runs curved along the ring, or a **spoke** child, whose parent is a node one ring in, with a straight line out. Arcs are used where the axis node comes first in its level; spokes where it comes last (rings 4 and 6, where the key is bought at P3, and Overkill on ring 10).
- **The keys:** Damage II (ring 4) and Damage III (ring 6) sit on the axis. Nothing on rings 4 or 6 has a child except the key, so the only line out to ring 5 runs through Damage II and the only line out to ring 7 runs through Damage III. Everything offered from level 5 on hangs from Damage II, and everything from level 7 on hangs from Damage III.
- **Offers and copies owned:** Stairs' as they were (its 7 moved offers, 235's Notes, round 2), so the kinds mix by level as they did there. No more moves were needed: every parent is owned by its child's offer.

By level (ring: node, angle, parent, how it joins):
- L1: Boss Damage 0°, root, axis.
- L2: Damage % 0°, Boss Damage, axis; Opener −22°, Damage %, arc; Ball Speed +22°, Damage %, arc.
- L3: Crit 0°, Damage %, axis; Crit Damage +14°, Crit, arc; Execute −30°, Opener, spoke; Boss Rush +30°, Ball Speed, spoke.
- L4: Damage II (key) 0°, Crit, axis; Deep Strike −30°, Execute, spoke; Boss Damage II +30°, Boss Rush, spoke.
- L5: Damage % II 0°, Damage II, axis; Combo Damage −33°, arc; Crit Damage II +33°, arc.
- L6: Damage III (key) 0°, Damage % II, axis; Execute II −33°, Combo Damage, spoke.
- L7: Boss Damage III 0°, Damage III, axis; Opener II −33°, arc; Boss Rush II +33°, arc.
- L8: Damage % III 0°, Boss Damage III, axis; Combo Damage II +33°, arc.
- L9: Damage IV 0°, Damage % III, axis; Deep Strike II −33°, arc.
- L10: Boss Damage IV 0°, Damage IV, axis; Overkill −33°, Deep Strike II, spoke.

Questions:
1. Does the radar read? Rings 1, 4, 6 and 10 show no arc line, because their off-axis nodes come in by spokes. Would you rather every ring carry an arc, even if that means moving offers so each level's axis node comes first?
