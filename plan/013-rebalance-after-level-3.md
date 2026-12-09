---
id: 013
title: Rebalance upgrade costs and level 3's clear target after level 3's changes
status: ready
kind: build
blocked_by: [012]
---

## Original ask
> Add a second ticket that depends on this one to rebalance upgrade cost and clear threshold based on these changes.

("This one" is ticket 012: level 3 keeps bringing in new bricks, and its starting checkerboard starts a little further back.)

## Intent
Ticket 012 changes how level 3 plays: new bricks keep arriving for the whole round, and the checkerboard starts further from the paddle. That changes what a round pays and how soon it clears. Once it is in, rebalance the upgrade costs and the clear target so the demo's progression holds its goals again.

## Done when
- Level 3's clear target and the upgrade costs are retuned against bot runs made after ticket 012.
- The demo's progression is measured with bot campaigns, as `docs/design.md` "Where it stands" measures it, and Notes give rounds to first clear each level, before and after.
- The docs that hold the numbers are updated: the target in `docs/design/levels.md`, the costs in `docs/design/upgrades.md`'s upgrade list, and the measured figures in `docs/design.md` and `docs/design/upgrades.md` ("What the bot measured").
- `tests/run.sh test` passes.

## Decided
- It runs after ticket 012.
- What to rebalance: upgrade costs and the clear threshold.

## Your call
- Which levels' targets and which upgrades' costs change. The ask names level 3's changes, so start there *(assumed)*.
- How many seeds and campaigns are enough to trust the numbers.

## Pointers
- `plan/012-level-3-keeps-coming.md` — its Notes give the bot's figures after the change.
- `docs/design.md` — "Where it stands" and the demo's round goal (~30 rounds).
- `docs/design/upgrades.md` — the phase table, "What the bot measured" and every upgrade's cost.
- `data/upgrades/*.tres` — `first_cost` and `growth`.
- `levels/level_3.tscn` — `target`.
- `src/debug/phases.gd`, `tests/balance.gd` — the phase table and the bot; `CLAUDE.md` "Commands" lists the bot runs.

## Feedback

## Notes
