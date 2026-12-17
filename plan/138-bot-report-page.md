---
id: 138
title: The bot's report page in the gallery
status: ready
kind: build
parent: 133
blocked_by: [137]
---

## Original ask
> The balance bot should be about making charts of capabilities, expected outcomes based on performance with different upgrade paths & strategies.

> Would be nice to explore the upgrade trees of bots for these phase changes in the report.

## Intent
One command turns the paths' JSON into an HTML page in the ball build gallery, so the user can see the pacing at a glance and look into each strategy's upgrade web at each phase change.

## Done when
- A command writes the page (`plan/mockups-ball/r/<id>-*.html`, linked from `plan/mockups-ball/index.html`) from the bot's JSON.
- Per strategy over rounds: coins and gold a round, distance reached, damage by source, rounds between purchases, the phase boundaries against their bands.
- At each phase change, the upgrade web drawn with owned, on offer and affordable nodes, per strategy, comparable side by side.
- The flags listed, each linking to its place in the charts.
- Built once from a real run and published in the gallery; the link in Notes.

## Decided
- See 133 ("The bot").

## Your call
- Chart library or hand-drawn SVG, layout, how the web is drawn (from `src/hub/web.tscn`'s positions or simplified).

## Pointers
- `plan/mockups-ball/index.html` (the gallery, its STATUS map), `plan/mockups-ball/r/096-1-measured.html` (the last report).
- `plan/070-ball-build-mockups.md`: the gallery's standing rules.
- `src/hub/web.tscn`: node positions and links.
