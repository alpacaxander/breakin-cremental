---
id: 090
title: Ball Speed and the Return Lane
status: running
kind: build
parent: 078
blocked_by: [088]
---

## Original ask
> Upgrades that revolve around speeding balls up

> 75: ... The Slow should be a cap which goes 1 -> .75 -> .5 based on number of upgrades of this type. Step edge. inbound only. B, edge.

## Intent
Ball Speed raises the ball's speed (072's numbers). The Return Lane keeps a fast ball returnable: in a band by the paddle, a ball moving toward the paddle is capped at 1, 0.75 or 0.5 of base speed by the Return Lane copies owned, changing at the band's edge, drawn as edge marks.

## Done when
- Ball Speed and the Return Lane work as `docs/` says and are on the web.
- In the lane an inbound ball is capped, by copies owned, at 1, 0.75 or 0.5 of base speed, as a step at the edge; an outbound ball isn't slowed.
- The lane is drawn as 075's look B, edge marks.
- The standing rules in 078 hold.

## Decided
- See 078 (Return Lane).

## Your call
- The lane's width, and whether the cap at 1 shows its marks before any copy is owned.

## Pointers
- `plan/mockups-ball/r/075-1-fast-ball.html`: the lane, X cap, look B.
- `src/sim/round.gd` (`speed_of`, boosts), `src/sim/ball.gd`, `docs/design/physics.md`.
- `src/level/arena.gd`.

## Feedback

## Notes
