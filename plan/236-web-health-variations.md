---
id: 236
title: "Three layouts of the Health branch (compass web round 6)"
status: done
kind: explore
parent: 229
blocked_by: [234]
---

## Original ask
See 234.

## Intent
Three variations of the Health branch (the west arm of the compass web) for round 6's switcher, so the user can swap between them and round 5's layout.

## Done when
- Three variations of Health, each a distinct idea of how the branch is laid out and ordered, are in the file 234's Notes give Health, each with a short name and a line saying its idea.
- Each works with any choice of the other two branches' variations, as 234's Notes require.
- Your variation file is in the gallery beside round 6: publish only that file (re-read the live version just before, so no other file is lost), and add nothing to the page or `index.html`.

## Decided
- See 234's Decided. 235, 236 and 237 each do one branch (Damage, Health, Arena), at the same time.

## Your call
- The three ideas, and everything about them within 234's rules: what runs on the spine, the order and grouping of the nodes, which side shoots go which way, offers if 234 allows moving them.

## Pointers
- See 234's Pointers, and 234's Notes for the file and the rules.
- `plan/229-ten-level-web.md` Decided: what the Health branch must hold (its key nodes, tiers).

## Feedback
- Approved: asked for directly.
- 2026-12-27: "Move the health fun line lane & wind to be connected to shield. Arena generations is good but move combo closer to seed. Damage braid is good but move closer to seed. Procs make the branches off of main more diagonal down and move closer to seed." Closed; follow-ups 260 to 263.

## Notes
Round 6 with Health's three layouts: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (pick them in the Health select; `plan/mockups-ball/r/232-6-health.js`, gallery version `1798349807-1a54`, only that file added). Checked in headless Chrome against round 5's Damage and Arena: each draws all 20 Health nodes, steps the 30 phase starts and gives no `232-6:` warning.

- **Lanes:** a row an idea, west is later: aim (Guide, Guide Bounces), balls (Multiball, Return Lane, Second Wind), the paddle on the spine (Speed, Size, Speed II, Size II K9, Speed III, Size III), its life and shield (Regen, Recovery, Shield, Shield Recharge, Regen II), the field and the boss (Boss Slow, Shove K7, Shove Force, Boss Slow II). Each lane is a chain off Paddle Speed by one bus. The most compact: 6 columns.
- **Timeline:** a column a level, so how far west a node sits says when it comes. The spine has one node a level (Paddle Speed to Multiball at 1, Return Lane 2, none at 3, Shield 4, Shield Recharge 5, Regen II 6, Shove K7 7, Shove Force 8, Paddle Size II K9 9, Paddle Speed III 10), and each level's other nodes sit beside it. 12 columns.
- **Fun line:** like the Procs line: a line west through Multiball (now the arm's first node, off the root), Shield, Shove K7 and Paddle Size II K9. Each has its own upgrades north and the paddle stats and paddle life of its time south.

What I chose: no offer moves, so every node's copies owned are round 5's and the branch totals match in any mix. Parents are moved only to a node owned no later than the child, so nothing shows as owned before its parent. Both keys still block what lies behind them: K7 blocks Shove Force and Boss Slow II everywhere (and Paddle Size II onward in Timeline and Fun line), and K9 blocks Paddle Speed III and Size III. The file is written by a throwaway script (not kept), so edit the file itself.

Questions:
1. Which idea (or which parts of each) should Health keep?
2. Timeline puts unrelated nodes under each other (Paddle Speed II hangs off Shield because both come at level 4). Is that fine, or should a parent always be related to its child?
