---
id: 147
title: Reference mockup of the web as built, with levels and phases
status: ready
kind: explore
parent: 133
---

## Original ask
> Create a new mockup like 141 for the current upgrade tree with the levels and phases noted. I will use that as reference for iteration

## Intent
A gallery page like 141's, but showing the upgrade web as it is built now rather than proposed layouts. Each node is noted with the level and phase it comes in at. The user will use it as the reference when iterating on the web and the pacing.

## Done when
- A round in the gallery (`plan/mockups-ball/r/147-1-*.html`, linked from `plan/mockups-ball/index.html` and added to its STATUS map) shows the whole web as built: every node at its place in `src/hub/web.tscn`, with its lines, gates and key nodes marked as 141 marks them.
- Each node shows its first price (coins, gold or 1 key) and the level and phase it is first bought at, taken from the phase table (`src/debug/phases.gd`).
- The page lets the user step through the phases (level 1 phase 1 through level 3 phase 3) and see what is owned at each one.
- Notes give the numbers' source (the commit and the run) and any node whose price and phase disagree.

## Decided
- Build it from the tree, prices and phase table as 145 leaves them *(assumed: 145 is recutting `phases.gd` now, so the planner dispatches this once 145's commit lands)*.

## Your call
- Everything else in the page: how levels and phases are shown, the hover card, zoom, and whether to reuse 141's page code.

## Pointers
- `plan/141-pacing-web-mockup.md` and `plan/mockups-ball/r/141-1-pacing-web.html`: the page to work like.
- `src/hub/web.tscn` (layout and lines), `data/upgrades/` (each upgrade's cost, growth, max rank and effect), `src/debug/phases.gd` (the phase table).
- `plan/mockups-ball/r/138-1-bot-report.html`: the bot report, with the web at each phase change.
- `docs/design/upgrades.md`, `docs/art.md` ("Upgrade screen"), `docs/palette.md`.
- `plan/mockups-ball/index.html`: the gallery and its STATUS map.

## Feedback

## Notes
