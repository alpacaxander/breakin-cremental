---
id: 114
title: Arena Size, an upgrade that makes the play area bigger
status: done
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
- Built: `arena_rows` stat; `Board.grow` (run first in `Round._init`) adds 4 rows a copy, tiles the painted pattern down and grows `length` by the columns added, so the boss still enters from as far past the back wall (rounds get that many beats longer); painted columns keep their place, so first contact comes 1 to 3 beats sooner. The boss grows with the rows, same HP and pay. `Round.loss_line` now sits one column into the grid at least (from 28 rows it fell on or off the grid's edge), and `ComboFire` coarsens its cells past 20 rows (fx's 1 ms budget test failed at 4.3 ms). Rules test `_arena`; the fuzz now checks against the round's grown board.
- My calls: 3 copies of +4 rows, Damage, 1,000 ×5 (1,000, 5,000, 25,000), hanging off Paddle Size at (2, -3), glyph the arena's walls round two bricks with a grow badge, card counts the rows added. No smaller-size picker (undo is the way back). Level dialog and Summary unchanged.
- Ceiling 32 rows (level 3 maxed, zoom 0.59): a brick draws 8.3 x 36.8 px, the ball 7.1 px. Every "maxed" shot and the bot's maxed runs now play on the bigger arena (store shots too, not re-shot).
- Unseen by the user: the bigger arenas (`play_maxed_1`, `play_maxed_3`, `play_boss` shots), the node's glyph, the coarser fire past 20 rows.
