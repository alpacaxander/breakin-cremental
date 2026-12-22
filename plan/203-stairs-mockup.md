---
id: 203
title: Mockups of Stairs, a level of diagonal stripes
status: done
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
- The shear flips direction each cycle.
- The advance steps 1 column.
- The opening where a channel runs on into the row below (round 2 rank 0: 4 columns) is the same size at every Brick Density rank.
- Brick Density widens the bands (8, 12, 16 columns: 50, 60, 67%), the channels staying 8 wide; 67% at rank 2 is fine.
- Stairs starts at 20 rows.

## Your call
- The designs: stripe angle, width and spacing, and the delay between rows.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1, the user's answers: "1. D Wide Bands 2. Vertical cut. 3. Where do I see this version? What does this mean? Also, I like the rolling option." Asked what question 3 meant (the shear flipping direction each cycle, top-down then bottom-up), they chose "Add it". And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 2 (`r/203-2-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call. Also D Wide Bands with the shear flipping direction each cycle.

- Round 2, the user's answers: "1. I like the flip. 1 column steps. 2. The stairs have a gap so that the ball can go diagonally down the steps. Higher densities should keep this gap. Give me an ascii representation that identifies the gap I am refering to." Planner's reading, sent back as ASCII to confirm before round 3: the opening where a channel runs on into the row below (the channel's width less the 4-column shift: 4 columns at rank 0, 2 at rank 1, none at rank 2).

- Shown the ASCII (the `v` opening, where a channel runs on into the row below), the user: "Yes, this opening should be constant size regardless of density." Round 3 (`r/203-3-*.html`): D Wide Bands, flipping, 1-column steps, at each Arena Size copy and Brick Density rank, the opening the same at every rank.

- Round 3, the user: "1. Yes, this is good. 2. Add a todo ticket to organize level density from ~25% to ~67%. This density is ok 3. Lets start levels at a base of 20." Closed; the density ticket is 210.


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

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m203-2 (gallery round 203-2, `plan/mockups-ball/r/203-2-wide-bands-grow.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- D Wide bands as decided (45°, each brick row 4 columns right of the one above, bands 8 wide), rolling (the cycle spread over all brick rows, so more rows means a shorter gap between them), vertical cut at column 28 and at the pattern's end. Twelve live views: Brick Density 0 to 2, each at Arena Size 0 to 3. Two across or one across; a view off screen pauses.
- Arena Size: +4 rows (2 brick rows) and +15 columns a copy, 24, 28, 32 and 36 rows (zoom 0.79, 0.68, 0.59, 0.53). The bands run on down by the same rule; the front stays at column 28; the pattern's end, the moat and the boss move back 15 columns a copy, as levels.md says. 36 rows is past today's 32-row ceiling (a brick 7.4 px wide).
- Brick Density: the bands keep their 8 columns and the channels narrow, 8, 6, then 4 columns (period 16, 14, 12): 50, 57 and 67% fill. Bricks to the moat: 438/620/824/1064 at rank 0, 501/704/942/1216 at rank 1, 584/820/1101/1416 at rank 2 (Arena Size 0 to 3).
- Shear: top to bottom every cycle, or flipping (bottom to top every other cycle); the boss always steps with the last row. Step 1, 2 or 4 columns, 1 column a second.

Questions:
- Does the flip stay, or top to bottom only? And which step: 1, 2 or 4 columns?
- Density: D starts at 50%, so packing it goes past the 50% the other levels top out at. Keep that (channels 6 and 4), or thin rank 0 (say bands 6 of 16, 38%) so rank 2 lands near 50%?
- Base size: 24 rows makes Arena Size 3 a 36-row field, past the 32-row ceiling. Keep, or start Stairs at 20 rows (32 at max)?

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m203-3 (gallery round 203-3, `plan/mockups-ball/r/203-3-wide-bands-opening.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- D Wide bands, 45° (each brick row 4 columns right of the one above), rolling, flipping each cycle, 1-column steps (1 a second), vertical cut; the shear and step controls are gone. Twelve live views as in round 2: Brick Density 0 to 2 at Arena Size 0 to 3 (24 to 36 rows).
- The opening held: it is the channel less the 4-column shift, so the channels stay 8 wide at every rank and density widens the bands instead: 8, 12, then 16 columns (period 16, 20, 24), 50, 60 and 67% fill. Bricks to the moat: 438/620/824/1064 at rank 0, 531/736/990/1276 at rank 1, 584/828/1094/1416 at rank 2 (Arena Size 0 to 3).
- An Openings toggle (on by default) draws a sky dash on each row seam where a channel runs on into the row below, so the 4 columns can be checked at every rank and size; mid-shear, while one row has stepped and the next has not, it reads 3 or 5 for a moment.

Questions:
- Does widening the bands read as Brick Density here, with the opening at 4 columns at every rank?
- Rank 2 at 67% packs past the 50% the other levels top out at. Keep, or a gentler 8, 10, 12 (50, 56, 60%)?
- Base size, still open from round 2: 24 rows makes Arena Size 3 a 36-row field, past the 32-row ceiling (209 is judging that cap). Keep, or start Stairs at 20 rows?
