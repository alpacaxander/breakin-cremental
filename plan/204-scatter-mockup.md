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
