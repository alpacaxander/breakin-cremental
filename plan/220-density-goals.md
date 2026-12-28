---
id: 220
title: Every level pattern at 25, 33, 50 and 67% density
status: running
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
