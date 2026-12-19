---
id: 160
title: Paddle Size has no half-arena cap
status: done
kind: build
parent: 133
---

## Original ask
> The paddle size upgrade has a 'up to half the size of the arena' disclaimer. Remove that functionality and disclaimer.

## Intent
Paddle Size no longer stops at half the arena's height, and no text says it does. The cap was never built (physics.md marks it *planned*), so this removes the text and the plan for it.

## Done when
- Paddle Size's text (`data/upgrades/paddle_size.tres`) no longer mentions half the arena, in the game and in `docs/design/upgrades.md`'s table.
- `docs/design/physics.md` and `docs/design/upgrades.md` ("Upgrades with a natural ceiling") no longer give Paddle Size a cap, planned or built.
- No code caps the paddle's length by the arena.
- `tests/run.sh test` and `boot` pass.

## Decided

## Your call
- Whether Paddle Size's ranks or growth change now it has no ceiling *(assumed: they stay)*.

## Pointers
- `data/upgrades/paddle_size.tres`, `src/sim/paddle.gd`, `docs/design/physics.md` (the paddle, "Slow at first"), `docs/design/upgrades.md`.

## Feedback

## Notes
- Dropped "to half the arena's height at most" from Paddle Size's text (`paddle_size.tres`, upgrades.md's table and `tests/cases/play_hub_menu.gd`'s expected text), the planned cap from physics.md's "Slow at first", and paddle size from upgrades.md's "natural ceiling" list.
- No code capped the length (`Paddle.solid()` only clips the part past a wall), so no code changed.
- Your call: ranks (10) and growth (×6) stay; nothing in this ticket measured a need to change them.
- `tests/run.sh test` and `boot` pass.
