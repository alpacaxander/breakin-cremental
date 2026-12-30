---
id: 426
title: An animation preset picker, and the game's six beats as switches
status: running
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
