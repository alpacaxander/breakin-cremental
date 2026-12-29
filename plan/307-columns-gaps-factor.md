---
id: 307
title: The upgrade factor of Columns with gaps at the top and bottom
status: running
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

## Notes
