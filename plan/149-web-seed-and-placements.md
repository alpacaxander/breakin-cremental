---
id: 149
title: Damage as the web's seed; Damage % at level 2 phase 2, Ball Speed at level 2 phase 3
status: draft
kind: build
parent: 133
---

## Original ask
> Percent damage should be phase 2 level 2
> Ball speed should phase level 2 phase 3
> Damage should be seed upgrade.

## Intent
Damage becomes the web's seed node, the one owned or offered first. Damage % comes in at level 2 phase 2 and Ball Speed at level 2 phase 3. Like every placement, they're held there by price or by the node they hang off.

## Done when
- Damage is the seed (`is_seed`) in `src/hub/web.tscn`, and the web still reaches every node.
- In a full `bot paths` run, best value first buys Damage % in level 2 phase 2 and Ball Speed in level 2 phase 3.
- `src/debug/phases.gd` and the Admin presets are recut from that run, and `docs/design/upgrades.md` gives the new places.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- One resource per upgrade (133).

## Your call
- Where Paddle Speed, today's seed, goes, and what hangs off what.
- Whether a price, a gate or both hold each node back.

## Pointers
- `src/hub/web.tscn` (`is_seed`, links), `data/upgrades/damage.tres`, `damage_percent.tres`, `ball_speed.tres`, `paddle_speed.tres`.
- `src/debug/phases.gd`, `tests/balance.gd` (`bot paths`), `plan/mockups-ball/r/147-1-web-as-built.html` (where each node is bought today).
- `docs/design/upgrades.md`.

## Feedback

## Notes
