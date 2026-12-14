---
id: 047
title: Mockup of the play screen with a bigger arena
status: running
kind: explore
parent: 046
---

## Original ask
> With the changes being worked on right now the play area can give more room to the actual arena since there is less information needed on the screen. Specifically, What info must be on the screen with the new design in order of importance?

> 1. This should be only shown when bricks get close to it. Update ticket if needed.
> 2. The power queue can be a set of icons behind the paddle and maybe some hint to use it when powers are first introduced.
> 3. Not needed.

(1 is how close the field is to the loss line; 2 the power queue; 3 a readout of spare balls left.)

## Intent
With no timer, Setup, score target or placeable tray, the play screen needs much less around the arena, so the arena can take more of the screen. The mockup shows the play screen laid out for the redesign: the loss line's glow appears only as bricks near it; the power queue is a set of icons in the strip behind the paddle, with a hint to use it the first time powers appear; there is no readout of spare balls. What is left of the HUD (the combo and the round's coins, the parts with a job left) is fitted around the bigger arena.

## Done when
- A round in the mockups artifact shows the play screen at 1280 × 720 with the arena larger than today's, in a few layouts to pick from.
- It shows the loss line hidden with the bricks far off and glowing as they near it, the power queue as icons behind the paddle, and the first-time hint for the queue.
- Notes list what each layout keeps, moves or drops, and the questions for the user.

## Decided
- The loss line shows only as bricks get close to it (ticket 028 builds this).
- The power queue is a set of icons behind the paddle, with a hint to use it when powers are first introduced.
- No readout of spare balls left.
- No timer, SETUP, score against a target, placeable tray or footer pieces for them.

## Your call
- How much bigger the arena gets, and how. The grid is 2:1 (columns = rows × 4), so the screen's width limits it: today ~1094 px wide (58 paddle lane, 1024 grid, 12 walls) by 524, which grows to ~1.17× at most edge to edge. A variant that changes the aspect or the lane is fine to show, marked as such.
- Where the combo and coins go, and their size; whether the level's name or a brick legend stay anywhere.
- The queue icons' look, how many show, and the hint's words and place.
- Whether to show the boss's HP or distance; ticket 048 handles how HP looks, so keep it light here.

## Pointers
- `docs/design/redesign.md` — the redesign: the advance, the loss line, the power queue.
- `docs/art.md` — "Level screen" (today's HUD, footer, strip behind the paddle, charges in reserve) and "Arena zoom".
- `docs/palette.md` — colours and their meanings.
- `src/level/hud.gd`, `src/level/arena.gd` — today's HUD and arena drawing.
- `tests/out/shots/` — screenshots of today's game, if present (`tests/run.sh shots level` makes them).
