---
id: 031
title: "Setup and placement come out"
status: done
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
- A level opens straight into Play (`level.gd` `start()` builds a round on an empty layout); the Summary's and the pause panel's Retry start a new round. `setup_ui.gd`, the arena's ghost and grid, the HUD's SETUP title, `Progress.layouts`/`layout()`/`set_layout()` and the bot's layout search (and `tests/layouts/`) are gone; an old save's `layouts` is ignored and dropped at the next save. Placeables nodes stay buyable but inert.
- Kept for 034 to 040: `Layout` (Item, `fits`, `fitted`, `count`, `add`, `to_data`), `PlaceableKind` and all placed-item rules and drawing; deleted only `from_data`, `item_at` and `remove`.
- Hints: O1 moved to level 1's first WAITING, ahead of the launch line; the drag, tray-pulse and Cannon-aim rows, the SETUP and PLACED moments go; the hub's Play pulse lasts until WAITING. Admin presets and `phases.gd` held no layouts, so nothing changed there.
- A new music piece that starts on Play starts at the calm mix so its drums still come in. Tests and shot lists were rewritten or trimmed (Setup, drag and placed-item shots removed); `test`, `boot`, `bot check` pass, and the level, fx, store, items, hints and play shot lists run clean. Decisions are in redesign.md's "Decided by implementers".
