---
id: 137
title: The bot: upgrade paths by strategy, phases and flags
status: done
kind: build
parent: 133
blocked_by: [136]
---

## Original ask
> The balance bot should be about making charts of capabilities, expected outcomes based on performance with different upgrade paths & strategies. Identify weakpoints where it is too long or two quick to go through a phase. Identify where there are gaps between upgrade costs where players are not regularly getting upgrades.

> also find what upgrades or options of upgrades a bot has at certain phase changes.

## Intent
Chain 136's samples into paths: from a fresh save, sample the current upgrades, take the median pay, spend it by a strategy, repeat, playing whichever unlocked level pays more a round. Each path marks where each level's phases start and end, what was owned, on offer and affordable at each change, and raises flags where the pace is off.

## Done when
- Paths run for each strategy in 133: cheapest first, best value, save up for the next unlock, one category first, and each order of key choices.
- Each path records, round by round: level played, coins and gold, distance, damage by source, what was bought; and the rounds where each level's phase 1, 2 and 3 start and end by 133's definitions.
- At each phase change it records the nodes owned, on offer and affordable.
- Flags: a phase outside its band (133's pace), more than 2 rounds in a row with nothing bought, a level overtaken too early or too late, a stat at its ceiling early, the round 1 check missed.
- Written as JSON for 138; a text summary prints too. Paths run their samples in parallel.

## Decided
- See 133 ("Phases", "The bot").

## Your call
- How "best value" measures power, how "save up" picks its target, the seeds a step, and the bands for levels 2 and 3 from 133's ×0.77 rule.

## Pointers
- `tests/balance.gd` (136's sampler; `_price`, `HubWeb.buyable` for what the web offers).
- `src/hub/web.gd`, `src/hub/web.tscn`, `src/autoload/progress.gd` (ranks, `stat`, `snapshot`).

## Notes
- `tests/balance.gd`: mode `paths` (keys `strategy=`, `rounds=` cap 150, `seeds=` 11 a step), with 8 paths: best value, save up, damage/speed/procs/survival first, and cheapest first for each order of the key nodes (the others take keys by key price). All live paths' samples of a round go in one batch: `_batch` now spreads `[level, ranks, seed]` units over the workers (index modulo the count) and `_sample` uses it too. Each round the path takes each sampled level's median round (by coins), plays the one paying more (or the top level if its round clears it), banks, then spends through the real web; phases come from the median rounds (a killed boss counts as damaged), overtaken = N+1's median round pays more than the median of N's clearing rounds. JSON `tests/out/bot/paths.json` `{paths: [{name, rounds, phases, changes, flags}], bands}`; `bot check` gains a 3-round path.
- Your call: best value is measured: each round it also samples one more copy of the 5 cheapest it could pay for after a round like the last, on the same seeds, and buys the most coins a round per coin (with no gain shown, the cheapest). Save up targets the cheapest unowned node on offer; it and "<category> first" save at most 3 rounds of pay (`SAVE`) for what they want, else buy the cheapest: with no cap, speed and damage first stalled 50+ rounds at 70 coins a round. Seeds a step: 11 (odd, so the median is one round). Bands: level 1's × 0.77 per level, rounded, which is design.md's table. Overtake wanted between 25% and 75% of N+1's phase 1; "ceiling" flags an upgrade of more than 1 copy maxed before the last level unlocks.
- Full run: about 5 minutes on 16 CPUs; on the ball build's numbers every path clears all 3 levels in 18 to 54 rounds, level 1's phase 1 lasts 2 to 6 rounds, and N+1 overtakes N on its first round, so most flags fire (143's work). Docs: CLAUDE.md commands, architecture.md's bot row, design.md's "How it is measured". No look to see in the game.
