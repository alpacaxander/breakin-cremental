---
id: 081
title: Cut the special bricks and their placement
status: done
kind: build
parent: 078
blocked_by: [080]
---

## Original ask
> Cut gold brick

> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

## Intent
The 072 list drops the special bricks: Gold, Tough, Splitter, Booster, Knockback, Black Hole (and the Wormhole), Cannon (and its shots and Booster Shot), the Bumper and Refresh left from Setup, the placeables, and the placing of kinds by counts and chances. Every level brick is plain. Their upgrades go with them. Split and Shove come back later as procs (ticket 091), so the knockback's push may stay if Shove can use it *(assumed)*.

## Done when
- No special brick kind, placement by count or chance, placeable or their upgrades are left in the game, the HUD, the effects, the cues, the hints, the Admin panel, the bot or the tests.
- The web holds no node for them and stays connected.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- What of the chain's delay (fuses, `CHAIN_DELAY`) and the knockback's push to keep for the procs and Shove.

## Pointers
- `src/kinds/`, `data/kinds/`, `data/upgrades/`.
- `src/sim/round.gd` (BUILDING step 2, CHAINS, BLACK HOLES, SHOTS, KNOCKBACK), `src/sim/layout.gd`.
- `src/level/arena.gd`, `src/level/fx/fx.gd`, `src/autoload/sfx.gd`, `src/autoload/hints.gd`.
- `src/hub/web.tscn`, `src/debug/admin.gd`, `src/debug/phases.gd`, `tests/balance.gd`.

## Feedback

## Notes
- Cut src/kinds, data/kinds, Layout, Shot, the 16 upgrades (refunded in Progress.GONE), placement by count and chance, gate bricks, Black Holes, Cannons, Refresh, the ItemViews layer and nine cues; every brick is a plain Brick (`boss` flags the boss), Tally.broken is a count, Round.new(board, stats, seed). The web keeps 30 nodes, relinked (SpareBall2, Multiball, SpareBall3, Guide4 moved); Phases.ADDS rebuilt; level 3's painted gold tiles are plain.
- Your call: fuses and CHAIN_DELAY are cut (procs set their own step in 085/089); knock_back and its carry stay, marked ponytail for Shove (091), and so does the knockback_brick cue, which audio.md keeps for Shove. Knockback Distance/Freeze go.
- No key node is left (the Black Hole was the only one) until Chain Lightning (086): keys are still paid; the hub keys hint is dormant and the summary key hint points at nothing, both marked ponytail.
- test, boot, bot check and the touched shot lists pass. Clips that use the cut API (most through tests/clips/_kit.gd) are broken, not fixed: _kit and so every clip on it, black_hole_hold, black_hole_release, booster, cannon, splitter, gold_break, wormhole, mechanic, setup_brick, setup_drag, l3_chaos, cash_out_l3, combo_peak, first_clear, fresh_l2, hand, retry, level_columns, level_checkerboard, tb_b1b_tens, tb_b1d_l1/l2/l3, tb_b2b_one_take, tb_b5b_climb, tb_b6b_hole, tb_b6b_volley, web_key, web_fill.
