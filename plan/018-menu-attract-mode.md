---
id: 018
title: The main menu's background arena plays itself forever
status: running
kind: build
role: frontend
---

## Original ask
> Create a ticket to make the title screen auto play a game in the background. There is already a game in the background but it is static. Have it play infitely so bricks keep comming in as they are replaced. Does not need to have any mechanics other than the basic paddle, ball, and bricks so as minimal as possible.

Asked how a broken brick comes back, the user picked: "Columns slide in" (when the front column empties, the columns shift toward the paddle and a new column comes in from the back wall, like level 3 keeps bringing bricks).

## Intent
The main menu's background arena (walls, paddle, ball, bricks) is drawn but holds still. It should play a game by itself, with no end: the ball bounces, the paddle returns it, and bricks break. When the front column is gone, the columns slide toward the paddle and a new one comes in from the back wall, so there are always bricks. Only the basic paddle, ball and bricks. No special bricks, items, abilities, combo or coins. Keep it as small as possible.

## Done when
- On the main menu the ball moves at a constant speed, bounces off the walls, the paddle and the bricks, and breaks bricks.
- The paddle moves by itself and never misses, so it goes on forever with no player input *(assumed: never missing)*.
- When the front column of bricks is all broken, the remaining columns slide one column toward the paddle and a new column appears at the back wall, and this repeats without end.
- The logo, buttons, focus, keyboard and mouse control, and Esc behave as they do now.
- `docs/art.md` ("Main menu") describes the moving background in place of "not moving".
- `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- Broken bricks come back by columns sliding in from the back wall, not by respawning in place (the user's pick).
- Basic paddle, ball and bricks only. Nothing else from the game's mechanics.

## Your call
- Whether to reuse the sim (`src/sim/ball.gd`, `src/sim/collide.gd`, `src/sim/paddle.gd`) or write a small bounce loop in the menu script. Pick whichever makes the smaller diff.
- How the paddle tracks the ball, the ball's speed, how long the slide takes, and the HP of each new column (today: 1, 2, 3 from the front).
- Whether a hit makes a sound or effect. Default to none *(assumed)*.
- Whether the ball's path may pass behind the logo and buttons.

## Pointers
- `src/menu/main_menu.gd`: the current static `_draw()` of the walls, paddle, ball and bricks (constants WALL_TOP, BACK_WALL, BRICK, BRICK_HP, MISSING, PADDLE), plus the logo.
- `src/menu/main_menu.tscn`: the scene.
- `docs/art.md`, section "Main menu": the spec for the background.
- `src/sim/level_move.gd`: how level 3 steps bricks toward the paddle, as a reference for the slide.
- `src/sim/ball.gd`, `src/sim/collide.gd`, `src/sim/paddle.gd`: the game's ball, collision and paddle.
- `tests/cases/menu.gd`, `tests/shots/menu.gd`: the menu's test case and shot list.

## Feedback

## Notes
