---
id: 031
title: "Setup and placement come out"
status: running
kind: build
parent: 027
blocked_by: [030]
---

## Original ask
> 16. Setup goes away.

> Essentially, I want to remove the concept of placeables and instead move these mechanics to a chance to spawn certain kinds of bricks.

## Intent
The Setup phase and placing items go: a level opens straight into play. The tray, drag and rotate, saved layouts and the save's layout field go too. The placeable mechanics come back as special bricks in later tickets, so the sim code that makes them work may stay where those tickets can reuse it.

## Done when
- Picking a level starts the round with no Setup step, and Retry starts a new round directly.
- Nothing can be placed; the tray, the drag and rotate controls, saved layouts and their save field are gone, and an old save still loads.
- Placeables nodes in the web are inert or hidden until their brick tickets.
- `tests/run.sh test`, `boot` and `bot check` pass; the bot no longer searches layouts.

## Decided
- Setup goes away.

## Your call
- What of `PlaceableKind`, `Layout` and the placed-item physics to keep for tickets 034 to 040, and what to delete now.
- What the old Setup hints become (`src/autoload/hints.gd`).
- How the Admin panel's presets and `src/debug/phases.gd` drop layouts.

## Pointers
- `src/level/setup_ui.gd`, `src/level/level.gd`, `src/level/level.tscn` — Setup
- `src/sim/layout.gd`, `src/kinds/placeable_kind.gd` — placed items
- `src/autoload/progress.gd` — the save
- `src/debug/phases.gd`, `src/debug/admin.gd`, `tests/balance.gd` — layouts in debug and the bot
- `docs/design/redesign.md` — "Loop"

## Feedback

## Notes
