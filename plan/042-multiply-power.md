---
id: 042
title: "Multiply, a power that multiplies every ball"
status: running
kind: build
parent: 027
blocked_by: [041]
---

## Original ask
> - Some new powers might be: Multiply all balls on the arena by N, Gain a multiball shot.

## Intent
A new power, Multiply, with its own brick: fired from the queue, every ball in the arena becomes N balls. It's a coin node in level 3's price band.

## Done when
- A Multiply Brick drops a Multiply power; firing it turns every ball in play into N balls.
- A Multiply upgrade unlocks it from a coin node in level 3's band.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- It's a coin node in level 3's band.

## Your call
- N, how the copies leave (directions), a cap on balls if performance needs one, and any extension upgrade.
- Its glyph and where it hangs in the web.

## Pointers
- `src/sim/ball.gd`, `src/sim/round.gd`
- `docs/design/redesign.md` — "Powers"

## Feedback

## Notes
