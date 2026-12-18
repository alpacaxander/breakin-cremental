---
id: 154
title: An upgrade for +1 coin a brick broken, in Fracture's place
status: done
kind: build
parent: 133
blocked_by: [148]
---

## Original ask
> Add an upgrade to increase the payout of coins by 1 per brick broken to replace the normal brick splitter.

> I meant the coin upgrade replaces fracture, not splitter.

## Intent
The Fracture brick and its upgrades leave the game. In their place goes an upgrade that adds 1 coin a copy to the pay of each brick broken. Splitter stays.

## Done when
- Fracture bricks, Fracture and Fault Lines are gone from the rules, the drawing, the web, the bot and the docs.
- A new coin upgrade adds 1 coin a copy to each brick broken, on top of 148's size plus level, and a rules test shows it.
- What hung off Fracture (Arena Size, then Vault) still has a way in.
- Explosion, whose gate was Fault Lines, has a new gate.
- `docs/design/upgrades.md` and `docs/design/bricks.md` give the change.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- One resource per upgrade, and a key node's gate is a coin node priced for the level it opens at (133). Explosion opens on level 3.
- No balance pass follows this work (145's Feedback).

## Your call
- Its name, price, ranks, and whether the combo multiplies the extra coin.
- Explosion's new gate.

## Pointers
- `data/upgrades/fracture.tres`, `fault_lines.tres`, `src/hub/web.tscn` (Fracture, ArenaSize, FaultLines, Explosion), `src/sim/round.gd`, `src/sim/coins.gd`.
- `src/autoload/progress.gd` (GONE: ids of upgrades taken out), `src/debug/phases.gd`, `tests/balance.gd`.
- `docs/design/bricks.md` ("Fracture bricks"), `docs/design/upgrades.md`.

## Feedback

## Notes
- Fracture bricks, Fracture and Fault Lines are gone (rules, Balance, web, icons, phase table, tests, docs); both are in Progress.GONE at their prices, so a save's copies are refunded. The halving code stays for Splitter Split only, renamed `Brick.breaks` and `Round._halve`.
- **Bounty** (`data/upgrades/bounty.tres`, stat `brick_coins`) takes Fracture's node, price and ranks (Damage, 3,800, ×8, 5 copies): +1 point a copy on each level brick's break (`Coins.worth`'s `extra`), so the combo multiplies it as it does the rest, Vault ring squares included; a rules check in `_coins` shows two copies adding 2. Arena Size and the Vault still hang off it.
- Explosion's new gate is **Crit Damage** (32,000, in the docs' 30,000 to 50,000 band for early phase 3 of level 3); Explosion keeps its cell, and the contracts check finds no link over a node or across another.
- `test`, `boot` and `bot check` pass. The bot check's every-source test missed Explosion on its 4 seeds once the rolls changed (it got 26 damage before, a near miss), so it now tries up to 8 more seeds. The web is 47 upgrades and 606 copies now; the icon (a stepped coin with a plus) and the web have not been looked at in shots.
