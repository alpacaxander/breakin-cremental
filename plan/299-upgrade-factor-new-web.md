---
id: 299
title: How much upgrades count on each level pattern, on the new web
status: done
kind: build
parent: 288
blocked_by: [298]
---

## Original ask
> Run a pass to determin the new upgrade factor for each level pattern.

From 211: "The idea is that I want to reorganize levels based on some number representing how big of a factor upgrades contribute to scoring higher. This would look like levels having the same health stats but different parameters on size, speed, and density. It would probably involve running each level with more and more upgrades and deriving this factor based on how fast the performance scales with more upgrades. Performance would be end of round score."

"Note that the implementation should be reusable so I can do this factor check with new or updated levels."

Later:

> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

## Intent
Rerun 219's upgrade factor on the new web for all ten patterns: each pattern played with more and more upgrades at the same brick and boss HP, its factor how fast end-of-round score grows with upgrades. The result ranks the patterns for the ordering (300), with no stop for the owner; its decisions are recorded for the owner's later review.

## Done when
- A report in the gallery (`plan/mockups-ball/r/299-1-*.html`, its `M` line) gives each pattern's factor with its noise, and the ranking.
- The bot's factor mode (219's, in `tests/balance.gd`) runs on the new web and stays reusable for new or updated levels.
- The ranking and the order it gives (higher factor later) are recorded in Notes for 300, and the factor mode's changes are committed; `tests/run.sh bot check` passes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Same HP on every pattern; the factor is how fast end-of-round score grows as upgrades are added (211).
- Reusable for new or updated levels (211).
- Each pattern at the same rows, density and speed, so the factor compares patterns, not settings *(assumed, from the suggestion "each pattern's settings fixed before the factor ranking")*.

## Your call
- 219's open questions: upgrades counted as coins spent or copies owned; seeds (30 gave about ±0.4).
- The common rows, density and speed to measure at.

## Pointers
- `plan/219-upgrade-factor-analysis.md` (the method, Notes, questions) and `plan/mockups-ball/r/219-1-upgrade-factor.html`.
- `tests/balance.gd` (`bot factor`), `plan/218-bot-upgrade-sweep.md` (the bot sweep).

## Feedback

## Notes
- **Built:** `bot factor` now takes every pattern scene in `levels/` that is not a place (the ten: level_1 to 3 and the seven named), so placed levels 4 to 10 are not swept twice and a new pattern scene is picked up by itself. Each factor gets a noise (the standard deviation over `BOOTSTRAP` 200 refits on every set's rounds resampled; `_fit` split into `_fit` and `_line`), the title, and the page is `plan/mockups-ball/r/299-1-upgrade-factor.html` (219's page, reworked for one setting: ranking with ± bars, the order, the charts; the table of every setting shows only when a list is given). `FACTOR_AXES` is now the one setting 40 rows, 33%, 60 s; `rows=20,40,64` etc. still move one axis. `bot check` passes. Gallery `M` line and STATUS added.
- **Run:** `bot factor seeds=60 workers=16`, 11 sets, level 2's HP, 24 min. Blocks 1.20±0.03, Columns 1.12±0.01, Scatter 1.09±0.02, Checkerboard 1.07±0.02, Jostle 1.05±0.02, Teeth 1.04±0.04, Locks 0.99±0.02, Stairs 0.92±0.02, March 0.86±0.03, Invaders 0.76±0.02 (r2 0.83 to 0.93). Seeds 1001 to 1060: Teeth 0.99, March 0.79, so the bootstrap undersells the spread about 2×; gaps under ~0.1 are noise (Scatter to Teeth are one cluster).
- Gallery updated: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui version `1798496042-5e1b`.
- **For 300, the order (higher factor later):** 1 Invaders, 2 March, 3 Stairs, 4 Locks, 5 Teeth, 6 Jostle, 7 Checkerboard, 8 Scatter, 9 Columns, 10 Blocks. The factor rests mostly on the first sets: with few upgrades the medians span 60× (Columns 8, Invaders 486 at 7,388 spent), while with many they're within 2 to 3×. So a low factor means a pattern that pays well early, which suits an early slot.

### For review
- **Upgrades counted as coins spent** (219's axis), not copies owned. Copies are uneven (a key node is worth far more than a crit copy), and coins spent tracks progress through the game. Copies owned would give larger factors, probably in a similar order.
- **60 seeds, one setting** instead of 219's 30 seeds at 7 settings. The Decided says every pattern at the same setting, so the extra settings bought nothing for the ranking, and 60 seeds halves the noise. Other option: 30 seeds over 7 settings (about the same time), which 219 already explored.
- **Common setting 40 rows, 33% density, 60 s.** 40 is the middle of 20 to 64 and near levels 4 to 7's arenas. 33% is the lowest density every pattern lays (Stairs' floor), and the most March, Checkerboard and Invaders can lay is 50. 60 s is about 298's 68 to 78 s to the line. Other options: 219's 46% (no pattern goal, Stairs and the capped patterns off it), or each level's own place (that would compare places, not patterns).
- **HP held at level 2's** (219's HELD), not a middle level's. At level 5 or 8 the medians flip between all and nothing from set to set (the late all-or-nothing round), so a median-based fit gets noisy. At level 2 the curve is smooth. Other option: level 5 HP with the mean, untried.
