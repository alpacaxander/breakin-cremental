---
id: 090
title: Ball Speed and the Return Lane
status: done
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
- Built: Ball Speed (`ball_speed.tres`, +10% of base a copy, 8 copies) and the Return Lane (`return_lane.tres`, 3 copies). `Round.speed_of` caps an inbound ball on the paddle's side of `return_edge()` at `base_speed` × `RETURN_CAPS` (1, 0.75, 0.5), and `_move` stops the ball on the edge so the speed steps there; an outbound ball goes at full speed. `Balance.base_speed` (500) is the unupgraded speed the caps and the trail (now 7 × speed ÷ base, so it shortens in the lane) are shares of. Arena draws the edge as 075's B: dim blue dashes, 2 units, 8 every 16. Checks in rules (`_return_lane`), the fuzz's timing model, and an `fx` shot `return_lane`.
- Your call: the width and "no marks before a copy" were already in the docs (physics.md: the edge 80 units from the arena's left edge; no band with no copy), so I followed them. The marks show only from the first copy.
- Web placement is temporary until 093: Ball Speed hangs off PaddleSpeed2 along row -4, the Return Lane off BallSpeed5 along row -2, the only free cells that keep the web's height inside the zoomed-out fit. That means Ball Speed waits on two Paddle nodes, and the Return Lane on five Ball Speeds.
- The card's name had a 150 px floor, which overflowed the 304 px card by 5 px for Frag's "3 KEYS". The larger web's mid save puts Frag's key node on offer for the first time, so the test caught it. I lowered the floor to 140.
