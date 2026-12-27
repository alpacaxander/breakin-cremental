---
id: 240
title: "A Stairs variation for Damage: the tiers' spine"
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
- Starting concept *(assumed, the planner's; change it if a better idea of the same kind comes up)*: the spine holds only the Damage tiers (Damage, II, III, IV) with the keys among them; every other upgrade sits on the diagonals, in offer order, so the spine reads as the flat ladder.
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
**Ladder** is the third Damage choice in round 6: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-240.js`, gallery version `1798409474-693a`, only that file updated; the file is in the working tree, not committed). Its line: Stairs with only the plain numbers on the main path, Damage and Damage % taking turns with the keys among them; every condition, crit and boss upgrade sits on the diagonals, in offer order. Checked in headless Chrome over all 80 mixes (5 Damage × 4 Health × 4 Arena as the files stand, every phase start drawn): 95 tiles, no `232-6:` warning, no error. Checked by script: no two nodes on one slot, each parent owned by its child's offer, and each key an ancestor of everything offered after it.

What I chose:
- **The concept, changed:** the planner's spine of only the Damage tiers (Damage, II, III, IV) can't work in this shape. Ten of the 25 nodes are offered before Damage II (L4 P3), so they would all hang off the root, and the wedge allows only one diagonal off the root. So the spine is the plain ladder: the Damage and Damage % tiers taking turns, plus Ball Speed (plain on 235's scale). Ball Speed is there because the nodes before the first key need three diagonals: L3 P2 offers three nodes, and a diagonal is a chain, so it can't hold two nodes from one phase. Crit Damage is plain on 235's scale but stays behind Crit, since it does nothing without it.
- **Offers and copies owned:** Stairs' own (its 7 moved offers included), read from its object, so the two differ only in layout. Nothing moved.
- **Lines:** each straight from parent to child. The root's diagonal sits 2 from Damage %'s (from Damage % on, they sit 3 apart as in Stairs), because no slot off the root can sit further up. The branch is 16 slots wide (Stairs 19) and runs from 3 up to 7 down.

**Spine** (1 down, 2 right a step): Damage (root), Damage % (L2), Ball Speed (L2), Damage II (key, L4), Damage % II (L5), Damage III (key, L6), Damage % III (L8), Damage IV (L9).

**Diagonals**, level by level, each a chain in offer order:
- Off the root: Boss Damage (L1), Boss Rush (L3), Boss Damage II (L4).
- Off Damage %: Opener (L2), Execute (L3), Deep Strike (L4).
- Off Ball Speed: Crit (L3), Crit Damage (L3).
- Off Damage II: Combo Damage (L5), Execute II (L6).
- Off Damage % II: Crit Damage II (L5).
- Off Damage III: Boss Damage III (L7), Opener II (L7), Boss Rush II (L7).
- Off Damage % III: Combo Damage II (L8), Overkill (L10).
- Off Damage IV: Deep Strike II (L9), Boss Damage IV (L10).

**How it differs from Stairs:** Stairs' spine takes turns between the kinds (Boss Damage, Damage %, Crit, Execute, Damage II, Combo Damage, Damage III, Damage IV, Boss Damage IV). Ladder's spine is all plain, and the kinds take turns across the diagonals instead: each level's conditional sits one step off the plain ladder. Its diagonals also tend to keep one stat family each: boss off the root, conditions off Damage %, crit off Ball Speed. Same as Stairs: each key gates everything offered after it, and the whole spine is owned by each spine node's next offer.

Questions:
1. Is a spine of all plain numbers (with Ball Speed) the reading you want for this variation, or should it be strictly the Damage tiers, at the cost of a long root diagonal or moved offers?
2. Ball Speed sits on the spine, so Damage II's parent is Ball Speed. Fine, or should Ball Speed move to a diagonal (which needs one offer moved, such as Execute or Boss Rush to L3 P3)?
