---
id: 376
title: "Boss builds the level: level 9, Locks"
status: done
kind: explore
parent: 367
blocked_by: []
---

## Original ask
> For each level pattern there is some system for moving forward. I want each level to have the boss to be generating blocks to move forward and move forward. The boss should on average move half the speed of the rest of the blocks. This gives enough room for the boss to generate the next section of the level. How this movement and pattern works depends on the level. This will also require generating less of the level up front so the boss can generate it over time. The balance test for this is that the boss should get to the middle of the arena at the same time as now. Give me mockups for each level in how this would work.

## Intent
How the boss lays level 9's Locks as it advances at half the field's speed on average, with less laid up front, reaching the arena's middle when it does today.

## Done when
- The page in 367's shared brief, for level 9, Locks.

## Decided
- 367's Decided and shared brief.

## Your call
- 367's Your call, for Locks.

## Pointers
- 367's Pointers; `levels/locks.tscn` (`levels/blocks.tscn` for Blocks), `levels/level_9.tscn`, `docs/design/levels.md` ("Level n: locks").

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

- **The section:** one airlock unit: the A frame, the B door and the room between them.
- **Slide out, door last.** The frame comes out of the boss, then the door slides shut into place, which is the airlock's own motion.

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
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (Boss builds the level, "9, Locks"; file `r/376-1-locks-boss-builds.html`, the source at `plan/mockups-ball/r/376-1-locks-boss-builds.html`).
- **How it lays and moves.** Level 9 at its place: 44 rows, 165 columns, pace 2.193 (a field step of 2 columns every 0.912 s), length 286. Today's Locks cycle is kept: close, move, open, move. On the move after a close (the doors shut) the boss holds while the field steps, and pushes the next 2 columns of the pattern (A frame, B door or room, by `Board.slab`'s rule) out of its face across the moat, sliding steadily over the step's slide (6 columns in 0.456 s) to land just in front of the moat. On the move after an open it steps with the field. So its half speed is in steps: 2 columns every other field step, 1.10 columns a second against the field's 2.19. A door's later columns are laid in the door's current state (shut if it is shut), and a new door joins the next cycle's front-to-back spread.
- **How much up front.** The boss starts at column 184, not 286: half today's way to the middle, so at half speed it gets there in today's time. The field is laid to the moat in front of it: 84 of today's 132 slab columns at 25% (7 of 11 units), 108 of 168 at 33%, 111 of 180 at 42%, 134 of 216 at 50%, 156 of 252 at 67%. It follows (L - mid) / 2: the boss holds 51 times before the middle, laying exactly the 102 columns from 184 to 286, so the level it has laid when it reaches the middle is today's level, to the column. The boss appears at the back wall at about 18 s instead of about 56 s.
- **The two times.** The boss's face crosses the arena's middle (column 82.5) at **1:33.9 in both**, by the rules and measured in the page (93.91 s; every density, as the density changes the slabs, not the cycle). Past the middle, by default, it has nothing left to lay and comes on at the field's speed, so it crosses the loss line at 2:11 in both too. No Boss Slow and no shoves in either.
- **Throws (my call).** While it lays, it makes no timed or hit throws (`THROW_*`): the laying is its throw, the pattern's next columns in front of the moat. Once the level is laid, today's throws go on as they are. Laid bricks pay as painted bricks do (they are the level); thrown ones still pay nothing. Not drawn in the page.
- Questions:
  1. Past the middle: should the boss come on at the field's speed once the level is laid (default; the round ends at 2:11 as today), or keep half speed and go on laying the pattern ("Half, laying on"; it crosses the loss line at 2:49 and lays 40 to 88 columns more than today)?
  2. Is laying on the shut beat right for Locks, the boss filling in while the doors are closed, or should it lay on the open beat?
  3. The laid columns slide out of the boss 6 columns over the field's 2-column slide, so they move 3 times as fast as the field. Is that fine, or should the moat close up so they come out at the field's speed?

