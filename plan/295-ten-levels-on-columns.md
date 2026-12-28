---
id: 295
title: Ten levels, all on level 1's pattern
status: running
kind: build
parent: 288
blocked_by: [289, 290, 291, 292, 293, 294]
---

## Original ask
> Build out the game to just use level 1 pattern 10 times.

> Scale hp and arena size as we normally do with new levels.

## Intent
Make the game 10 levels long, every one built on level 1's pattern (Columns), so the upgrades can be balanced before the levels differ. Levels 4 to 10 grow in HP and arena size from level to level the way levels 1 to 3 do today.

## Done when
- The level list has 10 levels; 4 to 10 use Columns' pattern, each with its own rows and HP grown as levels 1 to 3 grow, and a boss with its numbers in `docs/design/levels.md`'s table.
- Each level's first clear pays a key through level 9; level 10's boss ends the game.
- The phase table (`src/debug/phases.gd`) and the bot cover all 10 levels: `tests/run.sh bot sample level=10` runs.
- Every screen that lists or picks levels (the level dialog, the Summary, the music) works for 10; `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- Every level uses level 1's pattern for now; HP and arena size grow per level as they do with new levels today.
- 64 rows at most, Arena Size included (209).

## Your call
- How the growth in rows and HP carries on past level 3 (follow the step levels 1 to 3 take, or the curve in `docs/design/levels.md` if one is written).
- Music for levels 4 to 10: reuse the three pieces until new ones are made; say which in Notes.
- Speed for each level (the generator's speed at its rows).

## Pointers
- `levels/level_1.tscn` to `level_3.tscn`, `src/sim/board.gd` (`Levels.read`, `grow`, `pace`), `docs/design/levels.md` ("Arena size", "The boss" and its table), `docs/design/bricks.md` ("Brick HP").
- `src/debug/phases.gd`, `tests/balance.gd`, `docs/design.md` "Progression".

## Feedback

## Notes
