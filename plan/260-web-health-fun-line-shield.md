---
id: 260
title: "Health Fun line: Return Lane and Second Wind off the Shield"
status: done
kind: explore
parent: 229
---

## Original ask
> Move the health fun line lane & wind to be connected to shield.
>
> Arena generations is good but move combo closer to seed.
>
> Damage braid is good but move closer to seed.
>
> Procs make the branches off of main more diagonal down and move closer to seed.

(Said of round 6 of the compass web, `232-6-branches.html`. 260 to 263 each take one line of it, at the same time.)

## Intent
In Health's Fun line layout, hang Return Lane and Second Wind off the Shield. *(assumed: "lane" is Return Lane and "wind" is Second Wind.)*

## Done when
- In Fun line, Return Lane and Second Wind are connected to the Shield.
- Every mix of the menus still draws with no `232-6:` warning; edits, drag connections and export still work.
- Only `plan/mockups-ball/r/232-6-health.js` (its Fun line object) is changed, and only that file is published to the gallery (re-read the live version just before). Notes say what moved.

## Decided
- Return Lane and Second Wind connected to the Shield, in Fun line (Original ask).

## Your call
- Whether each hangs off the Shield directly or one off the other (Second Wind now hangs off Return Lane), and where they sit.
- Return Lane comes at level 2 and the Shield at level 4, so under the Shield Return Lane can't come before level 4: whether to move its offer (giving `owned` by 234's rules) or leave it held back, and say which.
- If 234's rules (the wedge: a node v slots off its axis at least |v| + 1 slots out) stop a move, the nearest version that fits, and say in Notes how close it got.

## Pointers
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/236-web-health-variations.md` Notes: Fun line.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "I did reorganizations to use." (No export given yet; asked for one.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Fun line now hangs Return Lane and Second Wind off the Shield: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (Health select, "Fun line"; only `plan/mockups-ball/r/232-6-health.js` changed (its Fun line object) and only that file was republished, gallery version `1798412272-5b72`). Checked in headless Chrome: all 96 mixes in the menus (6 Damage × 4 Health × 4 Arena) draw 95 tiles and step the 30 phase starts with no `232-6:` warning or error, and an export still names the variations.

What moved and what I chose:
- **Where:** Return Lane at [-8, -1], off the Shield [-7, 0] by an elbow at half a slot north (as Multiball's north block was drawn), beside Shield Recharge [-7, -1]. Second Wind still hangs off Return Lane, now at [-8, -2]. So both reach the Shield, and the two "ball comes back" nodes stay a pair. Their old slots under Multiball ([-4, -1], [-4, -2]) are left empty. Nothing else moved.
- **Offer:** Return Lane moves from level 2 to **level 5 phase 1**. With the Shield as its parent it can't come before level 4, and holding Health's copies owned to round 5's at every phase start rules out level 4: what it would have owned from level 2 has to go to nodes whose next copy comes due no sooner than 5.1. It then takes 2 copies by 5.2 and 3 by 6.1. Second Wind keeps level 7 (the Shield and Return Lane are owned well before then).
- **Copies owned** (`owned`, by 230's rule as 234 asks: the freed buys go to the copy due soonest, so Health's total matches round 5 at all 30 phase starts): Paddle Speed's 6th copy moves from 5.1 to 2.2, Multiball's 5th from 3.2 to 2.2, Paddle Size's 6th from 5.1 to 3.2, Regen's 6th from 6.1 to 3.2. All other nodes keep round 5's counts.
- The wedge holds: the nearest slot is 8 out and 2 off the axis.

Question:
1. Return Lane now comes at level 5, not 2. Is that fine, or should it stay early (it would then need another parent, or a different place)?
