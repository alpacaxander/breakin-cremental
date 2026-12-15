---
id: 101
title: Frag fires from charges the paddle refills
status: done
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
- Built: `Ball.frag_charges`, loaded to `int(stats.frag_charges)` by `launch()` and the paddle's face; `_roll` spends one on a ball's brick hit and queues `_frag` for `CHAIN_DELAY`; shards fly through their thrower (`Shard.thrower`). `frag_chance` became `frag_charges` (Frag 1, Magazine +1 ×3), Shards is 40,000 ×4 (2), Frag Damage 20,000 ×4 (3); Frag is one key node. Saves with Frag2/Frag3 drop and refund them by the existing rule.
- Web: Frag Damage (-12, 4..8) and Magazine (-10, 6..10) off Frag, Shards (-14, 4..6) off Frag Damage. Icons: Magazine is Frag's needles with Capacitor's battery badge, Frag Damage with the hit badge.
- Read literally: the opening volley's extra balls start uncharged (they neither touched the paddle nor waited on it). As with arcs, the shards leave the hit cell's centre even if the field stepped in the 0.15 s (ponytail).
- Checked: `tests/run.sh test`, `boot`, `bot check` pass; `shots fx` shows the frag fan 0.15 s after the hit. art.md's Frag row and architecture.md's procs paragraph updated.
