---
id: 092
title: The Shield behind the paddle
status: running
kind: build
parent: 078
blocked_by: [091]
---

## Original ask
> 76: Lets use option C but put it just behind the bumber as a sort of failsafe. Move the paddle and the loss line up if needed.

## Intent
The Shield is 076's option C, three layers that each stop one ball and recharge, set just behind the paddle so it catches only balls the paddle misses. The paddle and the loss line move right if it needs the room. 072's numbers.

## Done when
- The Shield works as `docs/` says, with three layers behind the paddle that bounce a missed ball back and recharge one at a time, and is on the web.
- It looks like 076's C.
- If the paddle and the loss line moved, the levels still play: their arena and the loss line's distance are in the docs.
- The standing rules in 078 hold.

## Decided
- See 078 (Shield).

## Your call
- How far the paddle and the loss line move, if at all.

## Pointers
- `plan/mockups-ball/r/076-1-shield.html`: option C.
- `src/sim/round.gd` (THE LOSS LINE, `loss_line()`), `src/sim/paddle.gd`, `src/level/arena.gd`, `docs/art.md`.

## Feedback

## Notes
