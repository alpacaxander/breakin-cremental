---
id: 100
title: Chain Lightning builds a static charge away from the paddle
status: running
kind: build
parent: 078
blocked_by: [099]
---

## Original ask
> To add some variability to these designs I want to organize:
> - explosions into explosive brick spawn chance
> - chain lightning into a low proc chance but with some upgrades that make it more common the longer the ball hasn't touched the paddle ie static charge.
> - Burn to trigger while the combo is past a certain level
> - Frag:
>   a. Rework to fire frags a split second after hitting the brick that triggers the proc
>   b. Trigger once after hitting the paddle.
>   c. Upgrades for shards. Upgrades for number of triggers after hitting paddle (so if there are 3 triggers then the proc will happen with the next 3 bricks after hitting the paddle.
>
> All of these should have their own seperate damage upgrades.

> Defaults are good, write the tickets and mark them as ready.

## Intent
Chain Lightning starts at a low chance, and its chance grows the longer a ball goes without touching the paddle, so long rallies behind the field set it off. It gets its own damage upgrade.

## Done when
- Each ball's charge grows away from the paddle and resets when the paddle touches it, as `docs/` says, and Chain Lightning's chance follows it.
- Its charge upgrades and its damage upgrade work and are on the web.
- The standing rules in 078 hold.

## Decided
- See 078, "Proc triggers". The arc keeps the look 073 round 3 picked.

## Your call
- None beyond the docs.

## Pointers
- `src/sim/round.gd` (`_arc`, `_roll`), `data/upgrades/chain_lightning.tres`, `data/upgrades/arcs.tres`.

## Feedback

## Notes
