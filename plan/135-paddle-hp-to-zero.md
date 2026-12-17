---
id: 135
title: The paddle shrinks to 0, a share for each brick that crosses
status: done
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

## Notes
- `Round._cross` takes `CROSS_TAKE` per crossing brick (no more once a cycle, no `PADDLE_FLOOR`), down to 0; `Collide` skips a paddle at 0, so the ball goes past (Shield untouched); the arena draws nothing for it. Checks in `rules.gd` (per-brick take, 0, regen from 0, a 0 paddle catches nothing) and `play_level.gd` (a 0 paddle and a crossing draw without errors).
- Share: 12 units a brick (an eighth of the base 96), as 134's physics.md has it, not a share of the current full length, so Paddle Size stays max HP. A paddle at 0 is not drawn.
- Round 1 check, by the bot (`bot batch level=1 ranks=fresh`, 40 seeds): kept the field's start (column 34), set level 1's front HP 1 → 2. Bricks broken: average 11.0, good 17.6, near-perfect catcher (`skill=good aim=0 reaction=0`) 20.9, so 1 to 2 walls of 12. With front HP 1 it was 25 / 34 / 29; 1.5 rounds to 2 at the front column anyway.
- `test`, `boot`, `bot check` pass. `audio.gd`'s blast now deals 5, since level 1's front bricks no longer break at 1.
