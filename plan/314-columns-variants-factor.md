---
id: 314
title: Columns variants that break contact, their upgrade factor
status: done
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

> Mark 314 as done.

## Notes
- **Result:** cutting how many bricks touch barely moves Columns' factor. Columns scores 1.11±0.03 in run 1 and 1.11 again on seeds 1001 to 1060 (run 2). A Segments 1.09±0.02 and 1.04, B Offset segments 1.07±0.04 and 1.09, D Short segments 1.07±0.03 and 1.07. That is 0.02 to 0.07 off, about what 307's gaps take off (1.07 and 1.06) and inside the two runs' spread. 307's Gaps + thin is still the lowest version (0.98 and 1.04). Unbreakable bricks raise the factor: C Blocked scores 1.40 and 1.42, and C2 (the same with no combo) 1.12 and 1.21. Run 1 was one `bot factor seeds=60 workers=14` run of all ten patterns and every version on ae4a47d (43 min); C2 was added after C came back high and ran alone with the same code. Run 2 was all seventeen sweeps on `base=1000` (44 min). The other patterns, run 1 then run 2: Blocks 1.29 and 1.27, Teeth 1.13±0.16 and 1.09, Checkerboard 1.09 and 1.10, Scatter 1.07 and 1.07, Jostle 0.98 and 1.02, Stairs 0.96 and 0.95, Locks 0.91 and 0.91, March 0.74 and 0.74, Invaders 0.69 and 0.73. Run 1 repeats 307 round 2's Columns, Gaps and Gaps + thin to the hundredth, so the runs reproduce exactly. Only Blocks has moved since (1.20 then).
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui, `r/314-1-columns-variants.html` (gallery version `1798519743-b182`). It shows the eight boards as laid at 40 rows and 33%, each with its factor, both runs and its fill, then the ranking of all eighteen, each version's score against spend over Columns', and a table.
- **How it was run (not committed):** `levels/columns_segments.tscn`, `columns_offset.tscn`, `columns_short.tscn`, `columns_blocked.tscn` and `columns_free.tscn` are Columns copied, plus 307's two scenes and its `tests/balance.gd` lines. For the post-laid versions, `_board` lays the board as a round would, then changes it and clears `density`, so the round lays it no further. In `src/sim/round.gd`, `_fill` leaves a brick of 1e6 HP or more as painted, `_cross` takes no paddle length for one, and `hit_brick` grows no combo for one of 1e9 or more (C2). It is all left uncommitted in the worktree.

### For review
- **Segment length (A):** 8 squares, 2 painted bricks, with 1-square gaps and columns every 8 instead of 9. This is the only length whose geometry lands near 33% (33.8%). D tries the shortest, 1 painted brick, columns every 7, 34.3%. It scores the same as A, so segment length doesn't matter here.
- **Offset (B):** every other column is moved 4 squares down after A is laid. That is half a segment rounded, since a 9-square period has no half. The bricks that would pass the floor are dropped, which gives 32.8%. The pattern repeats every 16 columns so the two kinds of column alternate.
- **Blocked (C):** every fifth painted brick row down each column is unbreakable (rows 5, 10 and 15 of 20, 3 a column), so the fill stays 33.3% (28.3% breakable). They keep their painted shape, so they never fold into explosive, splitter, booster or Vault bodies. They take no paddle length at the loss line: without that, 9 bricks a column at 12 units each would leave no paddle, and the run would measure that rather than chains. Their hits still grow the combo, as every hit does. Late builds farm it: the median best combo is 2,000 to 3,100 against Columns' 650 to 1,000, and pay is 2 to 3 times Columns'.
- **Added C2,** C with no combo from the unbreakable bricks (as a Vault core's hits give none), to see whether the blocking itself helps. It doesn't. The combo goes back to Columns' level, but weak builds break far fewer bricks (724 against 1,215 at the fourth set), while strong ones break nearly as many. So the curve starts lower and climbs as steeply: 1.12 and 1.21.
- **No top and bottom gaps on the new versions,** so each change is measured alone against today's Columns; 307 measured the gaps' own effect.

### Questions
- On these numbers, contact between bricks isn't what makes Columns upgrade-sensitive. Thin columns (with gaps) are the only change worth about 0.1. Should Gaps + thin become Columns, or should the next try be other thin shapes (2 wide, or thin without the gaps)?
- Unbreakable bricks raise the factor either way. Drop them as a way to lower it?
