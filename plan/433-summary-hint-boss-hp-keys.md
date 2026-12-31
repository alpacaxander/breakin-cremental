---
id: 433
title: The Summary loses the "still pays" hint and an undamaged boss's HP; keys stay hidden until the first one
status: running
kind: build
---

## Original ask
> Remove the 'Everything you hit still pays. Spend the coins in Upgrades.' hint on the end of round summary. If Boss is not damaged, do not show it's health in this summary. Do not show anything about keys untill you get your first key.

## Intent
- The round's Summary no longer shows the hint "Everything you hit still pays. Spend the coins in Upgrades."
- On a round where the boss took no damage, the Summary shows nothing about the boss's HP (no BOSS tag, no number, no bar). A round that damaged it shows them as today.
- Nothing about keys is on screen anywhere until the player has their first key (their first clear): no key count, no key glyph, no key price. *(assumed: "anything" covers the hub too, such as the top bar's key count and a key node's key price, not only the Summary.)*

## Done when
- The "lost" hint (O10) is gone from the hints table, its test and design.md's onboarding list.
- A Summary whose boss is at full HP shows no boss HP; one with the boss damaged still does.
- On a save with no level cleared, no key count, key glyph or key price shows on any screen; after the first clear they show as today.
- `tests/run.sh test` passes.

## Decided
- Only the "lost" line goes. "You keep the coins. Spend them in Upgrades." (O2, `keep_coins`) stays.

## Your call
- What a key node's price shows before the first key, if it shows no key price (for example nothing, as on a node not yet on offer).
- Whether the key hints (O9, `key` and `keys`) need any change; they already show only once keys are paid.

## Pointers
- `src/autoload/hints.gd` — the `lost` row (O10); `keep_coins` reads `seen(&"lost")`.
- `tests/cases/hints_level.gd` — O10's check.
- `docs/design.md` — O10 in the onboarding hints.
- `src/level/summary.gd` — the boss's HP left (line 75 on) and the first clear's key.
- `src/ui/coin.gd` — the key glyph, for a key price and the keys held.
- `docs/art.md` — the Summary's and the top bar's layout, to update to match.

## Feedback

## Notes
