---
id: 042
title: "Multiply, a power that multiplies every ball"
status: done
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
- Built: `multiply` power kind (`src/kinds/multiply.gd`), `multiply_brick`, the `multiply` upgrade (6,000 coins, Powers) and its web node. No change to `Round`: the kind adds copies through `Round.add_ball`.
- Calls (also in redesign.md as (042)): N = 2; each copy leaves from its ball, with its boost, turned 30° (alternating sides for N > 2), plain (a charge stays with the original); a cap of 64 balls (`balls`, `spread`, `cap` in `data/kinds/multiply.tres`); one node, max rank 1, off the second Power Brick at (12, -2); no extension upgrade; glyph is one ball branching into two.
- Gaps: balls caught, held in a Black Hole or waiting are not multiplied, and with no ball in play the power is wasted; the fuzz leaves Multiply out, as it does the Volley. The new upgrade shifted the fuzz's random ranks and exposed a fuzz gap: it expected drops to move while the round is held (a Spare Ball waiting), which they never do; `fuzz_physics.gd` now skips that check while held.
