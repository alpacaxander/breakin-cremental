---
id: 082
title: Cut Catch, the Guide, the Rear Paddle, Combo Reach and Pierce
status: done
kind: build
parent: 078
blocked_by: [081]
---

## Original ask
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

> 75: I don't like the concept of the overkill. Scrap it.

> Keys are still good as a gate for certain mechanics.

## Intent
The rest of what the 072 list drops: Catch, Guide and Guide Bounces, the Rear Paddle, Combo Reach, and Pierce, which 072 turned into Overkill, now scrapped too *(assumed: Pierce goes rather than returning)*.

## Done when
- None of them is left in the game, the save, the HUD, the effects, the cues, the hints, the Admin panel, the bot or the tests.
- An old save with those ranks, or with key nodes whose mechanic was cut, still loads, with their coins refunded by the save refund rule if it covers them.
- The standing rules in 078 hold.

## Decided
- See 078. Keys stay; only key nodes whose mechanic is cut go.

## Your call
- How an old save's cut ranks are handled, within today's refund rule.

## Pointers
- `src/autoload/progress.gd`: the save, the refund rule.
- `src/sim/round.gd` (CATCH, PIERCE), `src/sim/paddle.gd`.
- `src/level/arena.gd` (the guide), `src/hub/web.tscn`, `src/hub/upgrade_node.gd`, `src/hub/level_dialog.gd`.
- `docs/demo-release.md`: the save refund rule.

## Feedback

## Notes
- Cut the five from the rules, Balance, the web (14 nodes; PaddleSize2, PaddleSpeed2 and PaddleSize5 relinked or moved so every old save still reaches the seed), icons, arena, effects, cues (3 wavs and their generator lines), hints (the arena place, LAUNCHED and connect_round with them), the `catch` input, the bot, the tests and the docs. Ball.boost stays, marked ponytail, for a speed proc or the Return Lane. Key node stand-in in the tests is now Multiball.
- Your call: an old save's cut ranks are refunded at their per-copy prices through `Progress.GONE`, and its cut nodes are dropped like any missing node; state.gd checks a save holding all five.
- The bot now launches a held Spare Ball (it hung before, cut or not). Not fixed, out of scope: `bot batch` dies on a round that ends `line` (`ends` in `_batches` has no `line` key), as at HEAD.
- Broken by the cut, not fixed: clips `catch`, `pierce`, `rear_paddle`, `mechanic` and `tb_b6b_volley`; shots `items` and `play_guide` deleted.
