---
id: 379
title: Blocks and Jostle swap places (level 6 and level 10)
status: done
kind: build
parent: 288
blocked_by: [378]
---

## Original ask
> Add a reorganization ticket to swap the Blocks (6) and Jostle (10) level positions. Mark as ready.

## Intent
Level 6 plays Jostle and level 10 plays Blocks. Each place keeps its own rows, HP, boss, length, pace and keys; each pattern takes its own tint, motif and music with it *(assumed: as 316's reorder did)*.

## Done when
- `levels/level_6.tscn` names Jostle and `levels/level_10.tscn` names Blocks, and the game plays them there.
- The docs that list the order say so: `docs/design/levels.md` (the order and its tables), `docs/design.md`, `CLAUDE.md`'s order line, and anything else that names either pattern by level number.
- Tests and shots that pick a level by number for its pattern still film the pattern they mean.
- `tests/run.sh test`, `boot` and `bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The new order: 1 Columns, 2 March, 3 Checkerboard, 4 Scatter, 5 Stairs, 6 Jostle, 7 Teeth, 8 Invaders, 9 Locks, 10 Blocks (the owner).
- A place keeps its numbers; a pattern moves to it with nothing to retune (CLAUDE.md, "Content").

## Your call
- Whatever the swap leaves stale (a hint, a shot or a note tied to a level number), fixed or noted.

## Pointers
- 316, the last reorder: `plan/316-levels-by-interest.md` and its commit, `git show 8d1d72b --stat`.
- `levels/level_6.tscn`, `levels/level_10.tscn`, `src/content/levels.gd` (`Levels.read`).
- 378 (backdrops by pattern) lands first; 380 (the picked music) comes after and reads the order this leaves.

## Feedback

## Notes
- Swapped the `pattern` of `levels/level_6.tscn` (now Jostle) and `levels/level_10.tscn` (now Blocks); each place kept its numbers, and tint and motif travel with the pattern scene. Docs updated: CLAUDE.md's order line, design.md, levels.md (the order, the look line, the 4-to-10 table's pattern and cycle rows, the factors by level, both patterns' headers), palette.md's tint rows, architecture.md; `tests/cases/levels.gd` PLACES and fx.gd's heavy-level case (now level 10).
- Shots and clips: none picks level 6 or 10 for its pattern; `play_backdrop_<n>` films whatever level n plays, so 6 and 10 now film Jostle and Blocks.

### For review
- levels.md's cycle row recomputed from each pattern's `by / pace` (Jostle 0.73 s at level 6, Blocks 0.77 s at level 10); the boss-in-view times and column rows were left, as they are the place's. Other option: re-measure them; the place's numbers set them.
- The upgrade factors by level (314's run 2) were swapped with their patterns rather than marked stale; Blocks' was already stale (306).
- Music is by level number (`Sfx.music(level, ...)`), so levels 6 and 10 keep playing the third piece; 380 picks music on this order. Arena's braces ceiling comment now says "at 48 rows" rather than "on level 10".
