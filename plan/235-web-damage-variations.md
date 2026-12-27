---
id: 235
title: "Three layouts of the Damage branch (compass web round 6)"
status: needs-input
kind: explore
parent: 229
blocked_by: [234]
---

## Original ask
See 234.

## Intent
Three variations of the Damage branch (the east arm of the compass web) for round 6's switcher, so the user can swap between them and round 5's layout.

## Done when
- Three variations of Damage, each a distinct idea of how the branch is laid out and ordered, are in the file 234's Notes give Damage, each with a short name and a line saying its idea.
- Each works with any choice of the other two branches' variations, as 234's Notes require.
- Your variation file is in the gallery beside round 6: publish only that file (re-read the live version just before, so no other file is lost), and add nothing to the page or `index.html`.

## Decided
- See 234's Decided. 235, 236 and 237 each do one branch (Damage, Health, Arena), at the same time.

## Your call
- The three ideas, and everything about them within 234's rules: what runs on the spine, the order and grouping of the nodes, which side shoots go which way, offers if 234 allows moving them.

## Pointers
- See 234's Pointers, and 234's Notes for the file and the rules.
- `plan/229-ten-level-web.md` Decided: what the Damage branch must hold (its key nodes, tiers).

## Feedback
- Approved: asked for directly.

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
