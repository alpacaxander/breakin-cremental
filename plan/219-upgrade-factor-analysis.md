---
id: 219
title: How much upgrades count on each level pattern, across rows, density and speed
status: running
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

## Notes
- Runner, before dispatch: one sweep (`bot sweep level=blocks rows=40 density=50 speed=60 workers=8`, 11 sets of 20 rounds) took 20 s on this 16-core machine; the medians at sets 81 and 91 came out 13,468 and 8,467, so 20 seeds a set is noisy at the top.
