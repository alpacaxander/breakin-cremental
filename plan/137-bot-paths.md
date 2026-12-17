---
id: 137
title: The bot: upgrade paths by strategy, phases and flags
status: ready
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
