---
id: 314
title: Columns variants that break contact, their upgrade factor
status: running
kind: explore
parent: 288
blocked_by: []
---

## Original ask
> Queue up a few versions of columns like you describe to test the upgrade factor.

What the planner described, asked "If you had to guess a way to get the upgrade factor down for this pattern with minimal effect on density, how would you do it?":

> Break each column into short segments with one-square gaps between them, and keep the fill by adding slightly more of them. That cuts the number of bricks touching each other without cutting how many bricks there are.
>
> Other ways to try: thin columns (307 round 2); offset columns, with every other column shifted half a segment, so the segments don't line up across the gaps between columns; some unbreakable bricks inside the columns, to block chains.

## Intent
Measure, as 299 and 307 do, the upgrade factor of a few Columns versions that cut how many bricks touch while keeping the density, to see which lowers the factor most.

## Done when
- One run measures, side by side with their noise: today's Columns, 307's two variants (gaps; gaps and thin), and at least these: A Segments (each column cut into short segments with one-square gaps, the fill kept), B Offset segments (A with every other column shifted half a segment), C Blocked (today's columns with some unbreakable bricks inside to stop chains). The other nine patterns are in the same run, so the table compares.
- Each version's measured fill sits beside its factor, so "minimal effect on density" can be checked.
- A gallery page shows the numbers and a picture of each version; the link is under `## Notes`.

## Decided
- Keep the density as close to today's Columns as the version allows (the owner: "minimal effect on density").
- 299's `bot factor` method and settings (40 rows, 33% density, 60 s, level 2's HP, 60 seeds), in an isolated worktree, as 307. Nothing is committed to main but this ticket and its gallery page.
- Starts once 307's round 2 has reported, so the two bot runs don't share the CPU.

## Your call
- Segment length, how C's unbreakable bricks are placed and how many, and whether one or two more versions are worth adding.
- Whether the variants also carry 307's top and bottom gaps.

## Pointers
- `plan/307-columns-gaps-factor.md` (its method, Notes and both rounds), `plan/mockups-ball/r/307-1-columns-gaps.html`.
- `tests/balance.gd` (`bot factor`), `plan/299-upgrade-factor-new-web.md` Notes; `levels/columns.tscn`, `src/sim/board.gd`.
- The gallery: `plan/mockups-ball/index.html` (its `M` list) and artifact c17cd350-d2bc-4689-8b25-a43735ea50ad.

## Feedback

## Notes
