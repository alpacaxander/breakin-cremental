---
id: 037
title: "The Black Hole becomes a brick that spawns holes"
status: running
kind: build
parent: 027
blocked_by: [036]
---

## Original ask
> Black hole could be a special brick that when hit will spawn N black holes around the field. This way we can keep the black hole spawn rate low but increase its power when it is on the field.

> 12. Spawn semi random, not too close together. Black holes last a number of seconds. Black holes stay put and do not colide with bricks.

## Intent
The Black Hole is a rare special brick. When hit it spawns N black holes around the field, semi-randomly and not too close together. Each pulls, holds and sends out balls as the placed Black Hole does now, lasts some seconds, stays put and doesn't collide with bricks. Copies of the upgrade raise its power on the field; Black Hole Speed and Wormhole work as before, between the spawned holes.

## Done when
- Black Hole bricks appear, rarely, per their upgrade.
- Hitting one spawns N holes, spread out, which last a set time, stay put and ignore bricks.
- Black Hole Speed and Wormhole work with the spawned holes.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Low spawn rate, high power: copies raise what one brick does.

## Your call
- Since 036's simplify pass a knockback pushes placed items back like any field move (a `ponytail:` note in `src/sim/round.gd`; nothing stops them at the back wall). Decide whether this item moves with the field or stays put, and make it so.
- How copies split between brick count or chance and holes per hit, the hole lifetime (starting value 6 s), and the spacing rule.
- Whether holes may spawn in the paddle's side of the loss line.

## Pointers
- `src/sim/round.gd` — the Black Hole's pull and hold live here; `data/kinds/black_hole.tres`, `src/kinds/placeable_kind.gd`
- `data/upgrades/black_hole.tres`, `data/upgrades/black_hole_speed.tres`, `data/upgrades/wormhole.tres`
- `docs/design/redesign.md` — "Special bricks"

## Feedback

## Notes
