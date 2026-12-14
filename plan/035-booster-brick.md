---
id: 035
title: "The Booster becomes a gate brick"
status: running
kind: build
parent: 027
blocked_by: [034]
---

## Original ask
> Booster brick sounds good.

## Intent
The Booster is a special gate brick: the ball passes through it instead of bouncing, gets the Booster's boost, and the brick loses 1 HP. Booster Speed works as before.

## Done when
- Booster bricks appear as special bricks per their upgrade.
- A ball passes through one, gains the boost, and the brick loses 1 HP; it breaks at 0.
- Booster Speed still adds to the boost.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided

## Your call
- Its HP, whether the upgrade is a count or a chance, and what it does when broken with no ball.
- Whether cannon shots pass through it (Booster Shot needs that, ticket 038).

## Pointers
- `src/kinds/booster.gd`, `data/kinds/booster.tres`, `data/upgrades/booster.tres`, `data/upgrades/booster_speed.tres`
- `docs/design/redesign.md` — "Special bricks"

## Feedback

## Notes
