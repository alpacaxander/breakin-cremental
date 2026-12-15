---
id: 066
title: Explanatory lines are gone from pause, settings, end screen and summary
status: done
kind: build
---

## Original ask
> Write a ticket to remove the 'retry or upgrades ends the round with nothing paid' hint and mark it ready.

> Update the ticket to also remove the settings hints. Remove the end screen hints. Remove the summary hints.

## Intent
Four screens lose their always-on lines of explanation, and nothing else about them changes:

- **Pause panel:** the line "Retry or Upgrades ends the round with nothing paid" goes. Retry and Upgrades still drop the round unpaid.
- **Settings:** the hint at the end of each toggle row goes: "Scanlines and a curved screen", "No flashes, a softer glow, less shake", "Alt+Enter, on any screen", "Silent while the window is out of focus". The toggles and what they do stay (Alt+Enter still toggles fullscreen).
- **End screen:** "That was every level in the demo." and "Your save is kept: play on to buy the rest of the web and beat your best rounds." go, leaving the title and the buttons.
- **Summary:** the "Boss defeated" / "Level N unlocked" line under the title on a clear goes. The onboarding hints the Summary shows on a round that fell short stay *(assumed: these are counted onboarding hints, not the always-on line)*.

## Done when
- None of the lines above appear in the game.
- The docs no longer describe them (`docs/art.md`, `docs/demo-release.md`, `docs/design/overview.md`).
- `tests/run.sh test` passes, with the checks for these lines removed rather than inverted *(assumed)*. The checks that a clear says LEVEL CLEARED stay.
- `tests/run.sh shots` runs clean for the screens touched.

## Decided

## Your call
- Whether `docs/demo-release.md` drops O11 or keeps it as a removed item.
- How each screen's layout closes the gap the lines leave.

## Pointers
- `src/level/level.gd` — `UNPAID` and the `Unpaid` label in the pause panel.
- `src/menu/settings.tscn` — the `Hint` labels in the CrtRow, CalmRow, FullRow and MuteRow.
- `src/menu/end.tscn` — the `Over` and `PlayOn` labels.
- `src/level/summary.gd` — the line under the title on a clear (around line 70).
- `tests/cases/hints_arena.gd` — the O11 check and the header comment naming it.
- `tests/cases/play_level.gd`, `tests/cases/level.gd`, `tests/cases/play_hub_menu.gd` — checks for "Level 2 unlocked" and "Boss defeated".
- `docs/art.md` — the pause panel, Summary, Settings and end screen sections.
- `docs/demo-release.md` — O11 and the Summary and pause panel bullets.
- `docs/design/overview.md` — the Summary row ("Boss defeated" or the level it unlocked).

## Feedback

## Notes
- Removed the pause panel's `Unpaid` label and `UNPAID`, the four settings `Hint` labels, the end screen's `Over` and `PlayOn`, and the Summary's clear line (and its now-unused `unlocked`). The tests' checks for these lines are gone; the LEVEL CLEARED checks and `Progress.unlocked == 2` stay. The `o11_paused` shot is renamed `o7_paused` (it still shows O7 under the pause panel).
- O11 stays in `docs/demo-release.md` marked *Cut*, like O12; item 14 says so, and "What the game already says" loses its pause panel bullet.
- Layout: nothing added to close the gaps. Each panel is a container sized to its contents, so it shrinks; the settings toggle rows keep just their checkbox. Checked in the menu, ending, level, hints_arena and hints_level shots.
- `tests/run.sh test` passes.
