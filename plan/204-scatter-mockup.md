---
id: 204
title: Mockups of Scatter, a level of lone bricks, one from Perlin noise
status: done
kind: explore
parent: 202
---

## Original ask
> 3. Scatter give me some mockups of this including at least one perlin noise type layouts.

The idea it answers, as the planner pitched it:

> **Scatter.** Single bricks spread over the full height, painted to look random. The whole field moves as one, a column every second, with no waves: the calm level. It suits Chain Lightning, which jumps from brick to brick, and is hard for Explosion.

## Intent
Several layouts of Scatter, lone bricks spread over the field, at least one of them laid out by Perlin-type noise.

## Done when
- A round in the gallery (`plan/mockups-ball/r/204-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several Scatter layouts, at least one made from Perlin-type noise, each moving through its whole movement cycle.

## Decided
- At least one layout is Perlin-noise-type.
- The movement as pitched: the whole field as one, no waves *(assumed: the user said nothing against it)*.
- C Halftone (the dither).
- Levels painted by square, so the dither keeps its single-square holes.
- One run of noise for the whole length of the level, no repeating tile.
- Brick Density is Rise: the whole density curve lifts, so the cores spread and the edges fill.
- With Arena Size the noise runs on into the new rows at the same scale.

## Your call
- The other layouts, the noise's scale and threshold, and how a noise layout becomes a pattern that repeats.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "This is not really using the variable sized blocks to its fullest protential. It should feel much more like a perlin noise but it doesn't." Round 2 (`r/204-2-*.html`): Perlin layouts that read clearly as noise, making full use of the bricks of 1 to 4 squares (the game's variable sizes). Round 1's "lone" rule (no brick beside another) is the implementer's to keep or drop. Round 1's three questions left unanswered.
- Round 2: "Now give some versions with perlin density of bricks. This would look like high density has no holes, and lower density has higher and higher amounts of holes. Does that make sense?" Round 3 (`r/204-3-*.html`): some versions where Perlin noise sets the density of bricks: where it is high the bricks are solid with no holes, and as it falls there are more and more holes. Round 2's three questions left unanswered.
- Round 3, the user's answers: "1. C, I like the dither like effect of C. 2. I am not sure what this question means. 3. One run of noise for the whole length of the level." Asked question 2 again (C's single-square holes are finer than today's one-brick tiles), they chose "Paint by square". And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 4 (`r/204-4-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call.

- Round 4, the user: "1. Rise 2. Run on."


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m204-1 (`plan/mockups-ball/r/204-1-scatter.html`, gallery version `1797967849-e8f7`; `index.html` lists it). Both left in the tree, not committed. Its script ran 130 s of play against a stubbed DOM with no error; nobody has looked at it in a browser yet.

- **Four layouts**, live and side by side: A Perlin clouds (the noise's highest cells first), B Perlin veins (its cells nearest zero, so bricks follow winding lines), C Even scatter (best-candidate blue noise), D Jittered grid (one brick in each block a brick row tall, odd rows' blocks shifted half a block). Each a play screen with the self-playing ball and a strip under it: the whole level as painted, what is left, the repeats' seams, the view and the loss line moving over it.
- **Lone** (my call): no brick beside another in its row or above or below it; diagonal neighbours are allowed. Every layout keeps it, copies included. In dense parts of A and B that makes small checkerboard patches.
- **Size** (my call): level 4 by the guidelines in levels.md: 24 rows (90 × 24, zoom 0.79), 25% fill so 3 bricks a column (×1.2 on level 3), front at column 24, pattern to 101, moat, boss at 106 (48 wide), so ~105 s to the line at a column a second.
- **Noise** (my call): one octave of classic Perlin, lattice cells 4, 8 or 16 columns wide and square on screen. There's no threshold: the layout takes cells in noise order until it reaches the fill (20, 25 or 33%), so the fill stays fixed and the scale only changes how clumped it looks.
- **Repeat** (my call): the noise wraps along x with the repeat's period (32 or 64 columns), so a copy joins the next with no seam and the scene would hold one painted tile, as `repeat` does today. "None" makes the whole 78-column run at once with nothing tiled, which in the game would mean painting the whole length.
- **Movement** as decided: the whole field, boss included, steps 1 column every 1 s, with the glow 0.4 s before, the slide and the 2 s ball wait. There are no waves.
- Painted bricks are cut 4, 3+1, 1+3 or 2+2 squares, mostly 3. 10% are explosive (one whole painted brick, 64-unit blast), which shows how little a blast reaches here.

Questions:
1. Which layout, or which ones, should go on to a build, and at what scale and fill?
2. Lone as built (diagonals allowed), or stricter, with no diagonal neighbours either? Stricter caps the fill at 25% and breaks up the checker patches.
3. A 32-column wrapping tile, or one noise run the whole length?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m204-2 (`plan/mockups-ball/r/204-2-scatter.html`, gallery version `1797969654-f61f`; `index.html` lists it). Both left in the tree, not committed. Its script ran 130 s of play against a stubbed DOM with no error, and a headless Chrome screenshot of the first frame looks right; nobody has watched it move in a browser yet.

- **Lone dropped** (my call): noise needs bricks touching, and only touching bricks let the fill use flat and 2 × 2 shapes. Round 1 could only cut each lone brick down its own column.
- **Fractal Perlin** (my call): 1 to 3 octaves (default 3), scale 8, 16 or 32 columns (default 16), the threshold set by quantile so the fill stays at 20, 25 or 33%. Repeat 32 or 64 columns (default 64, as 32 shows the copies plainly), the noise wrapping along x so copies meet without a seam, or none.
- **The fill is the game's** (bricks.md, "Brick shapes"): explosive 1 × 1s first (2.5% a square, 10% a painted brick's 4), then sizes 3 half the time and 4 or 2 a quarter, a random shape that fits, column by column from the paddle side, then 1 × 1s. Each copy is filled on its own. Each screen lists the share of each size.
- **Four layouts:**
  - A Islands: noise painted by brick (1 × 4 squares), as the game paints today. It needs only a new pattern scene. Its edges are steps a brick tall.
  - B Contours: painted by square, so the edges follow the noise and leave 1 × 1s and 2s along them. It needs the level painted by grid square, not by brick.
  - C Grain: the noise's height picks the size, with 4s on the peaks, then 3s and 2s, and a dithered fringe of 1 × 1 dust (55% of the bricks are 1 × 1s). It needs painting by square and a per-square size cap in the fill.
  - D Veins: ridged noise (its zero lines), each brick lying flat or upright along its vein, half of them 4s. It needs painting by square and a per-square way to lie.
