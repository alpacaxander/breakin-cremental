---
id: 200
title: Chain Lightning that hurts the boss
status: done
kind: build
blocked_by: [198]
---

## Original ask
> Use suggested, mark as ready

The suggestion, from 196's finding: Explosion and Chain Lightning are brick-clearers while Frag and Burn also hurt the boss, so every proc personality is slower than cheapest and best value. "Closing that gap would take a rule change, such as lightning that arcs to the boss, not a number." The planner suggested a ticket for "lightning that can hurt the boss".

## Intent
Chain Lightning gets a rule change that lets it do real damage to the boss, so a lightning build doesn't stall on a level's boss phases while farming bricks well. Today an arc jumps to a random brick in reach, the boss only if one of its cells is within reach, and strikes each target once.

## Done when
- A rule change makes lightning hurt the boss meaningfully; `docs/design/bricks.md` ("Procs", Chain Lightning) and `docs/design/upgrades.md` describe it.
- In `tests/run.sh bot procs`, chain lightning first's boss phases (phase 2 to clear) on levels 2 and 3 are shorter than they are since 198 (phase 2 to clear: L2 rounds 37 to 48, L3 55 to 60), lightning's share of boss damage is in the Notes before and after, and the four proc personalities stay within 196's band (clears ±20% of their mean; since 198 last clears run 54 to 61) or the Notes say how far out.
- `tests/run.sh test` passes.

## Decided
- A rule change to Chain Lightning, not only numbers.

## Your call
- The rule: e.g. arcs prefer the boss when it is in reach, an arc can strike the boss more than once, a jump's reach to the boss is longer, or an arc that reaches the boss ends on it with a bigger hit.
- Any number retuned alongside it to stay in the band.

## Pointers
- `docs/design/bricks.md` ("Procs": Chain Lightning, proc damage), `src/sim/round.gd` (the arc), `data/upgrades/chain_lightning.tres`, `arcs.tres`, `lightning_damage.tres`.
- `plan/195-proc-personalities-run.md`, `plan/196-procs-roughly-equal.md` (Notes: the band and the numbers), `plan/198-bot-personalities-band-and-gates.md`.

## Feedback

## Notes
Built in f0f335a (`src/sim/round.gd` `_arc`, `Tally.boss_damage`, `bot procs` prints each proc's share of the boss's damage, a rules check, the docs).

- **The rule: the boss grounds an arc.** When a jump starts with the boss in view and its nearest cell (Board.point) at most 200 units away (ARC_REACH.y, no 90-unit minimum), the jump goes to the boss instead of a random brick and the arc ends there, its proc hit worth every jump it had left (`lightning_damage × left × base`). From the boss itself the distance is 0, so a ball's hit on the boss that rolls lightning grounds at once for the whole arc. An arc deals the same total either way: on the field it is spread over bricks, near the boss it lands in one hit. No draw when it grounds.
- **Numbers:** none changed. The four stayed in the band.
- **Before / after** (`bot procs`, 11 seeds a step; phases 1 / 2 / 3 start, 3 the clear; the before run reproduced 198's numbers exactly):

| Personality | L1 | L2 before | L2 after | L3 before | L3 after | Last clear before | after |
|---|---|---|---|---|---|---|---|
| explosion first | 1 / 17 / 28 | 29 / 40 / 50 | 29 / 40 / 50 | 51 / 51 / 61 | 51 / 51 / 61 | 61 (149) | 61 (149) |
| chain lightning first | 1 / 17 / 28 | 29 / 37 / 48 | 29 / 36 / **38** | 49 / 55 / 60 | 39 / 52 / **52** | 60 (152) | **52 (113)** |
| frag first | 1 / 17 / 28 | 29 / 39 / 47 | 29 / 39 / 47 | 48 / 50 / 55 | 48 / 50 / 55 | 55 (132) | 55 (132) |
| burn first | 1 / 17 / 28 | 29 / 32 / 47 | 29 / 32 / 47 | 48 / 49 / 54 | 48 / 48 / 48 | 54 (151) | **48 (112)** |

  Chain lightning first's boss phases (phase 2 to clear): L2 rounds 37 to 48 → 36 to 38 (11 rounds → 2); L3 55 to 60 → 52 to 52 (kills the boss the round it first reaches 25%). Burn first takes Chain Lightning with level 2's key, so it gains too.
- **Lightning's share of the boss's damage** (the rounds played on the level): chain lightning first L2 6% → **28%**, L3 9% → **29%**; burn first L3 6% → **25%**. Its share of all damage barely moves (chain lightning first L2 27% → 31%, L3 37% → 32%).
- **Against 196's band:** within. Clears against the mean: L1 28 (all equal); L2 mean 45.5, explosion +10% to lightning −16%; L3 (last clears) mean 54, explosion +13% to burn −11%, against ±20%. Last clears 48 to 61 (spread 13 rounds, was 7). Coins a round: L2 mean 7,122, burn +19% to frag −8%; L3 mean 39,393, burn +20% to lightning −21% (over 1 and 2 rounds), within ±⅓.
- **Ran:** `bot procs` before and after (157 s and 139 s), `test` passes. `bot presets` not rerun (201).
- **For the owner:**
  - Chain lightning first is now the fastest of the four, and its level 3 phase 1 runs 13 rounds (39 to 52; was 6): it reaches level 3 ten rounds sooner, then needs its farm to reach the boss. If lightning reads as too strong at the boss, the lever is the grounding reach (200 units) or grounding for fewer than all the jumps left.
  - A ball's hit on the boss that grounds draws a bolt of no length (from == to): only the node, the shake and the sound show it (`ponytail:` in `_arc`). Nobody has seen it; a short bolt into the boss is the upgrade if it reads as nothing.
  - Bricks within 200 units of the boss now take no arcs that start near them: every such arc goes to the boss.
  - Chain Lightning's card text gained "or grounds in the boss"; not seen in the UI.
