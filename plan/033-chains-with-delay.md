---
id: 033
title: "Everything chains, with a short delay"
status: done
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
- `Round` gains CHAINS: a special brick a blast or a Zap breaks gets a `Fuse` in `round.fuses` and its `on_broken` runs `CHAIN_DELAY` (0.15 s) later in step 4; a ball, pierce or shot break still goes off at once. Fuses move with their group and keep the round alive. Only kinds with their own `on_broken` wait (gold and tough don't).
- Pay and combo: only the effect waits; the break pays, grows the combo and throws debris at once.
- Determinism: the fuse's time is `now() + CHAIN_DELAY` on the round clock, checked at each step end with TIME_SLOP, so it is whole fixed steps.
- Flash: the arena draws a 2-unit frame in the brick's colour at its cell, brightening from LIT to 8 as it burns (steady under reduce flashing); new `fuses` strip in `tests/shots/fx.gd` shows it.
- Tests that assumed a blast's drop is instant now step past the delay or break by ball; `_no_chains` became `_chains`. test, boot and bot check pass.
