---
id: 219
title: How much upgrades count on each level pattern, across rows, density and speed
status: cancelled
kind: explore
parent: 211
blocked_by: [213, 214, 215, 216, 217, 218]
---

## Original ask
See 211.

## Intent
Run 218's sweep on every pattern (the three demo levels and the picks of 203 to 207) across a range of rows, densities and speeds, and derive one number for each setting: how fast the end-of-round score grows as upgrades are added. The user will reorganize the levels by it.

## Done when
- A report in the ball build gallery (`plan/mockups-ball/r/219-1-*.html`) gives that number for every pattern at each setting tried, shows the score-against-upgrades curves it comes from, and says how the number is worked out in plain words.
- The whole check (sweep, number and report) reruns from one documented command, for all patterns or one, so a new or updated level can be checked again.

## Decided
- See 211's Decided.

## Your call
- The number. The planner's suggestion is the score's elasticity to upgrades: the slope of log(score) against log(upgrades), so 1.5 means that 10% more upgrades bring about 15% more score. Pick another if the curves don't fit a straight line on that plot.
- Which rows (up to 64), densities and speeds to try, and how many seeds.
- How the report shows it (tables, charts, a ranking).

## Pointers
- See 211's Pointers. 218's command and Notes.
- `plan/mockups-ball/r/165-1-bot-report.html` and `tests/run.sh bot page` (how the bot's reports look and are made).

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

- "Use your suggestions." (in planning 288; cancelled: superseded by 299, which reruns the factor on the new web with these questions as its Your call. The bot factor mode and the page were committed in 28a725e.)

## Notes
- Runner, before dispatch: one sweep (`bot sweep level=blocks rows=40 density=50 speed=60 workers=8`, 11 sets of 20 rounds) took 20 s on this 16-core machine; the medians at sets 81 and 91 came out 13,468 and 8,467, so 20 seeds a set is noisy at the top.
- Report: https://claude.ai/artifact/8dGxTufYcFpw6tmksTTWSv (the page is `plan/mockups-ball/r/219-1-upgrade-factor.html`, uncommitted, as is the code).
- Built (uncommitted, explore): `tests/run.sh bot factor` in tests/balance.gd (THE FACTOR, `_factor`, `_fit`). It sweeps every pattern (each level and every other scene in levels/, so a new pattern is picked up by itself; `level=stairs` for one) at the middle of rows 20/40/64, density 25/46/67 and speed 30/60/120 s, and at each other value of one axis with the other two held (7 settings; `rows=`, `density=`, `speed=` lists replace an axis), 11 sets x 30 seeds each, prints a table and rewrites the page's data. All 8 patterns took 46 min on 16 cores. `bot check` passes.
- The number (my call): the planner's elasticity, with coins spent as the upgrade axis (the copies are uneven: a key node is worth far more than a crit copy): the least-squares slope of ln(median coins) on ln(coins spent), over the sets scoring above 0 (fresh scores 0 at HP 2), up to the set with the best median (past it the boss dies sooner and cuts the round). The curves fit well (r2 0.89 to 0.98), so the straight line holds.
- Findings: at 40 rows, 46%, 60 s, Teeth 2.24, Locks 1.91, Checkerboard 1.80, Blocks 1.77, Columns 1.63, March 1.42, Stairs 1.36, Scatter 1.24. Rows is the big lever: the factor rises from 20 to 64 rows on all 8 patterns (mean 1.32 to 1.96). Slower speed lowers it on all 8 (30 s 1.83, 120 s 1.54). Density is mixed (up on 4, down on 4). Noise: the same sweep on other seeds moved by up to 0.4 (Teeth 2.24, then 1.87), so smaller gaps are not real.
- Questions:
  1. Is coins spent the right upgrade axis, or do you want copies owned (closer to "number of upgrades"; untested, it would give larger factors)?
  2. Is 30 seeds enough? 60 seeds would roughly halve the ±0.4 noise and take about 90 min.
  3. Commit the `bot factor` mode and the page as they are?
- 2026-12-26, planner: these results predate Invaders (222) and Jostle (224), which `bot factor` picks up by itself from `levels/`, and 220's density goals (still a draft), which would change every pattern's densities. Rerun after the user answers the questions above and 220 is settled. `tests/balance.gd`'s `bot factor` and `r/219-1-upgrade-factor.html` are still uncommitted in the working tree.
