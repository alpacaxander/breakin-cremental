---
id: 199
title: "Admin panel: the key order as a row of the four key nodes to reorder, not a 24-item dropdown"
status: running
kind: build
---

## Original ask
> The debug tools for upgrades dropdown for proc priority is very unweildy because the list is so long. Can you come up with some other kind of ordering mechanism for this?

Offered a reorder row, four slot dropdowns, click-in-order, or first key only; the user picked the reorder row, with this preview:

```
Personality [ best value        v ]

[<] Chain Lightning [>]
[<] Explosion       [>]
[<] Frag            [>]
[<] Splitter        [>]

Level 1 phase  [1] [2] [3]
Level 2 phase  [1] [2] [3]
```

## Intent
In the Admin panel's presets (184), the key order dropdown, which lists all 24 orders of the four key nodes as long "A > B > C > D" strings, is replaced by the four key nodes listed in the current order, each with arrows that move it one place. Each move picks that order's presets at once, as choosing from the dropdown did. Every order stays reachable.

## Done when
- The Admin panel shows the four key nodes in the picked order, each with arrows that move it up or down one place, in place of the key order dropdown.
- Moving one picks that key order's presets (`Phases.table[strategy][order]`), and the phase buttons update, disabled where the path never gets there, as now.
- A personality with a single key order in the table (e.g. the proc personalities) shows its order without arrows that lead nowhere *(assumed)*.
- `tests/run.sh test` passes, and a screenshot of the panel looks right.

## Decided
- The reorder row, laid out as in the preview.
- Every one of the 24 orders reachable from the panel.

## Your call
- The arrows' glyphs and look (the preview's `[<]` `[>]` beside a vertical list), within `docs/art.md`'s UI rules and the minimal-text rule (no labels or hints).
- What happens for a personality whose table has only some orders.

## Pointers
- `src/debug/admin.gd`: the presets block (`strategies`, `orders`, `_pick`, `_preset_button`).
- `src/debug/phases.gd` (`Phases.table`, `owned`), `src/debug/phases.json` (the orders as comma-joined ids).
- `docs/devtools.md` (the Admin panel), `plan/184-admin-resources-and-preset-picker.md`.

## Feedback

## Notes
