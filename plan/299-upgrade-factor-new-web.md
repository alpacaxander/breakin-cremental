---
id: 299
title: How much upgrades count on each level pattern, on the new web
status: ready
kind: explore
parent: 288
blocked_by: [298]
---

## Original ask
> Run a pass to determin the new upgrade factor for each level pattern.

From 211: "The idea is that I want to reorganize levels based on some number representing how big of a factor upgrades contribute to scoring higher. This would look like levels having the same health stats but different parameters on size, speed, and density. It would probably involve running each level with more and more upgrades and deriving this factor based on how fast the performance scales with more upgrades. Performance would be end of round score."

"Note that the implementation should be reusable so I can do this factor check with new or updated levels."

## Intent
Rerun 219's upgrade factor on the new web for all ten patterns: each pattern played with more and more upgrades at the same brick and boss HP, its factor how fast end-of-round score grows with upgrades. The result ranks the patterns for the ordering (300).

## Done when
- A report in the gallery (`plan/mockups-ball/r/299-1-*.html`, its `M` line) gives each pattern's factor with its noise, and the ranking.
- The bot's factor mode (219's, in `tests/balance.gd`) runs on the new web and stays reusable for new or updated levels.
- The ticket ends `needs-input`, with the ranking and the proposed order for the owner.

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
