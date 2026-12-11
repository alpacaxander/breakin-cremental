---
id: 013
title: Rebalance upgrade costs and clear targets after tickets 009, 010 and 012
status: done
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
- Changed: level 3's target 12,000 → 18,000, and the first price of the 17 upgrades whose first copy is in level 3's band tripled (Pierce, Wormhole, Gold Brick, Splitter Respawn 1,250 → 4,000; Tough Brick, Zap Range, Blast Size, Black Hole Speed, Valve Cooldown 1,000 → 3,000; Catch, Zap/Blast Damage 1,500 → 4,500; Cannon, Power Efficiency → 6,000; Shockwave, Cannon Pierce → 7,500; Booster Shot → 12,000). Levels 1 and 2 left alone: both already sat in their goals, and level 2's target at 1,750 moved it only 7.9 → 8.5 rounds. Tests' price tables and the docs (levels, upgrades, design, demo-release, devtools, CLAUDE.md) follow.
- Rounds to first clear, 12 average campaigns (bases 0–1,100), mean (range): before (after 009/010/012, old numbers) L1 3.2 (2–6), L2 11.2 (7–17, 8 on level), L3 16.8 (14–22, 5.6 on level: under its 7–16 goal); after L1 3.2, L2 11.2, L3 22.8 (20–29, 11.6 on level, 10–13). Demo ~23 rounds against ~30. Phases at 18,000: 3.2 clears 0–5%, 3.3 70/95/85%.
- Your call: 12 campaigns for before and after (as design.md measured), 8 each for four trials (target 20,000 alone 9.1 rounds on L3; 16,000 with level-3 first prices ×1.5/×2/×3: 8.8/9.4/11.1). Prices move level 3 less than its target; going past 18,000 would push phase 3.3 (~22,200) below "nearly always clears", so reaching ~30 rounds needs more than these two levers.
- `tests/run.sh test` passes (the price tables in state.gd and play_hub_menu.gd now hold the new first prices). One earlier run failed the fx frame-budget check while 14 bot processes shared the CPU; it passed once they were done.
