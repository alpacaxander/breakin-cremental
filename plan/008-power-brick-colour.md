---
id: 008
title: Mockup of the Power Brick colour options
status: ready
kind: explore
---

## Original ask
> Power brick being red makes it look locked or unavailable. Is there another color we can use that still makes it look special?

> Create a mockup ticket for these options and mark it ready.

"These options", as the planner gave them and the user asked to mock up:

| | Colour | Why it works | Cost |
|---|---|---|---|
| **A** | Amber `ffa214` | Still reads as warm and "power-up", and is clearly not red. | It's the combo's middle colour, so a combo flash on a brick briefly matches it. It's also near gold bricks (`ffc825`), so it would need checking with both on one board. |
| **B** | Lemon `ffeb57` (unused) | The strongest classic arcade power-up look, and far from red. | It sits next to gold, so Power Bricks and gold bricks could be mistaken for each other. |
| **C** | Keep `ff5000`, change the shape | Draw the drop's square inside the brick, or give it a slow pulse. It reads as special through shape and motion, and it shows what the brick does. | It's still near red, but the shape tells it apart from a refusal. Nothing else in the palette changes. |
| **D** | Indigo `3003d9` (unused) | Cool, unlike anything in the danger range. | Dark, so it glows weakly. It's close to the strongest bricks' deep violet and to the placeables' blue. |

For A, B or D, move the whole abilities colour (drops, the charged ball's rim, the Zap, blasts, the ability upgrade nodes) rather than just the brick. The brick and its drop are one idea, so they should stay one colour.

## Intent
The Power Brick is drawn in the abilities orange (`ff5000`), which with bloom drifts toward the danger red (`ff0040`) used for "can't afford" and "doesn't fit", so it reads as locked or unavailable. The user wants to see options A to D above, next to the current look, to pick one that still makes the Power Brick look special.

## Done when
- An artifact shows the current Power Brick and options A to D side by side, each lit on the game's background with bloom, next to plain bricks at every HP step, a gold brick, an hourglass brick, the ball, the paddle and a "can't afford" red element.
- For A, B and D, each option also shows its drop, a charged ball's rim and an Abilities upgrade node in the new colour.
- For A, a combo flash on a brick is shown beside the Power Brick.
- For C, the mark or pulse is shown in motion.
- The link is in Notes, and the ticket is at `needs-input` for the user to pick.

## Decided
- The options are A to D above.
- For A, B and D, the whole abilities colour moves, not only the brick.

## Your call
- Whether the mockup is a hand-made HTML page or built from real screenshots.
- For C, which mark or pulse to show (one or two variants).

## Pointers
- `docs/palette.md` — every meaning's colour and the one-colour-per-meaning rule.
- `src/ui/palette.gd` — `ABILITY`, `DANGER` and the other colours, and `lit()` (how lit colours are pushed over the bloom threshold).
- `docs/art.md` — brick sizes (16 × 64 cell, drawn at 14 × 62), bloom and the drop and charge visuals.
- `docs/combo-effects.md` — the combo's flash on hits, for option A.
- `tests/run.sh shots` — real screenshots, if the mockup is built from the game.

## Feedback

## Notes
