---
id: 068
title: The boss fills the play area's height
status: done
kind: build
---

## Original ask
> Write a ticket to make the boss fill the hight of the play area.

> The width should grow with the hight. Mark as ready

## Intent
The boss stretches from the top wall to the bottom wall on every level, instead of being 2 brick rows tall and centred, and its width grows with its height. It stays square, as it is today at 128 × 128 units *(assumed)*. Nothing else about it changes *(assumed)*: its HP, its pay, its place at the level's end distance and the moat.

## Done when
- On each of the three levels, the boss spans every brick row, top wall to bottom wall, and is as wide as it is tall.
- Balls hit it wherever its face is, at any height, and nothing gets past it above or below.
- `docs/design/levels.md` (Phase 2, the layout drawings and the table of when the boss comes into view), `docs/art.md` (the Boss row) and the `Board.BOSS` comment describe the new size.
- `tests/run.sh test` passes, and `tests/run.sh shots` shows the boss full height on each level, its hits and kill included.

## Decided
- The width grows with the height.

## Your call
- How the wider boss fits the board: whether the field gets longer past the moat, and how the back wall rides on it.
- How its hit squash (5% taller) and kill swell look against the walls now that it touches them.

## Pointers
- `src/sim/board.gd` — `BOSS`, the boss's size in brick cells.
- `src/sim/round.gd` — the BOSS comment near line 113, where the boss's cells are built, and `boss_rect()`.
- `src/level/fx/fx.gd`, `src/level/hud.gd` — draw the boss and place its effects and drop from `boss_rect()`.
- `tests/cases/rules.gd`, `tests/cases/level.gd` — tests that use the boss's size or place.
- `docs/design/levels.md`, `docs/art.md` — the boss's size.

## Feedback

## Notes
- `Board.BOSS` is now `Board.boss_size()`: `rows` × 2 columns by every brick row (24 × 6, 32 × 8, 40 × 10 brick cells; 384, 512, 640 units square), placed from row 0. Rules test rewritten for it (a ball meets the face at any height); new shot `play_boss_l1` so each level's boss is seen. `tests/run.sh test` passes; shots checked on levels 1, 2 and 3, hits and kill included.
- Fit: the field is not made longer; the boss starts at `length` as before and the back wall rides on its back once nearer than the grid's edge (~52/73/69 s into an untouched round, added to levels.md's table). Nothing can be behind it now, so the riding only moves the drawn wall.
- Hit: the squash is now 10 units off the face (`Fx.BOSS_SQUASH`, about the old 8% of 128), back held, and no taller; the flash swells only at front and back, so the boss never crosses the top or bottom wall. Kill: the swell frame grows only at front and back, and the kill frame, explosion and the HUD's drop are placed on the part of the boss in view (cut to the grid), since a 640-unit boss is often partly off screen when it dies.
- Left as is: the kill's shockwaves (96 → 200 / 360 units) were sized for the 128-unit boss and now stay inside it; scale them to the boss if that reads weak.
