---
id: 037
title: "The Black Hole becomes a brick that spawns holes"
status: done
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
- Built: a new `black_hole` brick kind (`src/kinds/black_hole.gd`) spawns holes through `Round.spawn_holes`; the old placeable is now the `hole` kind, which nothing places. `BrickKind.most` (with `BrickKind.count`) caps it at one brick a level; the arena draws a small hole in it and redraws items while holes stand.
- Copies: one brick a level once owned, 2 holes per copy (2, 4, 6). Lifetime 6 s, held over while a ball it holds or will send out is still held. Spacing: centres 128 units apart, 20 tries a hole, else it is left out.
- Holes stay put (never pushed by the advance or a knockback) and spawn only right of the loss line, whole square inside the grid. A ball sent out of a hole a brick has come over is let out of that brick (Collide's rule).
- Fuzz `_rates` keeps placed holes (`hole_count`) and no Black Hole bricks, since a spawned hole goes at a step end, which the tick rate moves. `test`, `boot` and `bot check` pass; nobody has seen it in motion.
