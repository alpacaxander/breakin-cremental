---
id: 249
title: "Damage concept: Gradient"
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
Mock up the Gradient concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Gradient") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Left to right is time; distance from the axis is how conditional an upgrade is. Plain upgrades hug the axis and the most conditional sit at the edges. Unlike Ladder, there's no single path: the whole branch reads as a map of the plain-to-conditional scale."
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
**Gradient** is in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-249.js`, gallery version `1798410527-2b45`, only that file published; the file is in the working tree, not committed). Checked in headless Chrome: all 16 Health × Arena mixes give no `232-6:` warning or error; a script check finds no shared slot, no line over a tile it doesn't join, no crossing, and every parent owned by its child's offer. Screenshot taken at level 10 P3.

What I chose:
- **Position:** x is time, about half a slot a phase (x = 3 + phase start ÷ 2, rounded, with a nudge where two would share a slot), so the branch is 16 slots long. |y| is how conditional an upgrade is, in five bands: 0 the Damage tiers (the axis), 1 plain multipliers, 2 a chance or a fixed target, 3 and 4 the brick's or the round's state. North holds the ball's hits on bricks, south the boss, the ball and the combo.
- **Parent:** the keys sit on the axis (root, Damage II, III, IV), and each opens a fan: every node hangs off an earlier node of its key's fan that is one band nearer the axis or in its own band, so lines run only outward and on, drawn straight. Each key gates everything offered after it, as in Stairs.
- **My scale** is 235's with one change: Crit Damage sits with Crit in band 2, since it acts only on a crit (235 called it plain).
- **Offers and copies owned** are Stairs' (its 7 moved offers; owned copied from 9b851c7), which already mix the kinds by level. No other offer moved.

Nodes level by level (band, side, parent):
- L1: Boss Damage (2 S, root).
- L2: Damage % (1 N, root), Ball Speed (1 S, root), Opener (3 N, Damage %).
- L3: Crit (2 N, Damage %), Crit Damage (2 N, Crit), Execute (4 N, Opener), Boss Rush (3 S, Boss Damage).
- L4: Boss Damage II (2 S, Boss Damage), Deep Strike (3 N, Opener), Damage II key (0, root).
- L5: Damage % II (1 N, Damage II), Crit Damage II (2 N, Damage % II), Combo Damage (4 S, Damage II).
- L6: Execute II (4 N, Crit Damage II), Damage III key (0, Damage II).
- L7: Boss Damage III (2 S, Damage III), Opener II (3 N, Damage III), Boss Rush II (3 S, Boss Damage III).
- L8: Damage % III (1 N, Damage III), Combo Damage II (4 S, Boss Rush II).
- L9: Damage IV (0, Damage III), Deep Strike II (3 N, Damage IV).
- L10: Overkill (4 N, Deep Strike II; gold), Boss Damage IV (2 S, Damage IV).

Questions:
1. Does Gradient read as a map of the plain-to-conditional scale? Would you rather the bands be wider apart (one empty row between) at the cost of a taller branch?
2. Some parents follow the fan rule over the game's logic (Combo Damage II hangs off Boss Rush II, Execute II off Crit Damage II). Fine, or should parents follow the stat instead (each tier off its last tier), which would make the bands read as lanes?
