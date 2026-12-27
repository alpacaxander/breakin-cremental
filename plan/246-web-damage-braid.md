---
id: 246
title: "Damage concept: Braid"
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
Mock up the Braid concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Braid") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Two strands, plain and conditional, weave across the axis and cross at each key. The mix you asked for becomes the shape itself: you climb one strand, then the other."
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
**Braid** is in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-246.js`, gallery version `1798410552-ab91`; the file is in the working tree, not committed). Checked in headless Chrome: all 16 Health × Arena mixes with Braid give no `232-6:` warning or error. No line runs over a tile it doesn't join, and every parent is owned by its child's offer. The branch is 16 slots wide and 5 tall (y -2 to 2).

What I chose:
- **What position and parent mean:** each strand is a chain, so a node's parent is the strand's node before it, and its order follows the offers. x is progress: 2 to 7 is levels 1 to 4, 9 and 10 are levels 5 and 6, 12 to 16 are levels 7 to 10. y is which strand: the strands swap sides at each key, which sits on the axis. A tree can feed a key from only one strand, so the other strand's tip stops a slot short of the key, and its next stretch starts from the key on the far side. The plain strand feeds Damage II and the conditional strand feeds Damage III, so you climb one strand, then the other. The thick line marks that way to the keys. After Damage III both strands run free and end a slot apart.
- **The split:** the plain strand is a number that holds on every hit of its target: Damage tiers, Damage %, Crit Damage, Ball Speed, Boss Damage and Boss Rush. The conditional strand depends on a roll or on the brick's or round's state: Crit, Opener, Execute, Deep Strike, Combo Damage and Overkill. This puts 235's "lightly conditional" Boss Damage and Boss Rush on the plain strand and Crit on the conditional one. That keeps the strands near even (14 plain with keys, 10 conditional).
- **Offers:** Stairs' seven moves, plus one more: Boss Rush goes from L3 P2 to L3 P3. Two nodes offered in the same phase can't be on one chain, and L3 P2 had three (Crit Damage, Execute, Boss Rush). **Owned:** Stairs' counts with that one copy (Boss Rush at L3 P3's start) moved to Crit Damage, so the branch total at every phase start stays round 5's.
- **Nodes level by level** (P plain, C conditional; slot, parent):
  - Root: Damage [0, 0].
  - L1: Boss Damage P [2,-1] (root).
  - L2: Damage % P [3,-2] (Boss Damage); Ball Speed P [4,-2] (Damage %); Opener C [2, 1] (root).
  - L3: Crit C [4, 2] (Opener); Crit Damage P [5,-2] (Ball Speed); Execute C [6, 2] (Crit); Boss Rush P [6,-2] (Crit Damage).
  - L4: Boss Damage II P [7,-1] (Boss Rush); Deep Strike C [7, 1] (Execute), the tip; **Damage II** (key) [8, 0] (Boss Damage II).
  - L5: Damage % II P [9, 1] (Damage II); Crit Damage II P [10, 1] (Damage % II), the tip; Combo Damage C [9,-1] (Damage II).
  - L6: Execute II C [10,-1] (Combo Damage); **Damage III** (key) [11, 0] (Execute II).
  - L7: Boss Damage III P [12,-1] (Damage III); Opener II C [12, 1] (Damage III); Boss Rush II P [13,-2] (Boss Damage III).
  - L8: Damage % III P [14,-2] (Boss Rush II); Combo Damage II C [13, 2] (Opener II).
  - L9: Damage IV P [15,-2] (Damage % III); Deep Strike II C [15, 2] (Combo Damage II).
  - L10: Boss Damage IV P [16,-1] (Damage IV); Overkill C [16, 1] (Deep Strike II).
- Both kinds are on offer in every level from 2 to 10.

Questions:
1. Does the braid read as two strands crossing at the keys, even though each key joins only one strand's line?
2. Should the plain and conditional split stand as above (Boss Damage and Boss Rush plain, Crit conditional), or follow 235's three-way scale?
3. Should Damage IV be a third crossing on the axis, so the braid ends knotted? (It isn't a key, so I left the last stretch free.)
