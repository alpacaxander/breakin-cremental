---
id: 211
title: Level generators on three parameters, and how much upgrades count on each
status: ready
kind: group
---

## Original ask
> For all level patterns I would like each one two have a generator or runner or however it is organized that takes 3 main parameters:
> - Arena size (Row height)
> - Density (Percentage based)
> - Speed (How long a brick takes from entering to getting the the end line)
>
> Set up each of these levels as well as the pre existing levels.
>
> Then lets do a deep analysis of them at various levels for each of the 3 parameters with different levels of upgrades with the goal of finding how much of a factor upgrades impact the performance in each level.

Then:

> The idea is that I want to reorganize levels based on some number representing how big of a factor upgrades contribute to scoring higher. This would look like levels having the same health stats but different parameters on size, speed, and density. It would probably involve running each level with more and more upgrades and deriving this factor based on how fast the performance scales with more upgrades. Performance would be end of round score. I am not sure all the statistics terminology to use here.

And on 209: "Lets make 64 rows the hard cap." 208 (Invaders) is deferred.

On approving: "Note that the implementation should be reusable so I can do this factor check with new or updated levels."

## Intent
Every level pattern (Columns, March, Checkerboard, and the picks of 203 to 207) is built from three parameters: its size in rows, its density as a percentage, and its speed, the time a brick takes from coming in to reaching the loss line *(assumed: "entering" is coming into view at the back wall, "the end line" the loss line)*. Then each pattern is played with more and more upgrades, with the same brick and boss HP on every pattern, and one number is derived for each setting of the three parameters: how fast the end-of-round score grows as upgrades are added. The levels are later reorganized by that number.

## Done when
- Every child ticket is closed.

## Decided
- Three parameters: rows, density (a percentage) and speed (a brick's time from coming in to the end line).
- Generators for Columns, March, Checkerboard and the picks of 203 to 207; not Invaders (208, deferred).
- 64 rows is the hard cap.
- The analysis holds the HP the same on every level; performance is the end-of-round score.
- The factor check is reusable: it can be run again on a new or updated level.

## Your call (applies to every child)
- How a generator is organized (a script, a resource, a scene that builds itself) and whether the painted level scenes stay.

## Pointers
- `levels/level.gd` (a level's fields today: rows, repeat, length, density ranks, advance, HP) and `levels/level_1.tscn` to `level_3.tscn`.
- `src/content/levels.gd` (`Levels.read()`, a scene into a Board), `src/sim/board.gd` (`grow`, `densify`), `src/sim/level_move.gd` (the wave kinds).
- `docs/design/levels.md`: "Building a level", "The advance", "Arena size", "Designing a level", "Layouts".
- `docs/architecture.md` (how the code is laid out; follow it).

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
