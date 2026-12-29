---
id: 307
title: The upgrade factor of Columns with gaps at the top and bottom
status: done
kind: explore
parent: 288
blocked_by: []
---

## Original ask
> Queue up a ticket to run in paralell in an isolated worktree to see what the upgrade factor of a modified columns level would be if there were gaps on the top and bottom of 2 grid squares or 5 percent each (whichever is greater).

## Intent
Measure the upgrade factor, as 299 measures it, of a Columns variant with an empty gap along the top wall and along the bottom wall, each the greater of 2 grid squares and 5% of the field's height, and set it beside Columns as it is now.

## Done when
- The variant's factor and its noise sit beside today's Columns (and 299's table of all ten), measured the same way in the same run.
- A short page in the ball build gallery shows the numbers and a picture of the variant; the link is under `## Notes`.

## Decided
- Run in parallel, in an isolated worktree (the owner). Nothing is committed to main but this ticket.
- Gap each side: max(2 grid squares, 5% of the rows) (the owner).
- 299's `bot factor` method and settings (40 rows, 33% density, 60 s, level 2's HP, 60 seeds), so the numbers compare with 299's table.

## Your call
- How 5% rounds to whole squares, and whether the gap takes bricks out of the pattern or squeezes it.
- Whether a second size (for example 24 or 64 rows, where 2 squares and 5% differ) is worth measuring too.

## Pointers
- `tests/balance.gd` (`bot factor`, 299's mode), `plan/299-upgrade-factor-new-web.md` Notes, `plan/mockups-ball/r/299-1-upgrade-factor.html`.
- `levels/columns.tscn`, `src/sim/board.gd`.
- The gallery: `plan/mockups-ball/index.html` (its `M` list) and artifact c17cd350-d2bc-4689-8b25-a43735ea50ad.

## Feedback

> Do this again with Gap + Thin (1 width columns) version of columns.

(Round 2: the same measurement for Columns with round 1's top and bottom gaps and its columns 1 wide, beside today's Columns and round 1's gaps-only variant in the same run. How the thin columns meet the run's density, more of them or the same count thinner, is the implementer's call, recorded.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
- **Result:** Columns with the gaps scores 1.04±0.02 against today's Columns at 1.08±0.02 (r2 0.83 and 0.84), in one `bot factor seeds=60 workers=16` run of all ten patterns plus the variant on ea7bde8 (29 min). A second run on seeds 1001 to 1060 gave 1.10 for Columns and 0.98 for the variant. So the gaps lower the factor a little, by 0.04 to 0.12, putting Columns in the 0.98 to 1.04 cluster (Checkerboard 1.02, Jostle and Teeth 0.99) rather than second. The same run's other factors: Blocks 1.16, Scatter 1.07, Checkerboard 1.02, Jostle 0.99, Teeth 0.99, Locks 0.92, Stairs 0.89, March 0.80, Invaders 0.74. All are 0.01 to 0.08 below 299's, in about the same order: today's main has changed since 299.
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui, `r/307-1-columns-gaps.html` (gallery version `1798511175-0e01`). It shows both boards as drawn at 40 rows, the factors with 299's beside them, and Columns' and the variant's scores against spend.
- **How it was run (not committed):** `levels/columns_gaps.tscn`, a copy of Columns, plus a few lines in `tests/balance.gd` `_board` that take out every brick with a square inside the gap after the board is built at the asked rows. That way `bot factor` picks the variant up as an eleventh pattern. The code is left uncommitted in the worktree, as the ticket asks.

### For review
- **The gap rounds up to whole squares:** max(2, ceil(5% of the height in squares)). At 40 rows the height is 80 squares, so 5% is exactly 4 squares, one painted brick, and the two readings of "2 grid squares" (squares or grid rows) give the same 4. No brick is cut.
- **The gap takes bricks out, not squeezes them in.** Columns are the same all the way down, so for this pattern the two are the same thing, apart from the brick count. Density falls from 33.3% to 30%, and the columns stay 3 wide every 9 columns. Repacking to 33% instead isn't possible: the nearest layouts are 33.3% and 37.5%.
- **No second size measured.** 299's table is at 40 rows only, so a second size would compare with nothing. At 24 or 64 rows the gap (2 or 7 squares) cuts through painted bricks, which would need bricks trimmed rather than taken out. Worth a run only if the gaps go into the game at a level's own rows.

### Questions
- Do the gaps go in? On these numbers they make Columns slightly less upgrade-sensitive. If yes, should it be a Columns option at every level's rows (the trimmed-brick case above) or a new pattern?

### Round 2: gaps + thin columns
- **Result:** Columns with the gaps and 1-wide columns scores 0.98±0.02, against 1.11±0.03 for today's Columns and 1.07±0.02 for gaps only (r2 0.84, 0.85, 0.82). That was one `bot factor seeds=60 workers=16` run of all ten patterns plus both variants on edaa048 (32 min). Seeds 1001 to 1060 gave 1.04, 1.11 and 1.06. So thin columns take 0.07 to 0.13 off Columns' factor, about twice what the gaps take alone. That puts it with Jostle (0.98) and Stairs (0.96), below Scatter and Checkerboard. The same run's other factors are Blocks 1.20, Teeth 1.13±0.16 (noisy this run), Checkerboard 1.09, Scatter 1.07, Jostle 0.98, Stairs 0.96, Locks 0.91, March 0.74 and Invaders 0.69. Most are within 0.07 of round 1's run; Teeth is the exception. 305 (bricks slide steadily) landed between the two runs.
- **Page:** https://claude.ai/artifact/Qw37gU3pFLuba8y9svqtMB, `r/307-2-columns-gaps-thin.html` (gallery version `1798513854-3af1`). It shows the three boards as laid at 40 rows and 33%, the factors with round 1's run beside them, and the three scores against spend.
- **How it was run (not committed):** `levels/columns_gaps.tscn` is Columns copied. `levels/columns_thin.tscn` keeps only the middle column of each of Columns' 3-wide columns, with fills[0] 8.33 and a layout of 1 wide every 3 added. In `tests/balance.gd` `_board`, a few lines take out the gap's bricks for any `columns_*` pattern, as in round 1, and dump the laid boards for the page.

### For review (round 2)
- **The thin columns keep the density.** They come three times as often (1 wide every 3 columns, with 2-column channels between) rather than being the same 3 columns thinner. The board fills 30%, as gaps-only does, so the drop comes from the shape and not from fewer bricks. The same count thinner would fill about 10%, far off the run's 33%, and its factor would not compare with the table.

### Questions
- Does Gaps + thin replace Columns, or should it be a new pattern? At 0.98 it would move from the top of the order to the middle.
