---
id: 065
title: The fx shot list runs clean again
status: ready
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
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.

## Pointers
- `tests/shots/fx.gd` `_hot_beside` (and 056's Notes in `plan/056-shots-run.md`).
- `plan/061-boss-moat-wall.md` changed `levels/level_*.tscn`.

## Feedback

## Notes
