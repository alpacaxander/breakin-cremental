---
id: 119
title: Upgrades priced in the third resource
status: running
kind: build
parent: 113
blocked_by: [118]
---

## Original ask
> Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system.

## Intent
Let the resource 118 pays be spent: the upgrades 117's feedback picked cost it on the web. See 113.

## Done when
- Arena Size is priced in gold, in its own gold category on the web; its card shows the price in gold and the top bar the balance with the Stack icon.
- A save that bought Arena Size copies with coins loads and is refunded those coins (the save refund rule in `docs/design/upgrades.md`).
- Buying spends it, undo gives it back, and a save that can't afford a copy can't buy it.
- A test covers buying and undoing with the resource.
- The docs say it (`docs/design/upgrades.md` rules and list; 113's standing rules).

## Decided
- "Gold buys arena size upgrades only." (117's Feedback.) Arena Size (114, built in coins) moves to gold; every other upgrade, the Vault's included, stays in coins.
- "New catagory for gold purchasing upgrades" (117's answer 12): Arena Size moves into a new category, in gold.

## Your call
- The prices, the category's name, and where Arena Size sits on the web.

## Pointers
- `plan/117-third-resource-mockup.md`: Feedback; `plan/114-arena-size.md`: Notes; `data/upgrades/arena_size.tres`.
- `src/content/upgrade.gd` (`keys`, a second price), `src/autoload/progress.gd` (buy, undo, `keys()`), `src/hub/card.gd`, `src/ui/price.gd`, `src/hub/web.gd`.
- `tests/cases/hub.gd`, `tests/cases/state.gd`.

## Feedback

## Notes
