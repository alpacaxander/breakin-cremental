---
id: 149
title: Damage as the web's seed; Damage % at level 2 phase 2, Ball Speed at level 2 phase 3
status: done
kind: build
parent: 133
---

## Original ask
> Percent damage should be phase 2 level 2
> Ball speed should phase level 2 phase 3
> Damage should be seed upgrade.

## Intent
Damage becomes the web's seed node, the one owned or offered first. Damage % comes in at level 2 phase 2 and Ball Speed at level 2 phase 3. Like every placement, they're held there by price or by the node they hang off.

## Done when
- Damage is the seed (`is_seed`) in `src/hub/web.tscn`, and the web still reaches every node.
- Damage % and Ball Speed are priced, from estimates, for level 2 phase 2 and level 2 phase 3. The bot check of where they are bought waits for a later rebalance.
- `src/debug/phases.gd` and the Admin presets still hold on the new web (contracts pass), and `docs/design/upgrades.md` gives the new places.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- One resource per upgrade (133).

## Your call
- Where Paddle Speed, today's seed, goes, and what hangs off what.
- Whether a price, a gate or both hold each node back.

## Pointers
- `src/hub/web.tscn` (`is_seed`, links), `data/upgrades/damage.tres`, `damage_percent.tres`, `ball_speed.tres`, `paddle_speed.tres`.
- `src/debug/phases.gd`, `tests/balance.gd` (`bot paths`), `plan/mockups-ball/r/147-1-web-as-built.html` (where each node is bought today).
- `docs/design/upgrades.md`.

## Feedback
- "149: a" (asked: build the web change now with Damage % and Ball Speed priced from estimates and leave the bot check for a later rebalance; rebalance level 2 inside 149; or a separate balance ticket first). Build the planned web change in the Notes now; no balance pass (145's Feedback).

## Notes
- **Blocked: on main (d12b18e) the best-value path never gets to level 2 phase 3, so the run can't place Ball Speed there.** A baseline `bot paths strategy="best value"` (150 rounds, 11 seeds, `tests/out/bot/base149.json`) stays on level 1 for all 150 rounds. Level 1's rounds pay about 470 to 690. Level 2's median round pays 115 at round 30 and 597 at round 150, so level 2 never overtakes level 1. Level 2's phase 2 starts at round 85, and its phase 3 never comes. Flags: level 2 phase 1 lasted 62 rounds (8 to 15 wanted), and from round 59 nothing is bought for 3 to 6 rounds at a time. 151, 152 and 153 changed play with no paths rerun (153: "No bot rerun"). Prices or gates can't place a node in a phase the path never reaches.
- Planned web change, not built: Damage becomes the seed at (0, 0), and the whole web moves by (0, -2), so the layout is the same and only moved. Paddle Speed hangs off Damage. The Guide hangs off Paddle Size instead of Ball Speed, so the Guide and Multiball (level 2 phase 2 today) don't wait on Ball Speed. Damage % and Ball Speed are held back by their first price only.
- **Question:** should this ticket also rebalance level 2 so the path reaches its phase 3 (more than this ticket asks for: roughly a 145-sized pass after 151 to 153)? Or should a separate balance ticket run first, with 149 waiting on it? Or should I build the web change now, price Damage % and Ball Speed from estimates, and leave the bot check of their placements until after that rebalance?
- **Built (Feedback "a").** Damage is the seed at (0, 0) and first in `web.tscn`. The whole web moved by (0, -2) and Paddle Speed hangs off Damage. The Guide hangs off Paddle Size now, not Ball Speed, so the Guide and Multiball don't wait on Ball Speed. O3's pulse is on Damage (`hints.gd`). The tests, the hub shots and the docs (upgrades.md, art.md, design.md) follow.
- **Prices, estimated against today's level 2 buys, with no bot check:** Damage % costs 1,200 at first (was 500), about where Multiball (2,500) and the Return Lane (1,500) are bought in level 2 phase 2. Ball Speed costs 4,000 at first (was 20; growth stays ×6), next to Bounty and Shove (3,800), which open level 2 phase 3. Price alone holds both back, with no gate.
- **Phase table:** level 1 opens Damage then Paddle Speed now, and its Ball Speed and Damage % copies came out by hand. Level 2's copies are unchanged. Cut it again from `bot paths` after the next balance pass. `tests/run.sh test`, `boot` and `bot check` pass.
