---
id: 247
title: "Damage concept: Evolutions"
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
Mock up the Evolutions concept for the Damage branch (the east arm of the compass web) as an option in round 6's Damage menu. 244 to 249 each do one concept, at the same time.

## Done when
- The concept is in the file 243's Notes give this ticket, with a short name ("Evolutions") and a line saying its idea, and shows in the Damage menu.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes say what each node's position and parent mean in this concept, and list the nodes level by level.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- The concept, as given to the user and asked for: "Every conditional upgrade hangs off the plain one it grows from: Damage to Opener, Damage % to Execute, Crit to Overkill, Boss Damage to Boss Rush. Each connection then means 'this makes that stat interesting', not just 'this comes later'."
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
**Evolutions** is in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-247.js`, gallery version `1798410698-448f`, only that file; the file is in the working tree, not committed). I checked it in headless Chrome over all 16 Health × Arena mixes. None gives a `232-6:` warning, no line runs over a tile it doesn't join, and no two parents' lines cross anywhere in the web.

**What position and parent mean:**
- **A row for each stat.** That stat's plain tiers run along its row, left to right, joined by straight lines. The flat Damage tiers run on the axis: Damage, Damage II (key), III (key), IV. North of the axis, the rows going out are Damage %, then Crit. South, Boss Damage, then Ball Speed.
- **An evolution** (a conditional) sits one slot out and one along from the plain node it grows from, joined by a short diagonal. So a diagonal always means "this makes that stat interesting", and a straight line means "more of the same stat". Opener's row lies between the axis and Damage %; each stat's other evolutions sit on the row just outside its own.
- **Parents:** Damage → Opener; Damage III → Opener II; Damage % → Execute; Damage % II → Execute II; Crit → Overkill; Boss Damage → Boss Rush and Deep Strike (damage near the boss, then deep in the pattern, on the way to it); Boss Damage II → Boss Rush II; Boss Damage III → Deep Strike II; Ball Speed → Combo Damage and Combo Damage II (more hits a second, a bigger combo). Each II hangs off the matching tier of its stat where it has one, and off the stat itself where it doesn't (Ball Speed has no II).
- **Plain to plain:** Damage → Damage %, Damage → Boss Damage, Damage % → Crit → Crit Damage, Boss Damage → Ball Speed. A stat's later tiers hang off its own earlier tier. An outer stat hangs off the inner one beside it (Crit off Damage %, Ball Speed off Boss Damage), so its line runs along the inner row and never crosses it.
- Columns follow relationship, not time: Overkill (level 10) sits next to Crit (level 3).

**Offers and copies owned:** Stairs' (235, round 2), unchanged: its seven moved offers and its `owned`, so the branch's total at each phase start is round 5's. Every parent is owned by its child's offer.

**Nodes level by level** (plain / lightly conditional / conditional, 235's scale):
- L1: Damage (root), Boss Damage
- L2: Damage %, Ball Speed / Opener
- L3: Crit Damage / Crit, Boss Rush / Execute
- L4: Damage II (key) / Boss Damage II / Deep Strike
- L5: Damage % II, Crit Damage II / Combo Damage
- L6: Damage III (key) / Execute II
- L7: Boss Damage III, Boss Rush II / Opener II
- L8: Damage % III / Combo Damage II
- L9: Damage IV / Deep Strike II
- L10: Boss Damage IV / Overkill

**Trade-off:** the keys gate only the flat Damage tiers and Opener II. Every other stat's tiers follow their own earlier tier, so the meaning holds. The arm is 15 slots wide and 10 tall, narrower than Stairs' 19.

Questions:
1. Does the grammar read (straight line = the same stat, diagonal = what makes it interesting)?
2. Should the keys gate more, for example Damage II opening Damage % II and Crit Damage II, at the cost of those links meaning "comes later"?
3. Boss Damage → Ball Speed, Boss Damage → Deep Strike and Ball Speed → Combo Damage are my own pairings, since the concept names only four. Do they fit, or would you pair those differently?