- Movement is unchanged from round 1: the whole field, boss included, a column every 1 s.

Questions:
1. Which layout should go on to a build, at what scale and octaves?
2. Is B to D's painting by grid square (a change to how levels paint) worth it, or should the pick stay within A's painting by brick?
3. Should the pattern be a 64-column wrapping tile or one noise run the whole length? Round 1's question 3 still stands.

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m204-3 (`plan/mockups-ball/r/204-3-density.html`, gallery version `1797971124-b34a`; `index.html` lists it). Both left in the tree, not committed. A headless Chrome screenshot after 8 s of play shows all four layouts running with no console error; nobody has watched it move in a browser yet.

- **Density** (my call): fractal Perlin (scale 8, 16 or 32 columns, default 16; 1 to 3 octaves, default 2), turned into ranks over the tile so the controls are shares, not raw values. The top SOLID share of the noise (10, 20 or 35%) has density 1, no holes; the bottom EMPTY share (0, 20 or 40%) has density 0; between, the density falls from 1 to 0, Even (linear), Early (squared: holes soon after the solid core) or Late (square root: it stays nearly solid longer). Defaults give about a 52% fill. All four layouts use the same density, seed for seed, so they differ only in how the holes form. The strip under each shades the density behind the bricks.
- **Four layouts:**
  - A Speckle: each square painted at the density's odds, then the game's fill. Holes start as single squares, and as it thins the bricks shrink to 1 × 1s on their own.
  - B Knockout: the field filled solid with the game's bricks of 1 to 4 squares, then each brick kept at the density's odds at its middle, so every hole is a brick's shape and the sizes stay mixed to the end. It could be painted by brick as the game paints today, with the knockout a step of the round's fill.
  - C Halftone: an 8 × 8 Bayer dither on the squares, so holes open in a fixed order: a grid of pinholes, then rows of them, then a checker lattice of 1 × 1s.
  - D Erosion: a second noise a quarter the scale eats the squares where it is above the density, so holes open as small pits that widen and join.
