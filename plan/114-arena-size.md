---
id: 114
title: Arena Size, an upgrade that makes the play area bigger
status: running
kind: build
parent: 113
cleanup: simplify
---

## Original ask
> Upgrades that increase the size of the play area which in turn will mean more enemies spawn in that area. We can call it arena size.

## Intent
An upgrade, Arena Size, whose copies make the play area bigger, so more bricks come in a round. See 113.

## Done when
- Each Arena Size copy makes every level's arena bigger in play, and the round holds more bricks for it.
- The view zooms to fit, as a bigger level does today (`docs/design/levels.md`, "Arena size"); the arena frame and the UI stay put.
- Arena Size is a node on the web, with its icon and card.
- The level still plays as itself: its pattern fills the bigger area, its boss still spans the field and the loss line, paddle lane and back wall still work.
- A rules test covers a round built with Arena Size owned (its size and brick count).
- `tests/run.sh shots level` shows a level with Arena Size maxed; Notes say how small a brick and the ball get.
- The docs say it (see 113's standing rules), with the arena size ceiling (`docs/design.md`, open question 3) updated by what this sets.

## Decided
- It is called Arena Size.
- Its copies increase the size of the play area, which means more bricks spawn in it.

## Your call
- How much a copy adds, and how many copies. Suggested: +4 rows a copy, so rows stay a multiple of 4 and columns follow rows × 3.75; 2 or 3 copies, as the zoom allows (24, 28, 32 rows are zoom 0.79, 0.68, 0.59).
- How the pattern fills the new space. Suggested: tile the painted pattern downward; all three layouts repeat cleanly that way. Whether `length` also grows with the size.
- Where the field's front starts on a wider grid. Suggested: the same number of columns from the loss line, so first contact comes at the same time and the extra width shows more of the field.
- The boss: it spans every row, so it grows; whether its HP grows with it.
- Whether the player can pick a smaller size than they own (a bigger arena is harder to defend).
- Its category and place on the web, its price ladder and its icon glyph.
- How the level dialog's pictures and the Summary show a bigger level, if at all.

## Pointers
- `src/sim/board.gd`: rows, cols, zoom (`SCALE`), the boss's size.
- `src/sim/round.gd`: where the round builds the level from its pattern (`_make`).
- `levels/level.gd`, `src/content/level_data.gd`, `levels/level_1.tscn`: a level's `rows`, `length`, `repeat`, HP.
- `src/level/arena.gd`: the zoomed view.
- `src/content/upgrade.gd`, `data/upgrades/paddle_size.tres`: an upgrade's file and the stat it adds to.
- `src/hub/web.tscn`, `src/ui/upgrade_icon.gd`: the web and the icon glyphs.
- `tests/cases/rules.gd`, `tests/cases/contracts.gd`.
- `docs/design/levels.md` ("Arena size"), `docs/art.md` ("Arena zoom").

## Feedback

## Notes
