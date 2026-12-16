---
id: 102
title: Upgrades that speed the ball up after it hits the boss
status: done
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
- Built Boss Rush (`data/upgrades/boss_rush.tres`, stat `boss_boost`): each of a ball's own hits on the boss (not a proc's) adds 0.02 per copy to its `Ball.boost`, to `boost_cap`, now 1.5 (×1.5 of Ball Speed; with 1 copy the 25th hit, with 3 the 9th). The boost no longer resets at the paddle, so it lasts the ball's life: a lost ball takes it with it, a Spare Ball starts at 1. The Return Lane's cap still applies on top (speed_of). Rules test in `_boss`; the paddle checks now say a boost stays.
- My calls: one upgrade, 3 copies, 1,500 ×4 (1,500, 6,000, 24,000), so a level-2 buy; no new look: the trail already lengthens with `speed_of`. Icon: the Booster glyph with the hit badge.
- Web: three nodes off BallSpeed3 at (-8..-12, -6), category ARENA until 093 gives the code the Speed category (docs list it in Speed). Docs: physics.md, upgrades.md (32 upgrades, 106 copies, 4,033,547 coins), design.md, redesign.md, art.md, CLAUDE.md.
- Checked: `test` (only `fuzz_physics` fails, "a ball's path goes into a paddle" on seed 8, and it fails the same on the commit before this one), `boot` and `bot check` pass. Not seen in motion.
