---
id: 119
title: Upgrades priced in the third resource
status: draft
kind: build
parent: 113
blocked_by: [118]
---

## Original ask
> Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system.

## Intent
Let the resource 118 pays be spent: the upgrades 117's feedback picked cost it on the web. See 113.

## Done when
- The upgrades 117's feedback named are priced in the resource; the card shows the price in it and the top bar its balance, in its colour.
- Buying spends it, undo gives it back, and a save that can't afford a copy can't buy it.
- A test covers buying and undoing with the resource.
- The docs say it (`docs/design/upgrades.md` rules and list; 113's standing rules).

## Decided
- What it buys comes from 117's Feedback (the planner copies it here when 117 closes).

## Your call
- The prices.

## Pointers
- `plan/117-third-resource-mockup.md`: Feedback.
- `src/content/upgrade.gd` (`keys`, a second price), `src/autoload/progress.gd` (buy, undo, `keys()`), `src/hub/card.gd`, `src/ui/price.gd`, `src/hub/web.gd`.
- `tests/cases/hub.gd`, `tests/cases/state.gd`.

## Feedback

## Notes
