---
id: 241
title: "A Stairs variation for Damage: the conditions' spine"
status: done
kind: explore
parent: 229
blocked_by: [239]
---

## Original ask
> Remove the other versions of damage. Instead lets get some variations of stairs with different organizations of the spine vs the branches off the spine.

## Intent
One variation of Stairs (235's round 2) for round 6's Damage menu: the same staircase, but a different choice of which upgrades run on the spine and which on the branches off it. 240, 241 and 242 each make one, at the same time.

## Done when
- The variation is in the file 239's Notes give this ticket, with a short name and a line saying its idea, and shows in the Damage menu beside Stairs.
- It works with every Health and Arena choice, with no `232-6:` warning (234's rules).
- Notes list what runs on the spine and what on each branch, level by level, and how it differs from Stairs.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- Stairs' shape: the spine steps 1 down and 2 right a node and holds the keys (Damage II and III); branches run diagonally up and to the right (235's Feedback, round 1).
- Plain and conditional upgrades mixed throughout the Damage progression (235's Feedback, round 1).
- Only the organization of spine versus branches differs from Stairs (Original ask).

## Your call
- Starting concept *(assumed, the planner's; change it if a better idea of the same kind comes up)*: the spine holds the conditional upgrades (Opener, Execute, Deep Strike, Combo Damage and their IIs, Overkill) with the keys; the plain and lightly conditional upgrades sit on the diagonals, so the spine reads as the new ways to deal damage.
- Offers: *(assumed)* keep Stairs' offers (its 7 moved ones included), so the variations differ only in layout; move one only if the concept needs it, giving `owned` by 234's rules, and say so.

## Pointers
- `plan/235-web-damage-variations.md` Notes, round 2: Stairs, its scale of plain and conditional, its offers by level.
- `plan/mockups-ball/r/232-6-damage.js`: Stairs' object, to start from.
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/239-web-damage-stairs-files.md` Notes: which file this ticket writes.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "None of these are really speaking to me. Give me some brand new concepts for laying out the damage section." Closed; questions not answered.

## Notes
**Conditions** is the third choice in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-241.js`, gallery version `1798409330-99ef`, only that file updated; the file is in the working tree, not committed). Its line: Stairs with the conditions on the spine; the plain and boss upgrades run up the diagonals. Checked in headless Chrome: all 48 mixes (3 Damage × 4 Health × 4 Arena) step every phase start with no `232-6:` warning or error; no line crosses another or passes within 0.75 slot of a tile it doesn't join.

What I chose:
- **The spine** (1 down, 2 right a step, from the root): Opener (L2), Execute (L3), Deep Strike (L4), Damage II (L4, key), Combo Damage (L5), Execute II (L6), Damage III (L6, key), Opener II (L7), Combo Damage II (L8), Deep Strike II (L9), Overkill (L10). Every conditional and both keys; nothing plain.
- **The diagonals** (up and right, a chain, each holding what is offered before the next step): off the root, Boss Damage (L1), Damage % (L2), Ball Speed (L2), Boss Rush (L3); off Opener, Crit (L3), Crit Damage (L3); off Execute, Boss Damage II (L4); off Damage II, Damage % II (L5), Crit Damage II (L5); off Damage III, Boss Damage III (L7), Boss Rush II (L7); off Opener II, Damage % III (L8); off Combo Damage II, Damage IV (L9); off Deep Strike II, Boss Damage IV (L10). Deep Strike, Combo Damage and Execute II have none.
- **How it differs from Stairs:** Stairs' spine alternates plain and conditional (Boss Damage, Damage %, Crit, Execute, Damage II, Combo Damage, Damage III, Damage IV, Boss Damage IV) and hangs Opener, Deep Strike, Execute II, Opener II, Combo Damage II, Deep Strike II and Overkill on its diagonals; here those swap: the spine is only conditions and keys, and the Damage tiers (Damage IV), Damage %, Crit and the boss upgrades are on the diagonals. The first diagonal leaves the root itself (its first node at [2, -1], as the wedge allows no [1, -1]), since Boss Damage, Damage % and Ball Speed come before Opener.
- **Offers and copies owned:** Stairs' (its 7 moved offers included), read from its object at load, so none moved here. Every parent is owned by its child's offer and its first copy.
- Trade-off: 11 spine steps make the branch about 22 slots wide (Stairs 19); the keys sit 4th and 7th on the spine, so Damage II gates everything from L5 on and Damage III everything from L7 on, as in Stairs.

Questions:
1. Does a spine of only conditions read better than Stairs' alternating one, or does it bury the plain Damage tiers (Damage IV ends up a side node)?
2. Is a diagonal off the root itself (Boss Damage, Damage %, Ball Speed, Boss Rush) acceptable, or should the first spine step be Boss Damage, as in Stairs?
