---
id: 150
title: Groups 3 wide on levels 1 and 2; level 3 whole at every arena size
status: draft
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
