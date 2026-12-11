---
id: 020
title: The main menu's background game gets the normal particle effects, and its paddle moves smoothly
status: done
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
- Effects: the menu adds an `Fx` node, calls the new `Fx.alone(field)` (lets Fx run with no Round), and sets off Fx's own pieces from its bounce loop with Fx's constants: `_ask` + `_pulse` for a brick hit (chips off the face, flash) and a break (squares back out with the ball, filled once more), `_paddle_hit` for the return. The same calls and numbers as `_on_brick_hit` / `_on_brick_broken` for a plain brick with no combo, so the look is identical; a wall bounce shows nothing, as in the game.
- Layers as in the game: the menu sits at z 20 (ball and logo, buttons over them), its walls, bricks and paddle moved to a child at 10, Fx's layers about them. Left out: shake, freezes, bloom kicks, combo marks, coins and the ball trail (not an event's effect; Fx draws it from a round's balls).
- Jolt: the paddle copied the ball's y, so it turned instantly at every wall bounce and leapt at full speed to each new random aim. Now it heads for where the ball will next reach its line (`_meet`: walls folded, via the back wall when heading out) with limited acceleration (1500 px/s², up to 600 px/s, easing in over the last px). `tests/cases/menu.gd` checks it still meets the ball every time over 10 minutes and its speed never changes by more than 1.5 × that acceleration in a frame, and that the effects come with no combo, shake, freeze or coins.
- `docs/art.md` ("Main menu") updated. Checked by eye with temporary shots of a break and a paddle return (not committed).
