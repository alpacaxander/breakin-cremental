---
id: 434
title: The level dialog shows no locked levels
status: done
kind: build
---

## Original ask
> Do not show the locked levels in the level select modal

## Intent
- The level dialog (opened by the top bar's PLAY) shows a card only for levels the player can play: cleared ones and the next one unlocked. A locked level has no card at all, not a dimmed one under a padlock.

## Done when
- On a fresh save the dialog shows level 1's card only; after each first clear, one more card shows.
- No padlock or dimmed card is drawn in the dialog.
- docs/art.md's "Level dialog" paragraph says so.
- `tests/run.sh test` passes.

## Decided

## Your call
- How the cards lay out when there are fewer than 10 (still rows of 5, centred, is a sensible start), and whether the panel shrinks to fit.
- Whether the `lock` glyph becomes unused and can go.

## Pointers
- `src/hub/level_dialog.gd` — the dialog and its cards.
- `src/hub/card.gd` — a card, its locked look.
- `src/autoload/progress.gd` — `unlocked`.
- `docs/art.md` — "Level dialog".

## Feedback

## Notes
- The dialog still builds a card per level but hides the locked ones (`visible = Progress.is_unlocked(n)` in `refresh`), so the arrows pass over them; the padlock, the 30% fade and the disabled/focus/cursor switching are gone.
- Layout: still rows of 5, the grid centred (cards no longer expand to fill); the panel keeps its 920 px minimum width so BACK and PLAY stay apart, and its height follows the rows (one row until level 6 opens). Checked in `shots hub` (fresh, mid).
- The `lock` glyph had no other user and is deleted from `UpgradeIcon`; the padlock's UNIT became TICK (24 px). docs/art.md's "Level dialog" and design.md's upgrade-screen hint line updated.
- Tests: hub.gd and play_hub_menu.gd now check that locked cards are hidden (one card on a fresh save, two after the first clear); `tests/run.sh test` passes.
