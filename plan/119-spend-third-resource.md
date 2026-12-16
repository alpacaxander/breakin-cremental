---
id: 119
title: Upgrades priced in the third resource
status: done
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
- Built: `Upgrade.Category.GOLD` (meaning `&"gold"`, `Palette.GOLD` with dim umber `5d2c28`); a GOLD upgrade is priced in gold (`Upgrade.in_gold`), and `Progress.can_buy`, `buy`, `undo` and the refund path (`_pay`) use its currency. Save version 4: an older file's Arena Size copies are dropped and refunded 1,000 + 5,000 + 25,000 coins (`Progress.REGOLD`). The card prices it with the Stack; the hub's top bar has a gold counter left of the keys, shown as in the HUD (Vault owned or gold held), dim at 0. The bot passes each round's gold on. Tests: state `_gold` (buy, undo, short) and the version 3 refund; hub (card, top bar, click buy, right-click undo).
- My calls: the category is named Gold; Arena Size costs 3, 8, 19 gold (3 × 2.5^n; at about 1 Vault a round, some 30 rounds for all three). On the web the Vault and Arena Size swapped places: the Vault at (2, -3) off Paddle Size, Arena Size at (4, -3) off the Vault, since gold only comes once the Vault is owned.
- Checked: `tests/run.sh test`, `boot` and `bot check` pass. Docs: upgrades.md (terms, a Gold rule, layout, categories, list, totals 4,598,997 coins and 30 gold), overview.md (refund rule), art.md, palette.md, bricks.md, design.md, architecture.md, CLAUDE.md.
- Unseen by the user in the game: the gold counter in the hub's top bar, a gold price on a card, the Gold nodes' gold border and umber fill (gold sits near Speed's lemon on the web).
