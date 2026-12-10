---
id: 011
title: Mockup of an upgrade that grows the paddle with the combo
status: done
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
> Add a ticket to implement this but make it 1% growth per combo per copy, no cap.

Closed: ticket 014 builds it.

## Notes
Mockup: [Combo Reach](https://claude.ai/artifact/4dAUiArEs6xdhWFLK7jh3v), an HTML page (not built from the game): a playable 16-row arena (steer with the mouse, or the bot plays) with the HUD's combo, the paddle at each combo from 0 to 160 and at the end, and the node in the web.

What I chose (Your call):
- **Name and place.** Combo Reach, Arena (cyan), in First moves two steps left of the upper Combo Window (col 7, row 9 from the seed's column 6), where the web has room. Nothing else moves.
- **Size.** +6% of the base 96 per ×N step, up to +30% per copy, 3 copies (ceilings +30/+60/+90%, reached at combo 25, 50, 75). It counts in shares of the base, as Paddle Size does, so the two add and it gives the same units whatever Paddle Size is owned. At the top (5 Paddle Sizes, 3 copies) the paddle is 288 + 86 = 374 units: 73% of a 16-row board, 58% of level 3's.
- **Price.** 300, 1,500, 7,500 (×5): the first copy in level 2's band, the others in level 3's.
- **Look.** The grown length is drawn at both ends in the combo's colours (body in its dim `8a4836`, stripe in fire), so it reads as the combo's, not Paddle Size's. Each growth pops over 0.15 s with a small overshoot and a flash.
- **Variants side by side.** A grows on each ×N step, B jumps at the tier words (WARM, HOT, BLAZING, MELTDOWN), and C grows a little with every hit. For the end, it either burns off (holds 0.3 s, the cash-out's grow, then sheds the fire ends as squares toward the open side over 0.25 s, landing with the smash) or snaps back at once. My picks are A and burn off.

Questions:
1. Which growth: A, B or C?
2. When the combo ends: burn off or snap?
3. Is the size right: +6% a step, +30% a copy, 3 copies?
4. Is the place and price right: off the upper Combo Window, 300 / 1,500 / 7,500?
