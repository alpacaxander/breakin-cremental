---
id: 118
title: The Vault, the brick that pays a third resource
status: done
kind: build
parent: 113
blocked_by: [117]
cleanup: simplify
---

## Original ask
> Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system. This enemy would be a different color and could be the 'idea 2' above which breaks apart in which case it would have the same color but the shape of the 'idea 2' bricks.

## Intent
Build the brick 117's mockup settled and the resource it pays: earned in a round, counted in the HUD and the Summary, and kept in the save. Spending it is 119. See 113.

## Done when
- An upgrade, priced in coins, brings Vaults in; once owned, a round places them at a very low chance, without taking the place of plain bricks.
- A Vault looks and plays as Decided: a 1×1 gold core of 1 HP inside 8 to 12 1×1 magenta squares of 1 HP.
- Breaking the core pays 1 gold and leaves the combo alone; the ring squares are level bricks in colour only.
- The HUD counts gold left of the keys, with the Stack icon; the Summary shows what the round paid; the save keeps the balance, and an older save loads with none.
- `docs/palette.md` gives gold `ffc825` its meaning.
- A rules test covers placing a Vault, the core's pay and that the core leaves the combo alone; `tests/run.sh shots level` shows a Vault; the docs say it (113's standing rules).

## Decided
- A new brick, brought in by an upgrade, that pays a third resource when destroyed.
- The resource matches the brick's colour, which differs from the plain brick's.
- It does not contribute to the normal combo system.
- It is the Vault: a ring of bricks around a core brick ("Vault idea sounds good for 117.").
- From 117's Feedback (answers to the planner's merged list):
  - The resource is gold ("4. Gold"), colour `ffc825`, its icon the Stack ("Use stack.", round 6's `plan/mockups-ball/r/117-6-gold-icon.html`).
  - The core is 1 × 1, "1 hp", "Pays 1", and "Core should leave it alone" (the combo: its hit neither grows nor restarts it, and its pay is not multiplied).
  - The ring: "8-12 randomly dispersed around the center. always the 8 surrounding it plus some", 1 × 1 squares that match the standard brick in "Color only, 1hp".
  - Procs can reach the core through the ring, and a proc's kill pays the same ("8. yes, yes").
  - "Very low chance. Does not need to spawn in place of normal bricks."
  - "First version it is one upgrade that unlocks them"; it may grow at later levels or with upgrades later, not now.
  - "Vault spawn is always in coins": the unlock is priced in coins.
  - Its counter goes "Left of the keys".

## Your call
- Where a Vault goes when it is not in place of plain bricks (empty cells, the gaps between columns), and the chance.
- Whether the ring squares pay coins and grow the combo as level bricks do (the answer fixed their colour and HP only).
- The count's colour beside the Stack (the planner suggested primary text, as the keys' count, since gold text sits beside the coins' amber), the icon's size (the planner suggested the key's), and the Vault node's own icon (the planner suggested a Vault or Core shape, keeping the Stack for the currency). The user: "Figure out the rest on your own."
- The numbers.

## Pointers
- `plan/117-third-resource-mockup.md` and `plan/116-breaking-brick.md`: Feedback and Notes.
- `src/sim/round.gd` (`_make`), `src/sim/coins.gd`, `src/sim/combo.gd`, `src/sim/tally.gd`.
- `src/autoload/progress.gd`: the save, its version upgrades and `keys()`.
- `src/level/hud.gd`, `src/level/summary.gd`, `src/ui/top_bar.gd`, `src/ui/palette.gd`.

## Feedback

## Notes
- Built: the Vault upgrade (`data/upgrades/vault.tres`, Damage, 1 copy, 2,000 coins, on the web right of Arena Size at (4, -3), its icon a core in a ring of eight squares). As the round is built each pattern column rolls `stats.vault` (4%) and `Round._vault` places a Vault on cells the pattern leaves empty (`_open` folds a repeating pattern's unmade columns back onto its painted ones): a 1 HP gold core, its 8 squares and 0 to 4 more touching them, each a 1 HP quarter-cell piece (`Brick.pieces`, core first, `Brick.core`). The core pays 1 gold into `tally.gold` and skips the combo and the coins; a proc on its cell takes the core first, so procs reach it through the ring. Gold is saved (`Progress.gold`, `"gold"` in the save; an older file loads with 0, no version bump), counted in the HUD left of the keys with the Stack (`UiCoin.gold`, `UiPrice.gold`), and the Summary has a Vaults row with "+n". Rules test `_vaults`; shots `play_vault` and `summary_vault`; docs in bricks.md, upgrades.md, overview.md, art.md, palette.md (gold `ffc825`), architecture.md, design.md and CLAUDE.md (39 upgrades, 120 copies).
- My calls: Vaults go only on empty cells inside the pattern's columns, at 4% a column (about 1 a round on Pairs and Checkerboard, fewer on Columns). The ring squares are full level bricks: each pays 1 coin times the combo and grows it. The count is primary text, the Stack as tall as the key, and the counter shows only once the Vault is owned or the save holds gold. The node icon is the Vault shape, not the Stack.
- Checked: `tests/run.sh test`, `boot` and `bot check` pass; `shots level` shows two Vaults (one opened) with the gold counter at 1, and the Summary's Vaults row. Not built: gold flying to its counter (it only swells), a gold counter in the hub's top bar (119, with spending), the Vault in `src/debug/phases.gd`.
- Not yet seen by the user in the game: the Vault on the field, the Stack in the HUD and the Summary, the Vault node's icon.
