---
id: 421
title: "The boss builds Teeth (level 7)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Teeth, level 7, built as its round 3 mockup (374). The repeat is two lanes. The boss stands right behind each repeat it lays, and the teeth grow out of the walls at their lane's next switch, ghosts while they grow. The gap is the lane's own 4 columns.

## Done when
- The boss lays Teeth's lanes as on 374's round 3 page, with a lane's 4-column gap in front of it. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Teeth at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Teeth.

## Pointers
- 414's, and what 415 built for every level.
- `plan/374-boss-builds-teeth.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/374-3-teeth-boss-builds.html`.
- `levels/teeth.tscn`, `levels/level_7.tscn`.

## Feedback

## Notes
- **Built:** Teeth's boss lays two lanes at a time on Columns' cycle (`src/sim/laying/teeth.gd` extends `columns.gd`, which gains a `_lay` hook), named in `levels/teeth.tscn`. `Board._teeth` now sets the lanes on a grid ending at `length` (the last lane's gap is the moat), the front tooth cut at column 24 (`LevelMove.cut` keeps the lanes' parity), `repeat` two lanes, painting only the lanes in view. Each laid tooth grows out of the wall its comb's next switch takes it to, a ghost over that switch's slide (`Round.sprout`; `Board.ghost` takes a Vector2 offset; `Round._lock` skips ghosts, so their homes hold). New `tests/cases/lays_teeth.gd`; `levels.gd`'s Teeth check follows the new grid and drops the boss's column (it holds now). `tests/run.sh test` and `boot` pass.
- **Your call, Teeth:** kept round 3's grid with the cut front tooth: the 4-column gap and the middle time force the grid, not the in-view start. Dropped the in-view start: the boss starts on the back wall, just out of view, partway into a hold, in view at ~1, 4, 6, 6 and 36 s by rank. It starts further back only where Long Field would make it late, and never in front of the painted lanes. Columns' walk-back from the middle was tried and dropped, because at 67% it held 72 columns mid-arena and laid its repeat across the loss line. The middle time is the same tick as with no laying at all 150 combinations (5 densities × Arena Size 0–4 × Long Field 0–5), checked once. The tolerance is 415's (half a TICK).
- **Shortcut:** a tooth's growth is timed as the cycle is sorted, so a Boss Slow hold after that grows it before its comb's switch (a `ponytail:` in `Round.sprout`).
