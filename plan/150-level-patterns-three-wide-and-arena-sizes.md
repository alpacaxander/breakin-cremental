---
id: 150
title: Groups 3 wide on levels 1 and 2; level 3 whole at every arena size
status: done
kind: build
parent: 133
---

## Original ask
> Level 3 does not handle different sized arenas well. A row of bricks is broken on different sizes.
> Make level 1 and level 2 groups of bricks 3 wide instead of 2.

## Intent
Two changes to the level patterns. First, level 3's pattern breaks at arena sizes other than its base: a row of bricks comes out broken. Find out why, and make it come out whole at every size Arena Size can give. Second, the groups of bricks on levels 1 and 2 become 3 wide instead of 2.

## Done when
- Notes say what broke level 3's row at other arena sizes.
- Level 3's pattern is whole at its base size and at each Arena Size copy, and a test or shot shows it.
- Levels 1 and 2 paint their groups 3 bricks wide.
- `docs/design/levels.md` describes the new patterns.
- `tests/run.sh test` and `boot` pass, and the shots of the three levels show the new patterns.

## Decided
- The level-design guidelines in `docs/design/levels.md` ("Designing a level", from 145) still hold.

## Your call
- How the 3-wide groups keep levels 1 and 2 near those guidelines, and whether the bot is rerun for it.

## Pointers
- `levels/level_1.tscn`, `levels/level_2.tscn`, `levels/level_3.tscn`, `levels/level.gd`, `src/content/level_data.gd`, `src/sim/board.gd`.
- `data/upgrades/arena_size.tres`, `docs/design/levels.md` (grid rules, per-level arena size, the three layouts).
- 145's Notes in `plan/145-pacing-balance-in-depth.md` (how level 3 was repainted).

## Feedback

## Notes
- What broke level 3: `Board.grow` tiled the painted bricks down by the grid's whole height (10 brick rows), but the checkerboard repeats every 4, so each Arena Size copy put the top's left squares under the bottom's left squares: a 4-row band where the pattern needs an alternation. Now `grow` tiles by the pattern's own period (`Board._period`, the fewest brick rows that map every brick onto a like one; the full height if none, as before). `tests/cases/levels.gd` checks every level at 1 to 3 copies (it fails on the old tiling), and new shots `play_arena_3_1` to `_3` show level 3 whole.
- Level 1: walls 3 wide, 9 apart (`repeat` 12, lanes `size` 12), painted at 29, 41, 53 so the last copy still ends at 91 against the moat with `length` 96 unchanged. Level 2: groups of 3 with 3 empty (`repeat` 6), rows 0/4 from 22, rows 2/6 from 25, again flush at 93. Both keep 25% fill, 1.5 and 2 bricks a column and the same advance and boss timing, so "Designing a level" holds; bricks on the field go 96 to 108 and 140 to 144. Bot paths not rerun (only `bot check` and a 40-seed maxed level 1 sample, which clears 98%); the 3-deep walls are tougher to break through, which 145's follow-up can measure.
- Also widened levels 1 and 2's backdrop motifs to match (art.md calls them the bricks' pattern), and levels.md's drawings, table and throws line. Level 2 is still titled "Pairs" though its groups are 3: the owner may want a new name.
