---
id: 135
title: The paddle shrinks to 0, a share for each brick that crosses
status: ready
kind: build
parent: 133
blocked_by: [134]
---

## Original ask
> The paddle should be able to go to 0. This way a round ends early when you cant break the bricks fast enough because then you won't be able to catch the ball.

> I imaging the arena starts moving toward the paddle and at level 1 with no upgrades you are able to clear a column (2 width) or two.

## Intent
A round ends early when the bricks win: each brick that crosses the loss line takes a share of the paddle, the paddle can reach 0, and with no paddle the ball is lost and the round ends. Level 1's field start and front HP are set so a fresh save's first round clears roughly one or two walls.

## Done when
- A brick crossing the loss line takes its share of the paddle's full length, for each brick that crosses; the paddle can reach 0 and grows back as now.
- At length 0 the paddle catches nothing; the round ends when the last ball is lost (the Shield still returns a ball while it has layers).
- With no upgrades, level 1's first round clears roughly one or two walls, by a check the implementer leaves in `tests/cases/` or by the bot, noted in Notes.
- The arena and Fx draw a paddle at 0 without errors.
- `test`, `boot`, `bot check` pass; docs match.

## Decided
- See 133 ("The round").

## Your call
- The share per brick; whether a paddle at 0 is drawn at all; the field's starting distance and level 1's front HP to meet the round 1 check.

## Pointers
- `src/sim/round.gd` (`_cross`, `CROSS_TAKE`, `PADDLE_FLOOR`, the loss line), `src/sim/board.gd`, `levels/level_1.tscn`.
- `docs/design/overview.md`, `docs/design/levels.md` ("The loss line").
- `tests/cases/rules.gd`.
