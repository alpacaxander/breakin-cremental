---
id: 198
title: "Bot personalities: a band of affordable upgrades, a bias not a filter, and keys' gates unlocked"
status: done
kind: build
blocked_by: [196]
---

## Original ask
> The issue seems to be that the underperforming 4 personalities might be too strict in their goals. Instead maybe they should look at some set of upgrades within an offordability band (based on highest scoring round so far) and go for the one most fitting of their personality with some backup to purchase the cheapest if there isn't an upgrade that fits their personality within that band at the moment. Also, if they want to get a certain key upgrade they should prioritize unlocking the prerequisits rather than never use their key.

> Conceptually, does this make sense for all the personalities?

The planner answered: the key-gate rule fits all; the band fits every "first" personality and save up (best value already shortlists, cheapest is unchanged by it); and "most fitting, else the cheapest" is today's rule in shape, whose fallback almost never fires, so fit should be a bias on a value score rather than a filter. Asked whether that should apply to the four slowest or all of them as above:

> All of them. Mark as ready

## Intent
The balance bot's personalities become less strict, so that each plays like a player who leans toward a style rather than one who buys nothing else:
- **Keys' gates:** every personality that wants a key node and holds the key unlocks the nodes on the web's way to it (its gates), instead of leaving the key unspent. The proc four do this since 195; now all do.
- **An affordability band:** each personality chooses among the upgrades within a band of what it can afford, set from its highest-paying round so far, not the last round's pay.
- **Fit as a bias:** within the band, an upgrade's score is its value (as best value measures it, coins a round per coin) raised for upgrades of the personality's kind; it buys the top score. With nothing in the band, it buys the cheapest.

This applies to every "first" personality (damage and procs, hits, income, control, and the four procs) and to save up, whose kind is a node not yet owned. Best value and cheapest keep their buying rules and get the key-gate rule.

