---
id: 234
title: Round 6 of the compass web, with a switcher for each branch's layout
status: ready
kind: build
parent: 229
---

## Original ask
> Give me 3 variations of each of the other 3 directions. Allow me to swap between these options in the mockup

(Said of round 5 of 232, the compass web: Damage east, Procs south, Health west, Arena north. "The other 3" are Damage, Health and Arena, Procs having just been reworked as a line in round 5.)

## Intent
Make round 6 of the compass web: round 5 with a control for each of Damage, Health and Arena that swaps between that branch's layout variations. 235, 236 and 237 then each add three variations of one branch. This ticket builds the swapping and round 5's layout as each branch's first option, and says in its Notes how a variation is added.

## Done when
- `plan/mockups-ball/r/232-6-*.html` is round 5 (`232-5-procs-line.html` and `232-5-nodes.json`) with a switcher for Damage, Health and Arena, each listing "Round 5" plus whatever variations have been added, and any mix of the three choices draws a working web (stepping through the 30 phase starts, zoom, editing, export).
- Each branch's variations live in a file of their own, so 235, 236 and 237 can each write theirs at the same time without touching the page or each other's file; a branch with no file yet shows only "Round 5".
- `## Notes` says, for 235 to 237, the file each writes, what a variation may change (node positions, parents, which nodes run on the spine, offers) and what it must keep so every mix still works.
- An export names the variation chosen for each branch.
- Round 6 is in the gallery (its page and its `M` line in `plan/mockups-ball/index.html`; re-read the index and the live version just before publishing, so no other round's line or file is lost), with only "Round 5" in each switcher until 235 to 237 add theirs. No game code or doc changes.

## Decided
- 3 variations of each of Damage, Health and Arena, swappable in the mockup (Original ask).
- Procs stays round 5's line. Round 5's open questions (the line's sides, level 9 with no fun upgrade) are unanswered: keep its choices.
- Each branch's variations in a file of its own (so three agents can work at once).

## Your call
- The variation file's format and how the page loads it; how the switcher looks.
- What a variation may change, as long as any mix of the three branches still works: for example whether a variation may move a node's offer level or phase, and if so how the copies owned are worked out again (round 5 redid them by 230's arithmetic; see 232's Notes).

## Pointers
- `plan/232-web-mockup-quadrants.md`: Feedback and Notes of rounds 1 to 5.
- `plan/mockups-ball/r/232-5-procs-line.html`, `232-5-nodes.json`: round 5.
- `plan/mockups-ball/r/230-nodes.md`: how copies owned are worked out.

## Feedback
- Approved: asked for directly.

## Notes
