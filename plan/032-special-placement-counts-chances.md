---
id: 032
title: "Special bricks are placed by counts, then chances"
status: running
kind: build
parent: 027
blocked_by: [031]
---

## Original ask
> With this in mind we can go back to a number of special bricks per level for certain upgrades since there is a set number of bricks per level.

> 9. Since the pattern and size of the level is predefined we can generate the entire level on start and calcualate which bricks are special. 'N' special bricks are spread out randomely in the level first then the remaining normal bricks have a calculation to run to decide which or if it is transformed into a special brick.

## Intent
When a level is generated, special bricks are chosen for the whole level at once: first each kind with a count places its N bricks at random across the level, then each remaining plain brick rolls each kind with a chance. Each upgrade says whether it adds to a count or a chance. This applies to the existing special bricks (Gold, Tough, Hourglass, Power) now, and to the new kinds as their tickets add them.

## Done when
- Specials are picked across the whole generated level, phase 2 included, when the round starts.
- An upgrade's resource file says whether it adds to a count or a chance, and both work.
- The existing special bricks use the new placement.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Counts first, spread at random; then a chance roll for each remaining plain brick.

## Your call
- Which existing upgrades are counts and which are chances.
- Which kind wins when two land on the same brick, and whether the boss can be special (assumed: no).
- How "spread out" the counted bricks are (pure random or kept apart).

## Pointers
- `src/kinds/brick_kind.gd`, `src/kinds/kinds.gd` — special brick kinds
- `src/content/upgrade.gd` — upgrade resources
- `src/sim/board.gd` — where specials are picked now
- `docs/design/redesign.md` — "Placing special bricks"

## Feedback

## Notes
