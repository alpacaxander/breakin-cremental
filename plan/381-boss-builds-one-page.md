---
id: 381
title: Boss builds the level, every level and round on one page
status: done
kind: explore
parent: 367
blocked_by: [368, 369, 370, 371, 372, 373, 374, 375, 376, 377]
---

## Original ask
> Add better handling of different versions of the level movement mockups.

(Asked what that should be, the owner chose "One combined page": a single boss-builds page with all ten levels, a level tab plus a round switch (round 1, 2, 3…, Today), so they can flip versions of one level or compare levels without leaving the page.)

## Intent
One page holds every level's boss-builds mockup and every round of it, so the owner can switch level and round in place.

## Done when
- One page in the ball build gallery shows the ten levels (in the game's order since 379: Columns, March, Checkerboard, Scatter, Stairs, Jostle, Teeth, Invaders, Locks, Blocks) by tab, each with a switch for its rounds (1, 2, 3, as they exist) and Today, each round playing as its own page does, with its switches.
- The gallery points at it as the place for these mockups.

## Decided
- One combined page with a level tab and a round switch (the owner).

## Your call
- How the rounds' pages are brought onto one (framed, merged, or rebuilt on one engine), how the owner adds a round later, and what the gallery does with the separate pages.

## Pointers
- The pages: `plan/mockups-ball/r/36[89]-*-boss-builds.html`, `r/37[0-7]-*-boss-builds.html`; the tickets `plan/368-*.md` to `plan/377-*.md`; the group, `plan/367-boss-builds-the-level.md`.
- The gallery: `plan/mockups-ball/index.html` (`M`, `STATUS`); 317's rework of it, `plan/317-*.md`.

## Feedback

> 5. The seperate pages should leave the galary. Otherwise it looks good.

(Closed. The planner took the 30 separate round lines out of the gallery's list; the pages stay, reached from 381-1 and 381-2.)

## Notes
- Started on 2026-12-30 with 368 to 377 at needs-input after round 3, not done: the owner asked for this "after the new 'boss builds the level' changes go in", which round 3 was.
- Before anything else the local `plan/mockups-ball/index.html` was made to match the live gallery (version 1798662289-0d0e): the six missing round 3 lines (369, 370, 371, 374, 375, 376) added and the lines put in the live order; its sha256 then matched the live file's, and all 30 boss-builds pages match their live copies.
- The page: `plan/mockups-ball/r/381-1-boss-builds.html`, in the gallery only: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m381-1 (the gallery now opens on it). A bar of ten level tabs in 379's order (1 Columns to 10 Blocks) and a round switch (1, 2, 3, Today) over the round's page, which fills the rest of the screen. Checked in headless Chrome: every level's rounds load and every Today turns its switch on.
- Your call, framed: each round is its own page in a frame, untouched, so it plays as it does alone with its switches, and nothing is rebuilt that could drift from what the owner answered on. Today is the level's last round with its own Today switch turned on: the page is fetched, its Today button clicked once its script has run (if the fetch is refused it loads as is). The level and round picked are remembered in the browser; a round number missing on another level falls back to that level's last.
- Your call, a new round: add its page as `r/<ticket>-<n>-<pattern>-boss-builds.html` and raise that level's `rounds` in the page's `LEVELS` (one number). The level order is that list too.
- Your call, the gallery: 381's line is in the "Boss builds the level" group as "All levels", the group's newest, so it is listed first and opens by default; the 30 round lines stay (the M list's rule: never remove a line), so a single round can still be opened beside another in the gallery's panes. While 381 is the group's highest ticket the group follows 381's STATUS.
- Questions: (1) Today follows each page: beside the boss builds on Columns, Checkerboard, Scatter, Stairs, Teeth, Invaders and Blocks, alone on March, Jostle and Locks. Fine, or should Today be the level alone everywhere (that means rebuilding, or a Today-only switch in seven pages)? (2) Should the 30 separate round lines leave the gallery's list now that this page holds them?
