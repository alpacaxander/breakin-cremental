---
id: 010
title: Only the Rear Paddle's boost is lost at the paddle
status: ready
kind: build
---

## Original ask
> Keep only the rear paddle as lost on paddle hit. All other sources of speed should be kept

(Context: the planner had listed the boosts the paddle takes away: the Rear Paddle, the Black Hole and the Shockwave. The Booster's is already kept.)

## Intent
Today a ball touching the paddle drops back to the speed its Boosters gave it, losing what the Rear Paddle, Black Holes and Shockwaves added. From now on only the Rear Paddle's boost is lost at the paddle. Black Hole and Shockwave boosts are kept like the Booster's, for the rest of the round. The 2× speed cap stays.

## Done when
- A ball sped up by a Black Hole or a Shockwave keeps that speed after touching the paddle.
- A ball sped up by the Rear Paddle loses that part at the paddle, and keeps the rest.
- Catch (a caught ball) follows the same rule as the paddle.
- A check in `tests/cases/` fails if either rule breaks.
- The Shockwave's upgrade text no longer says "until they touch the paddle", and no player-facing text says a kept boost is lost.
- The docs that describe which boosts last (`CLAUDE.md` "Ball", `docs/design/physics.md`, `docs/design/upgrades.md`) say the new rule.
- The bot's report is re-run on the levels where Black Holes and Shockwave are owned, and Notes say how much a round's pay and clear rate moved.

## Decided
- Only the Rear Paddle's boost is lost at the paddle. Every other source of speed is kept.
- The cap (`boost_cap`, 2× base speed) is unchanged.

## Your call
- How a Shockwave's ×1.25, which multiplies the current boost, splits between the kept part and the Rear Paddle's lost part.
- Whether any balance value needs retuning after the bot run. If so, say so in Notes rather than retuning.

## Pointers
- `src/sim/ball.gd` — `boost` and `kept` (the part the paddle leaves alone).
- `src/sim/round.gd` — `set_boost`; the paddle bounce and Catch reset to `ball.kept`; the Rear Paddle, Black Hole and Shockwave boosts.
- `src/kinds/booster.gd` — how a Booster adds to `kept`, the pattern to follow.
- `data/balance.tres` — `boost_cap`, `black_hole_boost`, `shockwave_boost`.
- `data/upgrades/shockwave.tres`, `rear_paddle.tres`, `black_hole_speed.tres` — player-facing text.
- `tests/cases/rules.gd` — rules checks.
- `tests/run.sh bot phases` — the per-phase pay and clear rates.

## Feedback

## Notes
