---
id: 020
title: The main menu's background game gets the normal particle effects, and its paddle moves smoothly
status: running
kind: build
role: frontend
---

## Original ask
> Write a new ticket to give the normal particle effects to the title screen background game. Also the paddle seems to jolt arround too much.

## Intent
The main menu's self-playing background (ticket 018) draws no effects. It should show the game's normal particle effects for what happens there: hits and breaks on bricks, and the ball bouncing off the walls and the paddle *(assumed: the effects of those events, as the game draws them in a level)*. The background's paddle also jolts around too much and should move more smoothly.

## Done when
- In the menu background, a brick hit or break and a ball bounce show the same particle effects the game shows for those events in a level.
- No effect from a mechanic the background doesn't have shows up: combo, items, abilities, coins or the end of a round *(assumed)*.
- The paddle no longer jolts. It moves smoothly as it follows the ball, and it still never misses.
- The menu still has no sound, and the logo, buttons and controls behave as now.
- `docs/art.md` ("Main menu") says the background shows the effects.
- `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- The effects are the game's normal ones, not new ones made for the menu (the user's words).

## Your call
- How to reuse the game's effects without a Round. `Fx` listens to a Round's signals. Either drive its handlers or helpers from the menu's own bounce loop, or pull out the few pieces needed. Pick the smaller diff that keeps the look identical.
- Whether screen shake, freeze frames or bloom kicks belong in the background. Default to leaving them out, so the menu stays calm *(assumed)*.
- What makes the paddle jolt, and the fix (for example how its aim is picked on each return, or how it accelerates).

## Pointers
- `src/menu/main_menu.gd`: the background's bounce loop (the paddle's chase and `_aim`, the ball's bounces, brick breaks, the column slide).
- `src/level/fx/fx.gd`: the game's effects. See its handlers for brick hit, brick broken, ball bounced and paddle hit, and the helpers they call.
- `src/level/arena.gd`, `src/level/level.gd`: how Fx is put in the arena and wired to a round (`fx.watch(round)`).
- `docs/art.md`, sections "Effects" and "Main menu".
- `plan/018-menu-attract-mode.md`: the Notes on how the background was built.
- `tests/cases/menu.gd`, `tests/shots/menu.gd`: the menu's test case and shot list.

## Feedback

## Notes
