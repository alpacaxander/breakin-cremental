---
id: 221
title: Every level with adjustable Arena Size, Density and Speed
status: running
kind: explore
parent: 211
---

## Original ask
> Is there an artifact showing all the maps with these variables?

> Leave 220 undecided for now. Make a mockup where I can see all these levels and allow me to adjust these inputs

("These variables": the generator's three parameters from 212, Arena size in rows, Density in percent, Speed as the time a brick takes from entering to the end line.)

## Intent
One page that shows all the levels, where the user can adjust Arena size, Density and Speed and see each level change.

## Done when
- A gallery round where every built level (Columns, March, Checkerboard, Stairs, Scatter, Locks, Teeth, Big blocks) is shown and the three inputs can be adjusted.
- What each level shows matches what the game's generator builds for those inputs today (`Levels.read(n, rows, density, speed)`), not a redrawn copy.

## Decided
- Arena size is capped at 64 rows (209).
- Bigger arenas keep the columns-a-second rate (212).
- 220's density goals (25, 33, 50, 67%) are not decided yet: show the levels as they are built now.

## Your call
- How the real layouts get into the page (for example, exported from Godot for a set of input values, or the generator ported), and which input values it offers.
- How Speed is shown (moving field, a time label, or both), the page's layout, and whether the inputs are shared by all levels or set per level.
- Whether to show each level's actual fill next to the requested density.

## Pointers
- `src/content/levels.gd` (`read`, `read_named`) and the scenes in `levels/` (`level_1` to `level_3`, `stairs`, `scatter`, `locks`, `teeth`, `blocks`).
- 212 to 217's Notes: how each level meets the three inputs.
- `plan/mockups-ball/r/209-2-big-arenas-true-height.html` and `r/210-1-density-range.html`: earlier mockups of size and density, drawn from copies of the patterns.
- Gallery rules: `plan/mockups-ball/index.html` (round line in `M`, STATUS map).

## Feedback

## Notes
