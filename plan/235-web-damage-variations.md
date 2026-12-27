---
id: 235
title: "Three layouts of the Damage branch (compass web round 6)"
status: running
kind: explore
parent: 229
blocked_by: [234]
---

## Original ask
See 234.

## Intent
Round 3 (see Feedback): in Stairs, Crit and Crit Damage ("crit+", *assumed*) move to right after Damage II: on the main path after the key, and on offer after it.

Round 2 (see Feedback): a fourth variation, a staircase. Its main path steps 1 down and 2 right a node, holds the keys, and its branches run diagonally up and to the right. Its Damage progression mixes plain number upgrades with conditional ones throughout, rather than grouping them.

Round 1: Three variations of the Damage branch (the east arm of the compass web) for round 6's switcher, so the user can swap between them and round 5's layout.

## Done when
- Round 3: in Stairs, Crit and Crit Damage come right after Damage II on the path and in offer order, with no `232-6:` warning in any mix. Notes give the new by-level table.
- Round 2: the staircase is a fourth option in the Damage switcher, beside Lanes, Rungs and Line, with the same checks as round 1 (no `232-6:` warning in any mix). Notes say which upgrades it treats as plain and which as conditional, and how they alternate by level.
- Three variations of Damage, each a distinct idea of how the branch is laid out and ordered, are in the file 234's Notes give Damage, each with a short name and a line saying its idea.
- Each works with any choice of the other two branches' variations, as 234's Notes require.
- Your variation file is in the gallery beside round 6: publish only that file (re-read the live version just before, so no other file is lost), and add nothing to the page or `index.html`.

## Decided
- See 234's Decided. 235, 236 and 237 each do one branch (Damage, Health, Arena), at the same time.

## Your call
- Round 3: where exactly Crit and Crit Damage sit after Damage II (main path or its diagonal), their new offer phases, what moves up into the gap they leave on the path and at level 3, and the copies owned redone by the same rule. *(assumed)* Crit Damage II stays after Crit Damage.
- Round 2: which nodes besides the keys run on the staircase, where each branch leaves it, and how far the upgrades are reordered by level to mix the kinds. Moving offers is allowed by 234's rules (give `owned`, holding the branch's total at each phase start to round 5's). Whether "conditional" covers Crit, Boss Damage, Overkill and the like is a judgement on the user's sliding scale: record it. *(assumed)* Lanes, Rungs and Line stay as they are.
- The three ideas, and everything about them within 234's rules: what runs on the spine, the order and grouping of the nodes, which side shoots go which way, offers if 234 allows moving them.

## Pointers
- See 234's Pointers, and 234's Notes for the file and the rules.
- `plan/229-ten-level-web.md` Decided: what the Damage branch must hold (its key nodes, tiers).

## Feedback
- Approved: asked for directly.
- Round 1 (2026-12-27): "There is roughly a sliding scale of how interesting a damage upgrade is based on if it is just a number increase or if it adds some kind of condition to the damage. I would like these different kinds to be mixed throughout the damage progression.
Give another variation where upgrades go down 1 and to the right 2 with branches goin diagonally up and to the right with keays on the main bottom path."
- Round 2 (2026-12-27): "Reorganize this to move the crit and crit+ to right after damage 2."

## Notes
Round 6's Damage switcher: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage.js`, gallery version `1798349907-c4d8`; the file is in the working tree, not committed). Checked in headless Chrome: each of the three gives no `232-6:` warning, no line over a tile, and no crossing or shared line between two parents. Screenshots taken at level 10 P3.

What I chose:
- **Lanes:** a row for each stat. Damage % and Crit and Combo/Overkill run north, Boss Damage, Ball Speed/Boss Rush and the conditions (Opener, Execute, Deep Strike, then their IIs) run south, and the flat Damage ladder (II, III, IV) runs on the axis. Each tier sits at about its offer level + 1 slots out, so the columns read as levels. Trade-off: the keys (Damage II and III) gate only the flat ladder.
- **Rungs:** only the Damage tiers run on the axis (Damage, II, III, IV, then Boss Damage IV). Level 1 to 4's upgrades hang off the root as two small trees, bricks north (Damage %, Crit, Opener...) and the boss south (Boss Damage, Ball Speed, Boss Rush). Each key then opens a column across the axis holding its tier's upgrades: II opens Damage % II, Crit Damage II and Execute II, and III opens the seven level 7 and 8 nodes. The keys gate the most here. Boss Damage II stays under Boss Damage, because it comes before Damage II.
- **Line:** Procs' pattern turned east. The Damage % ladder (I, II, III) is the line. Off each step, its own upgrades hang south and a Damage tier (key), with what it opens, hangs north: Damage II off Damage %, III off II, IV off III. Ball Speed, Boss Rush, Boss Damage and Boss Damage II sit by the root, before the line.
- No offers moved, so the copies owned are round 5's. In every variation each node's parent is owned by the time the node is offered. Ids, names and copies stay as round 5 has them.