## Done when
- Every personality in `tests/balance.gd` (THE PATHS and PROCS) follows the key-gate rule, and none ends a run holding a key it could have spent through a gate it could afford.
- The "first" personalities and save up buy by the band and the biased score as above; THE PATHS comment describes the rule.
- `tests/run.sh bot procs` and `tests/run.sh bot presets` are rerun; `src/debug/phases.json` is regenerated.
- The Notes compare each personality's phase rounds per level and last clear, before (196's numbers) and after, and say whether "damage and procs first" leaves level 2 and "control first" kills level 3's boss.
- `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- The key-gate rule for every personality.
- The band is based on the highest-paying round so far.
- The band and the biased score for every "first" personality and save up; best value and cheapest keep their rules.
- With nothing fitting in the band, buy the cheapest.

## Your call
- The band's width (today's reach is SAVE = 3 rounds of the last round's pay) and whether it has a floor.
- The bias's strength (e.g. ×2 on its own kind), one knob or one per personality.
- How the value score is measured for the shortlist without making the run much slower (best value samples PROBES copies a round).
- Whether 196's proc tuning still holds under the new rule; if the proc four move apart, say so in the Notes rather than retune.

## Pointers
- `tests/balance.gd`: THE PATHS comment, `_strategies()`, `_procs()` (195's gate walk), `Path`, `SAVE`, `PROBES`.
- `plan/193-damage-and-procs-first.md`, `plan/195-proc-personalities-run.md`, `plan/196-procs-roughly-equal.md` (Notes: the numbers to compare against).
- `src/debug/phases.json`, `src/debug/phases.gd`, `tests/cases/contracts.gd` (walks every stored path).

## Feedback

## Notes
Built in 98597f2 (`tests/balance.gd` +111 −52, `src/debug/phases.json` regenerated, a sentence in design.md's "Where it stands").

- **The rule as built** (THE PATHS):
  - **Keys' gates, every strategy:** while it holds a key, it first wants the first copy of the node on the web's way from the seed to its next key node (`_way`, the web as a tree, `_tree`), if that is in its band; then the key, bought as soon as it is on offer (the key step now runs inside the spending loop, so gate and key can come in one round). A gate beyond the band waits while it buys by its own rule. `bot check` gains a "gates" verdict: every path, fresh with a key in hand and just the price of its way, unlocks its first key node (it fails for every path with the rule switched off).
  - **The band:** what it holds plus SAVE = **3 rounds of its highest pay so far** (coins and gold apart, `Path.best`); no floor, as what it holds already is one, and with nothing in the band it buys the cheapest.
  - **The score** (save up, damage and procs first, hits, income, control first, the proc four): in the band, the top of value × **BIAS = 5** on its kind, one knob for all. Value is taken as **1 / cost**, unmeasured (a `ponytail:` comment names probing the band as the upgrade path): probing like best value would sample a few more sets of upgrades a round for about 125 more paths in `bot presets`. So a personality buys its kind unless a copy of another costs under a fifth as much. Kinds: save up, a node not owned; a category; a proc's upgrades, plus its gates once its unlock is in reach (196's rule, kept).
  - Best value and cheapest keep their rules, with the gates first.
- **Tried:** BIAS 3. Everything clears sooner and closer to cheapest (damage and procs first 66, control first 68, save up 43, hits 49, income 44; the procs 48 to 57) and the personalities blur: burn's share of level 3 fell to 8%, frag's to 21%. At 5 each keeps more of its style and none stalls, so 5.
- **Before / after** (before: 196's `bot presets`; after: this one, 1,819 s; today's key order, the procs each in their own; phases 1 / 2 / 3 per level, phase 3 the clear; last clear with copies bought):

| Personality | L1 before | L1 after | L2 before | L2 after | L3 before | L3 after | Last clear before | Last clear after |
|---|---|---|---|---|---|---|---|---|
| best value | 1 / 16 / 19 | 1 / 16 / 19 | 20 / 26 / 35 | 20 / 27 / 35 | 36 / 41 / 46 | 36 / 42 / 47 | 46 (146) | 47 (151) |
| save up | 1 / 67 / 68 | 1 / 15 / 17 | 69 / 69 / 69 | 18 / 22 / 29 | 70 / 72 / 78 | 30 / 33 / 41 | 78 (151) | **41 (153)** |
| damage and procs first | 1 / 58 / 58 | 1 / 39 / 39 | 59 / x / x | 40 / 53 / 65 | x | 66 / 82 / 91 | x | **91 (136)** |
| hits first | 1 / 17 / 21 | 1 / 17 / 21 | 22 / 41 / 62 | 22 / 27 / 44 | 63 / 87 / 91 | 45 / 52 / 57 | 91 (156) | 57 (154) |
| income first | 1 / 16 / 20 | 1 / 16 / 19 | 21 / 29 / 35 | 20 / 25 / 34 | 36 / 48 / 51 | 35 / 40 / 42 | 51 (156) | 42 (151) |
| control first | 1 / 45 / 54 | 1 / 36 / 42 | 55 / 90 / 105 | 43 / 57 / 72 | 106 / 137 / x | 73 / 78 / 85 | x | **85 (154)** |
| cheapest | 1 / 17 / 28 | 1 / 17 / 28 | 29 / 35 / 42 | 29 / 35 / 42 | 43 / 50 / 53 | 43 / 50 / 53 | 53 (143) | 53 (146) |
| explosion first | 1 / 17 / 28 | 1 / 17 / 28 | 29 / 45 / 65 | 29 / 40 / 50 | 66 / 66 / 88 | 51 / 51 / 61 | 88 (161) | 61 (149) |
| chain lightning first | 1 / 17 / 28 | 1 / 17 / 28 | 29 / 40 / 58 | 29 / 37 / 48 | 59 / 76 / 86 | 49 / 55 / 60 | 86 (154) | 60 (152) |
| frag first | 1 / 17 / 28 | 1 / 17 / 28 | 29 / 39 / 50 | 29 / 39 / 47 | 51 / 51 / 68 | 48 / 50 / 55 | 68 (129) | 55 (132) |
| burn first | 1 / 17 / 28 | 1 / 17 / 28 | 29 / 44 / 52 | 29 / 32 / 47 | 53 / 74 / 81 | 48 / 49 / 54 | 81 (162) | 54 (151) |

  Over the 24 key orders: before, damage and procs first cleared level 3 in none (18 stuck in level 2's phase 1) and control first in 8 (139 to 146); after, **every strategy clears level 3 in all 24**: best value 41 to 49, save up 30 to 49, damage and procs first 86 to 142, hits first 54 to 61, income first 36 to 49, control first 82 to 109, cheapest 46 to 58 (before 41–70, 73–88, –, 81–106, 42–77, 139–146, 47–90).
- **Damage and procs first leaves level 2** (clears it at 65) and **control first kills level 3's boss** (85), in today's order and in every other.
- **Keys:** no path ends holding a key while a key node is unowned (before: 18 of 24 orders of best value, hits, income and cheapest, 16 of damage and procs first, 15 of control first). Save up's first key came at round 68 before, 17 now; damage and procs first bought no key node in 150 rounds before, Chain Lightning at 41 now.
- **The proc four against 196's band:** within it. Clears against the mean: L1 28 (all equal), L2 48 (+4% explosion to −2%), L3 57.5 (+6% explosion to −6% burn), against ±20%. Coins a round: L1 +25% / −17%, L2 +14% / −11%, L3 +30% (lightning, 72,079) / **−37% (frag, 35,140)**, frag just past ±⅓ (it was −32%; it clears level 3 in 8 rounds, so its mean holds fewer, cheaper rounds). Last clears 54 to 61 (spread 7 rounds, was 20). Their proc's share of damage, L2 / L3: explosion 12% / 9% (was 9% / 13%), lightning 27% / 37% (30% / 48%), frag 3% / 29% (9% / 41%), burn 3% / 11%, plus 29% lightning (4% / 25%, plus 24%): leaning, not single-minded, they spend less on their proc and more on cheap generic copies. Not retuned.
- **Ran:** `bot procs` and `bot paths` at BIAS 3 and 5, `bot presets` once at the end (172 paths, 1,819 s), `test` and `bot check` pass.
- **For the owner:**
  - The personalities now pace close together: last clears in today's order run 41 to 91, against 46 to never. Save up is now the fastest strategy (41, ahead of best value's 47): what it buys is each node's first copy, the cheapest of anything, with a ×5 lean. If the personalities should sit further apart, BIAS is the knob; one per personality is a small change.
  - Value is 1 / cost, not measured, so "the top score" is "the cheapest of its kind unless something else is 5 times cheaper"; the planner's "value as best value measures it" would need probes on every path (see the ponytail comment).
  - Frag first still holds its key from round 28 to 45: its gate Combo Damage stays outside 3 rounds of its best pay until then.
  - Damage and procs first's level 1 runs 39 rounds and control first's 42, past the 10 to 20 band: a balance matter (164/165), not the bot's.
