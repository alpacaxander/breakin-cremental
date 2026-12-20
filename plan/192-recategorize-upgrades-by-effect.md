---
id: 192
title: Upgrade categories by effect (Damage, Hits, Procs, Income, Control), with gold as a currency field
status: done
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
Built in 68991f1 (36 files, +199 −177).

- **What:** `Upgrade.Category` is `DAMAGE, HITS, PROCS, INCOME, CONTROL`, and the 52 `.tres` files carry the table's categories (9/10/17/6/10). `Upgrade.in_gold`, an exported bool, replaces `in_gold()` (which read the category); it is set on Arcs, Splitter Split, Payload and Shards, so their gold prices are unchanged and nothing else moved. Palette: `SPEED` → `HITS`, `SURVIVAL` → `CONTROL` (same lemon and green; `SHOVE` is still the green), and Income takes `GOLD`/`GOLD_DIM`; meanings `hits`, `control`, `income` (Procs stays `player`). The bot's "<category> first" strategies now run over all five (hits, income and control first are new; speed and survival first are gone), ready for 193. Docs: upgrades.md (Terms, Rules, Categories, the level table, the list), palette.md, art.md (Categories, a new "Gold-priced node" rule, the shove brick), architecture.md (the upgrade resource, the save history), bricks.md and design.md's one line each.
- **Your call:**
  - Hits keeps lemon, Control keeps green, the shove brick stays green (as assumed).
  - The marker: the Stack (the gold glyph from cards and the top bar) in the node's top left, 1.5 px a step (19.5 × 9) at (4, 3), on a base-colour cut-out from the border in, as the badge has bottom right; lit gold, secondary text on a preview (`HubNode.GOLD_MARK`, `UiCoin.draw_stack`). A first try at 1 px a step read as a speck at the web's zoom-out.
  - The field: a bool `in_gold`, not a currency enum; keys stay `keys` (a count, not a currency flag), as one resource per upgrade already follows from "keys > 0 means keys".
  - No save version bump: no price or resource changed, and refunds read `in_gold` from the upgrade as before.
  - Meaning names: `hits`, `income`, `control`.
- **Checked:** `tests/run.sh test` all ok (state now also checks which four are in gold); `tests/run.sh bot check` ok; `tests/run.sh shots hub`: the web shows Income gold (Combo, Bounty, Arena Size …), Hits lemon, Control green (Guide, Return Lane now green), and the Stack on the four gold nodes, previews included (maxed.png, cropped).
- **For the owner to look at:** the Stack mark on Splitter Split, a lemon node, sits close in hue to it; the cut-out keeps it apart, but it is small at zoom 0.76. `src/debug/phases.json` still names "speed first" and "survival first" until 193 reruns `bot presets`; `Phases.owned` takes a strategy by substring and falls back to the first, so the Admin presets still load. art.md's layout line still names 168's quarters by the old categories (noted there).
