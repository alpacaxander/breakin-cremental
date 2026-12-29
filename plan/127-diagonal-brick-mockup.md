---
id: 127
title: Mockup of a diagonal square brick with jagged sides on the grid
status: cancelled
kind: explore
---

## Original ask
> Another idea for a diagonal square. It should stay on the square grid so the sides are jagged. Another mockup for this.

## Intent
A brick shaped as a diagonal square, built from grid squares so its sides are jagged steps. The mockup shows how it looks among the bricks and how a ball plays off it.

## Done when
- A round in the gallery (`plan/mockups-ball/r/127-1-*.html`, linked from `plan/mockups-ball/index.html`) animates the brick among plain bricks, a ball bouncing off it and breaking it.
- The brick in different places: on each of the three levels' patterns, among plain bricks, by the walls, alone in open field, in a few sizes.
- Notes describe each variant and ask the questions it raises.

## Decided
- It is a diagonal square that stays on the square grid, so its sides are jagged.
- The mockup shows what it might look like in different places; how it gets onto the field is not part of it (asked in planning: "Just give some mockups of what it might look like in different places").

## Your call
- Its sizes, colour and how it breaks.
- How the ball bounces off the jagged sides (off each step as it is, or as if off a smooth diagonal).

## Pointers
- `docs/design/physics.md` (collision, minimum angles), `docs/art.md` (squares, no circles), `docs/palette.md`.
- `plan/mockups-ball/index.html`; `plan/096-measure-ball-build.md` Notes link the published gallery.

## Feedback
- "127 is great. Mark as backlog to come back to. The design is good but doesn't fit into the game currently so I may come back to this later."

> Mark 127, 126, 096 as cancelled or done

(Cancelled: the diagonal brick was never built.)

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m127-1 (`plan/mockups-ball/r/127-1-diagonal-brick.html`). Six live play screens, each with the bot aiming at the diamonds about two thirds of the time: Columns (level 1, 12 rows, a diamond in a gap, one cut into a column, one between columns), Pairs (level 2), Checkerboard (level 3, one at the pattern's front, one in an empty square, a big one deep in), Walls (cut in half by the top wall, touching the bottom wall at its tip, cut by the back wall), Open field (one large diamond alone) and Sizes (four sizes among Pairs bricks). A Kinds sheet below: a plain brick beside the four sizes, then one diamond's damage in six stages. A diamond takes the cells it covers; any plain brick it overlaps is left out.
- My calls (each is a control on screen):
  - **Shape.** The squares with |i| + |j| ≤ n around a centre square snapped to the grid, so the tips are one square and every side steps one square at a time. **Step A 16** uses 16-unit squares (a brick's width; true 45° on screen, but on half rows); **B 32** uses 32-unit squares (2 columns × 1 row, exactly on the cell grid), which is coarser and twice as big at a given n. Sizes n = 2, 3, 5 and 7 under A (80, 112, 176 and 240 units across); under B, n = 2 to 4, so the two smallest are the same.
  - **Colour.** Magenta, lit as a plain brick: its shape is its kind, so it takes no hue of its own. No other colour offered.
  - **HP.** 3 + n hits (plain bricks 3), a placeholder for the mockup only.
  - **Break.** **Whole**: one HP pool; the hole is its own jagged outline scaled about the centre by the share lost (as a plain brick's inset rectangle), and at 0 it breaks into its squares flying outward. **Rings**: each ring of squares holds an equal share of HP and pops off when that share is gone, so it peels from the outside and shrinks, with no hole.
  - **Bounce.** **X Steps**: off each step as it is, the exposed face the ball moves into with the least overlap, so one edge per hit as physics.md asks. A ball can land in a notch and take both faces in a row, which sends it back the way it came; on the whole the jagged side scatters it. **Y Smooth**: as if off a smooth 45° face, the face of the quadrant the ball is in; a level ball comes off it vertical, so the minimum angle has to nudge it every time.
  - **Look.** **Solid**: one shape with no seams, 1 unit inset at its edge as a brick. **Tiled**: every square drawn 14 in 16, which reads as a cluster of squares and is close to 115's broken pieces.
- Questions:
  1. Step A 16 (true 45°, on half rows) or B 32 (on the cell grid, coarser and bigger)?
  2. Bounce X (off each step, scatters, sometimes straight back) or Y (as off a smooth face, predictable, but a level ball goes vertical)?
  3. Break Whole (a stepped hole, as a plain brick) or Rings (it shrinks)? Rings shows HP by size instead of a hole, against 070's rule that the hole is the only mark of toughness.
  4. Solid or Tiled?
  5. Is magenta right, or should it have a colour of its own? If it does something a plain brick doesn't, the palette rule gives it a hue.
  6. What is its HP: the HP of its centre column times its area in bricks (a large one would be very tough), or one brick's worth?
  7. At a wall, does it get cut (Walls' top and back) or does it always stand whole (Walls' bottom)?
  8. Which sizes do you want? Under A, n = 2 fits Columns' 6-column gap; n = 7 is nearly half of level 1's height.
