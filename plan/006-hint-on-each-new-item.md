---
id: 006
title: A hint on each newly unlocked item in Setup
status: ready
kind: build
---

## Original ask
> When a player unlocks a new item, there should be the hint on every new item.

## Intent
When the player unlocks a new placeable, the next Setup should draw attention to it with a hint, and this should happen for every new item, not only the first ones. Today the tray's hint pulses all of the tray's slots, and only in the first two Setups that have something to place. The Cannon is the only item that gets its own hint (its slot pulses and a line says how to aim it). So an item unlocked later gets no hint at all.

*(assumed)* "Item" means a placeable in the Setup tray (free-form items and placeable bricks). It does not mean special bricks or abilities.

## Done when
- The first Setup after the player unlocks a new placeable shows a hint on that item's tray slot. This happens for each placeable, whenever it is unlocked.
- The hint goes away once the player places that item, like the tray hint today.
- Each item's hint is counted in the save like the other hints, so a reset save shows them again.
- The hint table in `src/autoload/hints.gd` lists the new hint.

## Decided
- Nothing beyond the ask.

## Your call
- Whether the hint is only a pulse on the slot or also a line of text naming the item or what it does, and how it fits with the Cannon's hint.
- What happens when several new items are unlocked before the next Setup.
- How many Setups a hint keeps showing if the player doesn't place the item.

## Pointers
- `src/autoload/hints.gd` — the hint table: `tray` (pulses `Slot_*`), `cannon` (one item's slot), `until`, `times` and the SETUP context.
- `src/level/setup_ui.gd` — the tray; names each slot `Slot_<kind>`.
- `docs/design.md` — "Onboarding": hints are a line or a swelling control, never pause, never need a click.
- `docs/design/placeables.md` — the placeables and how each unlocks.
- `docs/art.md` — how hints are drawn.

## Feedback

## Notes
