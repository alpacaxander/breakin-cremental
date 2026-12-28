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
Reorder levels 1 to 10 by 299's factor: patterns where upgrades count more come later.

## Done when
- The level list follows the order 299 gives; each level keeps the HP and arena size of its place.
- `docs/design/levels.md` and `docs/design.md` give the order and why; `tests/run.sh test` and `tests/run.sh bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Higher upgrade factor goes later.
- HP and arena size follow the place, not the pattern (stage 2's answer).

## Your call
- Ties within the factor's noise: break them by what keeps neighbouring levels different.

## Pointers
- `plan/299-upgrade-factor-new-web.md` (its Notes give the ranking and order); `plan/298-levels-on-their-patterns.md`.

## Feedback

## Notes
