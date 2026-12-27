---
id: 248
title: "Damage concept: Builds"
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
Mock up the Builds concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Builds") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Right after the root, Damage forks into two or three playstyles, such as crit, boss and brick-state. Each path has its own plain and conditional upgrades, and the keys sit where the paths meet again. You'd see the paths as builds to choose between."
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
**Builds** is the fifth option in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-248.js`, gallery version `1798410687-71a8`, only that file published; the file is in the working tree, not committed). Checked in headless Chrome over all 16 Health × Arena mixes with Builds: no `232-6:` warning or error, and every Damage node's parent is owned at its offer.

What I chose:
- **The shape:** three lanes, Crit north (y -2), State on the axis (the brick's and the round's state: Opener, Execute, Deep Strike, Combo), Boss south (y 2). They fork from the root, meet at Damage II (K4), fork, meet at Damage III (K6), fork, meet at Damage IV; then each lane's last upgrade forks off Damage IV alone. Each cell reads as a diamond. No thick lines: no lane is the main one.
- **Position:** the lane says the build; x is time, roughly a column a phase within each cell, so the three merges stand at L4 P3, L6 P3 and L9 P1.
- **Parent:** the node before it in its lane; a lane's first node hangs off the root or the merge before it.
- **The nearest version (needs your say, question 1):** a node has one parent, so each merge's real parent is the State lane's last node; the Crit and Boss lanes' last lines run on through their last tile into the merge, drawn only. In this plan every lane's end is owned before each merge's offer, so nothing on screen differs.
- **Lane contents:** Damage % I, II and III went one to each lane (State, Boss, Crit), so every lane has a node in every cell. Boss has plain (Ball Speed, Damage % II) and lightly conditional upgrades but no conditional one.
- **Offers and copies owned:** Stairs' (235, round 2) unchanged, its 7 moved offers included; no more moved.

Nodes by level (lane; plain / light / conditional):
- L1: Boss Damage (Boss, light).
- L2: Damage % (State, plain), Ball Speed (Boss, plain), Opener (State, cond).
- L3: Crit (Crit, light), Crit Damage (Crit, plain), Execute (State, cond), Boss Rush (Boss, light).
- L4: Deep Strike (State, cond), Boss Damage II (Boss, light), Damage II K4 (merge, plain).
- L5: Damage % II (Boss, plain), Crit Damage II (Crit, plain), Combo Damage (State, cond).
- L6: Execute II (State, cond), Damage III K6 (merge, plain).
- L7: Boss Damage III (Boss, light), Opener II (State, cond), Boss Rush II (Boss, light).
- L8: Damage % III (Crit, plain), Combo Damage II (State, cond).
- L9: Damage IV (merge, plain), Deep Strike II (State's last, cond).
- L10: Overkill (Crit's last, cond, gold), Boss Damage IV (Boss's last, light).

Questions:
1. Should a merge really take any of the three lanes (a node with several parents, any one owned), as the drawn lines say? The web's format has one parent a node, so that would be a change to the web itself.
2. Are Crit, State and Boss the builds you want, and is Combo right in State rather than Crit?
