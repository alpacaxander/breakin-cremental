---
id: 292
title: The 10-level web's stat tiers, and keys that unlock them
status: running
kind: build
parent: 288
cleanup: simplify
---

## Original ask
> For more upgrades during progression I want to create new upgrades which are more powerful versions of stat upgrades. So we have a +1 damage upgrade with many ranks but later we can have a +5 damage and later a +20 damage each with their own upgrade nodes and ranks.

> Paddle size, paddle speed can also have teirs.

> The key sinks I think we can rework to instead of unlocking procs, they onlock scaling type upgrades including arena size and density.

> 1. Each purchase is one currency. Rank 1 can cost a key and rank 2+ can cost coins.

(229's session; the rest of it is in `plan/229-ten-level-web.md`.)

## Intent
Add the stat tiers of 230's node plan as upgrades of their own (each a resource file with its own ranks), and change keys so the 9 key nodes are 230's (the next tiers, Arena Size, Brick Density, and the keyed procs), with rank 1 bought for a key and ranks 2 and up for coins.

## Done when
- Every tier in `plan/mockups-ball/r/230-nodes.md` ("Tiers") exists as an upgrade resource file adding to its stat.
- The 9 key nodes are 230's, in its key order; a key node's rank 1 costs a key and its other ranks coins; every other purchase costs one currency.
- Upgrades a key used to unlock that 230 makes coin nodes are coin nodes.
- `docs/design/upgrades.md` lists the new upgrades and the key rule; `tests/run.sh test` passes.

## Decided
- Stat tiers are separate nodes with their own ranks (+1, +5, +20 Damage is the owner's example); Paddle Size and Paddle Speed tier too (229).
- Keys unlock scaling upgrades, Arena Size and Brick Density among them, not only procs. 9 keys, one per first clear of levels 1 to 9.
- Each purchase is one currency; rank 1 can cost a key and rank 2 and up coins.

## Your call
- Each tier's step, ranks, price and growth; start from 230's plan and keep them easy to tune. The balance pass (296) sets them.
- How the bot and the phase table (`src/debug/phases.gd`) learn the new upgrades, if they need to before 295.

## Pointers
- `plan/229-ten-level-web.md` Decided; `plan/mockups-ball/r/230-nodes.json` and `230-nodes.md` (the node plan, each node's tier, level and currency).
- `data/upgrades/` (one file per upgrade), `docs/design/upgrades.md`.

## Feedback

## Notes
