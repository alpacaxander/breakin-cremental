---
id: 437
title: A page of all ten levels as built: size, density, speed and layout
status: running
kind: explore
---

## Original ask
> Give me a mockup with all the leves, their current sizes, densities, movement speed (averages), and just general info of how they are layed out.

## Intent
- One page the owner can look over showing all ten levels as the game builds them now, each with:
  - its size (rows, grid, zoom, length to the boss);
  - its density (rank 0, and how Brick Density changes it);
  - its movement speed, as averages (columns a second, cycle, how fast the boss comes on);
  - a picture of its layout, and a few plain lines on how it is laid out and how it moves.
- Beside those, for each level:
  - bricks a second reaching the paddle (density × rows × pace);
  - time to the boss: in view, its front at the middle (where it stops laying) and at the loss line, on an untouched field;
  - brick count: bricks and squares in all, and how many the boss lays against how many stand from the start;
  - brick HP front to back, and boss HP;
  - coins: what a full clear's bricks pay before combo (size plus the level's number);
  - the share of explosive, splitter, shove and booster bricks at rank 1 of their upgrade;
  - the ceilings: the density limit, and the rows at full Arena Size (64 at most).
- Nothing that hangs on the ball build, such as rounds to clear.
- The numbers are the game's as it is on main *(assumed: measured from the code or a headless run, not copied from the docs, which may lag)*.

