---
id: 192
title: Upgrade categories by effect (Damage, Hits, Procs, Income, Control), with gold as a currency field
status: running
kind: build
blocked_by: [185]
---

## Original ask
> How would you recatagorize upgrades?

The planner's proposal, which the user approved with:

> Yes, create the /planner ticket.

The proposal: **the glyph names the mechanic, the colour names the effect.** Five categories:

| Category | Grows | Upgrades |
|---|---|---|
| **Damage** | What one hit does | Damage, Damage %, Boss Damage, Crit, Crit Damage, Execute, Opener, Deep Strike, Combo Damage (9) |
| **Hits** | How many hits land: ball speed and ball count | Ball Speed, Boss Rush, Booster, Booster Speed, Booster Charges, One-Way, Multiball, Splitter, Splitter Health, Splitter Split (10) |
| **Procs** | Damage set off by hits | Explosion, Explosion Size, Explosion Damage, Cluster, Payload, Chain Lightning, Static, Capacitor, Lightning Damage, Arcs, Frag, Magazine, Frag Damage, Shards, Burn, Kindling, Burn Damage (17) |
| **Income** | Coins and gold a round | Combo, Combo Window, Bounty, Vault, Arena Size, Brick Density (6) |
| **Control** | The paddle and the field | Paddle Speed, Paddle Size, Regen, Recovery, Guide, Guide Bounces, Return Lane, Boss Slow, Shield, Shove (10) |

- Gold stops being a category: the four gold upgrades join their mechanic's (Splitter Split in Hits; Arcs, Payload, Shards in Procs). The gold colour moves to Income. Gold-priced nodes get a marker instead.
- Combo and Combo Window go to Income; Combo Damage to Damage.
- Survival becomes Control.
- The cost: a `currency` field, since `Upgrade.in_gold()` reads the category; the enum and the 52 resource files; the colours (theme, palette) and the docs. The web's layout and prices don't change.

## Intent
Make an upgrade's category say what it grows, so the web's colours read as kinds of power. Today Gold is a currency posing as a category (and needs an exception to "a mechanic's upgrades share one category"), Damage holds income upgrades, and Speed holds aim and control. Which resource an upgrade costs becomes its own field, apart from its category.

## Done when
- `Upgrade.Category` is `DAMAGE, HITS, PROCS, INCOME, CONTROL`, and every `data/upgrades/*.tres` has the category in the table above.
- Which resource a copy costs (coins or gold; keys as now) comes from its own field, not the category. Arcs, Splitter Split, Payload and Shards still cost gold, at the same prices; nothing else changes price.
- On the upgrade web, Income nodes are gold, and a gold-priced node is told apart from coin-priced ones by a marker, not by colour.
- `docs/design/upgrades.md` (Terms, Rules, Categories, the mechanics-by-level table, the list), `docs/palette.md`, `docs/art.md` and `docs/architecture.md` describe the new categories and the rule "glyph = mechanic, colour = effect", with no Gold category left.
- `tests/run.sh test` passes, and `tests/run.sh shots hub` shows the web in the new colours.

## Decided
- The five categories and the membership above, including the Combo split.
- Gold-priced upgrades are marked some way other than a category colour.
- The gold colour goes to Income.
- Survival is renamed Control.
- The web's layout and all prices stay as they are.

## Your call
- Hits keeps Speed's lemon and Control keeps Survival's green *(assumed: the proposal only renamed them)*; the shove brick stays green.
- What the gold-priced node's marker is (border, corner pip, price colour on the card, …), within `docs/art.md`'s node rules and the palette.
- The field's name and shape (`currency` enum or similar), and whether the key price (`keys`) folds into it.
- Whether the save needs a version bump: the prices and resources don't change, so probably not.
- The `Palette` meaning names for the new categories.

## Pointers
- `src/content/upgrade.gd` — `Category`, `meaning()`, `in_gold()`.
- `data/upgrades/` — the 52 resource files.
- `src/ui/palette.gd` — category colours and `GOLD_DIM`.
- `src/hub/upgrade_node.gd`, `src/hub/card.gd`, `src/hub/web.gd` — node and card colours, gold prices.
- `src/autoload/progress.gd` — gold spending, save version and `MOVED`.
- `tests/cases/state.gd`, `tests/cases/play_hub_menu.gd`, `tests/cases/contracts.gd`, `tests/balance.gd` — category tables and checks.
- `docs/design/upgrades.md`, `docs/palette.md` ("Meanings"), `docs/art.md` ("Upgrade screen"), `docs/architecture.md` (the upgrade resource, the save).

## Feedback

## Notes
