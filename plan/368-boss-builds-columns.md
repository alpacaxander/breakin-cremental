---
id: 368
title: "Boss builds the level: level 1, Columns"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 1's Columns as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 1, Columns.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Columns.

## Pointers
- 367's Pointers; `levels/columns.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_1.tscn`, `docs/design/levels.md` ("Level n: columns").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
- **Page:** https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m368-1 (the gallery, "Boss builds the level", "1, Columns"; file `plan/mockups-ball/r/368-1-columns-boss-builds.html`, not committed).
- **How the boss lays and moves (Your call):** only the painted walls are laid up front (columns 29, 41 and 53: 54 painted bricks, half of today's 108), with the moat right behind them and the boss at column 60 in place of 96. The lanes step as today (2 columns every 2 s, front to back, 0.05 s apart, sliding over 1 s). The boss is the last lane and steps on every other cycle only, 2 columns every 4 s: exactly half the field's speed, in steps of the same shape, so it keeps Columns' rhythm rather than crawling. On a cycle it holds, if the room in front of it holds the next wall (its place in the pattern, `repeat` behind the last) plus the 4-column moat, it lays that wall out of its face: the wall's 3 columns, front column first, 0.05 s apart like the lanes, each sliding steadily from the boss's face to its place over the same 1 s, cut into bricks of 1 to 4 squares as they come. At 25% that is a wall every 24 s (23, 47, 71, 95 s); at the other densities a wall every 2 × `repeat` s. A laid wall takes its pattern column's HP, as a copy does today (back HP past column 91).
- **The two times (untouched field, no ball, from the mockup's rules):** the boss's front reaches the arena's middle (column 22.5) at 74.02 s with the boss building and 74.02 s today at 25%; 74.12, 74.22, 74.32 and 74.42 s in both at 33 to 67% (the lane delay grows with the lane count). The game itself, run headless on level 1 with today's rules, puts today's boss there at about 74.1 s. They match because the boss's place in the pattern at that time comes out at column ~97, against today's 96: by the middle it has laid today's whole level (6 walls at 25%, as today's 6), so the bricks a round meets by then are the same.
- **What becomes of the throws (Your call):** the timed throws (`THROW_EVERY`, `THROW_FAST`) go, as the laying is now the boss's own production on a clock; a ball's hit still throws 2 columns of wall in front of the moat, at most every 5 s, paying nothing, as today (so stalling the boss to farm still pays nothing). A wall laid onto a throw's squares lays round them.
- **Unmeasured:** the coins a round (the same bricks by the middle, more after it), any bot run; the mockup's ball, HP (1 to 4 hits) and boss (300 hits) are stand-ins.

### Questions
1. After the middle the boss keeps its half speed and keeps laying, so it reaches the loss line at ~101.8 s against today's ~87.8 s, with one more wall (95 s). Keep that, or should it close up at the field's speed once past the middle (back to ~88 s at the line)? The siblings (369, 371, 372) offer the same choice.
2. Up front is only the painted pattern, so the boss starts 15 columns past the back wall and comes into view at ~30 s (today ~51 s): its first two walls are laid out of sight, just past the wall ("Past the wall" view shows them). Fine, or should the boss start in view?
3. Keep the hit throw beside the laying, or drop the boss's throws on this level entirely?
