---
id: 029
title: "Losing the ball ends the round; Spare Ball replaces Round Time"
status: running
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
