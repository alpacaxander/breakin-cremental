---
id: 196
title: "Procs retuned to roughly equal power, income and clears"
status: done
kind: build
blocked_by: [194, 195]
model: opus
---

## Original ask
> I want different procs to be roughly equivilent in power & effect on income and clear.

See 195's Original ask.

## Intent
Using 195's proc-personality run, the procs are retuned so no proc is clearly stronger or weaker than another. Each personality should earn about the same coins a round and clear each level in about the same number of rounds.

## Done when
- In 195's run, every proc personality lands within a stated band of the others on coins a round and on rounds to each level's clear. The band goes in the Notes with the before and after numbers.
- The docs give every changed number (`docs/design/bricks.md`, `docs/design/upgrades.md`).
- `tests/run.sh bot presets` is rerun on the result, so the presets match the new balance.
- `tests/run.sh test` passes.

## Decided
- The procs roughly equal in power, income and clearing.
- 194's explosive changes come first.

## Your call
- What "roughly" is (the band).
- Which levers to move: chances, proc shares, damage upgrades, prices.

## Pointers
- `plan/195-proc-personalities-run.md` (Notes: the run and its first numbers), `plan/194-rebalance-explosive-bricks.md`.
- `data/upgrades/` (each proc's files), `docs/design/bricks.md` ("Procs"), `docs/design/upgrades.md`.

## Feedback

## Notes
Built in 38dc29c (14 files, +40 −37: six data files, the docs, `tests/balance.gd` +8 −5, three test tables, `src/debug/phases.json` regenerated).

- **The band (my call):** each level's clear round within **±20% of the four personalities' mean**; coins a round within **±⅓ of the mean**. Coins a round is the mean over the rounds a path played on a level, so a path that clears fast has fewer, cheaper rounds in it (Frag on level 3) and it is the looser measure. Run-to-run noise from changes that touch nothing a path does is about ±3 to 5 rounds.
- **Levers moved** (old → new):
  - Explosion's chance 5% → **10%** (`explosion.tres`; the brick kinds now add up to 27%).
  - Explosion's start share 50% → **150%** of the hit (`balance.tres` `explosion_damage`); the other procs stay at 50%. Its bricks are rare and need breaking first.
  - Explosion Size 20,000 → **8,000**, Cluster 25,000 → **12,000**: one-offs that make blasts reach past the moat to the boss, bought earlier.
  - Explosion Damage 15,000 → **30,000** (Frag Damage's band): at 15,000 the explosion personality poured every round's pay into copies that don't touch the boss.
  - Lightning Damage +25% → **+50%** a copy, growth ×1.4 → **×1.6** (first copy still 1,200): fewer, bigger copies.
  - Frag and Burn: unchanged (see "Tried").
- **A bot fix:** a proc personality now chases its gates only once its proc's unlock is in reach: a key in hand, as before, or, for Burn, Burn's price within SAVE rounds of pay (`_want`, `_procs` puts the unlock first in `ids`). Burn used to buy Combo and Boss Damage, its gates, from round 1, which cleared level 1 at 16 against 28 with no proc bought until level 2; now all four play level 1 alike. That alone moved Burn's last clear 70 → 82 and changed no other personality.
- **Before / after** (`bot procs`, 11 seeds a step; phases 1 / 2 / 3, phase 3 the clear; coins a round; the proc's share of the damage):

| Personality | L1 | L1 coins | L2 | L2 coins | L3 | L3 coins | Shares L2 / L3 |
|---|---|---|---|---|---|---|---|
| *before (195)* explosion | 1 / 17 / 28 | 616 | 29 / 44 / 74 | 7,054 | 75 / 77 / 100 | 47,987 | 10% / 6% |
| *before* chain lightning | 1 / 17 / 28 | 628 | 29 / 44 / 66 | 6,163 | 67 / 87 / 102 | 79,834 | 29% / 50% |
| *before* frag | 1 / 17 / 28 | 779 | 29 / 39 / 50 | 7,272 | 51 / 51 / 68 | 33,302 | 9% / 41% |
| *before* burn | 1 / 13 / 16 | 916 | 17 / 32 / 40 | 5,321 | 41 / 55 / 70 | 55,821 | 4% / 26% (+23% lightning) |
| **after** explosion | 1 / 17 / 28 | 616 | 29 / 45 / 65 | 8,527 | 66 / 66 / 88 | 51,511 | 9% / 13% |
| **after** chain lightning | 1 / 17 / 28 | 575 | 29 / 40 / 58 | 4,895 | 59 / 76 / 86 | 51,805 | 30% / 48% |
| **after** frag | 1 / 17 / 28 | 779 | 29 / 39 / 50 | 7,272 | 51 / 51 / 68 | 33,302 | 9% / 41% |
| **after** burn | 1 / 17 / 28 | 521 | 29 / 44 / 52 | 5,321 | 53 / 74 / 81 | 58,417 | 4% / 25% (+24% lightning) |

  Clears against the mean: before, L1 25 (Burn −36%), L2 57.5 (+29% to −30%), L3 85 (+20% to −20%); after, L1 28 (all equal), L2 56 (+16% explosion to −11% frag), L3 81 (+9% explosion to −16% frag). The spread of last clears went from 34 rounds (68 to 102) to 20 (68 to 88). Coins a round after: L1 within +25% / −16%, L2 within +31% / −25%, L3 within +19% / −32% (frag).
- **Best value's pacing** (`bot presets`, today's key order): L1 1 / 16 / 19, L2 20 / 26 / 35, L3 36 / 41 / 46, last clear round 46 (146 copies), against 193's 1 / 16 / 19, 20 / 28 / 36, 37 / 43 / 47: a round or two sooner on levels 2 and 3, as best value takes Chain Lightning then Explosion. Others in today's order: cheapest 56 → 53, income first 53 → 51, hits first 98 → 91, save up 80 → 78; damage and procs first still stalls in level 2's phase 1 and control first still has no level 3 clear in 150 rounds (193's states).
- **Ran:** `bot procs` 10 times while tuning, `bot paths strategy=best` once, `bot presets` once at the end (172 paths, 2,269 s; phases.json regenerated, the four proc personalities in it for the first time), `test` and `bot check` pass.
- **Tried and dropped:** Frag 2 shards, Frag's start share 40% and 30%, Frag Damage +15% a copy and first costs of 20,000 and 50,000: frag first's last clear stayed 65 to 71 whatever frag's numbers were. It spends nothing on frag until its key (round 46, after its gate Combo Damage) and buys generic damage meanwhile, so frag's own numbers barely touch its pace; Frag is left as it was. Burn Damage +35% a copy and Explosion Damage +50% a copy changed nothing measurable either and were reverted. Explosion Damage at 6,000 made explosion first slower (the cheaper copies drew more of its pay).
- **For the owner:**
  - What the run mostly measures is how much of its pay a personality sinks into upgrades that don't hurt the boss. Explosion and Chain Lightning farm bricks; Frag and Burn hurt the boss (shards fly on with the ball, a burning boss takes three ticks). Every "<proc> first" path is still slower than cheapest (53) and best value (46); procs are worth less than generic damage for killing bosses. Evening that out would take a rule (lightning arcs to the boss, blasts that reach the boss more than once), not a number.
  - Frag first's lead is structural: its gate is Combo Damage, and it holds its key until round 46. Burn first takes Splitter with level 1's key and Chain Lightning with level 2's (lightning is 24% of its level 3 damage); the cheapest paths that take Splitter first clear level 3 by round 49, so Splitter is the strongest key.
  - Brick Density and Arena Size, bought as "the cheapest" between proc copies, set the boss back: the median round's boss share drops from 70 to 90% to 0 to 5% for several rounds after either (frag first round 45, explosion first round 55 to 62). It adds noise to every comparison and is a pacing matter for later balance passes.
  - CLAUDE.md's "Design constraints" still says explosive bricks are 2.25% a brick (it was 5% after 194, now 10%). I left CLAUDE.md alone; it needs the owner's edit.
  - Nobody has seen a field with 10% explosive bricks on screen.
