---
id: 032
title: "Special bricks are placed by counts, then chances"
status: done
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
- `Round._roll_specials` now picks across the whole level at build (bricks on and off screen, plus every pattern copy up to the end, phase 2 around the boss included): counts first at pure random, then a chance roll per remaining brick. Copies not made yet keep their kind in `Round.ahead` and take it when `_repeat` makes them. `BrickKind.share`/`rolls()` are gone; `Balance.chance()` reads `<kind>_chance`.
- Your call: Gold Brick and Tough Brick are chances (stat `gold_chance`/`tough_chance`, 0.05 a copy); Power and Hourglass stay counts. Kind order (Power, Gold, Hourglass, Tough) settles overlaps: counts take bricks in turn, and for chances the first kind that lands wins. The boss is never special. Spread is pure random. Recorded in redesign.md under (032).
- Tests rewritten for the new rule (rules, fuzz_logic, contracts, level, state, audio). fuzz_physics needed `volley[4] = 0` on a new volley: a Spare Ball's relaunch (029) tripped it once the seeds' picks changed. `test` (fx's fire check is flaky and passed on rerun), `boot` and `bot check` pass.
