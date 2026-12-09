---
id: 013
title: Rebalance upgrade costs and clear targets after tickets 009, 010 and 012
status: ready
kind: build
blocked_by: [009, 010, 012]
---

## Original ask
> Add a second ticket that depends on this one to rebalance upgrade cost and clear threshold based on these changes.

("This one" is ticket 012: level 3 keeps bringing in new bricks, and its starting checkerboard starts a little further back.)

Asked whether it should also wait for tickets 009 (level 2 pays 3 keys) and 010 (only the Rear Paddle's boost is lost at the paddle), so one rebalance covers all three:
> Yes.

## Intent
Three tickets change the balance: 012 (level 3 keeps bringing in new bricks, and its checkerboard starts further from the paddle), 009 (level 2's first clear pays 3 keys) and 010 (Black Hole and Shockwave boosts are kept at the paddle; only the Rear Paddle's is lost). Together they change what a round pays and how soon it clears. Once all three are in, rebalance the upgrade costs and the clear targets so the demo's progression holds its goals again.

## Done when
- The clear targets and the upgrade costs are retuned against bot runs made after tickets 009, 010 and 012.
- The demo's progression is measured with bot campaigns, as `docs/design.md` "Where it stands" measures it, and Notes give rounds to first clear each level, before and after.
- The docs that hold the numbers are updated: the target in `docs/design/levels.md`, the costs in `docs/design/upgrades.md`'s upgrade list, and the measured figures in `docs/design.md` and `docs/design/upgrades.md` ("What the bot measured").
- `tests/run.sh test` passes.

## Decided
- It runs after tickets 009, 010 and 012, so one rebalance covers all three.
- What to rebalance: upgrade costs and the clear threshold.

## Your call
- Which levels' targets and which upgrades' costs change.
- How many seeds and campaigns are enough to trust the numbers.

## Pointers
- `plan/009-level-2-pays-3-keys.md`, `plan/010-only-rear-paddle-boost-lost.md`, `plan/012-level-3-keeps-coming.md` — their Notes give what each changed and the bot's figures after it.
- `docs/design.md` — "Where it stands" and the demo's round goal (~30 rounds).
- `docs/design/upgrades.md` — the phase table, "What the bot measured" and every upgrade's cost.
- `data/upgrades/*.tres` — `first_cost` and `growth`.
- `levels/level_*.tscn` — each level's `target`.
- `src/debug/phases.gd`, `tests/balance.gd` — the phase table and the bot; `CLAUDE.md` "Commands" lists the bot runs.

## Feedback

## Notes
