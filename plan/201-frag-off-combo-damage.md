---
id: 201
title: Frag's key node moved off Combo Damage
status: done
kind: build
blocked_by: [200]
---

## Original ask
> Use suggested, mark as ready

The suggestion, from 196's finding: frag first clears fastest (round 68) because of its path, not Frag. Its key node hangs off Combo Damage (and Combo Damage off Combo), so chasing its gate buys strong non-Frag upgrades, and it buys nothing for Frag until its key at round 46; six Frag number changes didn't move it. The planner suggested a ticket for "Frag's key node moved off Combo Damage".

## Intent
On the upgrade web, Frag hangs off a different gate, so that reaching Frag no longer means buying Combo and Combo Damage, and frag first's pace measures Frag rather than its gate.

## Done when
- In `src/hub/web.tscn`, Frag links to a new gate node, not Combo Damage; its extensions (Magazine, Frag Damage, Shards) still hang off it; the web stays valid (`tests/cases/contracts.gd`).
- `docs/design/upgrades.md` (Rules: the key nodes' gates; the mechanics-by-level table) names Frag's new gate.
- `tests/run.sh bot procs` is rerun: the Notes give frag first's clears before and after, against the other three and 196's band. `tests/run.sh bot presets` is rerun at the end and `src/debug/phases.json` regenerated.
- `tests/run.sh test` passes and `tests/run.sh shots hub` shows the web laid out cleanly.

## Decided
- Frag's key node moves off Combo Damage.

## Your call
- Which node becomes Frag's gate, and where Frag and its extensions sit on the web. The docs place Explosion's and Frag's gates at prices for early phase 3 of level 3 (about 30,000 to 50,000 coins); keep to that or say why not.

## Pointers
- `src/hub/web.tscn` (the `Frag` node, `links`, `cell`), `src/hub/web.gd`.
- `docs/design/upgrades.md` ("Rules": No hard lockouts, the web's layout; "Mechanics by level").
- `plan/196-procs-roughly-equal.md` (Notes), `plan/195-proc-personalities-run.md`.

## Feedback

## Notes
Built in 919c2a0 (`src/hub/web.tscn`, upgrades.md, two test tables, `src/debug/phases.json` regenerated).

- **The new gate: Booster Speed** (15,000, Hits). The way to it, Return Lane 900 + Booster 10,000 + Booster Speed 15,000 = 25,900 past Boss Damage, costs what Combo Damage's did (Combo 800 + Combo Damage 25,000 = 25,800), so Frag goes on sale at the same pay as before. Only the gate's kind changed: boosters and their speed instead of a damage multiplier. Combo is still bought by every path on level 1.
- **On the gate's price:** I didn't keep the docs' 30,000 to 50,000. No node outside Frag's and Explosion's own extensions has a first price there; Combo Damage's 25,000 was the closest, and Explosion's gate, Crit Damage, is 8,000 (14,000 for its way) since 185. upgrades.md ("No hard lockouts") now gives the real prices and costs of the two ways.
- **Placement:** Frag is at (6, −4), one slot right of Booster Speed, above Bounty. Frag Damage is at (6, −6) and Magazine at (8, −6), both off Frag. Shards is at (10, −6) and now hangs off Magazine, since there was no third free slot next to Frag (as Payload hangs off Cluster). Shards now needs a Magazine copy (30,000) before it can be bought. The Vault moved one slot down to (10, −2), still off Arena Size, to make room. The bottom-right slots Frag used are now empty. The web's bounding box is unchanged, so the opening fit is the same.
- **Before / after** (`bot procs`, 11 seeds a step; the start rounds of phases 1 / 2 / 3, where 3 is the clear; the before run reproduced 200's numbers exactly):

| Personality | L1 | L2 before | L2 after | L3 before | L3 after | Last clear before | after |
|---|---|---|---|---|---|---|---|
| explosion first | 1 / 17 / 28 | 29 / 40 / 50 | 29 / 40 / 50 | 51 / 51 / 61 | 51 / 51 / 61 | 61 (149) | 61 (149) |
| chain lightning first | 1 / 17 / 28 | 29 / 36 / 38 | 29 / 36 / 38 | 39 / 52 / 52 | 39 / 52 / 52 | 52 (113) | 52 (113) |
| frag first | 1 / 17 / 28 | 29 / 39 / 47 | 29 / **43 / 48** | 48 / 50 / 55 | **49 / 54 / 59** | 55 (132) | **59 (134)** |
| burn first | 1 / 17 / 28 | 29 / 32 / 47 | 29 / 32 / 47 | 48 / 48 / 48 | 48 / 48 / 48 | 48 (112) | 48 (112) |

  Frag first now owns Frag by round 43 (at level 2's phase 2) and the Booster by 39; before, it held the key until about round 46. Frag's share of the damage: L2 3% → **13%**, L3 29% → 28%. Its share of the boss's damage: L2 2% → 8%, L3 10% → 10%. It now clears later: Combo Damage was what made it fast, as 196 suspected. It also plays level 1 longer (38 rounds against 33; level 1, with Combo, paid it up to 7,700 a round at rounds 30 to 38) while it saves up for the Booster.
- **Frag first against 196's band:** clears are within it. L1 is 28 for all four. The L2 clear's mean is 45.75; frag is +5% (explosion +9% to lightning −17%). The L3 clear (the last clear) mean is 55; frag is +7% (explosion +11% to burn −13%). Coins a round: L2 mean 8,027, frag **+27%** (10,161); L3 mean 39,751, frag −8% (36,572); **L1 mean 675, frag +45% (981), outside ±⅓**. That is the extra level 1 farming with Combo above. It was +25% (779) before.
- **The presets for the other strategies:** in today's key order (Chain Lightning, Explosion, Frag, Splitter) none changed. I checked with a clean `bot paths` at 802f4b3 against the new presets, and every strategy's phases are identical: best value 36, save up 32, damage and procs first 75, hits first 42, income first 38, control first 74, cheapest 44. Frag is their third key and none of them reaches it before the last clear. In the other key orders only the ones with Frag early moved. Cheapest (24 orders, clean before) is +5 with Frag as the first key (50 → 55, 56 → 61, 53 → 58), 0 to +3 with Frag second and 0 to +2 with it third. Against 198's presets, which are older than 200's lightning rule, orders with Frag first are now slower for every strategy: best value 46.7 → 49.3 on average, save up 45.3 → 47.7, hits 57.3 → 64.3, control 93.3 → 102.7, damage and procs first 107.3 → 129.7, income 46.7 → 47.3. Orders with Frag third or fourth got 2 to 11 rounds faster, but that comes from 200, not from this ticket. Over all 24 orders, last clears: best value 36 to 52, save up 26 to 52, damage and procs first 69 to 150, hits first 42 to 66, income first 34 to 50, control first 72 to 110, cheapest 42 to 61.
- **Ran:** `bot procs` before (cached) and after (143 s), `bot check`, `bot presets` once at the end (172 paths, 1,798 s), a clean `bot paths` at 802f4b3 in a scratch worktree for the before, and `test`, which passes. Two test edits: `play_hub_menu.gd` DRAWN gets the new cells and links in the new scene order (Magazine before Shards), and `hub.gd`'s far-row check uses Lightning Damage, since Magazine no longer sits on the bottom row.
- **Shot:** `tests/out/shots/hub/maxed.png` (from `tests/run.sh shots hub`). The Frag group (Frag, Frag Damage, Magazine, Shards) sits in the top row right of the Booster group, between it and the Income group, with no crossings. The links were checked by `contracts.gd`.
- **For the owner:**
  - Frag now sits in the Hits arm, among the boosters, and the Vault has moved. Is a proc behind the booster readable? Nobody has seen the web laid out this way in motion.
  - Shards now hangs off Magazine, so its gold waits for 30,000 coins of Magazine. If Shards should stay one link from Frag, the web needs another free slot by Frag. One way is to move Arena Size's arm one column right.
  - The docs' "30,000 to 50,000" for the level 3 gates was already off for Explosion (Crit Damage 8,000). If the level 3 key nodes should really wait for early phase 3 of level 3, it's a pricing pass on Crit Damage and Booster Speed, which would also move every strategy that buys them.
  - Frag first's level 1 coins a round is outside the band (+45%), because the bot farms level 1 with Combo while it saves for the Booster. That is the bot's choice of level, not Frag's strength.