## Done when
- A published Artifact with all ten levels, linked in Notes.
- Every number on it is from main, and Notes say how each was got (read from a level's scene, or measured).
- Any number that disagrees with docs/design/levels.md is listed in Notes.
- Status is needs-input.

## Decided

## Your call
- How the layout pictures are made: drawn from the real board (preferred, so they match the game), or stills from `tests/run.sh shots`.
- Whether it goes in the mockup gallery; if it does, add it to the gallery's STATUS map.

## Pointers
- `levels/level_<n>.tscn` and `levels/<pattern>.tscn` — each level's place and pattern.
- `docs/design/levels.md` — the tables ("The boss", "Arena size", the density table, "Designing a level") and each pattern's section.
- `src/sim/` — `Board`, `Levels.read`, the laying rules in `src/sim/laying/`.
- `tests/middle.json` — when each level's front reaches the middle.
- `plan/briefs/318-field.gd` and `plan/briefs/318-field/` — an earlier recorder of each level's field from the game's rules (round 4).
- `plan/438-one-level-size.md` — round 4's plan.

## Feedback
> What are some other numbers you think should be added to this?

The planner listed seven (bricks a second, time to the boss, brick count, brick and boss HP, coins, special brick share, ceilings); the owner: "Yes and get it started". They are in Intent.

Round 2:
> What is the max size of levels?

(Answered: level 10, 48 rows, 64 with Arena Size maxed; 180 × 48, 240 × 64.)

> Give me another version of 437 showing what these would look like at different max level sizes. There should be a side by side of what it is today

- Round 2 is a second page, the same numbers and drawings as round 1, for the ten levels under a few other caps on the largest level's size, each side by side with today's (48 rows on level 10).
> include 48 as well

- The caps to show: 24, 32, 40 and 48 rows *(assumed: as the largest size any level can reach, Arena Size maxed included, against today's 64, which is why 48 is a new cap)*. Under each cap, level 1 stays at 12 rows, level 10 and Arena Size's ranks share the cap (your call how), and the levels between are spread as evenly as whole multiples of 4 allow. Show each level at rank 0 and at Arena Size maxed. Columns stay rows × 3.75; pace, fills, HP and boss as today.
- *(assumed)* The numbers that move with size are re-measured the same way as round 1 (headless rounds on main, with the rows overridden in a throwaway scene); nothing is committed but the ticket.

Round 3:
> Can you add a way to zoom into these images?

- Add zoom to the level drawings on both pages (round 2's, and round 1's too, so they match), republishing each to its same artifact. *(assumed: click a drawing to open it large, then wheel or pinch to zoom and drag to pan; crisp at any zoom.)*

Round 4 (for 438, the one level size; read its Intent and "Decided"):
> Lets remove the scaling per level and add another level size upgrade to compensate. Set the max size to 32 rows.
>
> Include the in game movement pattern into this mockup for each level. Allow me to play / pause / speed up. The animations do not need to be exact, just the movement patterns should be accurate.

The owner picked: every level 12 rows; Arena Size keeps 4 ranks of +4 (to 28), then a new Arena Size II tier (+4, to 32); 32 is the cap.

- A third page: the ten levels under 438's plan, each at 12 rows and at every Arena Size step up to 32 (12, 16, 20, 24, 28, 32), side by side with today's size; with round 1's numbers for each.
- Each level's in-game movement, animated on the page, with play, pause and speed up (and a reset). The look need not be exact, but the motion must be the game's: recorded from the real rules in headless rounds (every body's place over time, the boss's laying included), then played back, not imitated in JS.
- Your call: how long a stretch of each level to record (up to the boss at the line is best, if the page stays a sensible size), and whether the playback sits in each level's section or in one shared player with a level and size picker. Round 3's zoom stays.

Round 5:
> Is there a way to select the density for the movement playback?

(Answered: no, round 4 recorded the motion at Brick Density rank 0 only; about 36 MB for all five ranks.)

> yes add the density picker

- Record round 4's motion at every Brick Density rank (0 to 4) and add a density picker to the player, on the same artifact; the page loads only the picked level, size and rank.

Round 6 (scrapped by the owner: "scratch the changes from round 6, they are no longer needed"; 438 keeps its decisions):
> For the different sized levels, the time for the boss to reach the midpoint should be the same, is that the case as is?

(Answered: within a level across Arena Size and density, yes (`tests/middle.json`); across levels no (68 to 102 s, Invaders 86 to 114 s by density); and under 438's shrink below a level's own rows, no.)

> Allow me to adjust this in the mockup as well. 15s increments from 60 to 180s.

Asked how a level reaches the time, the owner picked "Level length": the field moves at today's pace, a later time makes the level longer (the boss starts further back, with more bricks before it), an earlier one shorter.

- Add a middle-time picker to round 4's player: 60, 75, 90 … 180 s. At the picked time every level, at every plan size and density, has its length set so its boss's front reaches the middle at that time, at today's pace; recorded from the real rules as before, with the numbers (boss at the line, bricks, coins, bricks a second) at that time. Keep a "today" choice (each level's own time).

> The speed (average) should be 1 column a second on the lowest arena size and scale up with the arena size as well as the length to match. Does this formula work?

(Answered: yes. Pace = rows ÷ 12 columns a second (1 at 12 rows, 2.67 at 32) and the length to the boss scales by the same factor, so the level is the same in arena widths at every size and its middle time holds by itself; one length at 12 rows per picked time sets them all. What reaches the paddle grows with rows², 7.1× from 12 to 32 rows; every level shares one pace, so the per-level pace (1.08 to 2.61 today) goes.)

- Round 6 uses that formula in place of today's pace: pace rows ÷ 12, length scaled with it, the length at 12 rows set by the picked middle time. Keep "today" (each level's own rows, pace and length) beside it to compare.
- *(assumed)* The per-level drawings and tables follow the player's picked density rank and middle time (round 5's question). If the laid bricks' cuts still differ from the tables' (round 5's up to 2.5%), say why or make them agree.
- Your call: how to keep the page a sensible size (9 times × 6 sizes × 5 densities × 10 levels), for example fewer densities per time; say what you left out.

Round 7 (on round 4 and 5's page, its player and numbers; the owner: "Work on Round 7"):
> Teeth at higher densities looks broken. You can make the teeth taller & closer instead of just thicker.
>
> The locks cycle opens and closes too frequently. It should lock for a few cycles then unlock for a few cycles.
>
> Blocks should be only squares. The movement cycle should also be much longer staying still then moving slowly but a lot all at once. The boss should also generate a full square at once.

- Show the three patterns changed this way, beside today's, recorded from the rules changed in your worktree (a prototype for the mockup only, not committed):
  - **Teeth:** Brick Density makes the teeth taller and closer together, not thicker.
  - **Locks:** the doors stay shut for a few cycles, then open for a few. *(assumed: a picker for how many, say 2 to 4 each, so the owner can choose.)*
  - **Blocks:** every block is a square. Its cycle is much longer: it stands still for a long time, then moves slowly but a long way at once. The boss lays a whole square block at once.
- Your call: the numbers (how much taller and closer per rank, the Blocks still time and move length); put the ones the owner should pick on the page as choices, and say which you would pick.
- Record round 7 under 438's plan, not today's pace and length: pace rows ÷ 12 columns a second, length to the boss scaled the same, set so every level's boss front reaches the middle at 75 s, at every size (12 to 32) and density; "today" (each level's own rows, pace and length) beside it. The owner: "yes" (asked whether round 7 should use 438's pace and 75 s).

Round 8 (on the same page; build on round 7's prototype):
> 7 teeth: Split the difference, the teeth can get closer, taller, and thicker.
> 9 locks: Shut for 4, open for 2. Add to plan
> 10 blocks: Blocks and the boss should stop just short of the loss line. You can adjust the speed / lenght of the level to accomplish this but ideally the blocks and bosses are in the arena for 2 cycles. One cicle they are at the back of the arena, then they move to just before the end line, then the move fully past the end line.

- **Teeth:** one more choice, where Brick Density makes the teeth closer, taller and thicker together, splitting the change between the three; keep round 7's two beside it.
- **Locks:** settled, shut 4 cycles, open 2 (438). Record it as the Locks choice; no other counts.
- **Blocks:** each block, and the boss, is in the arena for about 2 cycles: it stands at the back of the arena for a cycle, moves to stop just short of the loss line and stands there, then moves fully past the line. Adjust its speed, cycle and length to get there (438's 75 s to the middle may not hold for Blocks; say what it comes to).

Round 8 answers (into 438): Teeth "closer, taller & thicker"; Blocks at 60% still, the gap between the boss and the last block to be fixed in the build. "I think that covers all the changes I want for this." Closed.

## Notes
- **Page:** https://claude.ai/artifact/HuNHRFqBWEj4H9KPb8exQv ("Ten levels as built"). It has an overview table, then one section a level: a drawing of the whole level from front to boss, three lines on how it is laid out, how it moves and how the boss lays it, the seven groups of numbers from Intent, and a table by Brick Density rank. A list of where the docs disagree is at the end.
- **How the numbers were got** (Your call: drawn from the real board, not from shots). A throwaway scene (not committed) built each level with `Levels.read(n)` and `Round.new` on a fresh save (`Progress.balance`), with `ball_speed` 0 so the ball never leaves the paddle and the paddle's length reset every tick so it never runs out. It stepped 60 ticks a second until the boss crossed the line, once at every Brick Density rank, and noted every body it saw (checked every 0.1 s).
  - **Read from the scenes** (`levels/level_<n>.tscn` and the pattern scenes, through `Levels.read`): rows, columns, zoom, length, boss HP, front/back HP, the scene fills, cycle, step and slide.
  - **Measured from the round:** loss line, front column, pattern end, where the boss starts, every time (in view, front at the middle, first brick at the line, boss at the line), brick and square counts (at the start and laid), measured density, laid HP range, coins and bricks a second.
    - Measured density is squares over (front column to pattern end) × height.
    - Coins are `Coins.worth` summed over every body, with no combo and no Bounty.
    - Bricks a second is the bodies that crossed (and their squares over 4) per second, from the first crossing until the boss crossed.
    - The boss's speed is (its start column − the middle) ÷ the time its front reached the middle.
  - **Rows at full Arena Size:** `arena_rows` set to 16, which is 4 ranks × 4.
  - **Odd bricks at rank 1:** each upgrade's first rank (explosion_chance 0.10, splitter_chance 0.04, shove 0.02, booster_chance 0.01) alone, counted over 8 seeds a level. Shown per painted brick (count ÷ squares/4) and per body.
  - **In the drawing**, each body sits at its painted column (`Round._first + Brick.depth`) and at the row where it first stood. Teeth's and Invaders' laid bricks are drawn mid-switch or mid-sweep, wherever they were when first seen.
- **Gallery** (Your call): left out. It is a reference sheet of the build, not a mockup round, so it has no STATUS to keep. Say if you want it listed.
- **Disagreements with docs/design/levels.md** (also on the page):
  1. Level 1 Columns: the boss reaches the line at 87.5 s, but the boss table says ~93 s (levels 2 to 10 match within ~1.5 s).
  2. Arena Size has 4 ranks (`arena_size.tres` max_rank 4, +16 rows; level 10 reaches 64), but the Arena size section says "Each copy (3 at most)" and "level 3 with Arena Size maxed (120 × 32)". Maxed, level 3 is 36 rows.
  3. "Designing a level" gives levels 4 to 10 3.25 to 15.7 bricks a second. Measured painted bricks a second at the line: 2.5 (Scatter), 5.4, 5.2, 7.1, 8.5, 12.2, then 37.6 on Blocks. At 48 rows Blocks is 60% dense at rank 0, against its 47.1% fill.
  4. The boss "comes on at half the field's speed": from its start to the middle it averages 47–54% on eight levels, but 66% on Jostle and 58% on Invaders.
  5. Level 10's boss comes into view at 27–44 s across the ranks, but the table gives ~30 s (rank 0 is 30.1 s).
  6. On Jostle and Invaders the hardest brick laid is short of the scene's back HP: 401k against 414,720, and 55.3M against 59.7M, because the boss stops laying before the last columns.
  7. Density counted over the whole pattern runs a few points over the density table where the end cuts a period: Columns 28.6% at rank 0 (table 25%), 52.4% at rank 3 and 61.9% at rank 4 (50, 60); Checkerboard 30% at rank 0 (25%).
- **Questions:**
  1. Anything to add or drop?
  2. Should the docs be fixed to match the build (items 1 to 7), or are any of those builds wrong?
- **Round 2 page:** https://claude.ai/artifact/95Eh2rM3yNnmBNXup86qy7 ("Ten levels at other size caps"). Buttons pick a cap (48, 40, 32, 24 rows; `#cap-40` and so on); a table gives every level's rows under each cap and today's; an at-a-glance table sets today against the picked cap (rows, zoom, boss at the line, bricks, painted bricks a second, coins); then a section a level: today's and the cap's drawings side by side (rank 0 and Arena Size maxed, all four at one scale), the boss's front over time for all four, and round 1's numbers in four columns (today, today maxed, cap, cap maxed), Brick Density ranks included. Not in the gallery, as round 1.
- **Round 2, how the caps are split** (Your call): level 10 keeps today's three quarters of the cap (48 of 64), rounded down to a multiple of 4, and Arena Size the rest at +4 a rank, so it has fewer ranks: 24 → 16 + 8 (2 ranks), 32 → 24 + 8 (2), 40 → 28 + 12 (3), 48 → 36 + 12 (3). The levels between are 12 + (level 10 − 12) × (n − 1) ÷ 9 rounded to the nearest multiple of 4; under 24 that is levels 1 to 5 at 12 rows and 6 to 10 at 16.
- **Round 2, how the numbers were got:** round 1's throwaway scene (not committed, deleted), but each level built with `Levels.read(n, rows)`, the generator's own rows override (Board.grow, as Arena Size uses: a length grows or shrinks with the columns, and a pattern painted taller than its rows is cut). 69 distinct (level, rows) pairs, every Brick Density rank each. Today's pairs reproduce round 1's numbers exactly. Odd-brick shares were not re-measured: they are a chance per brick and do not move with size.
- **Round 2, what stood out:** a smaller level reaches its boss sooner at the same pace (level 10 at 16 rows: boss at the line at 87 s against 136 s). Cut patterns change density: Stairs at 12 rows is 19% dense (33% at 20+), Blocks 40% at 16 rows against 60% at 48. Invaders slows sharply at 44 and 56 rows (boss at the line at 186 and 212 s, against 126 s at 40).
- **Round 2 questions:**
  1. Is the split right (level 10 three quarters, Arena Size fewer ranks), or should Arena Size keep 4 ranks at smaller steps (not possible below +4 a rank, as rows are multiples of 4), or level 10 take more?
  2. Which cap, if any, should become a ticket?
- **Round 3:** both pages republished to their same links with zoom on every level drawing. Click a drawing (or Tab to it and press Enter) to open it full screen. Wheel, pinch or double-click zooms in at the pointer, and dragging pans. There are buttons for −, +, Fit and Close, and the keys + − 0, the arrows and Esc work too. The view redraws from the level's brick list at each zoom, so it stays sharp at any size, down to single squares with 1 px gaps. You can't zoom out past the fit. On round 2's page each of the four drawings opens on its own, labelled with its cap and rank. Only the page code changed: data.json and every number are as before. The script was syntax-checked but not opened in a browser.
- **Round 3 question:** is the zoom enough (one drawing at a time), or do you want the four drawings of round 2 side by side in the zoom view, panning together?
- **Round 4 page:** https://claude.ai/artifact/3Qhwwm56iv34uPhwPanw9k ("Ten levels at one size"), a third page, not in the gallery (as rounds 1 and 2).
  - At the top is one shared player (Your call: one player, not one a section). You pick a level and a plan size (12, 16, 20, 24, 28 or 32 rows) and it plays that size beside the level's size today, on one clock. It has Play/Pause, Reset, ×0.5 to ×8, a scrubber, and Space to play or pause. Each level section has "Watch at 12 rows" and "Watch at 32 rows" buttons that load the player.
  - Both arenas are drawn at the game's arena size, so fewer rows means bigger bricks. They show the paddle, the loss line, the middle line (where the boss stops laying), laid bricks in a dim colour while they are on their way, and the boss.
  - Then an at-a-glance table. Pick a measure (boss at the line, front at the middle, boss in view, bricks, painted bricks a second, coins, density) to see it at every plan size and today.
  - Then a section a level with round 1's numbers at each plan size, and today's when it is over 32, Brick Density ranks included. Each section also has drawings of the whole level at every size, at one scale, with round 3's zoom.
- **Round 4, how it was got:** a throwaway scene (not committed, deleted) did the same as round 2, with `Levels.read(n, rows)` for rows 12 to 32 and each level's own rows. That makes 64 (level, rows) pairs, each run at every Brick Density rank.
  - Today's pairs give round 1's numbers again (level 1's boss at the line at 87.5 s; Blocks 37.6 painted bricks a second). The sim has not changed since round 2 (71f220f to 4e57d5c touch only the HUD, hints and Summary).
  - **The motion** (Your call: the whole round, from 0 s until the boss is at the line, 58 to 168 s) was recorded at rank 0 from the real rules. Every body's `place()` was read each 1/30 s.
  - The tracks are stored packed: bodies that move together share one track of keyframes, with straight runs between them. Playback is linear between keyframes, which is exact for the game's steady slides. The page only plays the recording back; it computes no motion of its own. The 64 recordings come to 7.2 MB, one file per pair, loaded when picked.
  - **Checked:** the real places were sampled every 5 s on seven recordings (levels 2, 4 and 6 to 10, at 20 or 32 rows; 73k body-samples). Played back, every body is within 0.35 units of its real place, which is under a pixel at every size, and the body counts matched every time.
  - Not seen in the motion: anything a ball does (breaks, Jostle's loose crates, Locks' and Teeth's 2 s wait for a ball, shoves). It is an untouched field, as the numbers are.
  - The page was opened in headless Chrome and screenshotted (the player on levels 1, 7, 8, 9 and 10, the tables and the drawings), but not played in a real browser.
- **Round 4, what stood out** (also on the page):
  1. Only rows change. A level's length grows or shrinks with its columns (Board.grow, as today), so at 12 rows every level is shorter as well as lower. Level 10 ends at column 219, not 354, and its boss is at the line at 81 s, not 136 s. Whether levels should keep their own length is one of 438's open items.
  2. At 12 rows the climb in what reaches the paddle is gone. Levels 1 to 8 give 1.1 to 2.5 painted bricks a second, Locks 3.3 and Blocks 5.7, against today's 1.6 to 37.6. The boss is at the line at 58 to 88 s at 12 rows on every level, and at 109 to 168 s at 32. Level 1 is the slowest at every size.
  3. At 12 rows Checkerboard's whole level (138 bricks) stands at the start, so its boss lays nothing.
  4. Patterns are cut at 12 rows. Stairs is 19% dense, against 29% at 16 rows and 33% from 20 rows on. Blocks is 37%, against 54% at 32 and 60% at 48.
  5. Invaders' boss comes into view at 36 to 46 s at every plan size, against 12 s today at 40 rows. Blocks' comes into view at 44 to 63 s, against 30 s.
- **Round 4 questions:**
  1. Should levels keep today's lengths (so that 12 rows does not also shorten them), or anything else per level (pace, length, density), to bring back the climb that the rows carried? This is 438's "Still to settle".
  2. Is Checkerboard with no laying at 12 rows acceptable, or should its laying be fixed before 438?
  3. Is one shared player enough, or do you want all six plan sizes playing at once?
- **Round 5:** the round 4 page (https://claude.ai/artifact/3Qhwwm56iv34uPhwPanw9k, the same link) now has a Brick Density row in the player, under Rows. It has a button for each rank (0 to 4), each labelled with the pattern's fill at that rank (for example "3: 64.3%"). The pick applies to both arenas, the plan size and today's, and stays when you change level or size. Each arena's label shows the density measured at that rank and when the boss reaches the line. The page loads only the recording for the picked level, size and rank: `m/<level>-<rows>-<rank>.json`, 320 files. Round 4's `m/<level>-<rows>.json` files are removed. The tables, drawings and zoom are unchanged. I also renamed the 12-row label from "rank 0" to "no Arena Size", so it is not mixed up with the density rank.
- **Round 5, how it was got:** round 4's recorder had been deleted, so I wrote a new throwaway one (not committed, deleted) on b44bd5e. The sim is unchanged since 4e57d5c.
  - The setup is the same as round 4: `Levels.read(n, rows)`, `Round.new` with seed 1 on a fresh save, `ball_speed` 0, and the paddle's length reset every tick, run until the boss crosses the line.
  - It ran the 64 (level, rows) pairs at every rank (320 runs on 12 processes, about 50 s at most each). Every body's `place()` was read each 1/30 s and stored as straight runs between keyframes.
  - Bodies that move together share one track, as in round 4's format, so `motion.js` is unchanged. The sharing was redone, which brings rank 0 to about 6.5 MB, under round 4's 7.2. All five ranks come to 43 MB, but the page only loads the picked file (0.01 to 1.3 MB).
  - **Checked on all 320 recordings:** each was played back with the page's own `motion.js` and compared with the real places, sampled every 5 s. Every body is within 0.23 units of its real place, and the body count matched at every sample. Every run ended with the boss at the line, at the same time as in the tables to 0.02 s.
  - **One difference from the tables:** the boss's laid bricks are cut into 1 to 4 squares at random. This run cut them differently from round 4's, even with the same seed, and I did not find out why.
    - Brick counts differ by up to 2.5% on 125 of the 320 runs (1-24 rank 1: 629 against 617). Timings are the same.
    - For that reason the player's labels give density and times, not a brick count. The page says so under the player.
  - The page was opened in headless Chrome at levels 1, 7 and 10 on different ranks and screenshotted, but not played in a real browser.
- **Round 5 question:** should the drawings and tables in each level's section follow the picked rank as well? Today they stay at rank 0, with every rank only in the density rows.
- **Round 6, paused by the owner** ("Pause 437."), then scrapped: nothing of it was published; its recordings and worktree are deleted.
- **Round 7:** the round 4 page (https://claude.ai/artifact/3Qhwwm56iv34uPhwPanw9k, the same link) now opens on round 7. A Show row switches between "Round 7: Teeth, Locks, Blocks changed" (levels 7, 9 and 10 only) and "Rounds 4 and 5: all ten, today's rules" (as before). In round 7 the player has a row of choices for the picked level:
  - Teeth: "Taller, then closer" or "Closer, then taller".
  - Locks: "Shut for 2/3/4, open for 2/3/4 cycles".
  - Blocks: "Half a lane" or "A whole lane", and "still 60% or 80% of the cycle".
  - Beside: "Today's level" (its own rows, pace and length, round 5's recording) or "Today's rules at this size, 438's pace" (Your call: an extra choice, so the pattern's change can be told apart from 438's change of size and pace).
  - Under the player, a table by size compares the picked choice, today's rules at 438 and today's level (grid, cycle, slide, columns a second, length, density, bricks, standing at the start, laid by the boss, front at the middle, boss at the line, painted bricks a second). A section at the end ("Round 7: what changed, and what I would pick") holds the notes below. The level sections, drawings and zoom are round 5's.
- **Round 7, how it was got:** the three patterns' rules were changed in this worktree as a prototype, not committed: `Board._teeth` and a new `Board._blocks_r7`, `laying/teeth.gd`, `laying/locks.gd`, `laying/blocks.gd` and the Locks wave in `Round._sort`, each switched on by an environment variable. A throwaway recorder (not committed) ran each level at 438's plan: pace rows ÷ 12 columns a second (`every` scaled), and the length found by search so the boss's front reaches the middle at 75 s. The level is stepped down to the longest length that gets there by 75 s, and the rest is taken up by a longer wait before the first cycle (up to 3 s on Teeth and Locks, 15 s on Blocks moving half a lane, 25 s moving a whole lane). Set-up as round 5: seed 1, fresh save, `ball_speed` 0, the paddle reset every tick, until the boss crosses the line; every body's place each 1/30 s.
  - 540 recordings: the 15 choices and today's rules at 438 (levels 7, 9 and 10), at 12 to 32 rows and every Brick Density rank. They are stored in round 5's format, but the five ranks share one file (`m7/<choice>/<level>-<rows>.json`, 108 files, 52 MB), as the artifact holds at most 512 files.
  - **Checked:** every recording was played back with the page's own `motion.js` and compared with the real places every 5 s. Every body is within 0.25 units of its place, and the body counts match. Every front reaches the middle at 75.0 s, except Blocks (half a lane, 60%) at 12 rows rank 4, whose boss crosses the line at 74.98 s before it gets there. The recorder in today's mode reproduced round 5's level 7 at 12 rows exactly (end tick 3562).
  - Opened in headless Chrome on each level and screenshotted, but not played in a real browser.
- **Round 7, the choices and my picks** (Your call):
  - **Teeth:** every tooth stays 3 columns wide (rank 0's). Brick Density closes the gap between lanes from 4 columns to 1 while the teeth grow from 7/12 of the height to 8/9.
    - Taller, then closer: gaps 4, 3, 3, 2, 1; lengths 58, 67, 83, 83, 89%.
    - Closer, then taller: gaps 4, 3, 2, 1, 1; lengths 58, 67, 69, 67, 89%.
    - Density in play is 25 to 68%, on the scene's fills. **I would pick taller, then closer**: it keeps a 3-column gap up to rank 2.
  - **Locks:** the doors shut on one cycle and stay shut for 2 to 4 cycles, then open for 2 to 4. They still shut front to back and open back to front. A unit the boss lays during a shut spell comes out shut. **I would pick shut 3, open 2.**
  - **Blocks:** every block is a square, the full height less a margin at each wall. Brick Density makes the squares bigger: the margin falls from 1/6 of the height at rank 0 to 1/24 at rank 4, and the space between squares stays near 7 columns at 12 rows. The field moves a lane (a square and its space) or half a lane at once, sliding over 40% or 20% of the cycle and standing still the rest, at the same columns a second as every level. That is 11 to 16 s a cycle moving half a lane, and 22 to 32 s moving a whole lane. The boss holds a whole square until the square and the moat fit, then pushes it out of its face as one. **I would pick half a lane, 80% still**: a 3 s slide after about 11 s still, and 5 or 6 moves before the middle.
- **Round 7, what stood out** (also on the page):
  1. Teeth at rank 4 is a wall of slits either way: 1-column gaps, and the tips 1/9 of the height from the far wall, so the switch moves a tooth only that far and almost disappears.
  2. Under 438 a cycle shortens as the rows grow (Locks: 2 s at 12 rows, 0.75 s at 32), so "shut 3 cycles" is 6 s at 12 rows but 2.25 s at 32.
  3. Blocks under 438 holds only 3 to 5 squares before its boss, so the field stands empty in front of the boss for long stretches (24 rows rank 0: from 50 to 75 s). One move after the middle can carry the boss to the line: it is there before 80 s on 11 of 30 recordings (half a lane, 80%) and 20 of 30 (a whole lane), against 88 to 96 s on Teeth and Locks.
  4. Blocks' density in play runs over the scene's (50 to 53% at rank 0 against 47.1%, 73 to 78% at rank 4 against 66.7%): the last square sits flush to the moat, and over 3 to 5 lanes one space fewer counts.
  5. Prototype detail: Teeth's lanes now sit closer than the field's 4-column step, so the boss lays each new pair where it stands before the cycle's step.
- **Round 7 questions:**
  1. Teeth: which order? And should rank 4 still switch visibly, which would need a fill under 66.7% or a little width back?
  2. Locks: which counts? Should the spells be counted in seconds instead of cycles, so they hold steady at every size?
  3. Blocks: which move and still time? Should smaller squares (two or three stacked a lane) be tried, to give more than 3 to 5 a level and stop the boss reaching the line early?
- **Round 8:** the same page (https://claude.ai/artifact/3Qhwwm56iv34uPhwPanw9k), now on round 8. The Show button reads "Round 8: Teeth, Locks, Blocks changed".
  - Teeth has a third choice, "Closer, taller and thicker", beside round 7's two.
  - Locks has no picker: it shows the shut 4, open 2 recording only.
  - Blocks has new choices: "Pace: 438's / Twice 438's" and "still 60% / 80%".
  - The table, Beside and the notes section ("Round 8: what changed, and what I would pick") work as in round 7.
  - Round 7's Blocks recordings and its other Locks counts are removed from the page. They were the 72 files the page no longer reaches.
- **Round 8, how it was got:** I built on round 7's uncommitted prototype and recorder in this worktree. I did not merge main (441 changes src/sim).
  - **Teeth's choice:** `R7_TEETH=c`.
  - **Blocks:** a new rule, `Board._blocks_r8` plus `_r8_start` and `_r8_step` in `laying/blocks.gd`, switched on by `R8_BLOCKS`. The board now keeps the loss line from `Board.pace`.
  - **What I recorded:** 150 runs, all on a fresh save with an untouched field, as before. Teeth "c" is at 438's pace and 75 s, the same as round 7. Blocks gets its own cycle and length (below), with no 75 s search.
  - **Checked:** every recording was played back with the page's `motion.js` and compared every 5 s. Every body is within 0.2 units of its place, and the body counts match. I opened the page in headless Chrome on all three levels and took screenshots, but did not play it in a real browser.
- **Round 8, the choices and my picks** (Your call):
  - **Teeth "closer, taller and thicker":** Brick Density grows all three by turns:
    - widths 3, 3, 4, 4, 7 columns;
    - gaps 4, 3, 3, 2, 2;
    - lengths 58, 67, 73, 75, 86% of the height.

    Density in play is 25 to 69%, on the scene's fills. **I would pick it.** At rank 4 the gaps are still 2 columns, and the tips stay 1/7 of the height from the far wall, so the switch between walls still shows. Round 7's two choices leave 1-column slits at rank 4, with the tips 1/9 from the wall.
  - **Locks:** shut 4, open 2, as settled (438).
  - **Blocks, the layout:** a conveyor of square blocks, one a lane.
    - **The lane** is half the arena from the loss line to the back wall: 18 columns at 12 rows, 58 at 32. The field moves a whole lane each cycle.
    - **Each block** stands a cycle at the back of the arena, then a cycle with its front 1 column short of the loss line, then moves past the line.
    - **Brick Density** grows the squares: 14 to 16 columns a side at 12 rows (capped at 16 from rank 2), 42 to 50 at 32 rows.
  - **Blocks, the boss:**
    - The first block stands at the back when the round starts.
    - The boss holds two lanes behind it, out of sight past the back wall. Each cycle it lays a whole square a lane in front of itself, also out of sight, and the square slides into the arena with the field's step.
    - Once the boss has laid every square, it comes on the same way as a block: a cycle out of sight, a cycle at the back, a cycle just short of the line, then over the line.

    So every block, and the boss, is in the arena for 2 cycles.
  - **Blocks, the pace:**
    - **At 438's pace** (rows ÷ 12 columns a second), moving a whole lane makes the cycle 18 s at 12 rows and 21.75 s at 32. Only 2 blocks come before the boss, and its front reaches the middle at 67 to 83 s.
    - **At twice 438's pace** the cycle is 9 to 10.9 s, 5 to 7 blocks come before the boss, and its front reaches the middle at 71 to 80 s.
    - **The length** is the whole number of blocks that brings the middle nearest 75 s, so 438's 75 s does not hold exactly. The page's table gives the time for each size.
    - **I would pick twice 438's pace, 80% still:** a 2 s slide after 7 to 9 s standing, and enough blocks to see the rhythm.
- **Round 8, what stood out** (also on the page):
  1. At 438's pace, Blocks has only 2 blocks a level at every size. Each move is a whole lane, so a cycle takes 18 to 22 s.
  2. The table's Density counts from the front to the pattern's end. On Blocks that span includes the lane the boss holds in, so it reads under the fill: 32 to 49% at 438's pace, 39 to 61% at twice. In the arena, each lane holds about the fill's share.
  3. At twice 438's pace, Blocks sends 34 to 48 painted bricks a second at 32 rows, against 11 to 29 on Teeth, because each square is large.
  4. The boss lays out of sight, past the back wall. A square never comes out of a boss that the player can see: the boss is in view only for its own two cycles, after it has laid everything.
- **Round 8 questions:**
  1. Teeth: is "closer, taller and thicker" the one?
  2. Blocks: 438's pace or twice it, and 60% or 80% still? Or another pace, given that 438's own gives only 2 blocks a level?
  3. Blocks: is laying out of sight past the back wall acceptable, or should the boss be seen laying? Seeing it would mean it stands in the arena longer than 2 cycles.
