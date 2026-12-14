---
id: 033
title: "Everything chains, with a short delay"
status: running
kind: build
parent: 027
blocked_by: [032]
---

## Original ask
> 1. Let everthing chain is good. But lets add a slight delay to chains like this so it is readable from the player that the chain is taking place.

## Intent
A special brick goes off however it broke: a ball, a blast, a Zap, a cannon shot or a pierce. A special broken by a ball goes off at once; one broken by another special's effect goes off after a short delay, so the player can follow the chain step by step, and a brick waiting to go off shows it.

## Done when
- Every special brick's effect fires whatever broke it.
- Effects set off by another effect wait a short delay per step (starting value 0.15 s), and a waiting brick visibly flashes or pulses.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Everything chains; chained steps are delayed so they are readable.

## Your call
- Whether a delayed step's pay and combo extension also wait, or only the effect.
- How the delay is kept deterministic in the headless sim (fixed steps).
- What the waiting flash looks like.

## Pointers
- `src/sim/round.gd`, `src/sim/hit.gd` — how breaks resolve
- `src/kinds/blast.gd`, `src/kinds/zap.gd`, `src/sim/shot.gd` — damage that isn't a ball
- `docs/design/redesign.md` — "Chains"

## Feedback

## Notes
