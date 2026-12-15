---
id: 099
title: Explosive bricks, and a damage upgrade for each proc
status: running
kind: build
parent: 078
blocked_by: [098]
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
Explosion stops being a chance on a hit: explosive bricks appear on the field, and one that breaks blasts its neighbours. Proc Damage goes, and Explosion gets its own damage upgrade, the first of the four per-proc damage upgrades.

## Done when
- Explosive bricks appear and blast as `docs/` says; a blast that breaks another explosive brick sets it off too.
- Explosion's own damage upgrade works, and Proc Damage is gone (its file, its node, its tests).
- A test checks by arithmetic from the upgrade files, at Explosion and Explosion Size maxed, that a blast sets off fewer than one other explosive brick on average *(assumed: 074's math check, carried over from the cut Cascade)*.
- The standing rules in 078 hold.

## Decided
- See 078, "Proc triggers". The blast keeps 073's Explosion C look.

## Your call
- None beyond the docs.

## Pointers
- `src/sim/round.gd` (`blast`, `_roll`, `_proc_hit`), `data/upgrades/explosion.tres`, `data/upgrades/proc_damage.tres`.
- `src/sim/` where columns enter from the back.

## Feedback

## Notes
