---
id: 416
title: "The boss builds March (level 2)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> There are exceptions to this like the alternating rows of march.

> March movement: Alternating rows should move together and move past the other alternating rows. They should ladder past each other.

## Intent
March, level 2, built as its round 3 mockup (369). Its bands ladder: each set of alternating bands steps a whole repeat past the other, which changes today's March motion too. As each set steps, the boss lays each of its bands' next group into the room the step opens, as a ghost.

## Done when
- March's bands ladder and the boss lays them as on 369's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for March at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- March's alternating bands move together and ladder past each other (the owner).

## Your call
- 414's, for March.

## Pointers
- 414's, and what 415 built for every level.
- `plan/369-boss-builds-march.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/369-3-march-boss-builds.html`.
- `levels/march.tscn`, `levels/level_2.tscn`.

## Feedback

## Notes
- Built (416): `src/sim/laying/march.gd`, `LevelMove.ladder` (each set of bands steps a whole repeat, half a cycle apart; `Board.densify` keeps `by` the layout's repeat at 1 column a second) and `Round.lay_at` (a lay at a set time, so each band's next group is laid as its band steps, a ghost into the room it opens). The boss holds one field cycle and lays, then moves the repeat in two halves with the sets; the painted pattern is cut to 6 groups a row (72 bricks, all on screen). `_repeat` now makes nothing on a laying board, past the middle too. `tests/cases/lays_march.gd` holds it at every density; `middle` passes.
- Your call: the boss starts out of view at column 62 (65 at 50 and 67%), with the leading set's last group at the moat; instead of round 3's start "on time", its laying sets the field's first step (1.15, 1.9 or 1.65 s, never sooner than the scene's 1 s) and which set leads (the sign of `apart`), found by search so the front reaches the middle at 68.15 s; checked at every Brick Density with Arena Size 0, 1 and 4 and Long Field 0, 3 and 5. Tolerance: 415's half a tick. The step slides over a quarter cycle (1.5 s at 25%).
- Left: at 30 to 67% the boss reaches the middle before laying the stub of a group the pattern ends on (columns 92 to 93), so it is never laid; at the bot's rows=12 the painted pattern does not fit before the start, and the boss comes late (ponytail in march.gd).
