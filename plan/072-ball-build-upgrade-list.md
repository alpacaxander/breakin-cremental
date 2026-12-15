---
id: 072
title: Spec of the ball build's upgrade list
status: ready
kind: explore
parent: 070
blocked_by: [071]
---

## Original ask
> Upgrades around the ball doing more damage
> Upgrades that revolve around speeding balls up
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> Keep combos for sure. Coins based on brick hp is fine. Combo damage multiplier can be a late game upgrade.

(The user chose a spec of the upgrade list before the web is mocked up.)

## Intent
A draft replacement for the 41 upgrades, in the direction set out in 070's Intent, for the user to judge before the web and its card are mocked up (ticket 077). It says what the categories are, what each upgrade does a copy, how many copies and what they cost, what of today's list goes, and how brick HP grows against them.

## Done when
- A page in the gallery lists the categories and every upgrade: name, category, what a copy does, copies, prices.
- It lists which of today's 41 upgrades stay, change or go.
- It shows brick HP per level and per column against the damage a round can reach at the level's start and with its upgrades, enough to see that each level starts too hard and gets beatable (the three stages in `docs/design.md`, "Progression").
- Notes list the decisions for the user.

## Decided
- See 070's Decided. The combo damage multiplier is a late-game upgrade; combos themselves stay.

## Your call
- The categories (the chat suggested Damage, Speed, Procs, Survival) and their count.
- How many upgrades. The chat suggested about 25; fewer, deeper ones are fine.
- How brick HP grows (per column, per level) and how coins follow brick HP.
- Whether any of the cut special bricks survive as something else.

## Pointers
- `docs/design/upgrades.md`: today's 41 upgrades, the price bands, the mechanics by level.
- `docs/design.md`: "Progression", the stages and their goals.
- `docs/design/levels.md`: the levels' sizes, the advance, the boss's HP.
- `data/balance.tres`, `src/sim/coins.gd`: today's numbers and the coin formula.

## Feedback

## Notes
