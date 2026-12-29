---
id: 379
title: Blocks and Jostle swap places (level 6 and level 10)
status: running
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
