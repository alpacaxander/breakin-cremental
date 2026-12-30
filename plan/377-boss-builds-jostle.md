---
id: 377
title: "Boss builds the level: level 10, Jostle"
status: needs-input
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 10's Jostle as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 10, Jostle.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Jostle.

## Pointers
- 367's Pointers; `levels/jostle.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_10.tscn`, `docs/design/levels.md` ("Level n: jostle").

## Feedback

> Keep laying past the middle, Boss not in view, What does 'keep its throws' mean?


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m377-1 (`plan/mockups-ball/r/377-1-jostle-boss-builds.html`, gallery version `1798579079-530a`; the page and its `M` line, `g:"Boss builds the level"`, `gr:"10, Jostle"`, are in the working tree, not committed). One live screen of level 10 (48 rows, 180 columns, 2.614 columns a second, the pattern from column 24), a ball playing itself, from the round's start past the middle until the boss crosses the line, then again. Below it, an overview of the whole level, off-screen part included, with the other level's boss dashed where it would be now, so the two can be seen meeting at the middle. Switches: Boss builds / Today, Brick Density (25, 33, 42, 50, 67%), ¼× to 8×, Again. Today is the same engine with the level as built: the whole field laid up front, the boss at 354 creeping with it, and the throws every 20 s and on a hit.

How the boss lays and moves (my calls):
- **It creeps, steadily, at exactly half the pace** (1.307 columns a second). Jostle's field creeps with no steps, so a boss in steps would be the one thing on the level that jumps.
- **Up front:** with steady half speed the balance test fixes the start: to reach the middle (column 90, the grid's middle; its front face) at today's 101.0 s, it starts at (354 + 90) / 2 = 222. The field up front is the pattern from column 24 to its moat in front of 222: 191 columns in place of 324 (59%), 133 crates in place of 214 at 25%.
- **How it lays: strip by strip, pushed out of its face.** The field creeps away from the boss at 1.307 columns a second, so a room opens between the last strip and the moat. When it is as wide as the pattern's next strip (`Board._jostle`'s rule, the sides small, medium, small, large, small, medium carried on from where the up-front field stopped), the boss's face glows and pushes that strip's crates out, top to bottom 0.06 s apart, each sliding out of the boss across the moat to its place on the grid, steadily, in 0.6 s. Then they stand racked and creep with the field. The strips so abut exactly as today's, and the boss lays one every 4 to 14 s (5, 11 or 18 columns at 25%). A pushed crate takes no knock until it stands in place but blocks the ball and pushes loose crates aside; a ball's hit breaks its bricks.
- **The throws:** the timed one (every 20 s, 10 s in rage) goes, as the laying is the boss's steady output; a ball's hit still flings a small crate loose at most every 5 s, as today, the one loose crate the boss makes.

The two times (all five densities, Node against the page's own engine, and on screen): the boss reaches the middle at **101.0 s building and 101.0 s today**. By then the field has had as many crates as today's (25%: 223 against 214; 33%: 291 / 303; 42%: 373 / 388; 50%: 426 / 426; 67%: 613 / 613), as the boss has laid what today's level laid up front. The other times move: the boss comes into view at the back wall at 32 s (today 67 s) and reaches the loss line at 170 s (today 135 s), since it keeps half speed past the middle. Checks: no NaN, no two racked crates overlapping after 170 s at any density. I looked at headless Chrome stills at 45 s and 104 s; nobody has seen it in motion yet. Brick and boss HP are the mockup's (2 hits a brick, 400 the boss), not the game's.

Questions:
1. Past the middle it keeps half speed, so the round runs to 170 s in place of 135 s, 26% longer, and the boss stays in view from 32 s. Is that right, or should the boss speed up past the middle (or start later and catch up) so it reaches the loss line at 135 s too?
2. Is pushing whole strips out of its face the laying you want for Jostle? The other ways: extruding the crates steadily as the room opens (no beat at all), or flinging each crate loose to settle off the grid by friction (more Jostle-like chaos, but the rack would no longer stand on the grid).
3. Should the timed throw go, as here, or stay beside the laying?
