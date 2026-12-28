---
id: 292
title: The 10-level web's stat tiers, and keys that unlock them
status: done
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
- **Built:** 27 tier files (230's "Tiers": Damage II to IV, Damage % II and III, Boss Damage II to IV, Paddle Speed and Paddle Size II and III, and the II/III of Crit Damage, Execute, Opener, Deep Strike, Combo Damage, Boss Rush, Booster Speed, Regen, Boss Slow, Bounty and the four proc damages), each adding to its base's stat, in its category and icon. The 9 key nodes are 230's in its order; `Upgrade.cost` charges a key node's rank 1 in keys and ranks 2+ in coins from `first_cost`; `first_amount` gives a key node's rank 1 its own step (Chain Lightning 6% then +1.5%, Splitter 4% then +1%, Explosion 10% then +3%). Frag is a coin node (25,000). Save version 6 refunds Arena Size, Brick Density, Shove and Frag copies (`Progress.MOVED`).
- **Your call, prices:** a tier takes its base's growth, 230's copies and effect, and a first price of its base's times 10 per level between their offers in 230 (Damage II 8,000, IV 800,000,000). Key nodes' coin ladders are placeholders (Chain Lightning 2,000 ×5, Arena Size and Shove today's rank 2 on). Brick Density's ranks 3 and 4 add nothing until a level has more densities (220/298). All for 296.
- **Your call, bot:** the tiers and Damage II/III and Paddle Size II are off the web until 294 (contracts' OFF_WEB), so the bot buys none yet. The bot takes keys in one order, 230's (`KEY_ORDER`, only those on the web), not every order (9! at 9 keys), so the Admin panel's key-order arrows are gone; `bot presets` was rerun (11 paths, 6 min) for `phases.json`. The fuzz skips the tiers, as it does the Black hole, so its seeds hold; the O9 key pulse names today's key nodes (294 adds the new ones).
- **For later:** `CLAUDE.md` still says four key nodes (Chain Lightning, Splitter, Explosion, Frag); a key node's card text gives only its first copy's step. `tests/run.sh test`, `boot` and `bot check` pass.
