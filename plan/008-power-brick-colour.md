---
id: 008
title: Mockup of the Power Brick colour options
status: done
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
> Add a ticket to implement the B Lemon For the color.

Closed: ticket 015 builds option B.

## Notes
- **Mockup:** https://claude.ai/artifact/RG9Hky3SorUU3mv5537LDd. One board each for Current, A (amber), B (lemon), C1 (orange with a drop mark), C2 (orange with a slow pulse) and D (indigo). Every board shows the same slice of level 1 (zoom ×4/3): plain bricks at 1 to 4 HP, gold, hourglass, two Power Bricks, the ball, a charged ball's rim, a drop on its way to the paddle, a red ghost of a placed brick that doesn't fit, the HUD's ability readout, an owned Abilities node, a can't-afford Buy and the red low timer. A Bloom switch shows rest, mid combo and combo top (glow ×1, ×2 and ×3, like `GLOW` to `GLOW_MAX`).
- **Hand-made, checked against real screenshots (my call).** The boards are drawn on a canvas. Each lit colour is drawn at its hue's full brightness, as the screenshots show (ff5000 stays ff5000, 1 HP shows as ff6afd), with a two-level glow added in linear light and tuned against `play_charged.png`. Crops of that screenshot, the hub's owned Power Brick node and the HUD readout sit at the top so the Current board can be compared with the real game. CRT is off.
- **Combo flash (A).** On every board, the brick under the first Power Brick breaks every 1.8 s with the combo's mark at heat ⅓ (combo about 20). At that heat the fire is exactly amber `ffa214`: a 67-unit square ring with a 3-unit line, plus thrown squares.
- **C variants (my call).** C1 puts a socket in the brick: a 10-unit base-colour square with a 6-unit lit square in it, i.e. the drop's square. C2 pulses: every 1.6 s the glow rises from boost 4 to 10 and the brick grows by 2 units. Both are animated, with a Pause button. Under reduced motion the page starts paused on a frame that shows the combo's mark.
- **Dims (my call, not tuned).** A and B use `bf6f4a` (Endesga's rust-tan) for an owned node's fill. Lemon has no darker shade in Endesga 64 that is still readable under the primary text. D uses `0c0293`.
- **Question:** Which option do you want: Current, A, B, C1, C2 or D? Or a mix, such as A or D with the C1 mark? If it's A, B or D, check the dim fill on the Abilities node too.
