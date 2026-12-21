---
id: 198
title: "Bot personalities: a band of affordable upgrades, a bias not a filter, and keys' gates unlocked"
status: running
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
