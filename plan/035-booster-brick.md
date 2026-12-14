---
id: 035
title: "The Booster becomes a gate brick"
status: done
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
- The Booster is a BrickKind with `gate`: `Round._pass` lets a ball or shot through (on_ball_hit/on_shot_hit, then one hit), `Ball.through` keeps the sweep off the brick it is inside, and the Guide's line goes through. Drawn dim with a lit dashed centre line. The placed gate (`PlaceableKind.gate`, its crossing code and look) is removed, since the Booster was its only kind; tests that used it now use a wall or a Booster brick.
- Your call: 3 HP; a count (1 a copy, as before); broken with no ball it does nothing (no fuse). Shots pass through too, taking 1 HP, no speed, charged with Booster Shot. A charged ball spends its charge on it. Recorded under (035) in redesign.md.
- `test`, `boot` and `bot check` pass. The fuzz_logic model now also seats a charge put on the paddle when a later ball_added in the same step (a Splitter fuse) comes first; the reshuffled random rounds hit that gap.
- Not done: the HUD legend would show the Booster in the same swatch as the Splitter, and one more coloured entry may overflow its one row (hud.gd's ponytail).
