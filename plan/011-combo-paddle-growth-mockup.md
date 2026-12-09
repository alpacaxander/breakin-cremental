---
id: 011
title: Mockup of an upgrade that grows the paddle with the combo
status: ready
kind: explore
---

## Original ask
> Create a mock up ticket for an upgrade that grows the paddle based on combo size. Mark as ready.

## Intent
The user wants to see a new upgrade: the paddle grows as the combo grows. The mockup should show how it looks and feels in play, so the user can judge it before it is built.

## Done when
- An artifact shows the paddle growing as a combo builds, from no combo up to a high one, and what happens when the combo ends.
- It shows the upgrade's node in the upgrade web: its title, its text, its ranks and their effect, and roughly where it would sit.
- The link is in Notes, and the ticket is at `needs-input` for the user to judge.

## Decided
- It is an upgrade, bought in the web.
- The paddle's size follows the combo's size.

## Your call
- How size maps to combo (steps at combo tiers or smooth, and how big it gets), how it shrinks when the combo ends, and whether to show one or a few variants side by side.
- The category, price band and ranks to propose, and how it stacks with Paddle Size.
- Whether the mockup is an HTML page or built from the game.

## Pointers
- `docs/combo-effects.md` — the combo's tiers and effects, and how they look today.
- `src/sim/combo.gd` — how the combo counts and ends.
- `src/sim/paddle.gd`, `data/upgrades/paddle_size.tres` — the paddle and the existing Paddle Size upgrade.
- `docs/design/upgrades.md` — the categories, the web's groups by level and every upgrade's cost.
- `docs/art.md`, `docs/palette.md` — paddle and combo visuals; the combo heat colours.

## Feedback

## Notes
