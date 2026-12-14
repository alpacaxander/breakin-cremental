---
id: 065
title: The fx shot list runs clean again, and the fx fire check stops flaking
status: done
kind: build
parent: 027
---

## Original ask
> Start the runner and do all this work in main.

(Raised by the runner from 062's report: "The fx shot list logs a script error in `_hot_beside`, which this change doesn't touch.")

## Intent
`tests/run.sh shots fx` ran clean after 056, and now logs a script error in `_hot_beside` (the `hot_vs_orange_red` shots). Make it run clean again, showing what it showed before *(assumed: raised by the runner, not by the user; likely 061's level changes, since 056 built the shot on the 7 plain bricks level 1 started with)*.

## Done when
- `tests/run.sh shots fx` runs with no errors, and the `hot_vs_orange_red` pictures show what their shot names.
- fx's case check "at HOT it lights with its bottom rows alone" passes or fails for a reason every time: 064 saw it fail once in a full `test` run and pass on reruns (053 had seeded it with `seed(3)`; 051 then moved the fire's start to HOT). Fix it at its cause, with the reason in Notes.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.

## Pointers
- `tests/shots/fx.gd` `_hot_beside` (and 056's Notes in `plan/056-shots-run.md`).
- `plan/061-boss-moat-wall.md` changed `levels/level_*.tscn`.

## Feedback

## Notes
- `hot_vs_orange_red`: seed 7 now rolls specials onto all but 3 of level 1's on-screen bricks (not 061 as guessed: the special rolls moved), so `_plain(round, 1)[4]` was out of bounds. The shot now takes the on-screen level bricks in order and makes the four it uses (0, 2, 4 and the last) plain 1 HP, so it no longer depends on the roll; the strips show the three breaks in the fire and the lemon blast. `shots fx` runs with no errors.
- The fire check's cause: `seed(3)` never pinned the fire, since the bottom row's flicker read `Time.get_ticks_msec()`, so the grid after the 40 steps differed every run (hash checked over 4 runs: 4 different grids) and a cell reached row 4 in ~2% of them. `ComboFire` now flickers on `_lit`, the steps burned since it lit (same speed, reset whenever it is out), so a seeded run repeats exactly (the same grid hash 6 runs out of 6; it reaches row 2). The check and its seed are unchanged.
- Checked: `test fx` passed 20 of 20, full `test` 3 of 3, `boot` and `bot check` pass.
