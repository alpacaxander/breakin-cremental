---
id: 369
title: "Boss builds the level: level 2, March"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 2's March as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 2, March.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for March.

## Pointers
- 367's Pointers; `levels/march.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_2.tscn`, `docs/design/levels.md` ("Level n: march").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m369-1 (`r/369-1-march-boss-builds.html` in the ball build gallery, its `M` line under "Boss builds the level", "2, March"). The page file is in the tree, not committed.
- **How the boss lays and moves on March:** the field marches as today (the zipper: bands 0, 2, 4 step 2 columns, then 1, 3 at 0.15 s, every 2 s, each step sliding over 1 s). The boss starts at column 64, just behind the back wall, so only what is on screen is laid up front: the pattern to column 60 (72 bricks at 25%, 90 / 114 / 135 / 135 at the other ranks, against today's 144 / 168 / 210 / 264 / 264 to column 94). It marches at half time: 2 columns every other cycle, with the zipper's second half (the odd bands), sliding over 1 s as they do, 0.5 columns a second. As the field pulls away from it, each band's next group of 3 is sent out of the boss's face (lit sky on that band's row) and slides across the moat to its place in the pattern over 0.6 s, the moment it fits in front of the moat; then it marches with its band. At 25% each band gets a group every 12 s, odd and even bands 6 s apart. The groups are the layout's own (repeat, band, shift at each rank), so the field as laid is the pattern as painted, with no gaps or overlaps (checked in node over every rank and switch).
- **The two times:** the boss's front reaches the arena's middle (column 30 of 60, dashed on screen) at **68.15 s**, today and as built by the boss, at every rank and either step; the page shows both, computed and as seen in the round. In the field's own columns the boss is at column 98 (today's start) at that moment, so by the middle it has laid exactly today's whole level (144 bricks at 25%).
- **Your call, made:** half speed in steps, 2 columns every other beat (a switch offers 1 column every beat: same times, a smoother boss). Up front: only the screen. The boss's throws (`Round.THROW_*`) are dropped: the laying is the boss's steady output, laid bricks are level bricks and pay as ever, and the field never runs dry while it lays, which was the throws' job; neither view on the page throws.
- **Questions:**
  1. After the middle: does the boss keep laying at half speed (it crosses the loss line at 127.7 s against 97.7 s today, and lays about 60 more bricks), or stop laying and close up at the field's speed (crosses at 97.7 s, as today, with today's brick count)? The page has both ("After the middle").
  2. The boss's step: 2 columns every other beat (marching at half time with the field's stride), or 1 column every beat?
  3. Is "the middle" the boss's front face at column 30 (used here), or its centre?
  4. Boss Slow holds the field's cycle today; with the boss on its own cadence, should it hold the boss's steps (and so its laying) too?
