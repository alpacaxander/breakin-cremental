---
id: 177
title: Brick Density, a 2-rank upgrade that packs each level's pattern tighter
status: done
kind: build
parent: 133
cleanup: simplify
---

## Original ask
> I want to add an upgrade for brick density with 2 ranks. This rank is meant for late level 2 & level 3 to increase per play payout by enabling higher combos and bigger effects from procs. For this to work conceptually we need a way for levels to interperate what density means for putting more bricks in the level. Level 1 would put columns closer together, level 2 would reduce the gaps between rows, level 3 would reduce the gap between groups of squares.

> Can we make level 2 keep the gaps between rows even at max ranks?

> On this level there are alternating rows of A & B where:
> - A is a row of alterating between 3x4 square of bricks and 3x4 empty space.
> - B is an empty row of size 4.
>
> What I am asking for is that ranks in this upgrade can reduce the size of B rows but never make the size less than 2. It can also reduce the size of the empty 3x4 squares on A rows.

> Yes, this looks good. [...] I think rank 1 should be paced (and placed on the upgrade tree) for phase 3 of level 2.

## Intent
A new upgrade, Brick Density, with 2 ranks, that puts more bricks into each level so a round pays more, through longer combos and procs that hit more. It is meant for late level 2 and level 3. Each level decides what density means for its own pattern:

- **Level 1, Columns:** the 3-wide walls move closer together. The empty gap between them goes from 9 columns to 6 at rank 1 and 3 at rank 2 *(assumed: as drawn in planning, not objected to)*.
- **Level 2, March:** the pattern alternates two kinds of row. A rows are 3 × 4-square blocks of bricks with 3 × 4 empty spaces between them. B rows are empty and 4 squares tall. Each rank makes the B rows 1 square shorter (4 → 3 → 2, never below 2) and the empty spaces on A rows 1 column narrower (3 → 2 → 1). The blocks keep their size, and every other A row stays shifted by half its period. In the 32-square-tall field that fits 4, 5 and 5 A rows; rank 2 has 4 squares to spare.
- **Level 3, Checkerboard:** the gap between pairs of columns of squares goes from 16 columns to 8 at rank 1 and 0 at rank 2, where it becomes one continuous checkerboard *(assumed: as drawn in planning, not objected to)*.

The fill goes from 25% to about 35% to about 50% on every level (47% on level 2). Rank 1 is priced and placed on the web for phase 3 of level 2.

## Done when
- The upgrade exists with 2 ranks, and with each rank owned each level builds its field as above. Shots of each level at ranks 0, 1 and 2 show it.
- A level's own scene or data says what density does to it, so a new level states its own.
- The field still works at each rank: the advance's waves, the boss's throws (the pattern carried on), the moat and Arena Size give no overlaps and no stuck bodies, and a rules test pins each level's brick count at each rank.
- Rank 1 sits on the web where a level 2 phase 3 player reaches it, priced for that phase.
- `docs/design/levels.md` (each layout), `docs/design/upgrades.md` (the list), `docs/design.md` and CLAUDE.md's upgrade count give the change.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- 2 ranks. Level 1 tightens its walls, level 2 its B rows and A gaps, level 3 its pair gaps.
- Level 2's B rows never go below 2 squares tall, and the A rows' 3 × 4 blocks keep their size.
- Rank 1 is paced and placed for level 2 phase 3.
- One resource per upgrade, and a node priced for the level it opens at (133). 178 checks the placement and price with the bot.

## Your call
- How the density lives in the level data (fields on the level scene, a per-level rule in code, or something else) and how it reaches the build of the field.
- Where rank 2's 4 spare squares go on level 2 (at the bottom, or split above and below).
- The stagger's offset when level 2's period is odd (rank 1's period is 5 columns).
- How the advance's waves follow the new spacing (Columns' lanes, March's bands, Checkerboard's pairs, particularly at gap 0).
- Its category, node and gate on the web, its price and growth, its icon and its name, if Brick Density doesn't fit.

## Pointers
- `levels/level_1.tscn`, `level_2.tscn`, `level_3.tscn`, `src/content/level_data.gd`: the painted patterns and their fields (`repeat`, `length`, `advance`).
- `src/sim/board.gd` (`grow`, Arena Size's way of adding rows), `src/sim/round.gd` (building the field, the filling passes, the boss's throws), `src/sim/level_move.gd`.
- `data/upgrades/arena_size.tres`: an upgrade that changes the field as the round is built. `src/hub/web.tscn`, `src/hub/web.gd` (layout B on slots, 176).
- `src/debug/phases.gd`, `tests/balance.gd`: the phase table and the bot's strategies, which need to know the new upgrade.
- `docs/design/levels.md` ("Layouts", "Arena size", "Designing a level"), `docs/design/bricks.md` ("Brick shapes"), `docs/design/upgrades.md`.

## Feedback

## Notes
- Built: `data/upgrades/brick_density.tres` (Damage, 2 ranks, 3,000 ×8, stat `brick_density`, icon arena + plus) on node BrickDensity at (10, -4) off Arena Size, which level 2 phase 3 owns; added to `Phases` level 3 phase 1 (bought during L2 phase 3) by hand until 178 recuts the table. `Round._init` calls `Board.densify(rank)` after `grow`.
- Density lives in each level scene as one per-rank `density: Array[Vector4i]` (repeat, band, shift, the advance's size; index 0 as painted; `Board.density`; four parallel arrays until the simplify pass): the pattern is bands from the top, each band's bricks re-laid on the rank's repeat and odd-band shift, extra bands added down while they fit (each as the band two above), then each brick copied every repeat up to the rightmost so the repeat's seeds are whole. Level 1 12/9/6 columns; level 2 repeat 6/5/4, band 8/7/6, shift 3/3/2 (rank 1's odd period rounds the half up to 3, so odd rows start where they were painted); level 3 repeat 32/24/16. Level 2's 4 spare squares at rank 2 go at the bottom.
- Waves: the advance's `size` takes the rank's (Columns' lanes 9/6, March's bands 7/6); `LevelMove.wave_at` PAIRS now takes `Board.repeat`, so a pair is found by its place in the repeat (front iff its column is first in the period) and the ripple is `apart` for every 2 `size` columns between pairs, unchanged at rank 0 and correct at Checkerboard's gap 8 and gap 0.
- Checks: `tests/cases/levels.gd` `_density` pins each level's bricks to the moat at each rank (108/126/198, 144/216/268, 224/264/384; with Arena Size too), no overlaps, the pattern whole every repeat, spot squares, the boss's throws of the packed pattern, and 8 cycles of the advance with no body a whole step behind. Shots `play_density_<level>_<rank>` in `tests/shots/level.gd` (looked at: as drawn). `tests/cases/level.gd` pins density 0 (its column 42 brick). test, boot and bot check pass. Not done: the level dialog and backdrop motif still show the level as painted.
