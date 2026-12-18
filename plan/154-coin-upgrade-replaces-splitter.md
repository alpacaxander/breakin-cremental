---
id: 154
title: An upgrade for +1 coin a brick broken, in Fracture's place
status: ready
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
