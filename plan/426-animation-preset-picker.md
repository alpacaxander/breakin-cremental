---
id: 426
title: An animation preset picker, and the game's six beats as switches
status: done
kind: build
parent: 425
blocked_by: [415]
---

## Original ask
> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

## Intent
A way to switch, while playing a level, between 069's seven presets and that level's three, and to flip each toggle by hand. This ticket makes the game's own six beats switchable. 427 and 428 add the ideas.

## Done when
- While a level is played, the picker lists 069's seven presets (less the slide) and that level's three from 384 to 413. Picking one changes the look at once, with no restart.
- Each toggle can be switched by hand. A preset shows as picked while the toggles match it, as on 381-2.
- The game's six beats switch on and off: warning glow, landing shake, landing squares, arrival swell, hit flash, break pop.
- An idea a preset names that the game doesn't have yet is ignored, as on 381-2.
- With nothing picked, the game looks as it does today.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/devtools.md` says how to use it.

## Decided
- 425's.

## Your call
- 425's.
- Whether the pick is remembered between runs.

## Pointers
- 425's.

## Feedback

## Notes
- Built: `src/debug/looks.gd`, a window of its own (F1 in a debug build, at the top right, can stay open while the round plays), with 069's seven presets, the open level's three and the picked one's note, and a switch for each of the six beats. They live in `Fx.looks` (a static, all on by default). The warning glow is gated in `LevelArena._step_glow`; the landing shake, squares and arrival swell in `Fx._land`; the hit flash on a brick that holds (a ball's swell and chips, a proc's chips) and the break pop (squares and swell) in Fx. Checked in `tests/cases/fx.gd` (`_looks`) and seen in a screenshot on Blocks and Columns.
- Your call, where: its own tool file and window, not a section of the Admin panel, so it is small, sits away from the paddle and can stay open mid-round (devtools.md: one file a tool). The presets are copied into `src/debug/looks.json` (069's under "069", each level's under its pattern's name) because the game reads nothing under `plan/`. A preset is lit while the switches match the one picked last, not the first match as on 381-2: with the ideas ignored, most presets match Today until 427 and 428 land.
- Your call, remembered: no. Every run starts on today's look, so a normal play, the tests and the shots never pick up a dev's choice. The switches carry from level to level within a run, and the level row follows the level open.
- Your call, numbers and picture vs. rules: nothing new here. The six beats keep today's numbers, and none of them moves a brick's picture, so the question is 427's and 428's.
