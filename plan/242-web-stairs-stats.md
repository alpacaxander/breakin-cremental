---
id: 242
title: "A Stairs variation for Damage: a stat on each diagonal"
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
- Starting concept *(assumed, the planner's; change it if a better idea of the same kind comes up)*: each diagonal is one stat's family (Crit and Crit Damage; Boss Damage I to IV with Boss Rush; Damage % I to III; Execute and Execute II; ...), and the spine holds each family's first upgrade, in offer order, with the keys; so a diagonal reads as one stat growing.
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
**Stat stairs** is the last option in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-242.js`, gallery version `1798409339-618d`, only that file published; the file is uncommitted). Its idea: Stairs with one stat on each diagonal; the spine holds the Damage tiers (keys among them) and each stat's first upgrade in offer order, and that stat's later tiers climb the diagonal off it. Checked in headless Chrome over all 64 mixes as the files stand (Round 5, Stairs, 241's Conditions, Stat stairs × 4 Health × 4 Arena): no `232-6:` warning or error, and every Stat stairs node is on offer at its own phase start (its parent owned).

- **Spine** (1 down, 2 right a node), with its diagonal (up and right) in brackets: Boss Damage L1 (Boss Damage II L4, III L7, IV L10); Ball Speed L2 (Boss Rush L3, Boss Rush II L7); Damage % L2 (Damage % II L5, III L8); Opener L2 (Opener II L7); Crit L3 (Crit Damage L3, Crit Damage II L5); Execute L3 (Execute II L6); Deep Strike L4 (Deep Strike II L9); Damage II L4, key (none); Combo Damage L5 (Combo Damage II L8); Damage III L6, key (none); Damage IV L9 (none); Overkill L10 (none).
- **Level by level** (spine / branches): L1 Boss Damage / none; L2 Ball Speed, Damage %, Opener / none; L3 Crit, Execute / Boss Rush, Crit Damage; L4 Deep Strike, Damage II / Boss Damage II; L5 Combo Damage / Damage % II, Crit Damage II; L6 Damage III / Execute II; L7 none / Boss Damage III, Boss Rush II, Opener II; L8 none / Damage % III, Combo Damage II; L9 Damage IV / Deep Strike II; L10 Overkill / Boss Damage IV.
- **How it differs from Stairs:** Stairs' spine alternates Damage tiers with conditionals and each diagonal holds whatever comes before the next step, so each key gates everything offered after it. Here a diagonal reads as one stat growing; the spine front-loads (7 of its 12 nodes by L4) and the later levels' buys are mostly up the diagonals. Trade-offs: the keys gate only Combo Damage (and II), Damage III, IV and Overkill; the spine's tail (Damage II on) is sparse; and the branch is 25 slots wide (Stairs 19), so the whole web fits at about 29%.
- **My calls:** Ball Speed leads its own diagonal with Boss Rush (both ball speed, as round 5 chained them) rather than Boss Rush joining Boss Damage as the starting concept had it, so the Boss diagonal is Boss Damage I to IV alone. The flat Damage tiers stay on the spine (the root is Damage I, and the wedge leaves no room for a diagonal off the root). Overkill, one of a kind, ends the spine.
- **Offer moved (1):** Ball Speed L2 P3 to L2 P1, because it and Opener both fell at L2 P3 and a spine node's parent must be owned at its offer's phase start. The kinds by level are unchanged. Copies owned are Stairs' but for three counts, set by hand rather than by 230's full rule: Ball Speed owns 1 at L2 P2 and 2 at L2 P3, Boss Damage 9 at L2 P2, Damage % 5 at L2 P3; the branch total at each phase start is still round 5's.

Questions:
1. Does one stat a diagonal read better than Stairs' mix, given the keys then gate far less?
2. Boss Rush with Ball Speed (speed) or with Boss Damage (the boss)?
