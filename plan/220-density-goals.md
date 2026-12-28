---
id: 220
title: Every level pattern at 25, 33, 50 and 67% density
status: done
kind: build
parent: 288
blocked_by: [297]
---

## Original ask
> 210, Update the patterns so every level has 25, 33, 50, 67 percent density values. These are goals so just do the closest that a pattern is capable of getting without breaking the pattern inspiration.

And on 288, stage 4 ("Build out all levels"), with "Use your suggestions" (the suggestion: each pattern's settings fixed before the factor ranking, starting with the density goals).

And on 209: "Each level should determine its own implementation of fullfilling the speed, density, and size parameters."

## Intent
Each of the ten level patterns (Columns, March, Checkerboard, Stairs, Scatter, Locks, Teeth, Big blocks, Invaders, Jostle) has density values of 25, 33, 50 and 67%. They are goals: each pattern lays out as close to each as it can without breaking the idea behind it, in its own way.

## Done when
- Each pattern builds at each of the four goals, and its actual fill at each is listed (in levels.md or the scene) beside the goal.
- Where a pattern can't reach a goal (Checkerboard holds at most 50%, Stairs at least 33% today), it lays out at its closest and the shortfall is recorded.
- `tests/run.sh test` and `tests/run.sh bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The four goals: 25, 33, 50 and 67%. Closest the pattern allows; its idea comes first.
- Each level decides how it meets them (209).
- Density's way of packing on each new level, as decided in 203 to 207 (their Decided sections).
- No balance-bot runs (sample, sweep, paths, procs): balance by reasoning, and say in For review what would want checking. `tests/run.sh bot check`, the 5 s self-check, still runs. 299 measures and 301 balances with the bot.

## Your call
- How Brick Density's ranks map onto the four values, with its ranks as 292 and 296 left them. This was once asked of the owner and never answered: record the mapping in Notes.
- What each pattern changes to reach a value.

## Pointers
- See 211's Pointers. Each pattern's scene in `levels/` and its ticket's Notes (212 to 217).
- `plan/210-level-density-range.md` Notes and `plan/mockups-ball/r/210-1-density-range.html` (the proposal 210 made).

## Feedback

> Middle path

(Answering the planner's choice: no bot runs in 220, 298 and 300; the bot kept for 299's measurement and 301's final balance.)

## Notes
- **Built:** every pattern's scene has `fills` 25, 33.3, 41.7, 50, 66.7 (March 25, 30, 40, 50, 66.7, which steer its layouts to distinct fills), so Brick Density's ranks 0 to 4 ask those on all ten. Each lays its closest; the fill laid at each goal, at its own rows and at 64, is the table under "Arena size" in `docs/design/levels.md`, with each pattern's limit, and each pattern's section gives its numbers.
- **Shortfalls:** Columns 60% at 67 (walls 3 wide: 60 or 75); March 50% at most (46.5 on 16 rows); Checkerboard 50% at most; Stairs 33% at least (both 25 and 33 lay 33); Invaders 50% at most at 24 rows (56 at 64); Blocks 30% at 25 on 20 rows (a short run; 24.6 at 64 rows). The rest land within 1 to 3 points (whole squares, columns or strips).
- **Code:** `Board._stairs` reads its channel from the painted top row rather than from `fill`, so its fill can be 25 while its painted 8-wide channels stay. March loses its two `repeat` 3 layouts. `tests/cases/levels.gd` checks every rank 0 to 4; the move and timing checks of Teeth, Blocks and Invaders read their patterns at their old densities (29, 47, 27%), which their sequences were worked out at.
- `tests/run.sh test` and `tests/run.sh bot check` pass. No bot runs (Decided).

### For review
- **Brick Density's ranks map to 25, 33, 42, 50 and 67%** (ranks 0 to 4; 42 is not a goal but splits the 33-to-50 gap). Other options: 25, 33, 50, 58, 67 (keeps ranks 0 to 2 as 296 tuned them, but Columns' ranks 3 and 4 both lay 60 and Invaders' 2 to 4 all lay 50); 25, 33, 50, 67 with rank 4 adding nothing (a dead copy, which 297 counted as major); max rank 3 (against "its ranks as 292 and 296 left them"). Chosen because the steps are even (×1.33, ×1.25, ×1.2, ×1.33) and every copy adds on Columns, which levels 1 to 10 all are today. For 301 to check: on levels 1 to 10 rank 2 now lays 43% (was 50) and ranks 3 and 4 lay 50 and 60 (were 50 and 50), so the first copies pay a little less and the full set more.
- **Every pattern's own density (rank 0) is 25%**, Stairs' 33. Other option: 210's two tiers (the solid patterns, Stairs, Locks, Blocks and Jostle, starting at 40 to 50%). Chosen because the Intent gives every pattern the same four values and 299 compares patterns at the same settings. For 298 and 301: the solid patterns now start far thinner than their mockups, so they pay less a round at rank 0 than they did.
- **March tops out at 50%**: its `repeat` 3 layouts (57 and 67%, 62 laid) put the groups 3 columns apart, the groups' own width, so they merge into stripes; dropped as breaking the pattern. Its fills 30 and 40 rather than 33 and 42: at 16 rows bands 7 and bands 6 both lay 37%, so 33 and 42 would give ranks 1 and 2 the same layout; 30% (29.6 laid) is nearer 33 than 37 is. Other option: keep the stripes for 62% at rank 4.
- **Stairs stays 33% at the least** (25 asked lays 33): narrower bands than the 4-column slope would part the steps and open a wider way down, against 203's fixed opening. Other option: a smaller slope at low density (3 columns: 27%), which changes the stairs' angle.
- **Columns lays 60% at 67** (60 is 7 off, 75 is 8 off); Invaders and Checkerboard stop at 50 (aliens need their gaps and sweep room; a checkerboard is at most half full).
