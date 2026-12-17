---
id: 138
title: The bot's report page in the gallery
status: done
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

## Notes
- `tests/run.sh bot page` (`_page` in `tests/balance.gd`; `from=` the paths JSON, `to=` the page) writes `tests/out/bot/paths.json` plus the web's nodes (cell, title, max, key, category colours from `Palette`) and links from `src/hub/web.tscn` into the data block of `plan/mockups-ball/r/138-1-bot-report.html`; the page draws everything in the browser, so a new round's page starts as a copy of it. Gallery line added, STATUS "138" done; CLAUDE.md lists the command.
- Your call: hand-drawn SVG, no library. Layout: the strategies table (click a row to pick) and every path's coins a round with the picked one lit; then the picked path's stacked charts on one round axis (coins log, gold, distance by level with kills capped, damage share by source, copies bought with empty rounds red, phase bars with their wanted band under each), dashed lines at phase starts, one crosshair tooltip; its phase table against the bands. The web is drawn at its real cells, simplified to squares and straight links: owned filled in its category colour with the copies, affordable a thick cyan border, on offer a thin one, the rest faint, key nodes framed; a picker of the phase changes, all 8 strategies side by side (opens on level 2's phase 1). Flags grouped by strategy, each `#s<path>-r<round>` picks that path and marks the round red in its charts.
- Built from a fresh `bot paths` run (249 s): 8 of 8 strategies clear level 3 in 18 to 54 rounds, 60 of 64 finished phases miss their band. Rendered and checked in headless Chrome (no console errors). Gallery: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (version `1797546197-abf6`, round "Bot report").
- The page embeds its data (216 kB) rather than fetching a JSON beside it, so it also opens from the file.
