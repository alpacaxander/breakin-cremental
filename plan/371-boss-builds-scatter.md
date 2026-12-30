---
id: 371
title: "Boss builds the level: level 4, Scatter"
status: running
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
