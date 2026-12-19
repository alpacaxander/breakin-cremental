---
id: 178
title: Balance Brick Density, rank 1 in level 2 phase 3
status: ready
kind: build
parent: 133
blocked_by: [177]
model: opus
---

## Original ask
> /planner Plan this ticket and a balance ticket to find out where it should go. I think rank 1 should be paced (and placed on the upgrade tree) for phase 3 of level 2.

## Intent
Use the balance bot to find where Brick Density (177) should go on the web and what it should cost, so that rank 1 is bought in level 2 phase 3 and rank 2 later on (the upgrade is meant for late level 2 and level 3). Show how much more a round pays with each rank.

## Done when
- On the best-value path, rank 1 is bought in level 2 phase 3, and rank 2 after it, on late level 2 or level 3, as far as the bot's runs show.
- Notes give each level's pay a round, combo and proc damage with ranks 0, 1 and 2, and how the phases' lengths changed against 165's.
- The node's place, price and growth are set from those runs, and `src/debug/phases.gd` and the Admin presets are recut if the path changed.
- `tests/run.sh test`, `boot` and `bot check` pass.
- Status ends at needs-input, so the user can review where it went.

## Decided
- Rank 1 is paced and placed for level 2 phase 3.
- The rules in 133 and the level-design guidelines in `docs/design/levels.md` still hold.

## Your call
- Which numbers move to get there (the density upgrade's price, growth and place on the web first; others only if the path needs it).
- How many strategies and seeds, as long as the best-value path is one of them.
- Whether to rebuild the gallery's bot report (`tests/run.sh bot page`).

## Pointers
- `plan/177-brick-density.md` (its Notes), `plan/164-balance-pass-short.md` and `plan/165-balance-pass-long.md` (how the last passes ran and the numbers they left).
- `tests/balance.gd`, `src/debug/phases.gd`, `data/upgrades/`, `src/hub/web.tscn`, `docs/design.md` ("Progression", "Where it stands").

## Feedback
> yes

## Notes
