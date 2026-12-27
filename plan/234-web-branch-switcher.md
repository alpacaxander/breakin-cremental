---
id: 234
title: Round 6 of the compass web, with a switcher for each branch's layout
status: done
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
Round 6: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-branches.html`, gallery version `1798349436-8dcf`). Round 5 with a select a branch (Damage, Health, Arena) in the header, each with only "Round 5" for now. Checked in headless Chrome with throwaway variation files: all 12 mixes of 2 × 2 × 3 draw 95 tiles, step the 30 phase starts and zoom with no error; round 5's mix warns of nothing; an edit, a switch away and back, an export (it names the three variations) and loading an export of another mix all work.

What I chose:
- **The files:** 235 writes `r/232-6-damage.js`, 236 `r/232-6-health.js`, 237 `r/232-6-arena.js`, beside the page; the page loads all three by `<script src>` and a missing one leaves "Round 5" alone. Each file is one statement: `(window.V232 ??= []).push({branch: 'Damage', name: 'Fan', about: 'one line, the option's tooltip', pos, parent, spine, lines, offer, owned}, ...)` with one object a variation, every field but branch and name optional. Publish it to the gallery with publish_files, listing only that file (patch mode keeps the rest); a conflict means another agent published first: get the version and retry.
- **What a variation may change**, for its own branch's nodes only (never the root `damage`, never another branch's; ids, names, copies and branch stay round 5's): `pos` `{id: [x, y]}` in slots, the root at [0, 0], x right, y down (unlisted nodes keep round 5's slot, the page's `P` inside its script block); `parent` `{id: parentId}`, a node of its own branch or the root; `spine` `[ids]`, the nodes whose line in from the parent is drawn thick (given, it replaces round 5's for the branch); `lines` `{id: [[x, y], ...]}`, the route of a node's line in (else round 5's where the node, its parent and the parent's slot are unchanged, else a square elbow); `offer` `{id: {level, phase}}`; `owned` `{id: [30 counts]}`, its copies owned at each phase start (index (level - 1) × 3 + phase - 1).
- **What it must keep, so every mix works:** its branch in its wedge, as round 5 is: a node v slots off its arm's axis at least |v| + 1 slots out along it, a line's corners at least |v| + 0.5 out (within one slot of the root, keep round 5's lines); no two nodes on one slot. If it moves an offer, it gives `owned` for the nodes whose counts change, worked out by 230's rule as 232 round 5 did, holding its branch's total at each phase start to round 5's, so every mix spends the same copies a round; a node with no `owned` keeps round 5's counts, held back until its offer and capped at its copies, as an edit is. The page says in the console (`232-6:` warnings) where a variation breaks any of these.
- **On offer** is now worked out live (offer reached, parent owned), which matches round 5's plan exactly on every phase start, so a moved parent or offer shows right. Edits are kept per mix in this browser (as their export, so a variation file's later changes still show); round 5's saved edits don't carry over.
