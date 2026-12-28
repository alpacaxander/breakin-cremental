---
id: 300
title: Levels ordered by their upgrade factor
status: ready
kind: build
parent: 288
blocked_by: [299]
---

## Original ask
> Use the results of the upgrade factor to determine the order, higher impact of upgrades goes later.

## Intent
Reorder levels 1 to 10 by 299's factor, as the owner approves it there: patterns where upgrades count more come later.

## Done when
- The level list follows the order approved on 299; each level keeps the HP and arena size of its place.
- `docs/design/levels.md` and `docs/design.md` give the order and why; `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- Higher upgrade factor goes later.
- HP and arena size follow the place, not the pattern (stage 2's answer).

## Your call
- Ties within the factor's noise: break them by what keeps neighbouring levels different.

## Pointers
- `plan/299-upgrade-factor-new-web.md` (its Feedback has the approved order); `plan/298-levels-on-their-patterns.md`.

## Feedback

## Notes
