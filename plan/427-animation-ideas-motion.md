---
id: 427
title: "Animation ideas that move a brick's picture: column wave, row cascade, stepped slide, wind-up, shiver, overshoot, elastic shove, idle bob, hit recoil"
status: running
kind: build
parent: 425
blocked_by: [426]
---

## Original ask
> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

## Intent
069's nine ideas that offset where a brick's picture is drawn, each a toggle in 426's picker. Each one works on every level's own motion, as 381-2 has it.

## Done when
- These nine ideas are in the picker and show on every level as on 381-2:
  - column wave
  - row cascade
  - stepped slide
  - wind-up
  - shiver
  - overshoot
  - elastic shove
  - idle bob
  - hit recoil
- They change only the picture, never where the rules have a brick.
- No idea draws a brick far from its place. On 381-2, stepped slide, column wave and row cascade threw Invaders' squadrons up to 1,900 units out of place (406's notes); in the game they don't.
- The presets that use them (Ripple, Clockwork and the levels' own) look as their notes describe.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/art.md` lists them as toggles, off by default.

## Decided
- 425's.

## Your call
- 425's.

## Pointers
- 425's.
- `plan/406-animation-preset-invaders-2.md` (Notes: the Invaders fault).

## Feedback

## Notes
