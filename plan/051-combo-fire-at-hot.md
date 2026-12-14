---
id: 051
title: The combo fire lights at HOT
status: ready
kind: build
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
- The fx case's fire check failed once and passed on reruns during ticket 032 (unrelated to that change): since this ticket touches the fire, find out whether it is flaky and make it reliable.

## Pointers
- `src/level/fx/fire.gd` — `FROM` (60 now) and `TALL`, the fire's start and growth.
- `src/level/hud.gd` — `TIERS`, the tier counts.
- `docs/combo-effects.md` — section J describes the fire.
- `tests/cases/` — the fx case checks when the fire lights.

## Feedback

## Notes
