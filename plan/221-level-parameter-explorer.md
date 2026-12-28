---
id: 221
title: Every level with adjustable Arena Size, Density and Speed
status: done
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

- "Use your suggestions." (in planning 288; closed: the exporter is committed, and questions 1 and 2 move to 298 and 220.)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m221-1 (gallery round 221-1, `plan/mockups-ball/r/221-1-level-explorer.html` with its data `r/221-1-levels.txt`, gallery version `1798316987-1521`; the round's files, its gallery line and the exporter `tests/dump_levels.gd`/`.tscn` are in the working tree, not committed). Headless Chrome screenshots at own values and at 64 rows, 67%, 55 s show all eight with no error.

- How the layouts get in: exported, not ported. `tests/dump_levels.gd` builds `Round.new(Levels.read(n, rows, density), fresh stats, seed 1)` for every level at each arena size (own, 12 to 64 rows by 4) and density (own, 10 to 90% by 5, plus 33 and 67), makes the pattern's copies out to the moat as `Round._repeat` would as the field comes on, and writes every brick's squares (gzip, 3.9 MB). 2,400 rounds, under 3 minutes to regenerate.
- Speed is not exported: it only scales the advance's `every` (Board.pace), so the page works it out from the built board's `crossing`, as the game does. The field steps `by` columns every `every` s, all at once (each level's own waves, the Locks snap and the Teeth switch are not shown), and bricks past the loss line are gone. Playback at 1×, 4× or 16×; each level starts over when its boss reaches the line.
- Inputs are shared by all eight levels so they compare side by side. Each level shows its rows × columns, its measured fill beside the asked density (the pattern's squares from its front to the moat, so Columns reads 28.6% at 25% from its end walls), the seconds to the line, the columns a second and its bricks.

Questions:
1. A speed set together with rows holds the seconds, not the columns a second: `Levels.read` grows the board before `Round` paces it, so 64 rows at 55 s comes on at 4.35 columns a second (own speed keeps 1 column a second at any size, 239 s to the line at 64 rows). Arena Size, which grows after the pace, keeps the columns a second as 212 decided. Is that what Speed should mean for the generator's rows, or should a set speed be measured at the level's own rows?
2. What the density slider shows today (220 left open): Checkerboard stops at 50%; Columns, March and Checkerboard jump between their layouts (Columns asked 67% builds 60.5%); March at 64 rows and 67% turns into long horizontal bars. Anything here to change before 220 is decided?
3. Should round 2 show each level's waves (the Locks snap, the Teeth switch, the lanes) instead of the whole field stepping at once? That needs frames exported from the real round, not the page's model.
- 2026-12-26, planner: the round is committed (3216eb6). The exporter `tests/dump_levels.gd`, `.tscn` and `.gd.uid` are still uncommitted; they are needed to regenerate the page after 220, 222 and 224 (Invaders and Jostle are not on the page yet). Commit the exporter?