- Repeat, fill (explosive 1 × 1s first, sizes 3, 4 and 2) and movement unchanged from round 2: 64-column wrapping tile by default, the whole field a column a second.

Questions:
1. Which way of making holes should go on to a build: A Speckle, B Knockout, C Halftone or D Erosion? At what solid, empty and thinning?
2. A, C and D paint by grid square, B by brick: does the pick need to stay within painting by brick (round 2's question 2)?
3. A 64-column wrapping tile, or one noise run the whole length (round 1's question 3)?

Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m204-4 (`plan/mockups-ball/r/204-4-halftone-sizes.html`, gallery version `1797973814-ad16`; `index.html` lists it). Both left in the tree, not committed. A headless Chrome screenshot shows the grid and the live screen with no console error; nobody has watched it move in a browser yet.

- **The pick only:** C Halftone (8 × 8 Bayer on the density), painted by square, one fractal-Perlin run along the whole level with nothing tiled. The noise's gradients are hashed by lattice point, so a square's noise is the same at every size: the top rows look alike in all four arenas.
- **Base** (my call): level 4 at 24 rows as before, with solid 5% and empty 50% (round 3 defaulted to 20/20, a 52% fill), so 27% fill and 3.2 bricks a column as painted, on levels.md's ×1.2 to ×1.3 a level after Checkerboard's 2.5.
- **Arena Size** (my call, as levels.md does it for today's levels): +4 rows and +15 columns a copy, the pattern's columns keep their place (front at 24), its end and the boss move back by the columns added. NEW ROWS: the noise **runs on** into the new rows at the same scale in squares (default: more blobs, each smaller on screen) or **stretches** with the rows (the same picture, zoomed out). The thresholds are shares of the whole level's noise, so the fill holds at every size (27 to 28%).
- **Brick Density** (my call): each rank lifts the density until the fill is ×1.4 and ×2 rank 0's, as 25% to 35% to 50% on the other levels: 27%, 38%, 55%. PACK: **Rise** (default) moves the whole density curve up, so the solid cores spread and the thin edges fill in; **Multiply** scales it, so the thin parts fill in and the cores, already solid, stay as they were.
- **The page:** a grid of the twelve (Arena 0 to 3 down, Density 0 to 2 across), one seed, the whole level to the boss with the noise shaded behind, the opening view in sky and the loss line in red, each with its fill and bricks a column. Click one (or use the top buttons) to play it on the live screen below, the whole field a column a second, its strip under it.
- **Over the ceiling:** levels.md caps the arena at 32 rows (level 3 maxed). Level 4 at 24 rows maxed is 36 rows (135 × 36, zoom 0.53), past it; so is any level from 4 on with 3 copies.

Questions:
1. Brick Density: Rise or Multiply?
2. Arena Size: noise runs on, or stretches?
3. The 32-row ceiling: may this level go to 36 rows with Arena Size maxed, or should the base be smaller (20 rows, so 32 at most) or Arena Size capped here?
