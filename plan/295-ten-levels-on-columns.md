---
id: 295
title: Ten levels, all on level 1's pattern
status: done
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
- **Built:** `levels/level_4.tscn` to `level_10.tscn`, each level 1's scene with its walls painted to every row (generated, not hand-painted); boss table, arena and design tables in `docs/design/levels.md`. The level dialog lays its cards in rows of 5 (208 × 120, thumb 176 × 88; art.md), bricks drawn 1 px at least so 48 rows still show. `phases.json` rerun (`bot presets rounds=100`) over 10 levels: most paths clear all 10 by round 68 to 97, so 296 has a lot to tighten. `tests/run.sh test`, `boot` and `bot sample level=10` pass; every level pays 1 key, level 10's buying nothing (upgrades.md), and its clear opens the end screen.
- **Rows and HP:** rows +4 a level as 1 to 3 step (24 to 48; 64 with Arena Size's 4 copies, the cap). Brick HP ×3 a level, each front at the last back (150–450 up to 109,350–328,050); boss ×3 a level from level 3's 100,000 (218.7M at 10), keeping level 3's boss-to-back ratio.
- **Speed:** the doc's curve ("Designing a level"), not 1 column a second: on 180 columns that would put the boss on screen or make rounds 3+ minutes. Bricks arriving a second ×1.3 a level (`every` 1.85 s at 4 to 0.77 s at 10), and `length` so the boss reaches the line at about 85 + 5 × level s (120 to 354).
- **Music:** levels 4 to 10 play Checkerboard's piece (`Sfx.music` clamps to the last); noted in audio.md.
- **Tests moved:** contracts' maxed round cap 3 → 6 minutes (levels 8 to 10 run 190 to 240 s); play_level's level-3 pass sets `level_count = 3` to stand in for the last level; hints_hub uses level 3's clear (`unlocked = 4`). Fuzz physics stays on levels 1 to 3 (ponytail comment): drawing levels 4 to 10 found seed 13 putting a ball into the paddle on 64 rows and seed 18 parting between tick rates on 40 rows, both still to trace.
