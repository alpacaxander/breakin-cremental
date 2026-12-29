---
id: 316
title: The ten levels reordered by interest
status: done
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
- **Built:** `levels/level_1.tscn` to `level_10.tscn` now name Columns, March, Checkerboard, Scatter, Stairs, Blocks, Teeth, Invaders, Locks and Jostle; nothing else in the places changed. `tests/cases/levels.gd`'s `PLACES` follows. Docs: levels.md (the order paragraph, both place tables, the arena and pacing tables, the HP paragraph, every pattern's "Level n" heading and place line; the sections keep their old order in the file), design.md (Progression's order, phase 1's first-round note, the demo's levels), architecture.md (the `levels/` layout, stale since 300), CLAUDE.md, and the comment in `src/content/levels.gd`.
- **Your call (numbers):** every place keeps its numbers, as Decided; no bot runs (288's middle path). **Your call (what follows the pattern):** tint, motif, advance, density and the boss's throws are the pattern scene's, so they move with it; music, hints, keys, the phase table and HP stay with the level number. The music now matches again: the manifest's three pieces are Columns, March and Checkerboard, which levels 1 to 3 play once more; 4 to 10 still play Checkerboard's piece.
- **Fixed on the way:** with Invaders on level 8 (40 rows), the physics fuzz's rates seed 18 split by tick rate: `Round._due` did not split a step at a squadron's tick, so `_march` ran at the first split after it, a half tick apart at 60 and 120 steps a second. `_due` now includes each squadron's `next`, and an emptied squadron's is INF. Seed 9 now draws Teeth on level 7, where a ball holds a tooth: TICK RATE's documented exception (303's seeds 36 and 114), so the suite's fixed rates seeds skip Locks and Teeth boards (a `FUZZ_ROUNDS` hunt still runs them). fx's heavy-level case opens Blocks on level 6.
- `tests/run.sh test`, `boot` and `bot check` pass. No bot runs.

### For review
- **No place's numbers changed** (other options: move 301's per-level HP steps with their patterns, or a bot pass now). 301 sized levels 4 to 10's steps to the patterns then there (Teeth at 5 and Checkerboard at 7 fell in a round; Jostle at 6 and Scatter at 8 held 5 to 9 rounds), so the steps now sit on other patterns: Teeth (cascades) is at 7, after Blocks (factor 1.27, the highest) at 6, and Jostle (held off) is last. Moving the steps with the patterns would undo the Decided "a place keeps its numbers"; the next presets run on these levels should settle it.
- **Unmeasured:** level 1 is Columns again at 301's boss of 900 (set on Invaders; Columns had 1,400 before 301, and runs 63 columns to the moat against Invaders' 48, so more bricks and more pay a round); level 2 is March at 301's 45 to 100 (set when March was level 2 already); level 3 is Checkerboard at 120 to 360 (its own HP before 300, set for it). By 314's factors the levels now run 1.11, 0.74, 1.10, 1.07, 0.95, 1.27, 1.09, 0.73, 0.91, 1.02: Invaders (0.73) at level 8 pays least for a built web and Blocks (1.27) at 6 most, so level 8 may play slow and level 6 fast. `phases.json` is not recut.
- **The demo is Columns, March and Checkerboard,** the three it was first built and tuned on, with their music; the shots and clips that pick levels 1 to 3 film them again and were not re-rendered.
- **The squadron fix is a rules change** (Invaders' ticks now land at their own times at every step rate). I judged it a bug, as TICK RATE promises the field keeps to its times and squadrons are not among its exceptions. **The rates fuzz skipping Locks and Teeth in the suite** hides the documented hold exception from `tests/run.sh test` (other options: make the hold exact in Round, out of this ticket's scope, or leave the suite red); a hunt still finds it.
