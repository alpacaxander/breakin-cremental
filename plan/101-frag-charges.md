---
id: 101
title: Frag fires from charges the paddle refills
status: running
kind: build
parent: 078
blocked_by: [100]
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
Frag stops being a chance on a break: the paddle loads a ball with charges, and each of the next bricks it hits fires shards a split second later, one charge each. Upgrades add shards and charges, and Frag gets its own damage upgrade.

## Done when
- A ball that touches the paddle holds Frag's charges; each ball hit on a brick spends one and fires the shards 0.15 s later, break or not, as `docs/` says.
- Shards, the charges upgrade and Frag's damage upgrade work and are on the web.
- The standing rules in 078 hold.

## Decided
- See 078, "Proc triggers". The shards keep 073's Frag C look.

## Your call
- None beyond the docs.

## Pointers
- `src/sim/round.gd` (`_fly`, `_land`, `_roll`), `data/upgrades/frag.tres`, `data/upgrades/shards.tres`.

## Feedback

## Notes
