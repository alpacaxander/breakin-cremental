---
id: 148
title: Find why bricks pay unexpected amounts; a brick pays its size plus its level
status: draft
kind: build
parent: 133
---

## Original ask
> It looks like they are paying enexpected amounts. Investigate this bug and rework it to be a flat value per brick based on level. Level 1 should pay 1 increasing by 1 per level (level 2 pays 2 etc). Create the ticket but mark it as draft for now.

> This means we should make a brick pay 1 per size. (From 153's ask: bricks of 4, 3, 2 and 1 squares.)

> Size(1-4) + level(1, 2, 3, etc). Combo still multiplies the pay. Remove boss lump sum, only key from boss.

## Intent
Bricks pay amounts the user doesn't expect. Find out why. Then replace pay by HP with a flat amount for each brick: its size (1 to 4) plus its level (1, 2, 3 ...). The combo still multiplies it. The boss pays no lump sum: beating it pays only the key.

## Done when
- Notes say what made bricks pay unexpected amounts, with a round that shows it.
- A broken brick pays its size plus its level, times the combo, whatever its HP. Today every brick is size 4, so level 1 pays 5 a brick; 153 brings in the other sizes.
- Killing the boss pays no coins; the first clear still pays 1 key.
- The HUD counter, the Summary and the bot report show the new pay.
- The docs that describe coins (overview.md "Coins", bricks.md, levels.md, design.md) give the new rule, and levels.md's guideline on the boss's lump sum is gone.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Pay = size + level: "Size(1-4) + level(1, 2, 3, etc). Combo still multiplies the pay. Remove boss lump sum, only key from boss."
- No balance pass follows this work (145's Feedback).

## Your call
- What an explosive brick's or a Vault ring's piece counts as for size, and whether damage on a brick left unbroken pays anything *(assumed: only the break pays)*.

## Pointers
- `src/sim/coins.gd`: the coin formula, the only place a round's pay is decided.
- `src/sim/tally.gd`, `src/sim/combo.gd`, `src/sim/round.gd`: what a hit scores and how a combo pays.
- `src/sim/balance.gd`, `data/balance.tres` (`coins_per_brick`), `levels/level.gd`, `levels/level_*.tscn`.
- `src/level/hud.gd`, `src/level/summary.gd`: where pay is shown.
- `tests/cases/rules.gd`, `tests/cases/level.gd`, `tests/cases/contracts.gd`, `tests/cases/fuzz_logic.gd`: checks on pay.
- `docs/design/overview.md` ("Coins"), `docs/design/bricks.md`, `docs/design/levels.md`.

## Feedback

## Notes
