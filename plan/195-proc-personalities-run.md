---
id: 195
title: "Balance runs: a personality for each proc, compared on income and clears"
status: done
kind: build
blocked_by: [193]
---

## Original ask
> Then I also want a different kind of balance run with personalities the prioritize different kinds of procs. I want different procs to be roughly equivilent in power & effect on income and clear. This should be a new part of balance runs.

## Intent
The balance bot gets a new kind of run: one personality for each proc, each favouring that proc's upgrades. The run reports the personalities side by side, on income (coins a round) and on clearing (rounds to each phase and each level's clear), so it shows whether the procs are roughly equal in power. The run is a standing part of the balance runs. 196 then tunes the procs from it.

## Done when
- A `tests/run.sh bot` command plays one path per proc personality from a fresh save and prints, for each, coins a round and the rounds to each phase and clear per level.
- The comparison also lands in the bot's HTML report (`tests/run.sh bot page`) *(assumed)*.
- `tests/balance.gd`'s header and `CLAUDE.md`'s Commands list the new run.
- `tests/run.sh bot check` and `tests/run.sh test` pass.

## Decided
- Personalities that prioritise different procs.
- Compared on power and on effect on income and on clearing.
- A new, standing part of the balance runs.

## Your call
- The procs, taken as the four: Explosion, Chain Lightning, Frag and Burn *(assumed)*. Splitter is a key node but not a proc.
- How a proc personality buys: its proc's key node and extensions first, and what it does when those are out of reach (as "<category> first" does today).
- Key order for each, which for Burn means a key order of its own, since Burn sits off Combo, not a key.
- Whether these personalities also get phase presets (183's `bot presets`, 184's Admin picker).

## Pointers
- `tests/balance.gd`: `_strategies()`, THE PATHS, `Path`.
- `plan/183-presets-by-personality-and-key-order.md`, `plan/193-damage-and-procs-first.md` (the personalities after 192).
- `docs/design/bricks.md` ("Procs"), `docs/design/upgrades.md` (each proc's upgrades).

## Feedback

## Notes
Built in 3c31b35 (`tests/balance.gd` +117 −15, the report page's template +16, a new gallery page `plan/mockups-ball/r/195-1-bot-report.html` with its index line, CLAUDE.md's Commands).

- **What:** `tests/run.sh bot procs` plays one path per proc personality from a fresh save (`_procs`, pick `proc`) and prints THE PROCS (`_compare`): per level the round each phase starts (phase 3 is the clear), the mean coins a round it played there and each proc's share of that level's damage. Its JSON is `tests/out/bot/procs.json`; `bot page from=procs to=<page>` draws it. The report page (all runs, 138's template) gains a table under Strategies with the same columns, procs as explosion · lightning · frag · burn % in their colours. `bot check` checks the personalities' setup (its own upgrades, gates, keys). 219 s at 16 workers.
- **Your call:**
  - The procs are the four (Explosion, Chain Lightning, Frag, Burn); a proc's upgrades are those whose icon draws its glyph (`UpgradeIcon.ICON`, the "mechanic" of upgrades.md), so Payload and Arcs count and Splitter doesn't. `PROCS` in balance.gd names them with their damage source.
  - Buying: the cheapest copy of its proc's upgrades, or the first copy of a node on the web's way from the seed to them (its gates: Crit Damage, Crit, Damage %, Boss Damage for Explosion; Combo Window, Combo, Boss Damage for Chain Lightning; Combo Damage, Combo, Boss Damage for Frag; Combo, Boss Damage for Burn), within SAVE rounds of pay, else the cheapest, as "<category> first". A keyed proc chases its gates only once a key is in hand: a first try chased them from round 1, so Explosion saved for Damage % and Crit on level 1 and cleared it at 30 against 16, the gate's place and not the proc's power. Now the three keyed personalities play level 1 alike (1 / 17 / 28) and part at the first key.
  - Keys: its own key node first, then Splitter (no proc's), then the other procs' in today's order. Burn has no key, so its order is Splitter, then today's (Chain Lightning, Explosion, Frag). Only the second key (level 2's clear) is spent in play, so each keyed personality gets its proc + Splitter, and Burn gets Splitter + **Chain Lightning** on level 3, a confound: lightning is 23% of Burn's level 3 damage.
  - Presets: yes, `bot presets` now also plays the four, each in its own key order, so the Admin picker lists them from the next presets run. phases.json was not regenerated here (172 paths, about 47 min); 196 reruns presets after its tuning anyway.
- **Ran:** `bot procs` (11 seeds a step, at most 150 rounds), `test` and `bot check` pass.

| Personality | L1 phases 1 / 2 / 3 | L1 coins a round | L2 phases | L2 coins a round | L3 phases | L3 coins a round | Last clear | Proc's share of damage, L2 / L3 | Its key / proc copies bought |
|---|---|---|---|---|---|---|---|---|---|
| explosion first | 1 / 17 / 28 | 616 | 29 / 44 / 74 | 7,054 | 75 / 77 / 100 | 47,987 | round 100 (163 copies) | 10% / 6% | key round 35; Explosion Damage ×9, Size ×2, Cluster 58, Payload 66 |
| chain lightning first | 1 / 17 / 28 | 628 | 29 / 44 / 66 | 6,163 | 67 / 87 / 102 | 79,834 | round 102 (165) | 29% / 50% | key round 29, level 1's clear |
| frag first | 1 / 17 / 28 | 779 | 29 / 39 / 50 | 7,272 | 51 / 51 / 68 | 33,302 | round 68 (130) | 9% / 41% | key round 46, after Combo Damage (45), 17 rounds into level 2 |
| burn first | 1 / 13 / 16 | 916 | 17 / 32 / 40 | 5,321 | 41 / 55 / 70 | 55,821 | round 70 (161) | 4% / 26% (+23% lightning) | Burn round 19, Combo round 7 |

- **First reading for 196:** the procs are not equal. Frag clears fastest (68) with the fewest copies; Explosion and Chain Lightning are slowest (100, 102). Explosion is weak everywhere: 6 to 10% of the damage even with Cluster and Payload, and its key waits for its gate, Crit Damage (key bought round 35, 6 rounds into level 2). Chain Lightning does half of level 3's damage and earns the most there (80k a round) but sits 15 rounds in level 3's phase 2 (87 to 102): it farms bricks well and hurts the boss little, so lightning's damage to the boss is the first thing to look at. Burn's lead on level 1 (clear at 16, not 28) is Combo, its gate, bought on round 7; the keyed three have no proc on level 1. Coins a round is a mean over the rounds played on a level, so a path that clears a level fast (Frag on level 3) has fewer, earlier rounds in it and a lower mean.
- **For the owner:** the gallery's index has 195-1 and STATUS "195": "done", not yet republished to the gallery artifact. The 138 page's template gained the table, so 143/145/165's pages, made from older copies, don't show it.
