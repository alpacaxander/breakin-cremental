---
id: 092
title: The Shield behind the paddle
status: done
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
- Built the Shield: `stats.shield` layers (≤ 3) behind the paddle in `Round` (`shield`, `shield_charge`, `shield_face`, `shield_grew`), a `Hit.Surface.SHIELD` wall in `Collide` for balls moving left, recharge 10 s (`shield_recharge` in balance.tres), `data/upgrades/shield.tres` (3,000, ×5, 3 copies) on the web at (9, -5) to (13, -5) off Shove; the arena draws 076's C strips, Fx throws 6 squares and the blue ring on a break and flashes a regrown layer. The paddle now meets only balls not moving right, so a sent-back ball passes through it (physics.md already said so).
- Your call: the paddle and the loss line don't move; the Shield fits in the 18 units behind the paddle on every level (physics.md says so now).
- Layer order follows physics.md over the mockup: owned layers are the front strips; a break moves the face back 4.5 units, and the layer growing back grows in front of those up, keeping its progress through a break. Shield cues stay on the wall bounce until the cues ticket.
- Checked: `tests/run.sh test` all ok (new `_shield` rules case), boot ok, `shots fx` has a `shield` strip that matches 076's C. Not played by hand.
