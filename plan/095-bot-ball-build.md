---
id: 095
title: The bot and the phase table play the ball build
status: done
kind: build
parent: 078
blocked_by: [093, 103]
---

## Original ask
> 72: ... Use this default but keep the mockup around somewhere for later iteration after I get to play with it.

## Intent
The balance bot and the phase table buy and play the new list, so its campaign and stage tables can measure the ball build against 072's model.

## Done when
- `tests/run.sh bot check` passes, and `tests/run.sh bot campaign skill=average rounds=400` runs to the end on the new list.
- The phase table (`src/debug/phases.gd`) holds three phases of the new list per level.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- How the bot picks what to buy.

## Pointers
- `tests/balance.gd`, `src/debug/phases.gd`, `docs/design.md` ("How it is measured").

## Feedback

## Notes
- The phase table is cut from one campaign (`bot campaign skill=average rounds=400`, base 0), split where its stages table ends each stage. Purchases made after a level's first clear (Frag, Frag Damage) go to the next level's stage 1, so the presets' keys hold. Level 3's stages never end, so its stages 2 and 3 are its rounds 1 to 2 and 3 to 6, the last of which owns all 114 copies. `docs/design/upgrades.md` ("Phases") now says this.
- The bot buys the cheapest copy on offer, first in scene order on a tie. That is 072's model's average player, so the buyer is unchanged.
- Fixes: `bot batch` crashed on a round lost at the loss line (its end tally still keyed the cut timer's `time`). The campaign now stops once every copy is bought, since a stuck campaign used to farm until round 400.
- Measured: the campaign clears level 1 on round 6 and level 2 on round 18, then gets stuck on level 3 with everything maxed by round 24. Maxed, level 3 clears 0% for clumsy and average and 5% for good (20 seeds). 096 measures this, and the owner rebalances.
- Clips that read `Phases` or the presets now get the ball build's copies and are not checked: setup_drag, setup_brick, web_buy, web_fill, launch, tb_b3c_spree, ability_pick (it already named the cut Zap and Blast), and shots/store.gd. Checked: test, boot, `bot check`, `bot phases`, and the campaign to its end (124 s).
