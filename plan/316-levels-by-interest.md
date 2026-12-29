---
id: 316
title: The ten levels reordered by interest
status: running
kind: build
parent: 288
blocked_by: [315]
---

## Original ask
> By interest. Write a ticket to reorder based on this list.

The list (the planner's, least interesting first, asked for an order "by how interesting the levels are"):

> 1. Columns
> 2. March
> 3. Checkerboard
> 4. Scatter
> 5. Stairs
> 6. Blocks
> 7. Teeth
> 8. Invaders
> 9. Locks
> 10. Jostle

## Intent
Each level's place (`levels/level_<n>.tscn`) plays the pattern at its number in that list, in place of 300's order by upgrade factor.

## Done when
- Levels 1 to 10 play Columns, March, Checkerboard, Scatter, Stairs, Blocks, Teeth, Invaders, Locks and Jostle.
- The docs and CLAUDE.md give the new order (`docs/design/levels.md`'s tables and "Level n" headings, design.md, wherever 300's order is named), and the demo, the first 3 levels, is now Columns, March and Checkerboard.
- `tests/run.sh test`, `boot` and `bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The order above (the owner).
- A place keeps its rows, HP, boss, length, pace and keys; only the pattern moves (`Levels.read`).
- After 315, so Locks moves as the Airlock.

## Your call
- Whether any place's numbers need changing for its new pattern (a pattern's upgrade factor, 314's run: Columns 1.11 now at level 1, Invaders 0.71 at level 8), and whether to check with the bot. 288's tickets have followed the owner's middle path (no full bot runs); record what was left unmeasured.
- What follows each pattern from 300's order (music, hints, a pattern's own tuning for its place) and whether it moves with the pattern or stays with the level.

## Pointers
- `levels/level_*.tscn`, `src/content/levels.gd`; `plan/300-order-levels-by-factor.md` (how it set the order), `plan/314-columns-variants-factor.md` Notes (the latest factors).

## Feedback

## Notes
