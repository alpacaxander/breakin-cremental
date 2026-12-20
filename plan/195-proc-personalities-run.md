---
id: 195
title: "Balance runs: a personality for each proc, compared on income and clears"
status: running
kind: build
blocked_by: [193]
---

## Original ask
> Then I also want a different kind of balance run with personalities the prioritize different kinds of procs. I want different procs to be roughly equivilent in power & effect on income and clear. This should be a new part of balance runs.

## Intent
The balance bot gets a new kind of run: one personality for each proc, each favouring that proc's upgrades. The run reports the personalities side by side, on income (coins a round) and on clearing (rounds to each phase and each level's clear), so it shows whether the procs are roughly equal in power. The run is a standing part of the balance runs. 196 then tunes the procs from it.

## Done when
- A `tests/run.sh bot` command plays one path per proc personality from a fresh save and prints, for each, coins a round and the rounds to each phase and clear per level.
- The comparison also lands in the bot's HTML report (`tests/run.sh bot page`) *(assumed)*.
- `tests/balance.gd`'s header and `CLAUDE.md`'s Commands list the new run.
- `tests/run.sh bot check` and `tests/run.sh test` pass.

## Decided
- Personalities that prioritise different procs.
- Compared on power and on effect on income and on clearing.
- A new, standing part of the balance runs.

## Your call
- The procs, taken as the four: Explosion, Chain Lightning, Frag and Burn *(assumed)*. Splitter is a key node but not a proc.
- How a proc personality buys: its proc's key node and extensions first, and what it does when those are out of reach (as "<category> first" does today).
- Key order for each, which for Burn means a key order of its own, since Burn sits off Combo, not a key.
- Whether these personalities also get phase presets (183's `bot presets`, 184's Admin picker).

## Pointers
- `tests/balance.gd`: `_strategies()`, THE PATHS, `Path`.
- `plan/183-presets-by-personality-and-key-order.md`, `plan/193-damage-and-procs-first.md` (the personalities after 192).
- `docs/design/bricks.md` ("Procs"), `docs/design/upgrades.md` (each proc's upgrades).

## Feedback

## Notes
