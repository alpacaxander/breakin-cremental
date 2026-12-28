---
id: 294
title: The 10-level web in the game, laid out as 232's round 7
status: running
kind: build
parent: 288
blocked_by: [290, 291, 292, 293]
cleanup: simplify
---

## Original ask
> I want the upgrade tree to be 4 branches off of the root node. One branch would be damage related, proc related, health related, and arena related.

> My idea is to have keys spread out throught each branch which roughly block off branches.

> Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity.

> It looks like you didn't keep my changes from round 6. Here is the export:

And on 287's four questions: "you pick".

## Intent
Replace today's 52-node web with the 97-node web of 232's round 7, as 287's round 2 left it: four branches off the root (Damage east, Procs south, Health west, Arena north), the owner's round 6 edits applied, the Black hole and the Cannon in the Procs line, and the 9 key nodes blocking off what lies behind them.

## Done when
- `src/hub/web.tscn` holds every node of 232 round 7 (Braid, Fun line and Generations, with `232-6-owner-edits.json` applied), at its slot and with its parent, each node naming its upgrade file.
- The upgrade screen shows and buys from the whole web: it pans or zooms enough to reach every node, and the previews, undo and key rules work as `docs/design/upgrades.md` says.
- `docs/design/upgrades.md` ("Mechanics by level", "The list") and `docs/art.md` ("Upgrade screen") describe the new web; `tests/run.sh test` passes and `tests/run.sh shots hub` shows it.

## Decided
- Four branches off the root: Damage, Procs, Health, Arena; 9 keys spread through them (229).
- The layout is 232 round 7 after 287's round 2: the owner's round 6 edits kept; Cannon at level 3 and Black Hole at level 5; Rebirth at level 9; no damage ladder for the Black hole; Cannon Frag off Pierce. (The four were left to the planner, "you pick"; these are the mockup's answers.)
- Round 6's preset stays a mockup; only round 7 is built.

## Your call
- How 97 nodes fit the upgrade screen (zoom, pan, how the view opens), within `docs/art.md`'s rules; keep it simple and flag anything the owner should see.
- Whether today's 141 layout's look (tiles, lines, category colours) carries over as is.

## Pointers
- `plan/287-web-black-hole-cannon-upgrades.md` Notes (round 2); `plan/mockups-ball/r/232-7-cannon-black-hole.html` and the `232-6-*.js` branch files it loads; `plan/mockups-ball/r/232-6-owner-edits.json`.
- `plan/232-web-mockup-quadrants.md` (the compass rounds); `plan/mockups-ball/r/230-nodes.json`.
- `src/hub/web.tscn`, `data/upgrades/`, `docs/art.md` "Upgrade screen".

## Feedback

## Notes