### Round 2
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (the gallery, "Boss builds the level", "9, Locks", `r:2`; the source at `plan/mockups-ball/r/376-2-locks-boss-builds.html`).
- **The cycle.** P is one airlock unit, A frame, B door and room: 24, 18, 17, 14 and 12 columns at 25 to 67%. In the field's distance the boss stands still for P while a gap one unit long opens behind the last unit, and then moves with the field for P, so it covers P for every 2P: half the field's speed. Each field step slides the boss its share of the step (0, 1 or 2 columns) over the same slide. It lays to the end of the round (the loss line). No throws of either kind.
- **The spawn.** Once the gap is a unit long, the unit comes out at the next still beat (a close or an open, when the field and the boss stand still): frame and door together slide out of the boss's face into the gap over the beat's first quarter cycle (0.23 s), the door at the walls as the frame is. On a close the door then shuts into place over the second quarter, last of the front-to-back spread, as the back door always is. A ghost until it stands where it belongs (the frame once out, the door once shut, or once out on an open), drawn as a faint violet outline: balls pass through it, it takes no damage, it holds no door. Then solid.
- **The start (my call).** Up front, whole units only, to column 144, 168, 177, 164 and 168 by density (60, 96, 108, 120 and 144 slab columns against today's 132, 168, 180, 216 and 252). The boss starts out of view at column 186, 188, 184, 184 and 186, already partway into its first wait (the gap behind the back wall, 20, 10, 0, 10 and 8 columns, picked so each unit comes out on a close where it can), and comes into view at 12.6, 23.6, 25.4, 18.1 and 18.1 s (today 56.4 s).
- **The two times.** The boss's face crosses the arena's middle (column 82.5) at **1:33.9 in both, at every density** (93.91 s by the rules; 93.92 s measured in the page). It reaches the loss line at 2:44, 2:52, 2:50, 2:49 and 2:49 by density, against today's 2:11.
- **The moat (my call).** For the middle to fall at today's time, the boss must stand at column 286 (today's start) in a move phase, so the unit it last laid ends on 286 less its moat; units end on 24 + nP. So the moat is 4 plus what is left of today's level after its whole units: 22 columns at 25%, 10 at 33%, 7 at 42%, 10 at 50 and 67%. With it, the level laid by the middle is today's to the unit at 33 to 67%, and one unit short (10 of 11) at 25%.
- **42% (P = 17).** A unit is an odd number of columns, so the boss's still phase ends halfway through a 2-column step (it slides 1 column in that step) and its units come out on an open and a close by turns. A unit out on an open beat keeps its door open (all doors are) and becomes solid as it lands; its door shuts with the others on the next close.
- Questions:
  1. The moat at 25% is 22 columns, so the boss's face is 34 empty columns behind the last door (the room and the moat). The other way is a moat of 4 at every density and the boss at the middle 2.7 s early at 25% (1.4 s at 42%, 2.7 s at the rest). Keep the exact time with the wider moat, or the moat of 4?
  2. The unit slides out over a quarter cycle (0.23 s), 29 to 46 columns, so it shoots out of the boss. A slower slide would push the door's shut past the close's spread. Is that fast slide fine?

### Round 3
- Page: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (the gallery, "Boss builds the level", "9, Locks", `r:3`; the source at `plan/mockups-ball/r/376-3-locks-boss-builds.html`).
- **The section and the gap (my call).** The section is now the room, an A frame and a B door (the same P: 24, 18, 17, 14 and 12 columns at 25 to 67%), so a unit the boss lays ends on its door, and the boss stands the game's moat, 4 columns, behind its last door at every density whenever it moves. During a wait the gap opens a unit, as the cycle has it. The unit slides out of the boss's face 16 columns (frame, door and moat) over the beat's first quarter cycle, in place of round 2's 29 to 46. Ghosts and the door's shut as in round 2; no throws.
- **The start.** The boss's face starts at column 163 (2 columns in view), with whole units up front to its moat: 6, 7, 8, 9 and 11 of today's 11, 14, 15, 18 and 21 (72 to 132 slab columns against 132 to 252).
- **Why the first wait is long (my call, the default "Long first wait").** From the back wall to the middle is 80.5 columns, while today the field moves 203.5 before its boss gets there, so on time the boss can average only 40% of the field's speed, not half. Run at half speed from the start ("Half from the start" on the page), it reaches the middle at 1:20.2, 1:12.0, 1:14.8, 1:11.1 and 1:14.8 by density, 14 to 23 s early. So its first wait is long: it stands at the back wall while the field moves 51 to 55 columns (23 to 25 s), laying a unit each time one opens (2 to 4 units), then waits and moves a unit by turns, at half speed, 3 to 6 times before the middle.
- **The odd room (my call).** In a move the boss's face is 4 behind a door, and the doors are on a grid of P from column 24, so it can stand at today's column 286 in the field (which on-time needs) only if one room is wider: the 6, 12, 8, 8 and 6 columns today's level leaves before its moat (286 is not a whole number of units from 24) go into the room where the boss's units begin (18 columns at 25%, 18 at 33%, 13 at 42%, 10 at 50%, 6 at 67%). With it, the level laid by the middle is today's, unit for unit, and the round from the middle on is today's.
- **The two times.** The boss's face crosses the arena's middle at **1:33.9 in both, at every density** (93.91 s by the rules; 93.92 s measured in the page), its last unit laid 3.5 to 5.3 s before. It stops laying there and comes on with the field: the loss line at 2:11 in both.
- Questions:
  1. On time from the back wall means the boss waits 23 to 25 s at the start (laying 2 to 4 units there) and then cycles at half speed. Keep that, or spread the extra wait over the cycles (each move about two thirds of a unit, 40% of the field's speed throughout), or keep half speed from the start and let it reach the middle 14 to 23 s early?
  2. One room, where the boss's units begin, is 6 to 12 columns wider than the rest so the time is exact. Keep it, or keep every room even and have the boss reach the middle 2.7 to 3.6 s off today's time?
