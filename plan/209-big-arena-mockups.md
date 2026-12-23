---
id: 209
title: Mockups of very big arenas, to judge removing the 32-row ceiling
status: done
kind: explore
parent: 202
---

## Original ask
> Give me some mockups with very big arenas so I can judge if we can remove the size cap.

## Intent
Arenas well past today's 32-row ceiling, shown so the user can judge whether the ceiling can go. The ceiling exists because a bigger field zooms everything in it down (levels.md "Arena size", design.md open question 3), so the mockups show the field at the size it would draw in the game's 1280 × 720 frame *(assumed)*.

## Done when
- A round in the gallery (`plan/mockups-ball/r/209-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several levels at several arena sizes past 32 rows, each at the size it would draw in the game.

## Decided
- The cap in question is the 32-row ceiling.
- 64 rows is the hard cap on arena size (grid rows, as levels.md counts them).
- 64 rows is fine as the upper limit.
- Each level decides for itself how it meets the speed, density and size parameters.

## Your call
- Which levels: the latest picks of 203 to 208, the three demo levels, or both.
- Which sizes, and how far past 32 rows (36 is where the 24-row levels land at Arena Size 3).
- Whether a ball plays, the boss and moat show, and the field moves.
- How each size reports what it costs: the brick, ball and gap in pixels, the zoom.

## Pointers
- See 202's Pointers.
- `docs/design/levels.md` "Arena size" (the ceiling, the zoom and what it costs at 32 rows); `docs/art.md` "Small sizes" and "Arena zoom"; `docs/design.md` open question 3.
- The latest rounds of 203 to 208 in the gallery: `r/203-2-wide-bands-grow.html`, `r/204-4-halftone-sizes.html`, `r/205-4-slabs-sizes.html`, `r/206-4-relay-grow.html`, `r/207-4-shove-sizes.html`, `r/208-2-squadrons-sizes.html`.

## Feedback
- Approved as drafted.

- Round 1, the user: "Lets make 64 rows the hard cap. Make sure to check if this prototype is using squares or bricks when it is refering to rows." The planner checked: the bricks, zoom and pixel sizes use the game's grid rows (a painted brick 2 rows tall, a row 2 squares), but the arena frame, the ball's bounds and the paddle's share of the side use 64 units a row where the game has 32 (`H: rows * 64`; `Board.CELL` is 16 × 32), so every field draws twice as tall as it would, its lower half empty. Round 2 (`r/209-2-*.html`): round 1 with the height fixed, the sizes capped at 64.


- Round 2, the user: "209, 64 Looks ok as an upper limit. Each level should determine its own implementation of fullfilling the speed, density, and size parameters." Closed.


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m209-1 (gallery round 209-1, `plan/mockups-ball/r/209-1-big-arenas.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- Levels: all nine, the three demo levels and the latest pick of each of 203 to 208 (Stairs' wide bands, Halftone, Slabs, Molars, Big blocks, Squadrons), picked with a button. Each paints its pattern as its round does (Halftone by square, the others by painted brick), then the game's cut into bricks of 1 to 4 squares.
- Sizes: 40, 48, 64, 96 and 128 rows, picked with a button. Below the chosen size, the same level at 32 rows, today's ceiling, for comparison. A size past a level's Arena Size 3 is drawn as if Arena Size had more copies: 15 more columns of run a copy, the pattern going on down, the boss rows × 2 columns square, as levels.md has it. Squadrons gets taller files, as 208-2 does, so at 96 and 128 rows its files nearly fill the height.
- True size: each screen is drawn in device pixels for a 1280 × 720, 1920 × 1080 or 2560 × 1440 screen (1080p by default), with every edge on a whole pixel, as Godot draws with no 2D antialiasing. A gap under half a pixel comes and goes. Wider than the window, it scrolls sideways.
- Costs: under each screen, the zoom, the bricks to the moat, and on the screen picked: the 1 × 1 and upright brick, the gap, the ball, the paddle (and its share of the open side) in pixels, and how long the ball takes to cross the grid. A table gives the same for every size from 12 to 128 rows.
- Moving: the ball plays itself, the paddle chases it at its real speed (600 units/s) and counts lost balls, and the field steps a column a second with the boss and moat. Each level's own waves and movement are left out (only the plain advance); the boss throws nothing. Time 1×, 4× or 16× (at 1× the boss takes minutes to arrive on a big field).
- Toggles: plain bricks or mixed kinds (explosive, splitter, shove, booster, Vault), to judge whether the kinds still read apart; glow on or off (a shadow-blur stand-in for the bloom, sized in screen pixels).

Questions:
- Up to which size does a level still read and play: 40, 48, 64, or more? Or should the ceiling go and something else answer what a big field costs?
- If the cap goes, should anything stop shrinking past a size (the gap, the ball, the paddle kept at a least size in pixels), or is shrinking with the field fine?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m209-2 (gallery round 209-2, `plan/mockups-ball/r/209-2-big-arenas-true-height.html`).

What changed from round 1:
- The field's height: a grid row is 32 units (2 squares of 16, as `Board.CELL` is 16 × 32), so the arena frame, the ball's bounds and the paddle's range now fill the frame's 608 game pixels at every size, with no empty lower half. The paddle's share of the open side is counted the same way (96 units of rows × 32), so it is twice round 1's figure.
- The sizes, capped at 64 rows: 36 (where the 24-row levels land at Arena Size 3), 40, 48, 56 and 64. The table runs 12 to 64 rows (44 and 56 added, 96 and 128 dropped).
- Everything else as round 1: the nine levels, true size on a 720p, 1080p or 1440p screen beside the same level at 32 rows, plain or mixed kinds, glow, time 1×, 4× or 16×.

Questions:
- Up to which size does a level still read and play: 36, 40, 48, 56 or 64? Is 64 the ceiling, or should it come down?
- Past 32 rows, should anything stop shrinking at a least size in pixels (the gap, the ball, the paddle), or is shrinking with the field fine?