Questions:
1. Which of the four Damage layouts (Round 5, Lanes, Rungs, Line) do you want, or which parts of each to combine?
2. Lanes lets the keys gate only the flat Damage ladder. Is that acceptable, or should the keys block more of what lies behind them, as in Rungs and Line?

Round 2: **Stairs** is the fourth option in the Damage switcher (same link; `232-6-damage.js`, gallery version `1798402998-2ac9`, the file still uncommitted). Checked in headless Chrome over all 80 mixes (5 Damage × 4 Health × 4 Arena as the files stand): no `232-6:` warning, no line over a tile, no crossing. Lanes, Rungs and Line are unchanged.
- **The shape:** the main path steps 1 down and 2 right a node from the root: Boss Damage, Damage %, Crit, Execute, Damage II (key), Combo Damage, Damage III (key), Damage IV, Boss Damage IV. Off each step a diagonal runs up and right, a chain holding what comes before the next step: off Boss Damage, Ball Speed, Boss Rush, Boss Damage II; off Damage %, Opener; off Crit, Crit Damage; off Execute, Deep Strike; off Damage II, Damage % II, Crit Damage II; off Combo Damage, Execute II; off Damage III, Boss Damage III, Opener II, Boss Rush II, Damage % III, Combo Damage II; off Damage IV, Deep Strike II, Overkill. So each key gates everything offered after it. The main path alternates a Damage tier (plain) with a conditional from Damage II on. Diagonals sit 3 apart, so no line runs near a tile it doesn't join. Trade-off: the branch is about 19 slots wide, so the whole web fits at about 33%.
- **The scale I used:** *plain*, a number on every hit: Damage I to IV, Damage % I to III, Crit Damage I and II, Ball Speed. *Lightly conditional*, a number on a fixed target or a chance: Crit, Boss Damage I to IV, Boss Rush I and II. *Conditional*, depends on the brick's or the round's state: Opener, Execute, Deep Strike, Combo Damage (I and II each), and Overkill.
- **By level** (plain / light / conditional): L1 Damage / Boss Damage / none; L2 Damage %, Ball Speed / none / Opener; L3 Crit Damage / Crit, Boss Rush / Execute; L4 Damage II / Boss Damage II / Deep Strike; L5 Damage % II, Crit Damage II / none / Combo Damage; L6 Damage III / none / Execute II; L7 none / Boss Damage III, Boss Rush II / Opener II; L8 Damage % III / none / Combo Damage II; L9 Damage IV / none / Deep Strike II; L10 none / Boss Damage IV / Overkill. Levels 2 to 9 each have at least one conditional, where round 5 put four in level 3 and three in level 7 and none in 2, 4, 5, 8 or 9.
- **Offers moved (7):** Opener L3 P1 to L2 P3, Deep Strike L3 P3 to L4 P1, Combo Damage L3 P3 to L5 P2, Boss Rush II L7 P1 to L7 P3, Combo Damage II L7 P2 to L8 P2, Deep Strike II L8 P2 to L9 P2, Overkill (gold) L7 P3 to L10 P1. Each node's parent is owned by its offer.
- **Copies owned:** 230's rule redone for the branch (each phase's buys go to new nodes first, then the copy due soonest at the node's round 5 pace). The root keeps round 5's counts, since a variation can't change them, and the branch total at each phase start is round 5's. With no moves the rule gives round 5 to within 2 copies a node; with the moves, other nodes shift by up to 5.

Round 2 questions:
3. Is this the staircase you meant? In particular: every main step holds a node, not only the keys, and diagonals are chains, each node behind the one below it.
4. Does the scale above match yours? Is Crit Damage plain and Boss Damage lightly conditional? Should L7 and L10 also get a plain upgrade (for example Crit Damage II moved to L7)?
5. Mixing the kinds needed 7 moved offers. Keep them for whichever layout you pick, or only for Stairs?
