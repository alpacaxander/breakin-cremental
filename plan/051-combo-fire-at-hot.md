---
id: 051
title: The combo fire lights at HOT
status: done
kind: build
blocked_by: [053]
---

## Original ask
> Add a ticket to make combo fire start at hot. Mark as ready.

## Intent
The combo fire (the fire that burns up from the arena's floor during a combo) lights at the HOT tier, a combo of 25, instead of at BLAZING, a combo of 60.

## Done when
- In play, the floor fire lights when a combo reaches 25 (HOT) and not before.
- `docs/combo-effects.md` ("J: combo fire") says it lights at HOT.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- It lights at HOT (`LevelHud.TIERS`: 25).

## Your call
- Whether its growth still runs from 0 at lighting to the field's full height at `COMBO_TOP`, or the curve changes so the lower tiers don't look too tall.

## Pointers
- `src/level/fx/fire.gd` — `FROM` (60 now) and `TALL`, the fire's start and growth.
- `src/level/hud.gd` — `TIERS`, the tier counts.
- `docs/combo-effects.md` — section J describes the fire.
- `tests/cases/` — the fx case checks when the fire lights.

## Feedback

## Notes
- Growth: kept as it was, 0 at lighting (now HOT) to the field's full height at `COMBO_TOP`, linear in heat. So at BLAZING the fire's target height is ~36% of the field (it was 0); the cooling keeps the visible flames lower than that. Retune `TALL` if the lower tiers look too tall in play.
- `FROM` is 25 in `src/level/fx/fire.gd`; the fx case reads `FROM`, so only its wording changed (BLAZING to HOT). Doc J says it lights at HOT and notes the owner's tuning was done with it at BLAZING.
- Gap: the `fx` shot `fire_x60` keeps its name and combo; it now shows the fire part-grown, not just lit. Not seen in motion.
