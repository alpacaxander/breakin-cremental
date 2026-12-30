---
id: 425
title: Brick animation presets in the game, to pick from
status: ready
kind: group
parent: 288
blocked_by: []
---

## Original ask
> 3. I cannot decide on the animations based on the mockup and need to see all of the presets for each level in engine.
> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

Earlier (382, 383):
> After the new "boss builds the level" changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
Put 069's brick animation toggles and every preset into the game, so they can be switched while playing each level. The owner then picks a look for each level from the real game (429), not from the mockups. Until the owner picks, the game looks as it does today *(assumed)*.

## Decided
- Every preset is seen in the game, on each level, before any is chosen (the owner).
- The presets come in two sets:
  - 069 round 3's seven, less the slide: Today, Quiet, Springy, Rush, Ripple, Clockwork and Built at the back.
  - Each level's own three, from 384 to 413, in `plan/mockups-ball/r/382/<level>-<n>.json` (made at the owner's ask).
- The slide is not a toggle, since every move slides (305; 382).
- This comes after the boss builds the levels (the owner's order).

## Your call (each child)
- Where the toggles and presets live in the game, and how they are switched *(assumed: from the Admin panel, a dev tool, not a player's setting)*. The game reads nothing under `plan/`.
- The effects' numbers. Start from 381-2's FX module, which carries 069 round 2's numbers.
- Some effects move only the picture, while `src/level/arena.gd` draws a brick where a ball meets it. How to square the two; record the choice.

## Pointers
- `plan/382-boss-builds-animations.md`, Notes: what each toggle does on each level, and which never fire where.
- `plan/069-brick-movement-mockup.md`, Notes: the toggles and the seven presets.
- Mockup pages:
  - `plan/mockups-ball/r/381-2-boss-builds-animations.html` (the FX module);
  - `r/069-2-brick-animations.html`;
  - `r/069-3-brick-animation-presets.html`.
- `plan/mockups-ball/r/382/*.json`, and the tickets `plan/384-*` to `plan/413-*`: each preset's reasons and questions.
- Code: `src/level/fx/fx.gd`, `src/level/arena.gd`, `src/sim/level_move.gd` (the heavy level), `src/debug/admin.gd`.
- Docs: `docs/art.md` ("Moving level", "Effects"), `docs/devtools.md`.

## Feedback

## Notes
