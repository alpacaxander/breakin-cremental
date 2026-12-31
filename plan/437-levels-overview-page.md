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

## Feedback
> What are some other numbers you think should be added to this?

The planner listed seven (bricks a second, time to the boss, brick count, brick and boss HP, coins, special brick share, ceilings); the owner: "Yes and get it started". They are in Intent.

## Notes
