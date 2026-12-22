---
id: 204
title: Mockups of Scatter, a level of lone bricks, one from Perlin noise
status: running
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

## Your call
- The other layouts, the noise's scale and threshold, and how a noise layout becomes a pattern that repeats.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "This is not really using the variable sized blocks to its fullest protential. It should feel much more like a perlin noise but it doesn't." Round 2 (`r/204-2-*.html`): Perlin layouts that read clearly as noise, making full use of the bricks of 1 to 4 squares (the game's variable sizes). Round 1's "lone" rule (no brick beside another) is the implementer's to keep or drop. Round 1's three questions left unanswered.
- Round 2: "Now give some versions with perlin density of bricks. This would look like high density has no holes, and lower density has higher and higher amounts of holes. Does that make sense?" Round 3 (`r/204-3-*.html`): some versions where Perlin noise sets the density of bricks: where it is high the bricks are solid with no holes, and as it falls there are more and more holes. Round 2's three questions left unanswered.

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
