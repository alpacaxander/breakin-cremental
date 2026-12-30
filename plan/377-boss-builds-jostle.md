---
id: 377
title: "Boss builds the level: level 10, Jostle"
status: done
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


> This building of the level replaces the other methods of the boss creating bricks.
>
> Most, not all, levels have a repeating pattern. The pattern for the boss should be, starting at the end of one instance of this pattern:
> - Stay still until the length of the repeating pattern passes
> - Spawn the pattern
> - Move with the rest of the level one length of the repeating pattern
> - Repeat
>
> There are exceptions to this like the alternating rows of march.
> Scatter having constant movement and constant generating bricks
> Blocks has sections of the pattern so it should build one big, move, wait, one small, move, wait
>
> Does this make sense?

(The planner's reading, which the owner then built on: with P one repeat of the pattern, the boss waits while the field moves P away, opening a gap one pattern long; lays one repeat into it; moves with the field for P; and repeats. It covers P for every 2P the field covers, so half the field's speed on average. No throws of either kind on any level.)

> It depends on the level on weather or not it should slide out or materialize in front. For each level give me a description of what the spawn section is / looks like and if you think it should slide out.

(The planner's description for this level, which the owner answered below:)

- **The section:** one strip of crates: 5 small (5 columns), 3 medium (12) or 2 large (18). Crates are not tiled, so the section length changes from strip to strip.
- **Slide out.** The strip is pushed out of the boss onto the rack. A crate knocked loose into the gap gets shoved along, which suits Jostle. Making crates appear in place could drop them on top of loose ones.
(Since 379, Jostle is level 6, at level 6's place: round 1 measured it on level 10.)

> Add a sort of ghost mode where the bricks are pass through while they are moving from the boss into possition. Take no damage in ghost mode.
>
> Stairs should be a column of squares & gaps, not a full staircase because that takes up too much of the screen.
>
> Send it back to the mockup ticket. Include your descriptions and my response.

(Round 2, from the owner's answers, on top of round 1's page: the boss starts out of view (not in view from the start); it keeps laying past the middle; it makes no throws; it runs the cycle above, with this level's spawn section as described; a spawned section is a ghost while it moves from the boss into its place (balls pass through it and it takes no damage), solid once in place; the boss still reaches the arena's middle at today's time, its starting point set to make that hold.)

> Add better handling of different versions of the level movement mockups.
>
> I changed my mind, the boss should stop generating in the middle.
>
> March movement: Alternating rows should move together and move past the other alternating rows. They should ladder past each other.
>
> Stairs movement: You are not understanding the columns I am refering to. It looks like you are splitting multiple steps. It should generate a step for each stairecase each generation.
>
> There seems to be a too big gap with the boss and the bricks on some levels. There should be a gap, but a relatively small & consistant one.

(Asked how the boss should start out of view and still reach the middle on time, the owner chose "Show its front at the start": the boss starts with its front just in view and runs the half-speed cycle from the start. Asked what "better handling of different versions" should be, the owner chose "One combined page": all ten levels on one page with a level tab and a round switch, built as 381 once this round is in.)

(Round 3, on round 2's page: the boss starts with its front just in view and runs its cycle from the start; it stops laying when it reaches the arena's middle *(assumed: and from there moves on with the field, as today)*; the gap between the boss and the bricks it has laid is small and the same on every level and density *(assumed: the game's moat, 4 columns, `Board.MOAT`, unless that breaks the cycle)*; ghosts and no throws as in round 2; it still reaches the middle at today's time. March and Stairs have their own lines above.)

> 1. Boss should arive in the middle on time. The starting in view is just for visualization in mockup and can be thrown out when implemented.
> 2. The latest mockup for each level looks good.
>
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

(Closed. Built as 414's children, 415 to 424: one a level, from its round 3 mockup, with the boss's start free to leave the view.)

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

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m377-2 (`plan/mockups-ball/r/377-2-jostle-boss-builds.html`, its `r:2` line beside round 1's; gallery version `1798658215-b193`; page and line in the working tree, not committed). Round 1's page at level 6's place (32 rows, 120 columns, 1.373 columns a second, today's boss at 162, the pattern from column 24), with the owner's answers: the cycle, ghosts, no throws, laying to the loss line. Switches: Boss builds / Today, Start (Behind the wall / In view), density 25 to 67%, ¼× to 8×, Again; the overview with the other level's boss dashed.

How it works (my calls):
- **The cycle, per strip of width w:** the boss stands still while the field creeps w away from its moat; at the end of the stand it pushes the strip's crates out of its face (top to bottom 0.06 s apart), each sliding steadily in 1 s to its place on the grid; then it moves with the field for w. The next strip's stand is that strip's width, so the beat changes strip by strip (at 25%: 3.6 s for a small strip, 8.7 s medium, 13.1 s large). Strips carry on the pattern's order from where the up-front field stopped, laid from the moat's front at the start, so the up-front field's last gap (under 5 columns, today's gap before the moat) stays as one seam.
- **Ghost:** a crate sliding out is drawn see-through and unlit; the ball passes through it, it takes no hit, blast or damage, and nothing moves it. It still shoves loose crates aside as it slides (the planner's reason for sliding out, which the owner answered on), so it never lands on one. Solid and racked once in place.
- **No throws**, timed or on a hit (Today keeps both).
- **The start, and a conflict.** The boss crosses the middle while moving with the field, so at that moment it stands in the field where today's boss does (162) and the strips it has laid end at today's moat: the start is the whole column, at each density, for which that holds, with the middle falling inside a move. On level 6 the three asks cannot all hold: at half speed from the start, reaching column 60 at today's 74.3 s means starting at about 111, inside the arena (120 columns). So the page has two starts:
  - **Behind the wall** (default, the owner's "not in view"): it starts at column 121 to 124 and rides with the field as today for 16 to 21 s, then cycles. It still comes into view at 0.7 to 2.9 s, since it starts right behind the wall.
  - **In view:** it starts at 109 to 117 (inside the arena) and cycles from the start, or after a 0.4 to 10.6 s ride where the strips need it to land on time.

The two times: the boss reaches the middle at **74.3 s building and 74.3 s today**, at every density and both starts (Node against the page's engine, 180 s a run). The loss line moves to 157 to 172 s (today 117 s), as it keeps laying at half speed past the middle. Up front at 25%: 94 of today's 131 columns behind the wall, 89 in view. Checks: no NaN, no racked crates overlapping after 180 s. Headless Chrome stills at 30 s and just after a push (ghosts sliding out); nobody has seen it in motion. Brick and boss HP are the mockup's.

Questions:
1. On level 6, which gives: the boss out of view at the start (Behind the wall, which still shows it within 3 s and rides at full speed for its first 16 to 21 s), half speed from the start (In view, about 9 columns of it showing at the start), or keep both and let it reach the middle later (from behind the wall at half speed, about 87 to 92 s against 74.3)?
2. Should a ghost crate shove loose crates aside as it slides out (as here), or pass through them too and land where a loose crate may be?

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m377-3 (`plan/mockups-ball/r/377-3-jostle-boss-builds.html`, its `r:3` line beside rounds 1 and 2; gallery version `1798661186-c507`; page and line in the working tree, not committed). Round 2's page at level 6's place with the owner's answers: the front in view at the start, the cycle from the start, laying stops at the middle, a small even gap. The Start switch is gone. Switches: Boss builds / Today, density 25 to 67%, ¼× to 8×, Again; the overview with the other level's boss dashed.

How it works (my calls):
- **What the boss lays:** today's own strips (`Board._jostle` to the moat in front of 162). The boss lays the last k of them and the rest are laid up front. k is the most strips whose last push still comes before the middle: 5 at 25%, 7 at 33%, 7 at 42%, 6 at 50%, 7 at 67% (18 to 74 crates). So when the boss reaches the middle the field is today's, strip for strip.
- **The start:** the boss begins its cycle at once, standing still 4 columns behind the up-front field. Its face starts at column 162 less the strips it will lay: 110, 110, 117, 113 and 109 over the densities, so 3 to 11 columns of it show. Up front: 81 to 89 columns against today's 131 to 134 (36 of 54 crates at 25%).
- **The cycle** is round 2's. For a strip w wide, the boss stands still for w / pace, pushes the strip's crates out of its face as ghosts (each slides to its place in 1 s), then moves with the field for w. After its last push it moves on with the field, 4 columns behind the field, as today's boss does. The last push comes at column 70, 63, 77, 78 and 61, so it lays nothing for its last 1 to 18 columns before the middle.
- **The gap:** each strip's crates now stand at the strip's back edge (today's game centres them). That puts the crates the boss has just laid exactly 4 columns (`Board.MOAT`) from its face, at the start and after every push, at every density. During a stand the gap grows by the strip being made room for, which is the cycle itself: 5 to 18 columns at 25%, 5 to 14 at 67%. To keep the field ending at 158, today's leftover (1 to 4 columns) becomes one seam in front of the up-front field's last strip. The up-front field starts a column early so its front crates still stand at 24.
- Ghosts and no throws as in round 2.

The two times: the boss reaches the middle at **74.3 s building and 74.3 s today**, at every density. Both modes reach the loss line at 117.3 s. I ran the page's engine in Node, 180 s at each density in both modes: no NaN, no racked crates overlapping, and a 4.00-column gap at the start and after every push. I looked at headless Chrome stills at 0, 13.6 s (ghosts sliding out) and 76 s. Nobody has seen it in motion. Brick and boss HP are the mockup's.

Questions:
1. While the boss stands still, the room for the next strip opens between it and the field: up to 22 columns from its face during a large strip's stand at 25%. Is that within the "small and consistent" gap you meant, or should the boss lay each crate as soon as there is room for it, so the gap stays at about 4 columns?
2. Because the strips have whole widths, the boss's last push comes 1 to 18 columns before the middle, and it then rides with the field without laying (about 13 s at 42% and 50%). Is that what "stop generating in the middle" means? If not, it can lay one strip more, with its last push just past the middle.
3. Round 2's question 2 is still open: a ghost crate shoves loose crates aside as it slides out. Should it pass through them instead?
