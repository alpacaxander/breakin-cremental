---
id: 155
title: Mockups of blue booster bricks
status: ready
kind: explore
parent: 133
---

## Original ask
> Give me some mockups for booster brick designs that are blue.

## Intent
Several designs for the booster brick, all blue.

## Done when
- A round in the gallery (`plan/mockups-ball/r/155-1-*.html`, linked from `plan/mockups-ball/index.html` and in its STATUS map) shows several blue booster designs on the field next to the other bricks.

## Decided
- Blue.

## Your call
- The designs, how a ball passing through one shows, and how each tells apart from the splitter brick, which is blue today (palette.md).

## Pointers
- `docs/palette.md` (brick colours, blue), `docs/art.md` (level screen, bricks), `docs/design/bricks.md` ("Booster bricks").
- `src/level/arena.gd` (how bricks are drawn), `plan/mockups-ball/index.html`.

## Feedback
- Round 1: "Give me some more variations like the chevrons for 155". Round 2: more designs in the vein of C (an unlit face with lit marks, its HP shown by marks going dark a pass), as a new round `r/155-2-*.html`; questions 2 and 3 of round 1 left unanswered.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m155-1 (`plan/mockups-ball/r/155-1-blue-booster.html`, gallery version `1797622037-89f6`; `plan/mockups-ball/index.html` lists it, with `"155":"needs-input"` in STATUS). Both files are left in the tree, not committed. Checked with headless Chrome screenshots (the field, the Kinds sheet, and 25 s of simulated play at +100 a pass); nobody has watched it move in a browser.

- **The field:** level 1's Columns (12 rows, violet), walls 2 columns wide every 8, the whole field stepping 2 columns every 2 s (the lanes' 0.05 s stagger left out), the ball playing itself. Boosters roll at 14% and splitters at 10% so the two often sit side by side; explosive, shove and Fracture bricks are there for colour only (no blasts, splits, pushes or breaks into halves). A booster takes 3 passes, the ball goes through without bouncing, and the ball gets +25 units/s a pass (or +100, to see it), its trail spreading out as it speeds up; its speed shows beside "Play". A lost ball is served again at 500.
- **The six designs** (how each tells apart from the splitter, which stays solid lit `0098dc`):
  - A Sky dash: today's booster (dashed line in the background's colour) in sky `00cdf9`, a paler, greener blue than the splitter's. Holed as any brick.
  - B Frame: a 2-unit sky rim round a dim `00396d` face; the hole opens in the face. Reads hollow, a gate.
  - C Chevrons: dim `00396d`, unlit, with three lit sky chevrons pointing away from the paddle. Its HP is its chevrons, not a hole: one goes dark a pass, from the top.
  - D Stripes: the splitter's own blue cut by horizontal lines in the background's colour every 6 units (speed lines); told apart by texture only.
  - E Lit lane: dim `00396d`, unlit, with a 2-unit lit sky dash down its middle; the inverse of today's. Holed as any brick.
  - F Indigo: `3003d9` (Endesga's blue-violet) with today's dash. It may sit too near the boss's violet `7a09fa`.
- **How a pass shows** (all three flash the brick and throw 5 chips in its colour along the ball's way): 1 Flash, as today's spec; 2 Wake, two dotted speed lines in the booster's blue either side of the ball's trail, fading over 0.45 s; 3 Gate ring, a square ring growing off the brick's edges over 0.35 s.
- **Palette:** A, B, C and E bring in sky `00cdf9`, which palette.md does not use yet. It sits between the player's blue and the logo's cyan `0cf1ff`, which is kept out of play so the two never share a screen; A pick there means a new row in palette.md.

Questions:
1. Which design (or which mix, for example C's chevrons on A's sky)?
2. Which pass look: 1, 2 or 3?
3. Is sky `00cdf9` fine in play so near the logo's cyan, or should the booster stay on `0098dc`/`00396d`, which leaves D, or B and E redone in those blues?
