---
id: 304
title: The new levels against their last design mockups
status: running
kind: explore
parent: 288
blocked_by: []
---

## Original ask
> Start up a report on the differences between the new levels and the last design mockup. Identify the key differences and present them concisely.

## Intent
A short report on how each of the ten levels, as the game now builds them, differs from the last design mockup made for its pattern. Only the key differences, presented concisely.

## Done when
- For each of the ten patterns, the report names the mockup it compares against and its key differences from the built level (layout, movement, density, sizes, boss throws, whatever differs that matters), or says it matches.
- The differences are short enough to read at a glance: a line or two each, the biggest first.
- The report is a page in the ball build gallery, linked under `## Notes`.

## Decided
- "The new levels" are the levels as committed, in 300's order. 301 is running and may still change HP, pace and density in `levels/`: compare against the last commit, not the working tree, and run any Godot export from a separate worktree (`git worktree add`) so 301's files and `tests/out/` are left alone. Remove the worktree when done.
- Only the key differences, concisely (the owner's words).

## Your call
- *(assumed)* "The last design mockup" read as each pattern's last mockup round (the picks of 203 to 208 and 223, with 209 for big arenas and 210 for density). Columns, March and Checkerboard predate those rounds: compare them with whatever their last mockup was, or with `docs/design/levels.md` if they have none, and say which.
- Whether a side-by-side picture helps for a difference, or a line of text is enough.
- What counts as key: lean toward what the owner would see playing, not internals.

## Pointers
- Built levels: `levels/*.tscn` (the ten pattern scenes and `level_1` to `level_10`), `src/sim/board.gd`, `src/sim/level_move.gd`, `docs/design/levels.md`; `tests/dump_levels.gd` exports what the game builds (221).
- Last mockups, in `plan/mockups-ball/r/`: `203-3-wide-bands-opening.html` (Stairs), `204-4-halftone-sizes.html` (Scatter), `205-4-slabs-sizes.html` (Locks), `206-4-relay-grow.html` (Teeth), `207-4-shove-sizes.html` (Big blocks), `208-2-squadrons-sizes.html` (Invaders), `223-1-jostle.html` (Jostle), `209-2-big-arenas-true-height.html`, `210-1-density-range.html`, `221-1-level-explorer.html` (the game as it was before 288).
- The gallery: `plan/mockups-ball/index.html` (its `M` list) and artifact c17cd350-d2bc-4689-8b25-a43735ea50ad. Each pattern's ticket Notes (`plan/203-*` to `plan/224-*`) say what was built where it differs.

## Feedback

## Notes
