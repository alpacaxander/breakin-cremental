---
id: 210
title: Organize the levels' densities from about 25% to about 67%
status: done
kind: explore
parent: 202
---

## Original ask
> Add a todo ticket to organize level density from ~25% to ~67%. This density is ok

(On 203's Stairs, whose Brick Density rank 2 packs to 67%.)

## Intent
Lay out the levels' densities as one range from about 25% to about 67%, so it is planned where each level, and each of its Brick Density ranks, falls in it.

## Done when
- The user has a proposal to judge: each level's fill at each Brick Density rank, across the range.

## Decided
- The range runs from about 25% to about 67%; 67% (Stairs at rank 2) is fine.
- Every level has density values of 25, 33, 50 and 67%, as goals: each pattern gets as close as it can without breaking its idea.

## Your call
- Which levels it covers, and the order they come in.
- Whether it is a table, a doc page or a mockup.

## Pointers
- `docs/design/levels.md` "Designing a level" (fill under about 50 to 60% today) and "Arena size" (Brick Density: 25% to about 35% to about 50%).
- The Decided sections of 203 to 207: each level's way of packing.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

- Round 1, the user: "210, Update the patterns so every level has 25, 33, 50, 67 percent density values. These are goals so just do the closest that a pattern is capable of getting without breaking the pattern inspiration." Closed; the build is 220.


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m210-1 (gallery round 210-1, `plan/mockups-ball/r/210-1-density-range.html`, gallery version `1797978512-1d2d`; the round's file and its gallery line are in the working tree, not committed). A headless Chrome screenshot shows it whole with no error.

What I chose:
- **A page**, not a doc edit: a range chart (each level's three ranks on one 20 to 70% axis, the 25 to 67% band shaded, hollow squares where a round mocked it differently), a table of how each rank packs, and each pattern drawn at each rank at its own rows, with its fill counted from the drawing and bricks a column.
- **Levels**: the eight with a layout, the three demo levels and the picks of 203 to 207. Invaders (208, deferred) and the tenth level have none yet.
- **The order**, by rank 0's fill, so it climbs: 1 Columns, 2 March, 3 Checkerboard, 4 Teeth, 5 Scatter, 6 Big blocks, 7 Stairs, 8 Locks. Provisional: 219's factor may reorder the levels later, and with density a generator parameter (211) the fills here are the generators' percentages for each rank.
- **The fills** (rank 0 / 1 / 2): Columns 25/33/50, March 25/38/47, Checkerboard 25/33/50 (its ceiling: one checkerboard), Teeth 29/35/50 (206 round 4), Scatter 33/45/58, Big blocks 47/60/67 (207 round 4), Stairs 50/60/67 (Decided), Locks 50/58/67.
- **Two changes** from the rounds: Scatter lifted from 27/38/55 so it climbs past Teeth (its fill is a free threshold, so this costs nothing); Locks trimmed from 50/60/70 to 50/58/67 (blocks at each wall 25, 29, 33% of the column: 12, 14, 16 squares at 24 rows) so nothing passes 67.
- **The shape**: two tiers. The open levels (1 to 5) start at 25 to 33% and top out at 47 to 58%; the solid ones (6 to 8: big blocks, bands, slabs) start at 47 to 50% and all end at 67%. Rank 0 jumps from 33% to 47% between levels 5 and 6, about one rank's worth.

Questions:
1. Is the two-tier ladder right, or should every level's rank 2 reach about 67% (which would mean Columns' walls 1 column apart, March's gaps closing, and Checkerboard filling its holes, so it stops being a checkerboard)?
2. Is the order right for now (Teeth 4, Scatter 5, Big blocks 6, Stairs 7, Locks 8), until 219's factor reorders?
3. Scatter lifted to 33/45/58 and Locks trimmed to 50/58/67: both fine?
