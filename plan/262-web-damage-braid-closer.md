---
id: 262
title: "Damage Braid: closer to the root"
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
Keep Damage's Braid layout, moved closer to the root.

## Done when
- Braid starts nearer the root than it does now (the gap between the root and the braid shrinks).
- Every mix of the menus still draws with no `232-6:` warning; edits, drag connections and export still work.
- Only `plan/mockups-ball/r/232-6-damage-246.js` is changed, and only that file is published to the gallery (re-read the live version just before). Notes say what moved.

## Decided
- Damage: Braid is good (Original ask).
- Closer to the root (Original ask).

## Your call
- Whether the whole braid shifts in or it is also tightened.
- If 234's rules (the wedge: a node v slots off its axis at least |v| + 1 slots out) stop a move, the nearest version that fits, and say in Notes how close it got.

## Pointers
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/246-web-damage-braid.md` Notes.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "I did reorganizations to use." (No export given yet; asked for one.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
The closer Braid is in round 6's Damage menu: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-damage-246.js`, gallery version `1798412208-2342`; the file is in the working tree, not committed). Checked in headless Chrome: all 16 Health × Arena mixes with Braid give no `232-6:` warning or error while stepping every phase start, and export names Braid. The page is unchanged, so edits and drag connections work as before.

What moved:
- **The whole braid shifts in one slot**, so it now starts right beside the root: the empty slot between the root and the braid is gone. The branch is 15 slots long, not 16.
- **The start is now a knot.** In the wedge, a node one slot out has to sit on the axis, so the two strands couldn't both start a slot from the root. Boss Damage, the only L1 node, moves from [2,-1] to [1, 0] on the axis, and both strands leave it: the plain one through Damage % [2,-1] and the conditional one through Opener [2, 1]. Opener's parent changes from the root to Boss Damage. Boss Damage is owned from L1 P3, so it's owned well before Opener's offer at L2 P3. This is as close as the wedge allows.
- **Everything else** is one slot nearer the root (x - 1). Damage % and Crit also come in one slot toward the axis (to y -1 and y 2) to stay in the wedge, so the strands now fan out from the knot. Damage II is at [7, 0], Damage III at [10, 0], and the tips are at [15, ±1]. Offers, copies owned and the spine are unchanged.

Not done: the stretches between the keys stay as long as before. The plain strand puts five nodes in a row before Damage II and five after Damage III, and those runs set the length.

Questions:
1. Does the knot at Boss Damage read well as the braid's start (both strands leaving one node), or should the two strands leave the root on their own as before, one slot further out?
2. Is one slot closer enough, or should it also be tightened, for example by folding the plain strand's long runs into two rows so the keys come nearer the root too?
