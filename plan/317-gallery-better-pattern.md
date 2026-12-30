---
id: 317
title: A better gallery, to search and compare mockups
status: done
kind: explore
blocked_by: []
---

## Original ask
> Create a better artifact pattern. This comparison artifact was meant to make it easy to search and find different mockups, iterations, and versions to compare.

## Intent
The ball build gallery (artifact c17cd350-d2bc-4689-8b25-a43735ea50ad) is reworked so it is easy to search, to find any mockup, its rounds and its versions, and to compare them.

## Done when
- A version of the gallery the owner can try: search, find a mockup by ticket, title or subject, see a ticket's rounds and versions together, and put two or more side by side to compare.
- Every page in the gallery today is still reachable, and the deep links (`#m<ticket>-<round>`) still work.
- The way agents and the planner add an entry and keep STATUS stays as simple as the `M` line, or simpler.
- The link is under `## Notes`.

## Decided
- Keep every entry and page (the planner's rule: read the live version and keep every line already in it).
- UI text minimal (the owner).

## Your call
- The layout, the search and the compare view, and how entries are grouped (ticket, subject, level, proc).
- Whether to update the gallery itself or show the new pattern as a version beside it first.
- Whether the older gallery, `plan/mockups/index.html`, joins it.

## Pointers
- `plan/mockups-ball/index.html` (the `M` list, `g`/`gr` groups and the `STATUS` map), `plan/mockups-ball/r/` (146 pages), `plan/mockups/index.html`.

## Feedback

> 317 - Gallary looks good, mark as done

## Notes
Gallery updated in place (version 1798573899-7fd3; the previous one, 1798573598-33b9, is in the artifact's history and git): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui

- **Find:** a search box (`/` focuses it, Esc clears) matching ticket number, title, round label and note, every word must match; a row of subject chips (the eight named patterns, Levels, Procs, Black hole, Cannon, Frag, Bricks, Web, Bot, Look), matched on the title and `g`, that combine with the search. Matches open their groups and show only the matching rounds.
- **Rounds together:** the list is one row a ticket (or `g` group) under the same status sections, its round count beside it; click to unfold its rounds, each with two lines of its note. The open mockup has a tab per round of its group above it, oldest first, so stepping through rounds is one click; its title opens the full note.
- **Compare:** `+` on a round in the list opens it beside the others; `+` in a pane opens the round before it on its left (the next one if it is the first). Up to 4 panes, each with its own round tabs and `×`; clicking a list round replaces the focused pane (cyan top). Panes not touched keep running.
- **Links:** `#m<ticket>-<round>` works as before; several panes are `#m279-3-m279-4` (commas don't pass through the artifact's URL).
- **Adding an entry:** unchanged. The `M` line and `STATUS` are as they were, every line kept; a new subject chip is one entry in `SUBJECTS`, optional. Committed as `317: gallery page` so the next agent adding a line builds on it rather than republishing the old page over it; revert that commit to go back.
- **Left out:** the older gallery (`plan/mockups/index.html`, 16 rounds of 047 to 060 from before the ball build) stays its own artifact: joining means copying its pages into this one. `r/219-1-upgrade-factor.html` and `r/311-2-airlock-sizes.html` are in the folder with no `M` line (311-2 is likely 315's, in progress).

Questions: does the list's one-row-a-ticket and the round tabs read well, or do you want the notes shown in the list again? Should the older gallery join?
