---
id: 102
title: Upgrades that speed the ball up after it hits the boss
status: running
kind: build
parent: 078
blocked_by: [090]
---

## Original ask
> - Add upgrades to increase the speed of the ball after hitting a boss. Write the ticket and mark as ready.

> It should last the rest of the round.

## Intent
Once the field in front of the boss is cleared, each trip to the boss is long and its hits come slowly, so the fight drags. New upgrades make a ball faster after it hits the boss, so the trips get shorter and the fight speeds up.

## Done when
- A ball that hits the boss gets faster, by the upgrades owned, as `docs/` says.
- The upgrades are on the web, in Speed.
- `docs/design/physics.md` (which says nothing boosts the ball), `docs/design/upgrades.md` and the other docs that state the upgrade count say this.
- The standing rules in 078 hold.

## Decided
- See 078.
- The speed lasts the rest of the round.
- It is upgrades (plural *(assumed: more than one upgrade, or one with several copies)*), and the speed comes from hitting the boss.

## Your call
- How much faster, whether each boss hit adds to it, any cap, and how it sits with Ball Speed and the Return Lane's cap.
- Whether the change shows on the ball.
- Cost, growth and max rank, as a best guess the user rebalances later.

## Pointers
- `docs/design/physics.md` ("Ball"), `docs/design/upgrades.md`, `docs/design/levels.md` ("The boss").
- `src/sim/`: the ball's speed, and what 090 built for Ball Speed and the Return Lane.

## Feedback

## Notes
