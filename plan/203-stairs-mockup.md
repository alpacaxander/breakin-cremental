---
id: 203
title: Mockups of Stairs, a level of diagonal stripes
status: running
kind: explore
parent: 202
---

## Original ask
> 1. Looks good, lets see some mockups.

The idea it answers, as the planner pitched it:

> **Stairs.** Diagonal stripes running down and to the right. Each brick row steps a moment after the row above it, so a shear rolls down the field. The ball runs along the diagonal channels, so bounce angles and the Guide matter here.

## Intent
Several designs of Stairs, as pitched: diagonal stripes of bricks, with each brick row stepping a moment after the row above, so a shear rolls down the field.

## Done when
- A round in the gallery (`plan/mockups-ball/r/203-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several designs of Stairs, each moving through its whole movement cycle.

## Decided
- The concept as pitched: diagonal stripes, each row stepping a moment after the one above.
- D Wide Bands, with the rolling row delay.
- The front and back edges are a vertical cut.

## Your call
- The designs: stripe angle, width and spacing, and the delay between rows.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1, the user's answers: "1. D Wide Bands 2. Vertical cut. 3. Where do I see this version? What does this mean? Also, I like the rolling option." Asked what question 3 meant (the shear flipping direction each cycle, top-down then bottom-up), they chose "Add it". And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 2 (`r/203-2-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call. Also D Wide Bands with the shear flipping direction each cycle.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m203-1 (gallery round 203-1, `plan/mockups-ball/r/203-1-stairs.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- Field: 24 rows (90 × 24, zoom 0.79), the next multiple of 4 after Checkerboard's 20; pattern from column 28 to 100, moat, then the 48-column boss at 106. Plain painted bricks only (not cut into 1 to 4 square pieces, no odd kinds), a ball playing itself, the boss and loss line as in 131.
- Four designs (angle from a brick row's shift; a brick row is 64 units tall, a column 16 wide): A Diagonal, 45°, 4 wide every 12 columns (33%); B Steep, 63°, 3 every 10 (30%); C Staircase, 34°, 6 every 16, each row's run starting where the one above ends (38%); D Wide bands, 45°, 8 every 16 (50%).
- Movement: each brick row is a wave, the top row first and each row below a delay later; the boss, in every row, steps with the last. All at 1 column a second. Controls: the delay (0.05, 0.1, 0.2 s, or rolling, the cycle spread over the 12 rows so the shear never stops), the step (1, 2 or 4 columns), time, and marks showing each brick's row.

Questions:
- Which design (or mix), and which row delay and step?
- Should the front and back edges follow the diagonal instead of the straight cut at column 28 and 100?
- Rows step top to bottom only, as decided; want a version where the shear alternates direction each cycle?
