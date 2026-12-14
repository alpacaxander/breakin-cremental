---
id: 029
title: "Losing the ball ends the round; Spare Ball replaces Round Time"
status: done
kind: build
parent: 027
blocked_by: [028]
---

## Original ask
> 1. Losing the ball is another way to end the round.

> 6. Sounds like you can come up with replacements.

## Intent
Losing the last ball ends the round, alongside a brick crossing the loss line. A queued power does not keep the round alive (the queue comes in 039). Round Time is replaced by Spare Ball: when the last ball is lost, a new ball launches from the paddle, once per copy owned.

## Done when
- With nothing keeping it alive, losing the last ball ends the round.
- The Round Time upgrade is gone and a Spare Ball upgrade takes its place in the web: each copy gives one more ball after the last is lost.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Spare Ball replaces Round Time, one relaunch per copy.
- No readout of spare balls left (the user: "Not needed").

## Your call
- Which of today's "keeps the round alive" cases stay (held charge, caught ball, Black Hole hold, falling drop, opening volley) until their own tickets change them.
- How a spare ball launches (from the paddle as at the start of the round, or straight away).
- Spare Ball's price, max rank and icon (reuse Round Time's node and price ladder if simplest).

## Pointers
- `src/sim/round.gd` — end conditions
- `data/upgrades/round_time.tres` — the upgrade being replaced
- `src/hub/web.tscn` — the web's nodes
- `docs/design/redesign.md` — "Ending a round", "Upgrades that change"

## Feedback

## Notes
- Losing the last ball already ended the round (BALL_LOST since 028). Round Time is now Spare Ball (`data/upgrades/spare_ball.tres`, stat `spare_ball`, +1 a copy): when the round would end BALL_LOST and a spare is left, `Round.step` makes a new ball and `hold()`s it on the paddle instead.
- Kept alive as before: caught balls, Black Hole holds, falling drops, held charges, the opening volley (until their own tickets).
- A spare is held as at the round's start (field, clock and combo wait; a click launches it, with Multiball's volley again). The bot launches it through its existing waiting-ball rule.
- Same three web nodes (renamed SpareBall*) and price ladder (40, x10, max 3); icon is the ball glyph with the loop badge; the unused timer glyph is gone. Decisions recorded in `redesign.md`. `test`, `boot` and `bot check` pass.
