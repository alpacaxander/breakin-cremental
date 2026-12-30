---
id: 371
title: "Boss builds the level: level 4, Scatter"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 4's Scatter as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 4, Scatter.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Scatter.

## Pointers
- 367's Pointers; `levels/scatter.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_4.tscn`, `docs/design/levels.md` ("Level n: scatter").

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

- **The section:** none; it is noise with no repeat. The boss creeps steadily and fills the opening gap one column at a time.
- **Appear in place.** Bricks print into the gap, top to bottom, as the gap opens. Sliding noise out of a flat face would look like a conveyor belt and lose the halftone look.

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
- Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m371-1 (the gallery, under "Boss builds the level", "4, Scatter"; `r/371-1-scatter-boss-builds.html`).
- **How the boss lays.** Up front only the halftone from column 24 to the boss's moat: the boss starts at column 83 (its front in view from the start), so 54 of today's 92 columns are laid (357 of 637 bricks at 25%, 56%). The field creeps on as today (1.08 columns a second, no steps). The boss creeps after it, steadily, as Scatter's field does: no steps. The room that opens in front of its moat (0.53 columns a second) is printed one column at a time, top to bottom, a column every 1.87 s: a violet print head runs down the column, with a faint beam from the boss, and each brick shows as the head passes its top, flashing violet into magenta. The columns come from the same noise run on past today's moat, ranked against today's run, so Brick Density's ranks lay the same fill and the laid field is today's level brick for brick up to column 115.
- **Its speed.** Exactly half (0.54) from column 83 reaches the middle 0.9 s late, and from column 82, 0.9 s early. A boss column has to be whole, so the boss creeps at 50.7% of the field's pace (0.549 columns a second), the speed that brings it from 83 to the middle on time. It starts with the field, at 1 s.
- **The two times** (the arena's middle is column 45 of 90, the boss's front on it; untouched field): today 70.3 s, the boss building it 70.3 s. At the middle the boss stands at today's column 120 in the field's own columns, so the field in front of it is today's whole level (637 bricks at 25% in both).
- **Past the middle** (a switch): *Keeps laying* holds the half pace to the loss line, at 139.5 s against today's 105.3, laying 815 bricks at 25%, 28% more than today, all paying. *Full pace* stops laying at the middle and goes on at the field's speed, reaching the line at 105.3 s with exactly today's bricks. It defaults to Keeps laying, the ask's "on average half".
- **Throws:** dropped on Scatter. A throw was "the pattern carried on in front of the moat", which is now what the laying does, all the time.
- Questions:
  1. Past the middle: keep laying at half pace (rounds about 34 s longer and 28% more bricks, so more coins, unless the boss's HP or the pace is retuned), or full pace from the middle (today's round length and bricks)?
  2. The boss is now in view from the start, its front 7 columns inside the back wall (today it shows at 28.7 s). Is that fine, or should the arena hide it until the old time?
  3. Should the throws stay as well (on a ball's hit, every 20 s), or does the laying replace them on every level?

### Round 2
- Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m371-2 (the gallery, under "Boss builds the level", "4, Scatter", r2; `r/371-2-scatter-boss-builds.html`, round 1's page with the changes below).
- **Out of view, against half pace.** The three can't all hold at once: with the boss at the middle at today's 70.3 s, its average pace to the middle is set by where it starts. Exactly half the field's pace puts its start at column 82.5, inside the 90-column arena (round 1). Starting it out of view means starting it at column 91 or further, which takes at least 61% of the field's pace. I kept the balance test (Decided) and your "not in view", and let the pace give: the boss starts at column 91, its front one column behind the back wall, and creeps at 61.3% (0.664 columns a second). It comes into view at 2.5 s. A switch, **Boss from column**, shows the trade: 83 (round 1: 50.7%, in view from the start), 91 (61.3%, in view at 2.5 s, the default) or 100 (73.3%, in view at 13.6 s). Hiding it until today's 28.7 s would take the field's full pace, so no half speed at all.
- **How it lays** (your description, kept): no section, as Scatter's noise has no repeat. The boss creeps steadily, never stopping, and prints the gap that opens in front of its moat one column at a time, top to bottom: a column every 2.39 s from column 91. Up front: the halftone from column 24 to the moat, 62 of today's 92 columns (399 of 637 bricks at 25%). It is the same noise, ranked against today's run, so up to the middle the field is today's level brick for brick.
- **Ghost mode.** On Scatter the bricks appear in place and don't travel, so the ghost is the print: a brick is a ghost from the moment the print head passes its top until 0.5 s later. While a ghost it's drawn as a faint violet body in a violet outline, balls pass through it and it takes no damage. Then it flashes solid magenta. If a ball is inside a ghost when its 0.5 s run out, it stays a ghost until the ball is clear, so a brick never turns solid round a ball.
- **Past the middle:** it keeps laying at the same steady pace to the loss line. That switch is gone. **Throws:** none.
- **The two times** (the boss's front on the arena's middle, column 45 of 90): today 70.3 s, the boss building it 70.3 s, at every density and every start. At the loss line: 127.5 s against today's 105.3 s, after laying 736 bricks at 25% (16% more than today's 637). From column 83 that's 139.5 s and 814 bricks; from 100, 118.1 s and 680.
- Questions:
  1. Out of view and on time means more than half pace: 61% from column 91. Is that fine? Or would you rather keep exactly half and have the boss in view from the start (column 83), or have it show later (column 100, 73%)?
  2. Is half a second of ghost right for a printed brick?

### Round 3
- Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m371-3 (the gallery, under "Boss builds the level", "4, Scatter", r3; `r/371-3-scatter-boss-builds.html`, round 2's page with the changes below).
- **Its front in view, half pace from the start.** The boss creeps at exactly half the field's pace (0.542 columns a second) from the round's start; to meet the middle at today's time at that pace it starts at column 82.5, its front 7.5 columns inside the back wall and the rest of it behind. (Round 1 rounded this to 83 and 50.7%; nothing needs a whole column, so it's exactly half now.) The Boss from column switch is gone.
- **How it lays** (as round 2): no section, since the noise has no repeat. It prints the room that opens in front of its moat one column at a time, top to bottom, a column every 1.85 s, from the same noise ranked against today's run. Each printed brick is a ghost for 0.5 s (balls pass through it, no damage), then solid. No throws.
- **The gap** is the game's moat, 4 columns, at every density: the column being printed now fills the room as it opens, so its back edge sits 3 to 4 columns from the boss and the last whole column 4 to 5. Round 2 printed a column further back, which would have left a 5-column moat at the middle. Where the noise is thin the nearest brick can sit further off, as it does in today's level.
- **It stops at the middle.** When its front reaches column 45, the field in front of it is today's whole level brick for brick (columns 24 to 115: 637 bricks at 25%; 737, 859, 924 and 1,114 at 33 to 67%). From there it lays nothing more and moves on with the field at 1.08 columns a second, so it reaches the loss line at 105.3 s, today's time, with today's bricks.
- **Up front:** 54.5 of today's 92 columns, 358 of 637 bricks at 25% (56%).
- **The two times** (the boss's front on the arena's middle, column 45 of 90): today 70.3 s, the boss building it 70.3 s (70.25 s worked out), at every density. Checked by running the page's engine headless at all five densities.
- Questions:
  1. Its front starts 7.5 columns in view at exactly half pace. Is that the "just in view" you meant, or should its face start at the back wall's edge (column 89, which takes 58.6% of the field's pace)?
  2. Is half a second of ghost right for a printed brick? (Round 2's question 2, still open.)
