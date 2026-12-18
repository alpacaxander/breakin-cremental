---
id: 154
title: An upgrade for +1 coin a brick broken, in the Splitter's place
status: draft
kind: build
parent: 133
blocked_by: [153]
---

## Original ask
> Add an upgrade to increase the payout of coins by 1 per brick broken to replace the normal brick splitter.

## Intent
The splitter brick and its upgrades leave the game. In their place goes an upgrade that adds 1 coin to the pay of each brick broken.

## Done when
- Splitter bricks are gone from the rules, the drawing, the web, the bot and the docs.
- A new upgrade adds 1 coin a copy to each brick broken, and a rules test shows it.
- `docs/design/upgrades.md` and `docs/design/bricks.md` give the change.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- One resource per upgrade (133).

## Your call
- Its name.

## Pointers
- `data/upgrades/splitter_chance.tres`, `splitter_hits.tres`, `splitter_split.tres`, `src/hub/web.tscn`, `src/sim/round.gd` (SPLITTERS), `src/sim/coins.gd`.
- `src/autoload/progress.gd` (GONE: ids of upgrades taken out), `src/debug/phases.gd`, `tests/balance.gd`.
- `docs/design/bricks.md` ("Splitters"), `docs/design/upgrades.md`, `docs/palette.md` (blue is the splitter's).

## Feedback

## Notes
