---
id: 148
title: Find why bricks pay unexpected amounts; pay a flat amount a brick by level
status: draft
kind: build
parent: 133
---

## Original ask
> It looks like they are paying enexpected amounts. Investigate this bug and rework it to be a flat value per brick based on level. Level 1 should pay 1 increasing by 1 per level (level 2 pays 2 etc). Create the ticket but mark it as draft for now.

> This means we should make a brick pay 1 per size. (From 153's ask: bricks of 4, 3, 2 and 1 squares.)

## Intent
Bricks pay amounts the user doesn't expect. Find out why, and replace HP-based pay with a flat amount for each brick, set by level: 1 on level 1, 2 on level 2, and 1 more for each level after that.

## Done when
- Notes say what made bricks pay unexpected amounts, with a round that shows it.
- A brick pays its level's flat amount (1 on level 1, 2 on level 2, 3 on level 3), not its HP.
- The HUD counter, the Summary and the bot report show the new pay.
- The docs that describe coins (overview.md "Coins", bricks.md, levels.md, design.md) give the new rule.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided

## Your call

## Pointers
- `src/sim/coins.gd`: the coin formula, the only place a round's pay is decided.
- `src/sim/tally.gd`, `src/sim/combo.gd`, `src/sim/round.gd`: what a hit scores and how a combo pays.
- `src/sim/balance.gd`, `data/balance.tres` (`coins_per_brick`), `levels/level.gd`, `levels/level_*.tscn`.
- `src/level/hud.gd`, `src/level/summary.gd`: where pay is shown.
- `tests/cases/rules.gd`, `tests/cases/level.gd`, `tests/cases/contracts.gd`, `tests/cases/fuzz_logic.gd`: checks on pay.
- `docs/design/overview.md` ("Coins"), `docs/design/bricks.md`, `docs/design/levels.md`.

## Feedback

## Notes
