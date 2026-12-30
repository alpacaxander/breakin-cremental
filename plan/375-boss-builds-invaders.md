---
id: 375
title: "Boss builds the level: level 8, Invaders"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 8's Invaders as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 8, Invaders.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Invaders.

## Pointers
- 367's Pointers; `levels/invaders.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_8.tscn`, `docs/design/levels.md` ("Level n: invaders").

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

- **The section:** one squadron of 4 files of aliens plus the gap behind it.
- **Slide out.** The squadron launches out of the boss like a mothership, then starts its sweep.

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
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery, "Boss builds the level", 8, Invaders; file `r/375-1-invaders-boss-builds.html`).
- **How it moves:** the squadrons sweep and step as today's INVADERS rules (ported tick for tick: a square a tick, 4 columns at the wall, close order, quicker as they thin). The boss steps 2 columns at each beat (the 2.15 s cycle), sliding over half of it, banking any step it cannot take: half the field's 1.86 columns a second, in steps on the field's beat. Its first step is held (2.2 s at 25%) so its last lands its front on the middle exactly at today's time.
- **How it lays:** up front, only the squadrons that fit in front of its moat (6 of today's 10 at 25%, 9 of 14 at 33 and 42%, 7 and 8 of 11 at 50 and 67%); the boss starts at column 153 (165 at 33/42%, 179 at 50/67%) in place of 234, so it is in view almost from the start at 25%. Each time a squadron's pitch (18, 13, 13, 17, 16 columns) opens behind the rearmost, it launches a whole new squadron out of its face, sliding into place over the slide time, in the phase of the squadron two ahead, so the alternation (neighbours sweeping opposite ways) carries on. By the middle it has laid about as many as today's level holds; it keeps laying after, as long as it lives.
- **Throws:** the timed throws (20 s, 10 s in rage) go, the laying is its timed output; a ball's hit (at most every 5 s) still throws today's small squadron into the room, which counts as the rearmost for the next laying.
- **The two times:** today's boss front at the middle, measured in the game (`Round`, level 8, fresh save, a huge paddle so the round runs on): 85.1, 97.0, 97.2, 113.3 and 112.1 s at 25 to 67%. The mockup's boss reaches it at exactly those times at every density (checked headless). Its own Today port lands within 1 to 3 s of the game at 25, 42, 50 and 67% (85.8, 98.7, 115.7, 113.8 s) and 109.5 s at 33%, as its ball breaks bricks and the jams near the loss line differ; above 25% today's boss is held up by the squadrons' close order, which is why those times are longer.
- Questions:
  1. The boss is in view from the round's start at 25% (its start is 3 columns past the back wall). Fine, or should less be laid up front and the boss wait off screen?
  2. Keep laying past the middle at half speed (the boss reaches the loss line later than today), or stop laying there and close up at the field's speed?
  3. Keep the hit throw of the small squadron, or drop throws entirely on Invaders?

### Round 2
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery, "Boss builds the level", 8, Invaders, r:2; file `r/375-2-invaders-boss-builds.html`).
- **The cycle:** from the end of a squadron's pitch, the boss holds while the field moves a pitch away (P/1.86 s, P = 18, 13, 13, 17, 16 columns at 25 to 67%), launches the next squadron out of its face, then moves P with the field, 4 columns on each beat (2.15 s, sliding over half of it, the last step short), and again: P every 2P/1.86 s, half the field's pace. Each squadron lands on the pattern's lattice, a pitch behind the rearmost; if that pitch has not opened at launch time (the field is slower), it holds until it does. It may not come within the moat of the rearmost's back; a step it cannot take is banked. It keeps laying past the middle to the loss line; near the line, with no room for a squadron, it comes on without laying. No throws of either kind.
- **Ghost:** a launched squadron slides from the boss's face to its place over the slide time (1.08 s), drawn dim and unlit; the ball passes through it and it takes no damage; solid once it lands. My call: it sweeps in step with the squadron two ahead while it slides out, not starting its sweep on landing as the planner's description had it. Started out of step, it reaches the wall at other times than the squadron ahead, and the close order then makes it lose whole steps (about 20% of the field's pace at 33%).
- **The start:** out of view at every density: column 151, 151, 151, 158 and 155, with 5, 7, 7, 6 and 6 squadrons laid up front (today 10, 14, 14, 11, 11 to column 234). A first hold (6.4, 24.2, 22.0, 34.4 and 32.1 s, off screen) is the fine knob on its timing. The boss comes into view at 6.7 s at 25% (22 to 39 s at the others; today 46 to 57 s).
- **The two times** (the boss's front at the middle; today's measured in the game, as in round 1): 85.1 / 85.1 s at 25%, 97.2 / 97.2 s at 42%; but 99.7 against 97.0 at 33%, 116.9 against 113.3 at 50% and 110.8 against 112.1 at 67%. At those three the squadrons jam in close order at the loss line, so the field near the boss makes only 1.2 to 1.4 columns a second, not 1.86. The boss then waits for each pitch to open (it moves at half the field's real speed), the hold stops counting, and its time jumps by a whole cycle (10 to 13 s) from one start column to the next. These are the closest any start column from 151 up gets. Starting in view does not help either: the times jump the same way there. (This page's own Today port reaches the middle at 85.8, 109.5, 98.7, 115.7 and 113.8 s; its jam at 33% runs slower than the game's.) The loss line comes at 164, 200, 183, 230 and 223 s, against today's 126, 169, 150, 172 and 172 s in the port.
- Questions:
  1. At 33, 50 and 67% (the jammed field), half the field's real speed misses today's time by 1.3 to 3.6 s. Accept that, or should the boss's half be counted from the level's pace (1.86 columns a second), which the jam then holds back anyway? Or should the squadrons' close order give way (for example, a squadron at the wall steps with less than the 2-square gap) so the field keeps its pace?
  2. The ghost sweeps in step with the squadrons ahead while it slides out, so the formation keeps its close order. Is that fine, or must it come out still and start its sweep only once it lands, which costs it steps?

### Round 3
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery, "Boss builds the level", 8, Invaders, r:3; file `r/375-3-invaders-boss-builds.html`).
- **The start:** the boss at column 149, its front one column in view, partway through a hold, with only the squadrons whose backs are in front of its moat laid (6, 7, 8, 5 and 6 of today's 10, 14, 14, 11 and 11 at 25 to 67%). It runs its cycle from the start, with no first hold off screen.
- **The cycle:** round 2's, but the hold now ends on the field, not on a clock: once its move is done, it launches as soon as the squadron a pitch behind the rearmost fits in front of its moat (the field has moved a pitch away). The squadron slides out of its face as a ghost, as in round 2. It then moves a pitch (13 to 18 columns), up to 4 columns on each of its beats (every 2.15 s), never into the moat in front of the rearmost's back (a step it cannot take is banked). That is exactly half the field's real speed on average, since each pitch it moves the pattern grows a pitch behind the field.
- **The gap:** the game's moat, 4 columns (`Board.MOAT`), at every density. After each launch and through each move it is 4 again at the boss's next beat (4 to 6 at the end of a move at 25%, where 18 columns are not whole 4-column steps). It opens only during a hold, as the room for the next squadron, and at the start at 33, 50 and 67% (9 to 17 columns), where the boss starts partway into a hold. Round 2's 11 columns came from waiting for room for the next squadron's whole pitch, not just its back.
- **At the middle:** it stops laying (5, 6, 6, 5 and 5 laid by then) and moves on with the field, 4 columns a beat and never into the moat, as today's boss does. The gap there runs 4 to 11 columns, because a squadron the ball has thinned steps quicker than the boss's 4 a beat. No throws.
- **The two times (my call: the front):** held to the field like this, the boss's face is the rearmost's back plus the moat through each move, so where the squadrons stand sets its time at the middle, and its beat, the one free knob, moves it 2.15 s at most. With today's front column (44) it reaches the middle at 85.1, 99.7, 90.7, 116.9 and 110.8 s against the game's 85.1, 97.0, 97.2, 113.3 and 112.1. Starting further back matches only 42% (from column 150, out of view), and one gap for every density (searched 4 to 18 columns) still misses one density by 4.1 s or more. So On time, the page's default, shifts the squadrons laid up front by 0, +1, −1, +5 and +1 columns from column 44 (the smallest shifts that hit), with the boss's first beat at 0.01, 1.94, 1.34, 0.74 and 1.97 s. It reaches the middle at 85.10, 96.99, 97.20, 113.29 and 112.10 s, today's times (checked headless; the page runs the same fixed steps). Column 44, the other switch, keeps today's front. The times are touchy: where the squadrons jam at the loss line, a column's shift can move them by a whole cycle (up to 20 s at 67%).
- **The loss line:** 125.8, 142.8, 141.9, 173.3 and 166.0 s (On time), against this page's Today port at 125.9, 169.0, 149.6, 172.0 and 172.0 s.
- Questions:
  1. On time moves the field's front by up to 5 columns (2.7 s at 50%) from today's column 44 so the boss's time matches. The other ways are a gap set per density (4, 10, 16, 15 and 5 columns at 25 to 67%) or accepting misses of up to 6.5 s with today's front. Is moving the front fine?
  2. After the middle the boss moves 4 columns a beat, as today, and the gap opens to 11 where the ball thins the rear squadron. Should it close up faster to hold the moat?
