---
id: 001
title: Admin panel buttons that open the special screens
status: ready
kind: build
---

## Original ask
> No end of game screen eg thanks for playing demo, wishlist on steam.

> There might be certain scenarios like this where there is a special screen for certain conditions. Add dev menu buttons to go to these screens

## Intent
The user hadn't seen the demo's end screen (`src/menu/end.gd`) because it only shows once, after the round that first clears the last level. Other screens may also only appear under certain conditions. The user wants the Admin panel (the dev menu) to have a button for each of these screens, so each can be opened on demand.

## Done when
- The Admin panel has a button for each screen that only appears under a condition, the demo's end screen included, and pressing it opens that screen.
- After a jump, the screen's normal way out (back button, Esc, Keep Playing and so on) still works.
- `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- These are buttons in the existing Admin panel (`src/debug/admin.gd`), which is in debug builds only.

## Your call
- Which screens count as "special". Find every screen, overlay or popup that only shows under a condition: the end screen, and possibly the onboarding hints, first-clear or key rewards, or a round's Summary when a level is first cleared *(assumed candidates; check the code)*. Say in Notes which ones you included and which you left out, and why.
- Whether a jump leaves the save as it is, or sets up the condition the screen needs (for example a level being cleared). If it changes the save, make that clear on the button.
- Where the buttons go in the panel and what they're called.

## Pointers
- `src/debug/admin.gd` — the Admin panel; `_button` builds its buttons.
- `src/main.gd` — navigation: `Main.show_end()`, `show_hub()`, `show_level(n)`.
- `src/menu/end.gd` — the end screen; `EndScreen.take()` is its once-only condition.
- `src/autoload/hints.gd` — the onboarding hints and their seen counts.
- `docs/devtools.md` — what the Admin panel has today. Update it to list the new buttons.

## Feedback

## Notes
