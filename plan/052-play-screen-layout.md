---
id: 052
title: The play screen gets a bigger arena under one top bar
status: done
kind: build
parent: 027
blocked_by: [031, 053, 056]
cleanup: simplify
---

## Original ask
> With the changes being worked on right now the play area can give more room to the actual arena since there is less information needed on the screen.

> Give me a version of 'C - One-line HUD, taller grid (changes the grid rule)' where the header row matches the proportions / size of the round 3 upgrades mockup.

> Give me a version with the pause button and the combo multiplier in the middle.

> Create a ticket to implement this and mark the ticket as ready. Coins hould show your balance.

## Intent
Build the play screen of mockup 047, round 4. With the timer, Setup, score target and tray gone, the arena grows under a single top bar: a pause button on the left, the combo's multiplier in the middle and the coin balance on the right. The grid's shape changes to make the arena taller (layout C).

## Done when
- In play the screen matches `plan/mockups/r/047-4-play-screen-pause.html`: an 84 px top bar, the arena about 19% bigger each way below it, and no footer.
- The top bar shows a pause button on the left that pauses the round as Esc does, the combo's ×N centred on the screen with its count beside it and its window bar under it, and the coin balance on the right.
- Every level's grid follows the new rule (60 columns on 16 rows, columns = rows × 3.75) and plays correctly with it.
- `tests/run.sh test`, `boot` and `bot check` pass; `tests/run.sh shots` shows the new layout.

## Decided
- Round 4 of mockup 047 as drawn: layout C's grid rule (columns = rows × 3.75), the arena 1215 × 620 at (41, 88) at zoom 1.1875 with whole-pixel 19 × 38 cells, and an 84 px top bar sized like the upgrade screen's (`plan/mockups/r/049-4-upgrade-web-levels.html`).
- The bar holds only a pause button (left), the combo's ×N centred with its count beside it and window bar under it, and coins (right). No labels (COMBO, COINS), tier word, boss readout or level name.
- Coins show the balance.
- No footer: no legend, level name or score.
- The loss line shows only as bricks get close (028 built it). The power queue sits behind the paddle (039 builds it).

## Your call
- How the grid change reaches the levels: their painted patterns, end distances and boss placement (030), the arena zoom rule and anything else that assumes 4 columns per row. Keep levels playable; ticket 044 retunes numbers.
- What becomes of the onboarding hints that used the HUD's line or the footer, and where the cash-out's flight now lands.
- How the Summary and pause panels sit over the new arena.

## Pointers
- `plan/047-play-screen-mockup.md` — Notes for rounds 2–4: sizes, positions, what was cut.
- `plan/mockups/r/047-4-play-screen-pause.html` — the mockup.
- `src/level/hud.gd`, `src/level/arena.gd`, `src/level/summary.gd` — today's HUD, footer, arena layout and Summary.
- `levels/level.gd`, `levels/level_*.tscn`, `src/content/levels.gd` — per-level grid sizes and patterns.
- `docs/art.md` ("Level screen", "Arena zoom", "UI pieces"), `docs/design/levels.md` (grid rules) — what the docs say now; 045 updates them.

## Feedback

## Notes
Built. Calls (also in redesign.md, "Decided by implementers", 052):
- **Grid:** `Board.cols` = rows × 15 / 4 and `zoom()` = 1.1875 × 16 / rows (`Board.SCALE`); lane still 58 units at 16 rows. Columns (12 rows) and Checkerboard (20) keep their rows; Pairs goes 18 → 16 rows, dropping its last brick row (96 bricks), since 18 × 3.75 is not whole. Painted columns, starts and end distances are unchanged, so the advance and the boss's arrival at the line are as before; bosses come into view later (≈3 s, 14 s, 4 s), which 044's numbers may want to see. Tests that hard-coded 64 columns were moved 4 columns in.
- **Bar:** ×N in `Title` (56), the count in a new `SmallNumber` (24 → 19, Jersey's pixel grid has nothing nearer 24), coins in `Number` (37 ≈ the mockup's 40). `ComboNumber`, the tier word and `LevelHud.tier()` are gone with the labels and footer.
- **Pause button:** an IconButton with a new `Shape.PAUSE` glyph at `UiTopBar.BACK`; it toggles like Esc, takes no focus, a click on it never launches, and it hides in the Summary (whose back button is in the same spot).
- **Hints:** the launch/onboarding hint line moves into the bar's middle, in the combo's place while the ball waits. The cash-out flies to the coin counter at the bar's right and shrinks to the counter's size as it lands.
- **Panels:** pause and Summary panels stay centred on the new arena frame (`LevelArena.FRAME`).
- **Main menu:** its self-playing arena stays at zoom 1, recentred (grid at (186, 110)) for the 60-column board.
- Gaps: docs (art.md, levels.md) still describe the old layout and 4 columns a row; 045 rewrites them.
