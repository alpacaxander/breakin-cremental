---
id: 083
title: The ball deals damage, and brick HP grows with depth and level
status: done
kind: build
parent: 078
blocked_by: [082]
cleanup: simplify
---

## Original ask
> Bricks having more health as a round goes on and levels increasing starting hp / hp scaling,
> Upgrades around the ball doing more damage

> Coins based on brick hp is fine.

> How tough a brick is does not need to be shown other than the hole being based on percent damage.

## Intent
The core of the ball build: a ball's hit deals its damage instead of 1, brick HP grows from the front of a level's pattern to its back and from level to level, the boss's HP and lump sum follow 072, coins come from HP taken, and the hole shows the percent of HP lost. Damage and Damage % are the first upgrades of the new list.

## Done when
- A hit takes the ball's damage off the brick. Brick HP, boss HP and boss pay per level are as `docs/` (from 072) give them.
- Coins are paid per point of HP taken, times the combo, plus the boss's lump sum.
- The hole shows the share of HP lost, for any HP.
- Damage and Damage % exist as upgrades with 072's numbers and are on the web (anywhere connected; ticket 093 lays the web out).
- The standing rules in 078 hold.

## Decided
- See 078. No damage numbers.

## Your call
- Where brick HP is computed (per level data or the round) and how the level scenes' painted HP fits in.

## Pointers
- `src/sim/round.gd` (`hit_brick`), `src/sim/brick.gd`, `src/sim/board.gd`, `src/sim/coins.gd`, `src/sim/tally.gd`.
- `src/content/level_data.gd`, `levels/level_1.tscn` and the others, `data/balance.tres`, `src/sim/balance.gd`.
- `src/level/arena.gd`: the hole.

## Feedback

## Notes
- Brick HP is a float (damage is not rounded). `Round.hit_brick` takes a `damage` (default 1); a ball's contact passes `Round.ball_damage()` = `damage × (1 + damage_percent)`, two new Balance stats moved by the new Damage and Damage % upgrades (072's prices), whose 17 nodes hang off the seed below it (a stand-in for 093). Tally counts `taken` (HP off level bricks, 1 point each) in place of `dents`; the boss's HP pays nothing, its kill pays `boss_pay`. The Summary's Bricks row pays `taken`; the Hits row is gone. A blast now hits once for `explosion_damage`.
- Your call: each level scene exports `front_hp` and `back_hp` (and 072's boss HP and pay); the round computes HP as it builds the board and as it makes each copy (`Board.depth_hp`, `Round._toughen`), the pattern running from the leftmost painted column to the one before the moat. The painted HP is multiplied by it, so the scenes keep painting 1 HP bricks.
- Fx tracks the boss's lost share itself for the lit strip, since a hit no longer takes 1. Damage has a new burst glyph (`UpgradeIcon`) and the BRICKS category until 093 picks colours.
- Tests and fx shots that count a point a brick make the round's level bricks 1 HP first. Verified: `test`, `boot` and `bot check` pass; `shots fx level play_level` run clean. The bot's phases and presets buy no Damage yet (095), so levels 2 and 3 are now far out of their reach.
